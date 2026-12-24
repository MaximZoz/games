// Офлайн на телефоне с Bluetooth: меню показывает те же вкладки, по которым
// оболочка разбирает нажатия. Раньше панель рисовала четыре иконки без
// «Сообщений», а нажатия считались по пяти: «Игры» открывали переписку,
// «Настройки» — каталог игр.

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:multigames_client/auth/auth_provider.dart';
import 'package:multigames_client/auth/auth_repository.dart';
import 'package:multigames_client/bluetooth/bt_hub.dart';
import 'package:multigames_client/bluetooth/bt_memory_radio.dart';
import 'package:multigames_client/bluetooth/bt_providers.dart';
import 'package:multigames_client/bluetooth/bt_radio.dart';
import 'package:multigames_client/core/offline_mode_provider.dart';
import 'package:multigames_client/core/server_link.dart';
import 'package:multigames_client/main.dart';
import 'package:multigames_client/screens/chats_layout_screen.dart';
import 'package:multigames_client/screens/chats_screen.dart';
import 'package:multigames_client/screens/games_screen.dart';
import 'package:multigames_client/screens/settings_screen.dart';
import 'package:multigames_client/ui/widgets/zozu_boot_splash.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'support/bt_test_kit.dart';

class _Offline extends OfflineModeNotifier {
  _Offline() : super(autostart: false);
}

class _Auth extends AuthStateNotifier {
  _Auth(super.ref) {
    state = AsyncValue.data(
      AuthUser(id: 'u-1', email: 'user@test.com', displayName: 'Аня'),
    );
  }

  @override
  Future<void> ensureSessionFresh() async {}
}

const _mobileNav = ValueKey('mobile-bottom-nav');
const _landscapeNav = ValueKey('phone-landscape-nav');

Finder _tab(Key nav, IconData icon) =>
    find.descendant(of: find.byKey(nav), matching: find.byIcon(icon));

Future<void> _pumpOfflineApp(
  WidgetTester tester, {
  required Size size,
  required bool bluetooth,
}) async {
  SharedPreferences.setMockInitialValues({'app_locale': 'ru'});
  tester.view.physicalSize = size;
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  final offline = _Offline();
  await offline.setPreference(OfflinePreference.offline);
  final hub = BtHub(
    radio: BtMemoryAir().join('a', state: BtRadioState.ready),
    supported: bluetooth,
    store: BtMemoryStore(),
    meshBuilder: btFastMesh,
    resetSessions: () {},
  )..setOffline(true);
  await hub.init();
  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        bootSplashEnabledProvider.overrideWith((ref) => false),
        offlineModeProvider.overrideWith((ref) => offline),
        authStateProvider.overrideWith(_Auth.new),
        btSupportedProvider.overrideWithValue(bluetooth),
        btHubProvider.overrideWith((ref) => hub),
      ],
      child: const MultiGamesApp(),
    ),
  );
  await tester.pump();
  await tester.pump(const Duration(milliseconds: 700));
}

Future<void> _tap(WidgetTester tester, Finder target) async {
  await tester.tap(target);
  await tester.pump();
  await tester.pump(const Duration(milliseconds: 400));
}

