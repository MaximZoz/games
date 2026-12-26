import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_web_plugins/url_strategy.dart';
import 'package:multigames_client/core/locale_provider.dart';
import 'package:multigames_client/l10n/app_localizations.dart';

import 'core/ios_viewport_sync.dart';
import 'core/android_notify_bridge.dart';
import 'core/gamepad/gamepad_host.dart';
import 'package:multigames_client/bluetooth/bt_game_turn_notify.dart';
import 'package:multigames_client/bluetooth/bt_nearby_notify.dart';
import 'package:multigames_client/chats/bt_chat_notify.dart';
import 'core/local_notify.dart';
import 'core/offline_mode_provider.dart';
import 'core/haptics.dart';
import 'core/app_theme_provider.dart';
import 'core/graphics_quality.dart';
import 'core/settings_provider.dart';
import 'core/sfx.dart';
import 'core/ui_feedback.dart';
import 'package:multigames_ui/widgets/api_action_surface.dart';
import 'package:multigames_ui/widgets/border_animation_scope.dart';
import 'package:multigames_ui/widgets/ui_shaders.dart';
import 'core/push_lobby_join.dart';
import 'core/push_notification_nav_stub.dart'
    if (dart.library.html) 'core/push_notification_nav_web.dart'
    if (dart.library.io) 'core/push_notification_nav_io.dart' as push_nav;
import 'router.dart';
import 'ui/app_theme.dart';
import 'widgets/open_in_app_banner.dart';
import 'ui/widgets/css_safe_area.dart';
import 'ui/widgets/keyboard_inset_hud.dart';
import 'ui/widgets/zozu_boot_splash.dart';
import 'src/console_log_stub.dart'
    if (dart.library.html) 'src/console_log_web.dart' as console_log;

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  SystemChrome.setSystemUIOverlayStyle(AppOverlays.systemUi);
  UiPressFeedbackBinding.onPress = UiFeedback.tap;
  unawaited(UiShaders.load());
  // Иначе deep-link вида /games/tictactoe/lobby/:id открывает «Главную»,
  // а в адресной строке остаётся старый path (дефолт — HashUrlStrategy).
  if (kIsWeb) {
    usePathUrlStrategy();
    // Иначе клик/трекпад в Chrome/Safari даёт системное «Вставить».
    BrowserContextMenu.disableContextMenu();
    // iOS PWA: сброс visualViewport offset → hit-test совпадает с картинкой.
    installIosViewportSync();
  }
  console_log.logToBrowser('main() started');
  unawaited(primeOfflinePreference());
  if (localNotificationsSupported()) {
    unawaited(initLocalNotifications());
  }

  runZonedGuarded(() {
    runApp(
      const ProviderScope(
        child: MultiGamesApp(),
      ),
    );
    console_log.logToBrowser('runApp() called');
    WidgetsBinding.instance.addPostFrameCallback((_) {
      console_log.logToBrowser('first frame built');
    });
  }, (error, stack) {
    console_log.logErrorToBrowser(error, stack);
    debugPrint('MultiGames error: $error\n$stack');
  });
}

/// Клик по push (PWA SW или Android FCM/локальный баннер) → go_router.
final _pushNotificationNavProvider = Provider<void>((ref) {
  final router = ref.watch(goRouterProvider);
  var alive = true;
  push_nav.installPushNotificationNavigation((path) {
    unawaited(followNotificationPath(
      go: router.go,
      path: path,
      isAlive: () => alive,
      currentLocation: () {
        try {
          return router.routerDelegate.currentConfiguration.uri.toString();
        } catch (_) {
          return '';
        }
      },
    ));
  });
  ref.onDispose(() {
    alive = false;
    push_nav.uninstallPushNotificationNavigation();
  });
});

/// Без Material-ползунка поверх списков (чат, друзья, поиск и т.д.).
/// Мышь/трекпад — как touch: можно тащить горизонтальные полосы (коллекции).
class _NoScrollbarBehavior extends MaterialScrollBehavior {
  const _NoScrollbarBehavior();

  @override
  Set<PointerDeviceKind> get dragDevices => const {
        PointerDeviceKind.touch,
        PointerDeviceKind.mouse,
        PointerDeviceKind.trackpad,
        PointerDeviceKind.stylus,
        PointerDeviceKind.unknown,
      };

  @override
  Widget buildScrollbar(
    BuildContext context,
    Widget child,
    ScrollableDetails details,
  ) {
    return child;
  }
}

class MultiGamesApp extends ConsumerWidget {
  const MultiGamesApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final router = ref.watch(goRouterProvider);
    final localeChoice = ref.watch(appLocaleProvider);
    final locale = effectiveAppLocale(localeChoice);
    // Клик по push: navigate внутри SPA, без reload и splash.
    ref.watch(_pushNotificationNavProvider);
    ref.watch(androidNotifyBridgeProvider);
    ref.watch(btChatLocalNotifyProvider);
    ref.watch(btNearbyNotifyProvider);
    ref.watch(btGameTurnLocalNotifyProvider);
    ref.watch(iosTraySyncProvider);
    final soundOn = ref.watch(soundEnabledProvider);
    Sfx.setEnabled(soundOn);
    Sfx.instance.setCategories(
      games: ref.watch(soundGamesEnabledProvider),
      notifications: ref.watch(soundNotificationsEnabledProvider),
      turn: ref.watch(soundTurnEnabledProvider),
    );
    Haptics.setEnabled(ref.watch(hapticsEnabledProvider));
    Sfx.instance.warmup(unlock: false);
    final themeId = ref.watch(appThemeIdProvider);
    final palette = AppPalettes.byId(themeId);
    return MaterialApp.router(
      title: 'Zozu Games',
      debugShowCheckedModeBanner: false,
      locale: locale,
      supportedLocales: AppLocalizations.supportedLocales,
      localizationsDelegates: const [
        AppLocalizations.delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
      scrollBehavior: const _NoScrollbarBehavior(),
      theme: buildAppTheme(palette),
      routerConfig: router,
      builder: (context, child) {
        final seasonal = ref.watch(seasonalBackgroundEffectsProvider);
        final simplified = effectiveSimplifiedGraphics(
          preference: ref.watch(simplifiedGraphicsPreferenceProvider),
          context: context,
        );
        syncAppGraphicsBinding(
          seasonalEnabled: seasonal,
          simplified: simplified,
        );
        return AppThemeRebuildScope(
          themeId: Object.hash(themeId, seasonal, simplified),
          child: BorderAnimationScope(
            child: AnnotatedRegion<SystemUiOverlayStyle>(
              value: AppOverlays.forPalette(palette),
              child: SelectionContainer.disabled(
                child: Listener(
                  onPointerDown: (_) => Sfx.instance.warmup(),
                  child: BootSplashHost(
                    // Непрозрачный фон под прозрачными Scaffold: иначе на Android
                    // при смене вкладки/экрана мигает предыдущий кадр.
                    child: ColoredBox(
                      color: palette.surfaceUnified,
                      child: CssSafeArea(
                        child: FakeKeyboardInset(
                          child: GamepadHost(
                            child: Stack(
                              children: [
                                Positioned.fill(
                                  child: child ?? const SizedBox.shrink(),
                                ),
                                const OpenInAppBanner(),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}
