import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:multigames_client/core/offline_mode_provider.dart';
import 'package:multigames_client/l10n/app_localizations.dart';
import 'package:multigames_client/ui/app_theme.dart';
import 'package:multigames_client/ui/widgets/go_online_dialog.dart';
import 'package:multigames_client/widgets/offline_network_badge.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'test_locale.dart';

class _Offline extends OfflineModeNotifier {
  _Offline({
    required bool deviceOnline,
    required bool serverReachable,
  }) : super(autostart: false) {
    state = OfflineModeState(
      preference: OfflinePreference.offline,
      deviceOnline: deviceOnline,
      serverReachable: serverReachable,
    );
  }

  @override
  Future<OnlineUnavailableReason?> tryGoOnline() async {
    return state.onlineUnavailableReason;
  }
}

Future<void> _pumpBadge(
  WidgetTester tester, {
  required bool hasNetwork,
  VoidCallback? onPressed,
}) async {
  await tester.pumpWidget(
    ProviderScope(
      child: MaterialApp(
        locale: const Locale('ru'),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: Scaffold(
          body: OfflineNetworkBadge(
            hasNetwork: hasNetwork,
            onPressed: onPressed ?? () {},
          ),
        ),
      ),
    ),
  );
  await tester.pump();
}

void main() {
  setUp(() {
    setUpTestLocaleRu();
    AppThemeBinding.debugReset();
  });

  tearDown(AppThemeBinding.debugReset);

  testWidgets('без связи значок красный', (tester) async {
    await _pumpBadge(tester, hasNetwork: false);
    final icon = tester.widget<Icon>(find.byIcon(Icons.cloud_off_rounded));
    expect(icon.color, AppColors.danger);
    expect(find.byTooltip('Нет связи'), findsOneWidget);
  });

  testWidgets('при связи значок зелёный', (tester) async {
    await _pumpBadge(tester, hasNetwork: true);
    final icon = tester.widget<Icon>(find.byIcon(Icons.cloud_off_rounded));
    expect(icon.color, AppColors.success);
    expect(find.byTooltip('Связь есть — можно перейти в онлайн'), findsOneWidget);
  });

  testWidgets('нажатие на значок открывает диалог онлайна', (tester) async {
    var tapped = false;
    await _pumpBadge(
      tester,
      hasNetwork: true,
      onPressed: () => tapped = true,
    );
    await tester.tap(find.byKey(offlineNetworkBadgeKey));
    expect(tapped, isTrue);
  });

  testWidgets('без связи диалог не включает онлайн и показывает причину',
      (tester) async {
    SharedPreferences.setMockInitialValues({'app_locale': 'ru'});
    final offline = _Offline(deviceOnline: false, serverReachable: false);
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          offlineModeProvider.overrideWith((ref) => offline),
        ],
        child: MaterialApp(
          locale: const Locale('ru'),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: Builder(
            builder: (context) => Scaffold(
              body: TextButton(
                onPressed: () => showGoOnlineDialog(context),
                child: const Text('open'),
              ),
            ),
          ),
        ),
      ),
    );
    await tester.tap(find.text('open'));
    await tester.pumpAndSettle();
    expect(find.byType(GoOnlineDialog), findsOneWidget);
    expect(find.text('Связь появилась'), findsNothing);
    expect(find.text('Интернет снова есть. Можно перейти в онлайн или остаться в офлайне.'), findsNothing);
    expect(
      find.text(
        'Сейчас включён офлайн: без интернета доступны только Bluetooth и игры с ботами.',
      ),
      findsOneWidget,
    );
    expect(find.byKey(goOnlineCloseKey), findsOneWidget);
    expect(find.text('Перейти в онлайн'), findsOneWidget);
    expect(offline.state.isOffline, isTrue);

    await tester.tap(find.byKey(goOnlineAcceptKey));
    await tester.pumpAndSettle();
    expect(find.text('Нет подключения к интернету.'), findsOneWidget);
    expect(offline.state.isOffline, isTrue);
  });

  testWidgets('интернет есть, сервер нет — диалог не пишет что связь появилась',
      (tester) async {
    SharedPreferences.setMockInitialValues({'app_locale': 'ru'});
    final offline = _Offline(deviceOnline: true, serverReachable: false);
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          offlineModeProvider.overrideWith((ref) => offline),
        ],
        child: MaterialApp(
          locale: const Locale('ru'),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: Builder(
            builder: (context) => Scaffold(
              body: TextButton(
                onPressed: () => showGoOnlineDialog(context),
                child: const Text('open'),
              ),
            ),
          ),
        ),
      ),
    );
    await tester.tap(find.text('open'));
    await tester.pumpAndSettle();
    expect(find.text('Связь появилась'), findsNothing);
    expect(find.textContaining('Сервер всё ещё недоступен'), findsNothing);
    expect(find.byKey(goOnlineCloseKey), findsOneWidget);
    await tester.tap(find.byKey(goOnlineAcceptKey));
    await tester.pumpAndSettle();
    expect(find.text('Нет связи с сервером.'), findsOneWidget);
    expect(offline.state.isOffline, isTrue);
    expect(find.byType(GoOnlineDialog), findsOneWidget);
    await tester.tap(find.byKey(goOnlineCloseKey));
    await tester.pumpAndSettle();
    expect(find.byType(GoOnlineDialog), findsNothing);
    expect(offline.state.isOffline, isTrue);
  });

  test('возврат связи в офлайне сам не готовит автопоказ диалога', () {
    const first = OfflineModeState(
      preference: OfflinePreference.offline,
      deviceOnline: false,
      serverReachable: false,
    );
    const restored = OfflineModeState(
      preference: OfflinePreference.offline,
      deviceOnline: true,
      serverReachable: true,
    );
    expect(first.hasNetwork, isFalse);
    expect(restored.hasNetwork, isTrue);
    expect(restored.shouldOfferOnline, isTrue);
    // Автопоказа больше нет: цвет значка меняется, диалог открывает только игрок.
  });
}