Future<void> _close(WidgetTester tester) async {
  await tester.pumpWidget(const SizedBox.shrink());
  await tester.pump(const Duration(seconds: 2));
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  setUp(ServerLink.instance.reset);
  tearDown(ServerLink.instance.reset);

  testWidgets('нижнее меню: «Сообщения» есть, каждая вкладка открывает своё',
      (tester) async {
    await _pumpOfflineApp(tester, size: const Size(390, 844), bluetooth: true);

    // Друзей без сервера нет, остальные пять вкладок — в обычном порядке.
    final icons = [
      Icons.home,
      Icons.person,
      Icons.chat_bubble_outline_rounded,
      Icons.sports_esports,
      Icons.settings,
    ];
    for (final icon in icons) {
      expect(_tab(_mobileNav, icon), findsOneWidget, reason: '$icon');
    }
    expect(_tab(_mobileNav, Icons.people), findsNothing);
    final xs = [
      for (final icon in icons) tester.getCenter(_tab(_mobileNav, icon)).dx,
    ];
    for (var i = 1; i < xs.length; i++) {
      expect(xs[i], greaterThan(xs[i - 1]), reason: 'порядок вкладок');
    }

    await _tap(tester, _tab(_mobileNav, Icons.sports_esports));
    expect(find.byType(GamesScreen), findsOneWidget);
    expect(find.byType(ChatsLayoutScreen), findsNothing);

    await _tap(tester, _tab(_mobileNav, Icons.settings));
    expect(find.byType(SettingsScreen), findsOneWidget);
    expect(find.byType(GamesScreen), findsNothing);

    await _tap(tester, _tab(_mobileNav, Icons.chat_bubble_outline_rounded));
    await tester.pump();
    await tester.pump();
    expect(find.byType(ChatsLayoutScreen), findsOneWidget);
    expect(find.byType(ChatsScreen), findsOneWidget);
    // В сообщениях Bluetooth уже включён, отдельной кнопки нет.
    expect(find.byKey(const ValueKey('bt-enable')), findsNothing);
    expect(find.byKey(const ValueKey('bt-switch')), findsOneWidget);
    expect(tester.takeException(), isNull);
    await _close(tester);
  });

  testWidgets('меню в альбоме: те же пять вкладок и те же экраны',
      (tester) async {
    debugDefaultTargetPlatformOverride = TargetPlatform.iOS;
    try {
      await _pumpOfflineApp(
        tester,
        size: const Size(844, 390),
        bluetooth: true,
      );

      expect(find.byKey(_landscapeNav), findsOneWidget);
      expect(
        _tab(_landscapeNav, Icons.chat_bubble_outline_rounded),
        findsOneWidget,
      );

      await _tap(tester, _tab(_landscapeNav, Icons.sports_esports));
      expect(find.byType(GamesScreen), findsOneWidget);

      await _tap(tester, _tab(_landscapeNav, Icons.settings));
      expect(find.byType(SettingsScreen), findsOneWidget);
      expect(find.byType(GamesScreen), findsNothing);

      await _tap(
        tester,
        _tab(_landscapeNav, Icons.chat_bubble_outline_rounded),
      );
      expect(find.byType(ChatsLayoutScreen), findsOneWidget);
      expect(find.byType(ChatsScreen), findsOneWidget);
      expect(tester.takeException(), isNull);
      await _close(tester);
    } finally {
      debugDefaultTargetPlatformOverride = null;
    }
  });

  testWidgets('без Bluetooth «Сообщений» нет, остальные вкладки на месте',
      (tester) async {
    await _pumpOfflineApp(tester, size: const Size(390, 844), bluetooth: false);

    expect(_tab(_mobileNav, Icons.chat_bubble_outline_rounded), findsNothing);
    expect(_tab(_mobileNav, Icons.people), findsNothing);

    await _tap(tester, _tab(_mobileNav, Icons.sports_esports));
    expect(find.byType(GamesScreen), findsOneWidget);

    await _tap(tester, _tab(_mobileNav, Icons.settings));
    expect(find.byType(SettingsScreen), findsOneWidget);
    expect(tester.takeException(), isNull);
    await _close(tester);
  });

  testWidgets('в офлайне на «Играх» есть вкладки «Игры» и «Лобби»',
      (tester) async {
    await _pumpOfflineApp(tester, size: const Size(390, 844), bluetooth: true);
    await _tap(tester, _tab(_mobileNav, Icons.sports_esports));
    expect(find.byType(GamesScreen), findsOneWidget);
    expect(find.byKey(const ValueKey('games-lobby-pill')), findsOneWidget);
    expect(find.text('Игры'), findsWidgets);
    expect(find.text('Лобби'), findsWidgets);
    expect(find.byKey(const ValueKey('bt-lobby-section-title')), findsNothing);

    await tester.tap(find.text('Лобби').first);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 200));
    expect(find.byType(GamesScreen), findsOneWidget);
    expect(tester.takeException(), isNull);
    await _close(tester);
  });
}
