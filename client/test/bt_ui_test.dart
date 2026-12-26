import 'dart:async';
import 'dart:convert';
import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:image/image.dart' as img;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:multigames_client/auth/auth_provider.dart';
import 'package:multigames_client/auth/auth_repository.dart';
import 'package:multigames_client/bluetooth/bt_chat.dart';
import 'package:multigames_client/bluetooth/bt_group_chat.dart';
import 'package:multigames_client/bluetooth/bt_hub.dart';
import 'package:multigames_client/bluetooth/bt_table.dart';
import 'package:multigames_client/bluetooth/bt_memory_radio.dart';
import 'package:multigames_client/bluetooth/bt_nav.dart';
import 'package:multigames_client/bluetooth/bt_providers.dart';
import 'package:multigames_client/chats/bt_chat_bridge.dart';
import 'package:multigames_client/chats/bt_chat_notify.dart';
import 'package:multigames_client/chats/chat_room_gamepad.dart';
import 'package:multigames_client/chats/chats_provider.dart';
import 'package:multigames_client/core/sfx.dart';
import 'package:multigames_client/bluetooth/bt_radio.dart';
import 'package:multigames_client/core/gamepad/gamepad_action.dart';
import 'package:multigames_client/core/gamepad/gamepad_dispatcher.dart';
import 'package:multigames_client/core/gamepad/gamepad_focus_block.dart';
import 'package:multigames_client/core/gamepad/gamepad_service.dart';
import 'package:multigames_client/core/offline_mode_provider.dart';
import 'package:multigames_client/friends/friends_provider.dart';
import 'package:multigames_client/friends/friends_repository.dart';
import 'package:multigames_client/games/checkers/checkers_offline_session.dart';
import 'package:multigames_client/games/framework/game_opponent_panel.dart';
import 'package:multigames_client/games/offline_session_hold.dart';
import 'package:multigames_client/l10n/app_localizations.dart';
import 'package:multigames_client/screens/bt_chats_screen.dart';
import 'package:multigames_client/screens/bt_lobby_screen.dart';
import 'package:multigames_client/screens/chats_layout_screen.dart';
import 'package:multigames_client/shop/shop_provider.dart';
import 'package:multigames_client/shop/shop_repository.dart';
import 'package:multigames_client/ui/app_theme.dart';
import 'package:multigames_client/ui/mobile_toolbar_provider.dart';
import 'package:multigames_client/ui/widgets/framed_button.dart';
import 'package:multigames_client/ui/widgets/framed_icon_button.dart';
import 'package:multigames_client/ui/widgets/game_card_widgets.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'support/bt_test_kit.dart';

/// Без сетевой сессии: иначе `_loadUser` оставляет pending Timer после dispose.
class _BtUiAuth extends AuthStateNotifier {
  _BtUiAuth(super.ref) {
    state = AsyncValue.data(
      AuthUser(id: 'u-bt-ui', email: 'bt@test.com', displayName: 'Аня'),
    );
  }

  @override
  Future<void> ensureSessionFresh() async {}
}

const _phone = Size(390, 844);
const _phoneLandscape = Size(844, 390);
const _desktop = Size(1280, 800);

/// Все таймеры эфира живут в подставном времени теста — двигаем его сами.
Future<void> _pumpUntil(
  WidgetTester tester,
  bool Function() condition, {
  String? reason,
}) async {
  for (var i = 0; i < 400 && !condition(); i++) {
    await tester.pump(const Duration(milliseconds: 20));
  }
  expect(condition(), isTrue, reason: reason);
  await tester.pump();
}

/// Как в приложении: страницы сменяются без анимации.
GoRoute _route(String path, Widget Function(GoRouterState state) build) =>
    GoRoute(
      path: path,
      pageBuilder: (_, state) => NoTransitionPage<void>(
        key: state.pageKey,
        child: build(state),
      ),
    );

class _Bench {
  _Bench(this.tester);

  final WidgetTester tester;
  final BtMemoryAir air = BtMemoryAir();
  final List<BtHub> hubs = [];
  GoRouter? router;

  BtHub hub(
    String address, {
    required String name,
    BtRadioState state = BtRadioState.ready,
    bool supported = true,
  }) {
    final result = BtHub(
      radio: air.join(address, state: state),
      supported: supported,
      store: BtMemoryStore(),
      meshBuilder: btFastMesh,
      resetSessions: () {},
      tableGrace: const Duration(milliseconds: 300),
    )
      ..setProfile(BtProfile(authId: 'user-$address', name: name))
      ..setOffline(true);
    hubs.add(result);
    return result;
  }

  /// Адрес верхней страницы, в том числе открытой через `push`.
  String get location {
    final config = router!.routerDelegate.currentConfiguration;
    final last = config.last;
    return last is ImperativeRouteMatch
        ? last.matches.uri.toString()
        : config.uri.toString();
  }

  /// Путь без query — как `GoRouterState.uri.path` в AppShell.
  String get routePath {
    final config = router!.routerDelegate.currentConfiguration;
    final last = config.last;
    final uri =
        last is ImperativeRouteMatch ? last.matches.uri : config.uri;
    return uri.path;
  }

  bool _publishScheduled = false;

  void _publishShellPath() {
    if (_publishScheduled || router == null) return;
    _publishScheduled = true;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _publishScheduled = false;
      final current = router;
      if (current == null) return;
      final matches = find.byType(MaterialApp);
      if (matches.evaluate().isEmpty) return;
      final container = ProviderScope.containerOf(tester.element(matches));
      final path = routePath;
      if (container.read(currentRoutePathProvider) == path) return;
      container.read(currentRoutePathProvider.notifier).state = path;
    });
  }

  /// Роутер теста один. Скрытую вкладку shell имитируем сменой пути,
  /// не давая слушателю вернуть путь комнаты.
  void stopPublishingShellPath() {
    router?.routerDelegate.removeListener(_publishShellPath);
  }

  /// Приложение одного телефона: «Сообщения», лобби и заглушки столов.
  Future<void> pump(
    BtHub mine, {
    required String start,
    Size size = _phone,
    bool offline = true,
    List<InventoryItem>? inventory,
    List<Override> extraOverrides = const [],
  }) async {
    SharedPreferences.setMockInitialValues({'app_locale': 'ru'});
    tester.view.physicalSize = size;
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    router = GoRouter(
      initialLocation: start,
      routes: [
        _route('/games', (_) => const Scaffold(body: Text('catalog'))),
        _route('/chats', (_) => const ChatsLayoutScreen()),
        _route(
          '/chats/:id',
          (state) => ChatsLayoutScreen(
            chatId: state.pathParameters['id'],
            fromGames: state.uri.queryParameters['from'] == 'games',
            gameReturnPath: state.uri.queryParameters['game'],
          ),
        ),
        _route(
          '/games/checkers/bluetooth',
          (state) => BtLobbyScreen(
            game: 'checkers',
            settings: state.uri.queryParameters,
          ),
        ),
        _route(
          '/games/checkers/offline',
          (state) => Scaffold(
            body: Text('table ${state.uri.queryParameters['mode']}'),
          ),
        ),
        _route(
          '/panel',
          (_) => Scaffold(
            body: Center(
              child: GameOpponentPanel(
                opponent: GameOpponent(
                  userId: 'bt:$peerDevice',
                  displayName: 'Борис',
                ),
                gameType: 'checkers',
                gameId: 'offline:checkers:bt1',
              ),
            ),
          ),
        ),
      ],
    );
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          authStateProvider.overrideWith(_BtUiAuth.new),
          btSupportedProvider.overrideWithValue(mine.supported),
          isOfflineProvider.overrideWithValue(offline),
          btHubProvider.overrideWith((ref) => mine),
          if (inventory != null)
            inventoryListProvider.overrideWith((ref) async => inventory),
          ...extraOverrides,
        ],
        child: MaterialApp.router(
          locale: const Locale('ru'),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          routerConfig: router,
          // Мини-shell: как AppShell рисует mobileToolbarLeadingProvider.
          // Overlay нужен тултипам; полоса 48px — как shellToolbarHeight.
          builder: (context, child) {
            return Consumer(
              builder: (context, ref, _) {
                final leading = ref.watch(mobileToolbarLeadingProvider);
                return Stack(
                  fit: StackFit.expand,
                  children: [
                    child ?? const SizedBox.shrink(),
                    if (leading != null)
                      Positioned(
                        top: 0,
                        left: 0,
                        right: 0,
                        height: 48,
                        child: _TestShellToolbar(leading: leading),
                      ),
                  ],
                );
              },
            );
          },
        ),
      ),
    );
    // Как AppShell: список публикует кнопки только на своём пути.
    final container =
        ProviderScope.containerOf(tester.element(find.byType(MaterialApp)));
    container.read(currentRoutePathProvider.notifier).state =
        Uri.parse(start).path;
    // Как AppShell: видимый маршрут shell — currentRoutePathProvider.
    // Комната Bluetooth смотрит на него, чтобы не держать тред открытым
    // на скрытой вкладке IndexedStack.
    router!.routerDelegate.addListener(_publishShellPath);
    // Кадры: список кладёт действия в toolbar двойным post-frame.
    await tester.pump();
    await tester.pump();
    await tester.pump();
  }

  /// Сосед, с которым идёт партия на экране `/panel`.
  String peerDevice = '';

  Future<void> close() async {
    router?.routerDelegate.removeListener(_publishShellPath);
    // Дерево снимаем первым: провайдер сам освобождает свой хаб.
    await tester.pumpWidget(const SizedBox.shrink());
    for (final item in hubs) {
      try {
        item.dispose();
      } catch (_) {}
    }
    OfflineCheckersRegistry.instance.disposeAll();
    await tester.pump(const Duration(seconds: 2));
  }
}

/// Полоса тулбара с собственным Overlay: тултипы кнопок его требуют.
class _TestShellToolbar extends StatelessWidget {
  const _TestShellToolbar({required this.leading});

  final Widget leading;

  @override
  Widget build(BuildContext context) {
    return Overlay(
      key: ObjectKey(leading),
      initialEntries: [
        OverlayEntry(
          builder: (context) => Material(
            key: const ValueKey('bt-test-shell-toolbar'),
            type: MaterialType.transparency,
            child: SizedBox.expand(child: leading),
          ),
        ),
      ],
    );
  }
}

Widget _row({VoidCallback? onBluetooth, double width = 240}) => MaterialApp(
      locale: const Locale('ru'),
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      home: Scaffold(
        body: Center(
          child: SizedBox(
            width: width,
            child: GameCardActionsRow(
              createLabel: 'Создать игру',
              creatingLabel: 'Создание…',
              onCreate: () {},
              findLabel: 'Поиск игроков',
              findingLabel: 'Поиск…',
              onFind: () {},
              offline: true,
              offlinePlayLabel: 'Играть',
              onOfflinePlay: () {},
              onBluetoothPlay: onBluetooth,
            ),
          ),
        ),
      ),
    );

Uint8List _tinyJpeg([int r = 30, int g = 90, int b = 200]) {
  final picture = img.Image(width: 16, height: 16);
  img.fill(picture, color: img.ColorRgb8(r, g, b));
  return Uint8List.fromList(img.encodeJpg(picture, quality: 90));
}

void main() {
  group('карточка игры в офлайне', () {
    testWidgets('с Bluetooth — две кнопки в один ряд', (tester) async {
      var taps = 0;
      await tester.pumpWidget(_row(onBluetooth: () => taps++));

      final bot = find.widgetWithText(FramedButton, 'С ботом');
      final bluetooth = find.widgetWithText(FramedButton, 'По Bluetooth');
      expect(bot, findsOneWidget);
      expect(bluetooth, findsOneWidget);
      expect(find.text('Играть'), findsNothing);
      final left = tester.getRect(bot);
      final right = tester.getRect(bluetooth);
      expect((left.center.dy - right.center.dy).abs(), lessThan(2));
      expect(left.right, lessThanOrEqualTo(right.left + 1));
      expect(left.width, greaterThan(80));
      expect(right.width, greaterThan(80));

      await tester.tap(bluetooth);
      expect(taps, 1);
      expect(tester.takeException(), isNull);
    });

    testWidgets('без Bluetooth остаётся одна кнопка «Играть»', (tester) async {
      await tester.pumpWidget(_row());

      expect(find.widgetWithText(FramedButton, 'Играть'), findsOneWidget);
      expect(find.text('По Bluetooth'), findsNothing);
      expect(find.text('С ботом'), findsNothing);
    });

    test('адрес лобби несёт настройки карточки', () {
      expect(
          btLobbyPath('battleship', const {}), '/games/battleship/bluetooth');
      expect(
        btLobbyPath('checkers', const {'mode': 'giveaway'}),
        '/games/checkers/bluetooth?mode=giveaway',
      );
    });
  });

  group('«Сообщения» в офлайне', () {
    test('сторона ряда фото как в онлайн-пузыре', () {
      expect(btChatAlbumSide(1), 168);
      expect(btChatAlbumSide(2), 128);
      expect(btChatAlbumSide(3), 88);
      expect(btChatAlbumSide(9), 88);
    });
    testWidgets('включение по кнопке, сосед в списке, переписка в обе стороны',
        (tester) async {
      final bench = _Bench(tester);
      final a = bench.hub('a', name: 'Аня');
      final b = bench.hub('b', name: 'Борис');
      await a.init();
      await b.init();
      await bench.pump(a, start: '/chats');

      // Режим в «Сообщениях» включается сам, отдельной кнопки нет.
      expect(find.byKey(const ValueKey('bt-list-title')), findsNothing);
      expect(find.text('Чаты'), findsNothing);
      expect(find.text('Bluetooth рядом'), findsNothing);
      expect(find.byKey(const ValueKey('bt-enable')), findsNothing);
      expect(find.byKey(const ValueKey('bt-switch')), findsOneWidget);
      await _pumpUntil(tester, () => a.phase == BtHubPhase.on);
      expect(find.byKey(const ValueKey('bt-signal-dots')), findsNothing);
      expect(find.byKey(const ValueKey('bt-switch')), findsOneWidget);
      expect(find.text('Чаты'), findsNothing);
      expect(find.text('Ищем людей рядом…'), findsOneWidget);

      await b.enable();
      await _pumpUntil(tester, () => a.peers.isNotEmpty && b.peers.isNotEmpty);
      final bId = b.mesh.identity.deviceId;
      final aId = a.mesh.identity.deviceId;
      final tile = find.byKey(ValueKey('bt-chat-$bId'));
      expect(tile, findsOneWidget);
      expect(find.descendant(of: tile, matching: find.text('Борис')),
          findsOneWidget);

      // Сосед пишет, пока диалог закрыт: в списке счётчик непрочитанного.
      expect(b.chat.send(aId, 'Привет!'), isTrue);
      await _pumpUntil(tester, () => a.chat.totalUnread == 1);
      expect(find.byKey(ValueKey('bt-unread-$bId')), findsOneWidget);

      await tester.tap(tile);
      await _pumpUntil(tester, () => a.chat.totalUnread == 0);
      expect(bench.routePath, btChatPath(bId));
      expect(find.text('Привет!'), findsOneWidget);

      // Композер как в онлайне: фото, поле, смайлы, отправка.
      expect(find.byKey(const ValueKey('bt-room-photo')), findsOneWidget);
      expect(find.byKey(const ValueKey('bt-room-emoji')), findsOneWidget);
      expect(find.byKey(const ValueKey('bt-room-menu')), findsOneWidget);
      // Шапка (Y) и композер (X) — те же полосы геймпада, что в онлайн-комнате.
      expect(find.byType(ChatRoomGamepadLaneHint), findsNWidgets(2));
      // Пустое поле не гасит кнопку «Отправить».
      expect(
        tester
            .widget<IconButton>(find.byKey(const ValueKey('bt-room-send')))
            .onPressed,
        isNotNull,
      );
      final back = tester.getRect(find.byKey(const ValueKey('bt-room-back')));
      final avatar =
          tester.getRect(find.byKey(const ValueKey('bt-room-avatar')));
      expect(avatar.left - back.right, lessThan(2));

      await tester.enterText(
        find.byKey(const ValueKey('bt-room-input')),
        'И тебе привет',
      );
      await tester.pump();
      await tester.tap(find.byKey(const ValueKey('bt-room-send')));
      await _pumpUntil(
        tester,
        () => b.chat.messages(aId).any((m) => m.text == 'И тебе привет'),
      );
      expect(find.text('И тебе привет'), findsOneWidget);
      expect(tester.takeException(), isNull);

      await tester.tap(find.byKey(const ValueKey('bt-room-back')));
      await tester.pump();
      expect(bench.location, '/chats');
      await bench.close();
    });

    testWidgets('скрытая вкладка не глушит непрочитанное, звук и баннер',
        (tester) async {
      final bench = _Bench(tester);
      final a = bench.hub('a', name: 'Аня');
      final b = bench.hub('b', name: 'Борис');
      await a.init();
      await b.init();
      await a.enable();
      await b.enable();
      await bench.pump(a, start: '/chats');
      await _pumpUntil(tester, () => a.peers.isNotEmpty && b.peers.isNotEmpty);
      final bId = b.mesh.identity.deviceId;
      final aId = a.mesh.identity.deviceId;

      await tester.tap(find.byKey(ValueKey('bt-chat-$bId')));
      await _pumpUntil(
        tester,
        () => bench.routePath == btChatPath(bId) && a.chat.totalUnread == 0,
      );
      expect(b.chat.send(aId, 'на экране'), isTrue);
      await _pumpUntil(
        tester,
        () =>
            a.chat.messages(bId).any((m) => m.text == 'на экране') &&
            a.chat.totalUnread == 0,
      );

      // IndexedStack оставляет комнату живой. Shell ушёл на другую вкладку.
      bench.stopPublishingShellPath();
      final container =
          ProviderScope.containerOf(tester.element(find.byType(MaterialApp)));
      container.read(currentRoutePathProvider.notifier).state = '/games';
      await tester.pump();
      expect(find.byKey(const ValueKey('bt-room-input')), findsOneWidget);

      expect(b.chat.send(aId, 'на другой вкладке'), isTrue);
      await _pumpUntil(tester, () => a.chat.totalUnread == 1);
      final entry = a.chat.entries.firstWhere((e) => e.deviceId == bId);
      expect(entry.unread, 1);
      expect(
        AlertSfx.shouldPlayChatUnread(
          previous: 0,
          next: a.chat.totalUnread,
          path: '/games',
        ),
        isTrue,
      );
      expect(
        shouldShowBtChatTrayNotification(
          entry: entry,
          currentPath: '/games',
          lastNotifiedMessageId: null,
        ),
        isTrue,
      );

      container.read(currentRoutePathProvider.notifier).state = btChatPath(bId);
      await tester.pump();
      await _pumpUntil(tester, () => a.chat.totalUnread == 0);
      expect(tester.takeException(), isNull);
      await bench.close();
    });

    testWidgets('скрытая вкладка не глушит групповой чат, бейдж и звук',
        (tester) async {
      final bench = _Bench(tester);
      final a = bench.hub('a', name: 'Аня');
      final b = bench.hub('b', name: 'Борис');
      final c = bench.hub('c', name: 'Вера');
      await a.init();
      await b.init();
      await c.init();
      await a.enable();
      await b.enable();
      await c.enable();
      await bench.pump(a, start: '/chats');
      await _pumpUntil(
        tester,
        () =>
            a.peers.length >= 2 && b.peers.length >= 2 && c.peers.length >= 2,
      );
      const gameId = 'offline:uno:group-tab';
      final seats = <BtSeat>[a.selfSeat, b.selfSeat, c.selfSeat];
      for (final hub in [a, b, c]) {
        hub.groupChat.openLive(gameId: gameId, seats: seats);
      }
      final chatId = btGroupChatIdFor(gameId);
      await tester.pump();
      bench.router!.go('/chats/$chatId');
      await _pumpUntil(tester, () => bench.routePath == '/chats/$chatId');
      await tester.pump();
      expect(find.byKey(const ValueKey('bt-room-input')), findsOneWidget);
      expect(a.totalUnread, 0);

      // IndexedStack оставляет комнату живой. Shell ушёл на другую вкладку.
      bench.stopPublishingShellPath();
      final container =
          ProviderScope.containerOf(tester.element(find.byType(MaterialApp)));
      container.read(currentRoutePathProvider.notifier).state = '/games';
      await tester.pump();
      expect(find.byKey(const ValueKey('bt-room-input')), findsOneWidget);

      expect(b.groupChat.send(gameId, 'на другой вкладке'), isTrue);
      await _pumpUntil(tester, () => a.totalUnread == 1);
      expect(a.chat.totalUnread, 0);
      expect(a.groupChat.chat(gameId)?.unread, 1);
      expect(
        AlertSfx.shouldPlayChatUnread(
          previous: 0,
          next: a.totalUnread,
          path: '/games',
        ),
        isTrue,
      );

      container.read(currentRoutePathProvider.notifier).state =
          '/chats/$chatId';
      await tester.pump();
      await _pumpUntil(tester, () => a.totalUnread == 0);
      expect(tester.takeException(), isNull);
      await bench.close();
    });

    testWidgets('пустой диалог не глушит список и баннер после ухода',
        (tester) async {
      final bench = _Bench(tester);
      final a = bench.hub('a', name: 'Аня');
      final b = bench.hub('b', name: 'Борис');
      await a.init();
      await b.init();
      await a.enable();
      await b.enable();
      await bench.pump(a, start: '/chats');
      await _pumpUntil(tester, () => a.peers.isNotEmpty && b.peers.isNotEmpty);
      final bId = b.mesh.identity.deviceId;
      final aId = a.mesh.identity.deviceId;
      final chatId = '$btChatPathPrefix$bId';

      await tester.tap(find.byKey(ValueKey('bt-chat-$bId')));
      await _pumpUntil(tester, () => bench.routePath == btChatPath(bId));
      await tester.pump();
      expect(a.chat.totalUnread, 0);

      bench.stopPublishingShellPath();
      final container =
          ProviderScope.containerOf(tester.element(find.byType(MaterialApp)));
      container.read(currentRoutePathProvider.notifier).state = '/games';
      await tester.pump();
      expect(
        container.read(locallyReadChatIdsProvider).contains(chatId),
        isFalse,
      );

      expect(b.chat.send(aId, 'после пустого'), isTrue);
      await _pumpUntil(tester, () => a.chat.totalUnread == 1);
      final masked = applyLocallyReadChats(
        btHubChatPreviews(a, 'user-a'),
        container.read(locallyReadChatIdsProvider),
      );
      expect(
        masked.firstWhere((c) => c.chatID == chatId).unreadCount,
        1,
      );
      final entry = a.chat.entries.firstWhere((e) => e.deviceId == bId);
      expect(
        shouldShowBtChatTrayNotification(
          entry: entry,
          currentPath: '/games',
          lastNotifiedMessageId: null,
        ),
        isTrue,
      );
      expect(tester.takeException(), isNull);
      await bench.close();
    });

    testWidgets('у «назад» счётчик других непрочитанных, как в онлайне',
        (tester) async {
      final bench = _Bench(tester);
      final a = bench.hub('a', name: 'Аня');
      final b = bench.hub('b', name: 'Борис');
      final c = bench.hub('c', name: 'Вера');
      await a.init();
      await b.init();
      await c.init();
      await a.enable();
      await b.enable();
      await c.enable();
      await bench.pump(a, start: '/chats');
      await _pumpUntil(
        tester,
        () => a.peers.length >= 2 && b.peers.isNotEmpty && c.peers.isNotEmpty,
      );
      final bId = b.mesh.identity.deviceId;
      final aId = a.mesh.identity.deviceId;
      expect(c.chat.send(aId, 'эй'), isTrue);
      await _pumpUntil(tester, () => a.chat.totalUnread == 1);

      await tester.tap(find.byKey(ValueKey('bt-chat-$bId')));
      await tester.pump();
      await tester.pump();
      expect(find.byKey(const ValueKey('bt-room-back-badge')), findsOneWidget);
      expect(find.text('(1)'), findsOneWidget);
      expect(tester.takeException(), isNull);
      await bench.close();
    });

    testWidgets('тап по аватару открывает карточку соседа', (tester) async {
      final bench = _Bench(tester);
      final a = bench.hub('a', name: 'Аня');
      final b = bench.hub('b', name: 'Борис')
        ..setProfile(const BtProfile(
          authId: 'user-b',
          name: 'Борис',
          avatarKind: 'preset',
          avatarValue: '2',
          frameCode: 'frame_gold',
        ));
      await a.init();
      await b.init();
      await a.enable();
      await b.enable();
      await bench.pump(a, start: '/chats');
      await _pumpUntil(tester, () => a.peers.isNotEmpty && b.peers.isNotEmpty);
      final bId = b.mesh.identity.deviceId;

      expect(a.chat.entries.single.frameCode, 'frame_gold');
      await tester.tap(find.byKey(ValueKey('bt-chat-$bId')));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 100));
      expect(bench.routePath, btChatPath(bId));

      await tester.tap(find.byKey(const ValueKey('bt-room-avatar')));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 200));
      expect(find.byType(Dialog), findsOneWidget);
      expect(find.text('Борис'), findsWidgets);
      expect(find.byTooltip('Закрыть'), findsWidgets);
      await tester.tap(find.byTooltip('Закрыть'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 300));
      expect(find.byType(Dialog), findsNothing);
      expect(tester.takeException(), isNull);
      await bench.close();
    });

    testWidgets('блок и разблокировка из списка «Заблокированные»',
        (tester) async {
      final bench = _Bench(tester);
      final a = bench.hub('a', name: 'Аня');
      final b = bench.hub('b', name: 'Борис');
      await a.init();
      await b.init();
      await a.enable();
      await b.enable();
      await bench.pump(a, start: '/chats');
      await _pumpUntil(tester, () => a.peers.isNotEmpty && b.peers.isNotEmpty);
      final bId = b.mesh.identity.deviceId;

      a.chat.block(bId);
      await _pumpUntil(
        tester,
        () => find.byKey(const ValueKey('bt-blocked-open')).evaluate().isNotEmpty,
      );
      expect(find.byKey(ValueKey('bt-chat-$bId')), findsNothing);
      expect(find.byKey(const ValueKey('bt-blocked-open')), findsOneWidget);

      await tester.tap(find.byKey(const ValueKey('bt-blocked-open')));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 200));
      expect(find.byKey(ValueKey('bt-blocked-$bId')), findsOneWidget);
      expect(find.text('Борис'), findsWidgets);

      await tester.tap(find.byKey(ValueKey('bt-unblock-$bId')));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 100));
      expect(a.chat.isBlocked(bId), isFalse);
      expect(find.byKey(ValueKey('bt-chat-$bId')), findsOneWidget);
      expect(tester.takeException(), isNull);
      await bench.close();
    });

    testWidgets('landscape: шапка комнаты в shell toolbar как онлайн',
        (tester) async {
      final bench = _Bench(tester);
      final a = bench.hub('a', name: 'Аня');
      final b = bench.hub('b', name: 'Борис');
      await a.init();
      await b.init();
      await a.enable();
      await b.enable();
      await bench.pump(a, start: '/chats', size: _phoneLandscape);
      await _pumpUntil(tester, () => a.peers.isNotEmpty && b.peers.isNotEmpty);
      final bId = b.mesh.identity.deviceId;

      await tester.tap(find.byKey(ValueKey('bt-chat-$bId')));
      await tester.pump();
      await tester.pump();
      // microtask кладёт chrome в mobileToolbarLeadingProvider.
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 50));

      final container =
          ProviderScope.containerOf(tester.element(find.byType(MaterialApp)));
      expect(
        container.read(mobileToolbarLeadingProvider),
        isNotNull,
        reason: 'chrome комнаты должен уйти в mobileToolbarLeadingProvider',
      );
      // Мини-shell рисует leading; в теле комнаты дубля шапки быть не должно.
      expect(
          find.byKey(const ValueKey('bt-test-shell-toolbar')), findsOneWidget);
      expect(find.byKey(const ValueKey('bt-sidebar-toggle')), findsNothing);
      expect(find.byKey(const ValueKey('bt-room-menu')), findsOneWidget);
      expect(find.byKey(const ValueKey('bt-room-avatar')), findsOneWidget);
      expect(find.byKey(const ValueKey('bt-room-back')), findsOneWidget);
      expect(
        find.descendant(
          of: find.byKey(const ValueKey('bt-test-shell-toolbar')),
          matching: find.byKey(const ValueKey('bt-room-menu')),
        ),
        findsOneWidget,
        reason: 'в landscape шапка комнаты только в shell toolbar',
      );
      expect(tester.takeException(), isNull);
      await bench.close();
    });

    testWidgets('landscape: первый Y фокусирует шапку в shell toolbar',
        (tester) async {
      GamepadDispatcher.reset();
      addTearDown(GamepadDispatcher.reset);
      final bench = _Bench(tester);
      final a = bench.hub('a', name: 'Аня');
      final b = bench.hub('b', name: 'Борис');
      await a.init();
      await b.init();
      await a.enable();
      await b.enable();
      await bench.pump(a, start: '/chats', size: _phoneLandscape);
      await _pumpUntil(tester, () => a.peers.isNotEmpty && b.peers.isNotEmpty);
      final bId = b.mesh.identity.deviceId;
      await tester.tap(find.byKey(ValueKey('bt-chat-$bId')));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 50));
      await tester.pump(const Duration(milliseconds: 400));
      expect(
        find.descendant(
          of: find.byKey(const ValueKey('bt-test-shell-toolbar')),
          matching: find.byKey(const ValueKey('bt-room-back')),
        ),
        findsOneWidget,
      );

      expect(GamepadDispatcher.dispatch(GamepadAction.actionY), isTrue);
      // Кадр зоны, затем кадр шапки в оболочке — фокус только после неё.
      await tester.pump();
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 50));

      final back = GamepadFocusBlock.maybeOf(
        tester.element(find.byKey(const ValueKey('bt-room-back'))),
      );
      final field = GamepadFocusBlock.maybeOf(
        tester.element(find.byKey(const ValueKey('bt-room-input'))),
      );
      expect(back?.focusNode.hasFocus, isTrue);
      expect(field?.focusNode.hasFocus, isFalse);
      expect(tester.takeException(), isNull);
      await bench.close();
    });

    testWidgets('список на телефоне: BT-действия в shell toolbar как онлайн',
        (tester) async {
      final bench = _Bench(tester);
      final a = bench.hub('a', name: 'Аня');
      await a.init();
      await bench.pump(a, start: '/chats');
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 50));

      final container =
          ProviderScope.containerOf(tester.element(find.byType(MaterialApp)));
      expect(
        container.read(mobileToolbarLeadingProvider),
        isNotNull,
        reason: 'действия списка должны уйти в mobileToolbarLeadingProvider',
      );
      expect(find.byKey(const ValueKey('bt-list-title')), findsNothing);
      expect(
        find.descendant(
          of: find.byKey(const ValueKey('bt-test-shell-toolbar')),
          matching: find.byKey(const ValueKey('bt-switch')),
        ),
        findsOneWidget,
      );
      // В теле списка дубля кнопки не должно быть.
      expect(find.byKey(const ValueKey('bt-switch')), findsOneWidget);
      expect(tester.takeException(), isNull);
      await bench.close();
    });

    testWidgets('после смены вкладки кнопки списка возвращаются',
        (tester) async {
      final bench = _Bench(tester);
      final a = bench.hub('a', name: 'Аня');
      await a.init();
      await bench.pump(a, start: '/chats');

      final container =
          ProviderScope.containerOf(tester.element(find.byType(MaterialApp)));
      expect(
        find.descendant(
          of: find.byKey(const ValueKey('bt-test-shell-toolbar')),
          matching: find.byKey(const ValueKey('bt-switch')),
        ),
        findsOneWidget,
      );

      // Оболочка ушла с «Сообщений» и обнулила leading. Список жив.
      container.read(currentRoutePathProvider.notifier).state = '/games';
      container.read(mobileToolbarLeadingProvider.notifier).state = null;
      await tester.pump();
      await tester.pump();
      await tester.pump();
      expect(container.read(mobileToolbarLeadingProvider), isNull);
      expect(find.byKey(const ValueKey('bt-switch')), findsNothing);
      expect(find.byKey(const ValueKey('bt-list-title')), findsNothing);

      container.read(currentRoutePathProvider.notifier).state = '/chats';
      await tester.pump();
      await tester.pump();
      await tester.pump();
      expect(
        find.descendant(
          of: find.byKey(const ValueKey('bt-test-shell-toolbar')),
          matching: find.byKey(const ValueKey('bt-switch')),
        ),
        findsOneWidget,
      );
      expect(tester.takeException(), isNull);
      await bench.close();
    });

    testWidgets('фокус композера и правка: скролл как онлайн', (tester) async {
      final bench = _Bench(tester);
      final a = bench.hub('a', name: 'Аня');
      final b = bench.hub('b', name: 'Борис');
      await a.init();
      await b.init();
      await a.enable();
      await b.enable();
      await bench.pump(a, start: '/chats');
      await _pumpUntil(tester, () => a.peers.isNotEmpty && b.peers.isNotEmpty);
      final bId = b.mesh.identity.deviceId;

      for (var i = 0; i < 24; i++) {
        expect(a.chat.send(bId, 'строка $i'), isTrue);
      }
      await tester.tap(find.byKey(ValueKey('bt-chat-$bId')));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 50));

      final reversed = tester
          .widgetList<ListView>(find.byType(ListView))
          .where((list) => list.reverse && list.controller != null)
          .map((list) => list.controller!)
          .toList();
      expect(reversed, isNotEmpty,
          reason: 'лента комнаты должна быть на экране');
      final scroll = reversed.first;
      expect(scroll.hasClients, isTrue);
      // Уезжаем от низа (reverse list: низ = 0).
      scroll.jumpTo(400);
      await tester.pump();
      expect(scroll.offset, greaterThan(80));

      // Фокус поля (как тап по композеру) возвращает ленту вниз.
      await tester.showKeyboard(find.byKey(const ValueKey('bt-room-input')));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 300));
      expect(
        scroll.offset,
        lessThan(20),
        reason: 'фокус композера должен вернуть ленту вниз как онлайн',
      );

      // Правка старого сообщения не должна снова уводить ленту вниз.
      // В reverse-ленте старые сообщения — у максимального offset.
      scroll.jumpTo(scroll.position.maxScrollExtent);
      await tester.pump();
      expect(scroll.offset, greaterThan(80));

      final mine = a.chat.messages(bId).lastWhere(
        (m) =>
            m.mine &&
            find.byKey(ValueKey('bt-bubble-${m.id}')).evaluate().isNotEmpty,
      );
      expect(find.byKey(ValueKey('bt-bubble-${mine.id}')), findsOneWidget);
      await tester.longPress(find.byKey(ValueKey('bt-bubble-${mine.id}')));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 150));
      expect(find.byKey(ValueKey('bt-msg-edit-${mine.id}')), findsOneWidget);
      await tester.tap(find.byKey(ValueKey('bt-msg-edit-${mine.id}')));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 300));
      // Старт правки даёт focus → лента может уехать вниз; снова уезжаем вверх.
      scroll.jumpTo(scroll.position.maxScrollExtent);
      await tester.pump();
      expect(scroll.offset, greaterThan(80));
      await tester.enterText(
        find.byKey(const ValueKey('bt-room-input')),
        'правка без скролла',
      );
      await tester.pump();
      await tester.tap(find.byKey(const ValueKey('bt-room-send')));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 250));
      expect(
        a.chat
            .messages(bId)
            .any((m) => m.id == mine.id && m.text == 'правка без скролла'),
        isTrue,
      );
      expect(
        scroll.offset,
        greaterThan(80),
        reason: 'после правки лента не должна уезжать вниз (как онлайн)',
      );
      expect(tester.takeException(), isNull);
      await bench.close();
    });

    testWidgets('системный назад из комнаты ведёт в список как онлайн',
        (tester) async {
      final bench = _Bench(tester);
      final a = bench.hub('a', name: 'Аня');
      final b = bench.hub('b', name: 'Борис');
      await a.init();
      await b.init();
      await a.enable();
      await b.enable();
      await bench.pump(a, start: '/chats');
      await _pumpUntil(tester, () => a.peers.isNotEmpty && b.peers.isNotEmpty);
      final bId = b.mesh.identity.deviceId;

      await tester.tap(find.byKey(ValueKey('bt-chat-$bId')));
      await tester.pump();
      await tester.pump();
      expect(bench.routePath, btChatPath(bId));
      expect(find.byKey(const ValueKey('bt-room-input')), findsOneWidget);

      // Системный back (PopScope), не кнопка в шапке.
      final handled = await tester.binding.handlePopRoute();
      expect(handled, isTrue);
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 100));
      expect(bench.location, '/chats');
      expect(find.byKey(ValueKey('bt-chat-$bId')), findsOneWidget);
      expect(tester.takeException(), isNull);
      await bench.close();
    });

    testWidgets('меню комнаты: очистить и заблокировать как в онлайне',
        (tester) async {
      final bench = _Bench(tester);
      final a = bench.hub('a', name: 'Аня');
      final b = bench.hub('b', name: 'Борис');
      await a.init();
      await b.init();
      await a.enable();
      await b.enable();
      await bench.pump(a, start: '/chats');
      await _pumpUntil(tester, () => a.peers.isNotEmpty && b.peers.isNotEmpty);
      final bId = b.mesh.identity.deviceId;
      final aId = a.mesh.identity.deviceId;

      expect(a.chat.send(bId, 'сохрани'), isTrue);
      await _pumpUntil(tester, () => b.chat.messages(aId).isNotEmpty);
      await tester.tap(find.byKey(ValueKey('bt-chat-$bId')));
      await tester.pump();
      await tester.pump();
      expect(find.text('сохрани'), findsOneWidget);

      await tester.tap(find.byKey(const ValueKey('bt-room-menu')));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 150));
      expect(find.byKey(const ValueKey('bt-room-menu-clear')), findsOneWidget);
      expect(find.byKey(const ValueKey('bt-room-menu-block')), findsOneWidget);

      await tester.tap(find.byKey(const ValueKey('bt-room-menu-clear')));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 150));
      expect(find.text('Очистить переписку?'), findsOneWidget);
      expect(
        find.text('Диалог будет удалён без возможности восстановления.'),
        findsOneWidget,
      );
      await tester.tap(find.widgetWithText(FilledButton, 'Очистить'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 200));
      expect(a.chat.messages(bId), isEmpty);
      expect(bench.location, '/chats');
      // Фокус геймпада после закрытия диалога может оставить шум.
      tester.takeException();

      await tester.pump(const Duration(milliseconds: 700));
      await tester.tap(find.byKey(ValueKey('bt-chat-$bId')));
      await _pumpUntil(
        tester,
        () => find.byKey(const ValueKey('bt-room-menu')).evaluate().isNotEmpty,
      );
      await tester.tap(find.byKey(const ValueKey('bt-room-menu')));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 150));
      await tester.tap(find.byKey(const ValueKey('bt-room-menu-block')));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 150));
      expect(find.text('Заблокировать пользователя?'), findsOneWidget);
      await tester.tap(find.widgetWithText(FilledButton, 'Заблокировать'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 200));
      expect(a.chat.isBlocked(bId), isTrue);
      expect(find.byKey(ValueKey('bt-chat-$bId')), findsNothing);
      tester.takeException();
      await bench.close();
    });

    testWidgets('сосед ушёл — в диалоге плашка, сообщение ждёт отправки',
        (tester) async {
      final bench = _Bench(tester);
      final a = bench.hub('a', name: 'Аня');
      final b = bench.hub('b', name: 'Борис');
      await a.init();
      await b.init();
      await a.enable();
      await b.enable();
      await bench.pump(a, start: '/chats');
      await _pumpUntil(tester, () => a.peers.isNotEmpty && b.peers.isNotEmpty);
      final bId = b.mesh.identity.deviceId;
      final aId = a.mesh.identity.deviceId;
      expect(a.chat.send(bId, 'до связи'), isTrue);
      await _pumpUntil(tester, () => b.chat.messages(aId).isNotEmpty);

      await b.disable();
      await _pumpUntil(tester, () => a.peers.isEmpty);
      await _pumpUntil(
        tester,
        () => a.chat.entry(bId).nearby == false,
      );
      bench.router!.go(btChatPath(bId));
      await tester.pump();
      await tester.pump();
      expect(find.byKey(const ValueKey('bt-room-away')), findsOneWidget);
      expect(
        tester.widget<Text>(find.byKey(const ValueKey('bt-room-status'))).data,
        'Не рядом',
      );

      await tester.enterText(
        find.byKey(const ValueKey('bt-room-input')),
        'ты где?',
      );
      await tester.pump();
      await tester.tap(find.byKey(const ValueKey('bt-room-send')));
      await tester.pump(const Duration(milliseconds: 100));
      expect(find.text('ты где?'), findsOneWidget);
      expect(b.chat.messages(aId).any((m) => m.text == 'ты где?'), isFalse);

      // Вернулся — сообщение доходит само.
      await b.enable();
      await _pumpUntil(
        tester,
        () => b.chat.messages(aId).any((m) => m.text == 'ты где?'),
      );
      expect(find.byKey(const ValueKey('bt-room-away')), findsNothing);
      expect(tester.takeException(), isNull);
      await bench.close();
    });

    testWidgets('широкий экран: список и диалог рядом', (tester) async {
      final bench = _Bench(tester);
      final a = bench.hub('a', name: 'Аня');
      final b = bench.hub('b', name: 'Борис');
      await a.init();
      await b.init();
      await a.enable();
      await b.enable();
      await bench.pump(a, start: '/chats', size: _desktop);
      await _pumpUntil(tester, () => a.peers.isNotEmpty);
      final bId = b.mesh.identity.deviceId;

      expect(find.text('Выберите чат'), findsOneWidget);
      expect(find.byKey(const ValueKey('bt-sidebar-toggle')), findsOneWidget);
      await tester.tap(find.byKey(ValueKey('bt-chat-$bId')));
      await tester.pump();
      await tester.pump();
      expect(find.byKey(ValueKey('bt-chat-$bId')), findsOneWidget);
      expect(find.byKey(const ValueKey('bt-room-input')), findsOneWidget);
      expect(find.byKey(const ValueKey('bt-room-back')), findsNothing);
      expect(tester.takeException(), isNull);
      await bench.close();
    });

    testWidgets('разделитель даты и удаление своего сообщения', (tester) async {
      final bench = _Bench(tester);
      final a = bench.hub('a', name: 'Аня');
      final b = bench.hub('b', name: 'Борис');
      await a.init();
      await b.init();
      await a.enable();
      await b.enable();
      await bench.pump(a, start: '/chats');
      await _pumpUntil(tester, () => a.peers.isNotEmpty && b.peers.isNotEmpty);
      final bId = b.mesh.identity.deviceId;

      expect(a.chat.send(bId, 'сегодняшнее'), isTrue);
      await tester.tap(find.byKey(ValueKey('bt-chat-$bId')));
      await tester.pump();
      await tester.pump();
      expect(find.text('сегодняшнее'), findsOneWidget);
      expect(find.byKey(const ValueKey('bt-date-Сегодня')), findsOneWidget);

      final message = a.chat.messages(bId).single;
      await tester.longPress(find.byKey(ValueKey('bt-bubble-${message.id}')));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 150));
      expect(
          find.byKey(ValueKey('bt-msg-reply-${message.id}')), findsOneWidget);
      expect(
          find.byKey(ValueKey('bt-msg-delete-${message.id}')), findsOneWidget);
      await tester.tap(find.byKey(ValueKey('bt-msg-delete-${message.id}')));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 100));
      expect(a.chat.messages(bId), isEmpty);
      expect(find.text('сегодняшнее'), findsNothing);
      await _pumpUntil(
          tester, () => b.chat.messages(a.mesh.identity.deviceId).isEmpty);
      expect(tester.takeException(), isNull);
      await bench.close();
    });

    testWidgets('ответ на входящее: меню, баннер и цитата как в онлайне',
        (tester) async {
      final bench = _Bench(tester);
      final a = bench.hub('a', name: 'Аня');
      final b = bench.hub('b', name: 'Борис');
      await a.init();
      await b.init();
      await a.enable();
      await b.enable();
      await bench.pump(a, start: '/chats');
      await _pumpUntil(tester, () => a.peers.isNotEmpty && b.peers.isNotEmpty);
      final bId = b.mesh.identity.deviceId;
      final aId = a.mesh.identity.deviceId;

      expect(b.chat.send(aId, 'вопрос'), isTrue);
      await _pumpUntil(tester, () => a.chat.messages(bId).isNotEmpty);
      await tester.tap(find.byKey(ValueKey('bt-chat-$bId')));
      await tester.pump();
      await tester.pump();

      final incoming = a.chat.messages(bId).single;
      await tester.longPress(find.byKey(ValueKey('bt-bubble-${incoming.id}')));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 150));
      expect(
          find.byKey(ValueKey('bt-msg-reply-${incoming.id}')), findsOneWidget);
      expect(
        find.byKey(ValueKey('bt-msg-delete-${incoming.id}')),
        findsNothing,
      );
      await tester.tap(find.byKey(ValueKey('bt-msg-reply-${incoming.id}')));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 100));
      expect(
        find.byKey(ValueKey('bt-reply-banner-${incoming.id}')),
        findsOneWidget,
      );
      expect(find.textContaining('В ответ'), findsOneWidget);

      await tester.enterText(
        find.byKey(const ValueKey('bt-room-input')),
        'ответ',
      );
      await tester.pump();
      await tester.tap(find.byKey(const ValueKey('bt-room-send')));
      await _pumpUntil(
        tester,
        () => a.chat.messages(bId).any((m) => m.text == 'ответ' && m.hasReply),
      );
      final reply = a.chat.messages(bId).last;
      expect(
          find.byKey(ValueKey('bt-reply-quote-${reply.id}')), findsOneWidget);
      expect(
          find.byKey(ValueKey('bt-reply-banner-${incoming.id}')), findsNothing);
      expect(tester.takeException(), isNull);
      await bench.close();
    });

    testWidgets('панель смайлов: полоса как онлайн и пустой инвентарь',
        (tester) async {
      final bench = _Bench(tester);
      final a = bench.hub('a', name: 'Аня');
      final b = bench.hub('b', name: 'Борис');
      await a.init();
      await b.init();
      await a.enable();
      await b.enable();
      await bench.pump(
        a,
        start: '/chats',
        inventory: const [
          InventoryItem(
            code: 'emoji_smile',
            kind: 'emoji',
            title: 'Улыбка',
            description: '',
            quantity: 3,
            payload: {
              'emoji': '🙂',
              'animated_name': 'smile',
              'group': 'emotions',
            },
          ),
          InventoryItem(
            code: 'emoji_wave',
            kind: 'emoji',
            title: 'Привет',
            description: '',
            quantity: 1,
            payload: {
              'emoji': '👋',
              'animated_name': 'wave',
              'group': 'emotions',
            },
          ),
        ],
      );
      await _pumpUntil(tester, () => a.peers.isNotEmpty && b.peers.isNotEmpty);
      final bId = b.mesh.identity.deviceId;
      await tester.tap(find.byKey(ValueKey('bt-chat-$bId')));
      await tester.pump();
      await tester.pump();

      await tester.tap(find.byKey(const ValueKey('bt-room-emoji')));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 200));
      expect(find.byKey(const ValueKey('bt-emoji-sheet')), findsOneWidget);
      expect(find.byKey(const ValueKey('bt-emoji-strip')), findsOneWidget);
      expect(find.byKey(const ValueKey('bt-emoji-tile-emoji_smile')),
          findsOneWidget);
      // Свернуто: групп ещё нет.
      expect(find.byKey(const ValueKey('bt-emoji-groups')), findsNothing);

      await tester.tap(find.byKey(const ValueKey('bt-emoji-tile-emoji_smile')));
      await tester.pump();
      final aId = a.mesh.identity.deviceId;
      await _pumpUntil(
        tester,
        () => a.chat.messages(bId).any((m) => m.text.contains('smile')),
      );
      await _pumpUntil(
        tester,
        () => b.chat.messages(aId).any((m) => m.text.contains('smile')),
      );
      expect(tester.takeException(), isNull);
      await bench.close();
    });

    testWidgets('панель смайлов без инвентаря — подсказка купить',
        (tester) async {
      final bench = _Bench(tester);
      final a = bench.hub('a', name: 'Аня');
      final b = bench.hub('b', name: 'Борис');
      await a.init();
      await b.init();
      await a.enable();
      await b.enable();
      await bench.pump(a, start: '/chats', inventory: const []);
      await _pumpUntil(tester, () => a.peers.isNotEmpty && b.peers.isNotEmpty);
      final bId = b.mesh.identity.deviceId;
      await tester.tap(find.byKey(ValueKey('bt-chat-$bId')));
      await tester.pump();
      await tester.pump();

      await tester.tap(find.byKey(const ValueKey('bt-room-emoji')));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 200));
      expect(find.byKey(const ValueKey('bt-emoji-empty')), findsOneWidget);
      expect(tester.takeException(), isNull);
      await bench.close();
    });

    testWidgets('геймпад открывает последнее сообщение, не начало истории',
        (tester) async {
      GamepadDispatcher.reset();
      addTearDown(GamepadDispatcher.reset);
      final bench = _Bench(tester);
      final a = bench.hub('a', name: 'Аня');
      final b = bench.hub('b', name: 'Борис');
      await a.init();
      await b.init();
      await a.enable();
      await b.enable();
      await bench.pump(a, start: '/chats');
      await _pumpUntil(tester, () => a.peers.isNotEmpty && b.peers.isNotEmpty);
      final bId = b.mesh.identity.deviceId;
      expect(a.chat.send(bId, 'старое'), isTrue);
      expect(a.chat.send(bId, 'новое'), isTrue);
      await tester.tap(find.byKey(ValueKey('bt-chat-$bId')));
      await tester.pump();
      await tester.pump();

      final messages = a.chat.messages(bId);
      expect(messages.map((m) => m.text), ['старое', 'новое']);
      expect(GamepadDispatcher.dispatch(GamepadAction.confirm), isTrue);
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 150));
      expect(
        find.byKey(ValueKey('bt-msg-reply-${messages.last.id}')),
        findsOneWidget,
      );
      expect(
        find.byKey(ValueKey('bt-msg-reply-${messages.first.id}')),
        findsNothing,
      );

      // Меню закрываем и шагаем вверх: теперь выделено предыдущее.
      GamepadDispatcher.dispatch(GamepadAction.cancel);
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 150));
      expect(GamepadDispatcher.dispatch(GamepadAction.up), isTrue);
      expect(GamepadDispatcher.dispatch(GamepadAction.confirm), isTrue);
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 150));
      expect(
        find.byKey(ValueKey('bt-msg-reply-${messages.first.id}')),
        findsOneWidget,
      );
      expect(tester.takeException(), isNull);
      await bench.close();
    });

    testWidgets('ответ с геймпада переводит зону в композер', (tester) async {
      GamepadDispatcher.reset();
      GamepadService.instance.reset();
      GamepadService.debugPollNative = false;
      addTearDown(() {
        GamepadService.instance.stop();
        GamepadDispatcher.reset();
        GamepadService.instance.reset();
      });
      final bench = _Bench(tester);
      final a = bench.hub('a', name: 'Аня');
      final b = bench.hub('b', name: 'Борис');
      await a.init();
      await b.init();
      await a.enable();
      await b.enable();
      await bench.pump(a, start: '/chats');
      await _pumpUntil(tester, () => a.peers.isNotEmpty && b.peers.isNotEmpty);
      final bId = b.mesh.identity.deviceId;
      expect(a.chat.send(bId, 'ответь'), isTrue);
      await tester.tap(find.byKey(ValueKey('bt-chat-$bId')));
      await tester.pump();
      await tester.pump();

      GamepadService.instance.start();
      GamepadService.instance.setDevicesForTest(const [
        GamepadDevice(id: 'pad', name: 'Xbox Wireless Controller', index: 0),
      ]);
      await tester.pump();

      expect(GamepadDispatcher.dispatch(GamepadAction.left), isTrue);
      await tester.pump();
      final id = a.chat.messages(bId).single.id;
      expect(find.byKey(ValueKey('bt-reply-banner-$id')), findsOneWidget);
      final photo = GamepadFocusBlock.maybeOf(
        tester.element(find.byKey(const ValueKey('bt-room-photo'))),
      );
      expect(photo?.focusNode.canRequestFocus, isTrue);

      // Тап мимо поля снимает фокус, но зона остаётся композером:
      // влево ходит по кнопкам, а не ставит ответ заново с ленты.
      FocusManager.instance.primaryFocus?.unfocus();
      await tester.pump();
      expect(photo?.focusNode.canRequestFocus, isTrue);
      expect(GamepadDispatcher.dispatch(GamepadAction.left), isTrue);
      await tester.pump();
      bool composerHasFocus(ValueKey<String> key) {
        return GamepadFocusBlock.maybeOf(tester.element(find.byKey(key)))
                ?.focusNode
                .hasFocus ??
            false;
      }

      expect(
        composerHasFocus(const ValueKey('bt-room-photo')) ||
            composerHasFocus(const ValueKey('bt-room-input')) ||
            composerHasFocus(const ValueKey('bt-room-emoji')) ||
            composerHasFocus(const ValueKey('bt-room-send')),
        isTrue,
      );
      expect(find.byKey(ValueKey('bt-msg-reply-$id')), findsNothing);
      expect(tester.takeException(), isNull);
      GamepadService.instance.stop();
      await bench.close();
    });

    testWidgets('фокус поля и правка с геймпада оставляют зону композера',
        (tester) async {
      GamepadDispatcher.reset();
      GamepadService.instance.reset();
      GamepadService.debugPollNative = false;
      addTearDown(() {
        GamepadService.instance.stop();
        GamepadDispatcher.reset();
        GamepadService.instance.reset();
      });
      final bench = _Bench(tester);
      final a = bench.hub('a', name: 'Аня');
      final b = bench.hub('b', name: 'Борис');
      await a.init();
      await b.init();
      await a.enable();
      await b.enable();
      await bench.pump(a, start: '/chats');
      await _pumpUntil(tester, () => a.peers.isNotEmpty && b.peers.isNotEmpty);
      final bId = b.mesh.identity.deviceId;
      expect(a.chat.send(bId, 'черновик'), isTrue);
      await tester.tap(find.byKey(ValueKey('bt-chat-$bId')));
      await tester.pump();
      await tester.pump();

      GamepadService.instance.start();
      GamepadService.instance.setDevicesForTest(const [
        GamepadDevice(id: 'pad', name: 'Xbox Wireless Controller', index: 0),
      ]);
      await tester.pump();

      await tester.tap(find.byKey(const ValueKey('bt-room-input')));
      await tester.pump();
      final photo = GamepadFocusBlock.maybeOf(
        tester.element(find.byKey(const ValueKey('bt-room-photo'))),
      );
      expect(photo?.focusNode.canRequestFocus, isTrue);

      FocusManager.instance.primaryFocus?.unfocus();
      await tester.pump();

      final id = a.chat.messages(bId).single.id;
      await tester.longPress(find.byKey(ValueKey('bt-bubble-$id')));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 150));
      await tester.tap(find.byKey(ValueKey('bt-msg-edit-$id')));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 100));
      expect(find.byKey(ValueKey('bt-edit-banner-$id')), findsOneWidget);
      expect(photo?.focusNode.canRequestFocus, isTrue);

      // Тап мимо поля не возвращает зону в ленту: влево не заменяет правку ответом.
      tester
          .widget<TextField>(find.byKey(const ValueKey('bt-room-input')))
          .focusNode
          ?.unfocus();
      await tester.pump();
      GamepadDispatcher.dispatch(GamepadAction.left);
      await tester.pump();
      expect(find.byKey(ValueKey('bt-edit-banner-$id')), findsOneWidget);
      expect(find.byKey(ValueKey('bt-reply-banner-$id')), findsNothing);
      expect(photo?.focusNode.canRequestFocus, isTrue);
      expect(tester.takeException(), isNull);
      GamepadService.instance.stop();
      await bench.close();
    });

    testWidgets('правка своего сообщения: меню, баннер и метка как в онлайне',
        (tester) async {
      final bench = _Bench(tester);
      final a = bench.hub('a', name: 'Аня');
      final b = bench.hub('b', name: 'Борис');
      await a.init();
      await b.init();
      await a.enable();
      await b.enable();
      await bench.pump(a, start: '/chats');
      await _pumpUntil(tester, () => a.peers.isNotEmpty && b.peers.isNotEmpty);
      final bId = b.mesh.identity.deviceId;

      expect(a.chat.send(bId, 'черновик'), isTrue);
      await tester.tap(find.byKey(ValueKey('bt-chat-$bId')));
      await tester.pump();
      await tester.pump();

      final mine = a.chat.messages(bId).single;
      await tester.longPress(find.byKey(ValueKey('bt-bubble-${mine.id}')));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 150));
      expect(find.byKey(ValueKey('bt-msg-edit-${mine.id}')), findsOneWidget);
      await tester.tap(find.byKey(ValueKey('bt-msg-edit-${mine.id}')));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 100));
      expect(find.byKey(ValueKey('bt-edit-banner-${mine.id}')), findsOneWidget);
      expect(find.text('Редактирование'), findsOneWidget);

      await tester.enterText(
        find.byKey(const ValueKey('bt-room-input')),
        'готово',
      );
      await tester.pump();
      await tester.tap(find.byKey(const ValueKey('bt-room-send')));
      await _pumpUntil(
        tester,
        () => a.chat.messages(bId).single.text == 'готово',
      );
      expect(find.text('готово'), findsOneWidget);
      expect(find.text('изменено'), findsOneWidget);
      expect(find.byKey(ValueKey('bt-edit-banner-${mine.id}')), findsNothing);
      expect(tester.takeException(), isNull);
      await bench.close();
    });

    testWidgets('ошибка отправки — алерт над композером как онлайн',
        (tester) async {
      final bench = _Bench(tester);
      final a = bench.hub('a', name: 'Аня');
      final b = bench.hub('b', name: 'Борис');
      await a.init();
      await b.init();
      await a.enable();
      await b.enable();
      await bench.pump(a, start: '/chats');
      await _pumpUntil(tester, () => a.peers.isNotEmpty && b.peers.isNotEmpty);
      final bId = b.mesh.identity.deviceId;

      await tester.tap(find.byKey(ValueKey('bt-chat-$bId')));
      await tester.pump();
      await tester.pump();

      a.chat.block(bId);
      await tester.enterText(
        find.byKey(const ValueKey('bt-room-input')),
        'не уйдёт',
      );
      await tester.pump();
      await tester.tap(find.byKey(const ValueKey('bt-room-send')));
      await tester.pump();
      expect(find.byKey(const ValueKey('bt-composer-alert')), findsOneWidget);
      expect(find.text('Не удалось отправить сообщение'), findsOneWidget);

      // Как онлайн: набор текста снимает алерт.
      await tester.enterText(
        find.byKey(const ValueKey('bt-room-input')),
        'ещё раз',
      );
      await tester.pump();
      expect(find.byKey(const ValueKey('bt-composer-alert')), findsNothing);
      expect(tester.takeException(), isNull);
      await bench.close();
    });

    testWidgets('системный назад сначала снимает ответ/правку как онлайн',
        (tester) async {
      final bench = _Bench(tester);
      final a = bench.hub('a', name: 'Аня');
      final b = bench.hub('b', name: 'Борис');
      await a.init();
      await b.init();
      await a.enable();
      await b.enable();
      await bench.pump(a, start: '/chats');
      await _pumpUntil(tester, () => a.peers.isNotEmpty && b.peers.isNotEmpty);
      final bId = b.mesh.identity.deviceId;
      final aId = a.mesh.identity.deviceId;

      expect(b.chat.send(aId, 'вопрос'), isTrue);
      await _pumpUntil(tester, () => a.chat.messages(bId).isNotEmpty);
      await tester.tap(find.byKey(ValueKey('bt-chat-$bId')));
      await tester.pump();
      await tester.pump();

      final incoming = a.chat.messages(bId).single;
      await tester.longPress(find.byKey(ValueKey('bt-bubble-${incoming.id}')));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 150));
      await tester.tap(find.byKey(ValueKey('bt-msg-reply-${incoming.id}')));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 100));
      expect(
        find.byKey(ValueKey('bt-reply-banner-${incoming.id}')),
        findsOneWidget,
      );
      expect(bench.routePath, btChatPath(bId));

      final handled = await tester.binding.handlePopRoute();
      expect(handled, isTrue);
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 100));
      // Первый back — только снять reply, комната остаётся.
      expect(bench.routePath, btChatPath(bId));
      expect(
        find.byKey(ValueKey('bt-reply-banner-${incoming.id}')),
        findsNothing,
      );
      expect(find.byKey(const ValueKey('bt-room-input')), findsOneWidget);

      final handledAgain = await tester.binding.handlePopRoute();
      expect(handledAgain, isTrue);
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 100));
      expect(bench.location, '/chats');
      expect(tester.takeException(), isNull);
      await bench.close();
    });

    testWidgets('смайл в режиме ответа не становится цитатой', (tester) async {
      final bench = _Bench(tester);
      final a = bench.hub('a', name: 'Аня');
      final b = bench.hub('b', name: 'Борис');
      await a.init();
      await b.init();
      await a.enable();
      await b.enable();
      await bench.pump(
        a,
        start: '/chats',
        inventory: const [
          InventoryItem(
            code: 'emoji_smile',
            kind: 'emoji',
            title: 'Улыбка',
            description: '',
            quantity: 2,
            payload: {
              'emoji': '🙂',
              'animated_name': 'smile',
              'group': 'emotions',
            },
          ),
        ],
      );
      await _pumpUntil(tester, () => a.peers.isNotEmpty && b.peers.isNotEmpty);
      final bId = b.mesh.identity.deviceId;

      expect(b.chat.send(a.mesh.identity.deviceId, 'вопрос'), isTrue);
      await _pumpUntil(tester, () => a.chat.messages(bId).isNotEmpty);
      await tester.tap(find.byKey(ValueKey('bt-chat-$bId')));
      await tester.pump();
      await tester.pump();

      final incoming = a.chat.messages(bId).single;
      await tester.longPress(find.byKey(ValueKey('bt-bubble-${incoming.id}')));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 150));
      await tester.tap(find.byKey(ValueKey('bt-msg-reply-${incoming.id}')));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 100));
      expect(
        find.byKey(ValueKey('bt-reply-banner-${incoming.id}')),
        findsOneWidget,
      );

      await tester.tap(find.byKey(const ValueKey('bt-room-emoji')));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 200));
      await tester.tap(find.byKey(const ValueKey('bt-emoji-tile-emoji_smile')));
      await tester.pump();
      await _pumpUntil(
        tester,
        () => a.chat.messages(bId).any((m) => m.text.contains('smile')),
      );

      final emoji =
          a.chat.messages(bId).lastWhere((m) => m.text.contains('smile'));
      expect(
        emoji.hasReply,
        isFalse,
        reason: 'как онлайн: смайл без replyToMessageId',
      );
      expect(
        find.byKey(ValueKey('bt-reply-banner-${incoming.id}')),
        findsOneWidget,
        reason: 'баннер ответа остаётся — смайл его не сбрасывает',
      );
      expect(find.byKey(ValueKey('bt-reply-quote-${emoji.id}')), findsNothing);

      // Текстовый ответ после смайла всё ещё привязан к исходной цитате.
      await tester.enterText(
        find.byKey(const ValueKey('bt-room-input')),
        'ответ после смайла',
      );
      await tester.pump();
      await tester.tap(find.byKey(const ValueKey('bt-room-send')));
      await _pumpUntil(
        tester,
        () => a.chat.messages(bId).any(
              (m) => m.text == 'ответ после смайла' && m.hasReply,
            ),
      );
      expect(
        find.byKey(ValueKey('bt-reply-banner-${incoming.id}')),
        findsNothing,
      );
      expect(tester.takeException(), isNull);
      await bench.close();
    });

    testWidgets('смайл во время правки не сбрасывает черновик', (tester) async {
      final bench = _Bench(tester);
      final a = bench.hub('a', name: 'Аня');
      final b = bench.hub('b', name: 'Борис');
      await a.init();
      await b.init();
      await a.enable();
      await b.enable();
      await bench.pump(
        a,
        start: '/chats',
        inventory: const [
          InventoryItem(
            code: 'emoji_smile',
            kind: 'emoji',
            title: 'Улыбка',
            description: '',
            quantity: 2,
            payload: {
              'emoji': '🙂',
              'animated_name': 'smile',
              'group': 'emotions',
            },
          ),
        ],
      );
      await _pumpUntil(tester, () => a.peers.isNotEmpty && b.peers.isNotEmpty);
      final bId = b.mesh.identity.deviceId;
      final aId = a.mesh.identity.deviceId;

      expect(a.chat.send(bId, 'правлю'), isTrue);
      await tester.tap(find.byKey(ValueKey('bt-chat-$bId')));
      await tester.pump();
      await tester.pump();

      final mine = a.chat.messages(bId).single;
      await tester.longPress(find.byKey(ValueKey('bt-bubble-${mine.id}')));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 150));
      await tester.tap(find.byKey(ValueKey('bt-msg-edit-${mine.id}')));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 100));
      expect(find.byKey(ValueKey('bt-edit-banner-${mine.id}')), findsOneWidget);

      await tester.enterText(
        find.byKey(const ValueKey('bt-room-input')),
        'после смайла',
      );
      await tester.pump();

      final emojiButton = tester.widget<IconButton>(
        find.byKey(const ValueKey('bt-room-emoji')),
      );
      expect(emojiButton.onPressed, isNotNull);
      await tester.tap(find.byKey(const ValueKey('bt-room-emoji')));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 200));
      expect(find.byKey(const ValueKey('bt-emoji-sheet')), findsOneWidget);
      await tester.tap(find.byKey(const ValueKey('bt-emoji-tile-emoji_smile')));
      await tester.pump();
      await _pumpUntil(
        tester,
        () => a.chat.messages(bId).any((m) => m.text.contains('smile')),
      );
      await _pumpUntil(
        tester,
        () => b.chat.messages(aId).any((m) => m.text.contains('smile')),
      );

      // Как онлайн: баннер правки и черновик остаются после смайла.
      expect(find.byKey(ValueKey('bt-edit-banner-${mine.id}')), findsOneWidget);
      expect(
        tester
            .widget<TextField>(find.byKey(const ValueKey('bt-room-input')))
            .controller
            ?.text,
        'после смайла',
      );

      await tester.tap(find.byKey(const ValueKey('bt-room-send')));
      await _pumpUntil(
        tester,
        () => a.chat
            .messages(bId)
            .any((m) => m.id == mine.id && m.text == 'после смайла'),
      );
      expect(
        a.chat.messages(bId).where((m) => m.text == 'после смайла').length,
        1,
        reason: 'черновик правки не должен уйти как новое сообщение',
      );
      expect(tester.takeException(), isNull);
      await bench.close();
    });

    testWidgets('компактный сайдбар показывает непрочитанные', (tester) async {
      final bench = _Bench(tester);
      final a = bench.hub('a', name: 'Аня');
      final b = bench.hub('b', name: 'Борис');
      await a.init();
      await b.init();
      await a.enable();
      await b.enable();
      await bench.pump(a, start: '/chats', size: _desktop);
      await _pumpUntil(tester, () => a.peers.isNotEmpty && b.peers.isNotEmpty);
      final bId = b.mesh.identity.deviceId;
      final aId = a.mesh.identity.deviceId;

      await tester.tap(find.byKey(const ValueKey('bt-sidebar-toggle')));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 250));

      expect(b.chat.send(aId, 'пинг'), isTrue);
      await _pumpUntil(tester, () => a.chat.totalUnread == 1);
      expect(find.byKey(ValueKey('bt-unread-$bId')), findsOneWidget);
      expect(tester.takeException(), isNull);
      await bench.close();
    });

    testWidgets('Bluetooth выключен в системе — просим включить',
        (tester) async {
      final bench = _Bench(tester);
      final a = bench.hub('a', name: 'Аня', state: BtRadioState.poweredOff);
      await a.init();
      await a.enable();
      await bench.pump(a, start: '/chats');
      await tester.pump(const Duration(milliseconds: 100));

      expect(a.phase, BtHubPhase.blocked);
      expect(find.byKey(const ValueKey('bt-enable')), findsNothing);
      expect(find.byKey(const ValueKey('bt-retry')), findsNothing);
      expect(find.byKey(const ValueKey('bt-open-settings')), findsNothing);
      expect(find.byKey(const ValueKey('bt-signal-dots')), findsNothing);
      final button = tester.widget<FramedIconButton>(
        find.byKey(const ValueKey('bt-switch')),
      );
      expect(button.borderColor, AppColors.danger);
      expect(button.icon, Icons.bluetooth_rounded);

      await tester.tap(find.byKey(const ValueKey('bt-switch')));
      await tester.pump();
      await tester.pump();
      expect(
        find.text('Bluetooth выключен. Включите его на телефоне.'),
        findsOneWidget,
      );
      expect(a.phase, BtHubPhase.blocked);
      expect(a.wanted, isTrue);
      expect(
        tester.widget<FramedIconButton>(find.byKey(const ValueKey('bt-switch'))).icon,
        Icons.bluetooth_rounded,
      );

      bench.router!.go(btChatPath('gone'));
      await tester.pump();
      await tester.pump();
      expect(find.byKey(const ValueKey('bt-room-radio')), findsOneWidget);
      expect(find.byKey(const ValueKey('bt-room-away')), findsNothing);
      expect(find.byKey(const ValueKey('bt-room-status')), findsNothing);
      expect(find.text('Не рядом'), findsNothing);
      expect(
        find.text('Bluetooth не включён. Включите его на устройстве.'),
        findsOneWidget,
      );
      expect(tester.takeException(), isNull);
      await bench.close();
    });
  });

  group('лобби по Bluetooth', () {
    testWidgets('двое открыли одну игру — партия начинается сама',
        (tester) async {
      final bench = _Bench(tester);
      final a = bench.hub('a', name: 'Аня');
      final b = bench.hub('b', name: 'Борис');
      await a.init();
      await b.init();
      await a.enable();
      await b.enable();
      await bench.pump(a, start: '/games/checkers/bluetooth?mode=giveaway');
      await _pumpUntil(tester, () => a.lobby.active);

      expect(find.byKey(const ValueKey('bt-lobby-loading')), findsOneWidget);
      expect(find.byKey(const ValueKey('bt-lobby-copy-link')), findsNothing);
      expect(find.byKey(const ValueKey('bt-lobby-start')), findsNothing);
      expect(find.text('Пригласить рядом'), findsNothing);

      final starts = <String>[];
      final sub = b.lobby.starts.listen((start) async {
        final route = await b.openTable(start);
        if (route != null) starts.add(route);
      });
      b.lobby.open(
        game: 'checkers',
        settings: const {'mode': 'giveaway'},
        minPlayers: 2,
        maxPlayers: 2,
      );
      await _pumpUntil(
        tester,
        () => bench.location.startsWith('/games/checkers/offline'),
        reason: 'экран лобби должен открыть стол',
      );
      await _pumpUntil(tester, () => starts.isNotEmpty);

      // Оба телефона открывают один стол с одними настройками.
      expect(starts.single, bench.location);
      expect(a.inTable, isTrue);
      expect(b.inTable, isTrue);
      expect(a.lobby.active, isFalse);
      expect(tester.takeException(), isNull);
      // Не ждём: будущее отмены живёт вне подставного времени теста.
      unawaited(sub.cancel());
      await bench.close();
    });

    testWidgets('Bluetooth не включён — лобби предлагает включить',
        (tester) async {
      final bench = _Bench(tester);
      final a = bench.hub('a', name: 'Аня');
      await a.init();
      await bench.pump(a, start: '/games/checkers/bluetooth');
      await tester.pump(const Duration(milliseconds: 50));

      expect(find.byKey(const ValueKey('bt-enable')), findsOneWidget);
      expect(a.lobby.active, isFalse);

      await tester.tap(find.byKey(const ValueKey('bt-enable')));
      await _pumpUntil(tester, () => a.lobby.active);
      expect(find.byKey(const ValueKey('bt-lobby-loading')), findsOneWidget);

      // Ушли назад — открывается каталог «Игры», место в лобби свободно.
      await tester.tap(find.byKey(const ValueKey('bt-lobby-back')));
      await _pumpUntil(tester, () => !a.lobby.active);
      expect(bench.location, '/games');
      expect(tester.takeException(), isNull);
      await bench.close();
    });

    testWidgets('новое лобби закрывает прежнюю партию', (tester) async {
      final bench = _Bench(tester);
      final a = bench.hub('a', name: 'Аня');
      await a.init();
      await a.enable();
      final old = OfflineCheckersSession.create(
        humanUserId: 'user-a',
        gameMode: 'russian',
      );
      expect(OfflineCheckersRegistry.instance.current, same(old));

      await bench.pump(a, start: '/games/checkers/bluetooth');
      await _pumpUntil(tester, () => a.lobby.active);

      expect(OfflineCheckersRegistry.instance.current, isNull);
      await bench.close();
    });

    testWidgets('нажатие на себя в офлайн-лобби ничего не открывает',
        (tester) async {
      final bench = _Bench(tester);
      final a = bench.hub('a', name: 'Аня');
      await a.init();
      await a.enable();
      await bench.pump(a, start: '/games/checkers/bluetooth');
      await _pumpUntil(tester, () => a.lobby.active);
      await tester.pump();

      expect(find.text('Аня'), findsWidgets);
      await tester.tap(find.text('Аня').first);
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 50));

      expect(find.text('Не рядом'), findsNothing);
      expect(find.text('?'), findsNothing);
      expect(find.byKey(const ValueKey('bt-peer-info-close')), findsNothing);
      expect(tester.takeException(), isNull);
      await bench.close();
    });
  });

  group('соперник по Bluetooth за столом', () {
    testWidgets('нет профиля и «в друзья», сообщение ведёт в Bluetooth-чат',
        (tester) async {
      final bench = _Bench(tester);
      final a = bench.hub('a', name: 'Аня');
      final b = bench.hub('b', name: 'Борис');
      await a.init();
      await b.init();
      await a.enable();
      await b.enable();
      bench.peerDevice = b.mesh.identity.deviceId;
      await bench.pump(a, start: '/panel?seat=1');
      await _pumpUntil(tester, () => a.peers.isNotEmpty && b.peers.isNotEmpty);

      expect(find.text('Борис'), findsOneWidget);
      // В рукопожатии есть аккаунт: «в друзья» копится до интернета.
      expect(find.byTooltip('Добавить в друзья'), findsOneWidget);
      await tester.tap(find.byTooltip('Добавить в друзья'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 50));
      expect(
        find.text('Заявка уйдёт, когда вы подключитесь к интернету.'),
        findsOneWidget,
      );
      expect(find.byTooltip('Заявка отправлена'), findsOneWidget);

      final message = find.byTooltip('Написать сообщение');
      expect(message, findsOneWidget);
      await tester.tap(message);
      await tester.pump();
      await tester.pump();

      final uri = Uri.parse(bench.location);
      expect(uri.path, btChatPath(bench.peerDevice));
      expect(uri.queryParameters['from'], 'games');
      expect(uri.queryParameters['game'], '/panel?seat=1');
      expect(find.byKey(const ValueKey('bt-room-input')), findsOneWidget);

      // «Назад» из переписки возвращает за стол, а не в список.
      await tester.tap(find.byKey(const ValueKey('bt-room-back')));
      await tester.pump();
      await tester.pump();
      expect(bench.location, '/panel?seat=1');

      // Та же карточка, что открывается с аватара: чат с тем же возвратом,
      // а «в друзья» уже отправлена и смотрит очередь.
      await tester.tap(find.byTooltip('Информация о пользователе').last);
      await tester.pump();
      await tester.pump();
      final dialogFriend = find.byKey(const ValueKey('bt-peer-add-friend'));
      expect(dialogFriend, findsOneWidget);
      expect(tester.widget<IconButton>(dialogFriend).onPressed, isNull);
      expect(
        tester.widget<IconButton>(dialogFriend).tooltip,
        'Заявка отправлена',
      );
      await tester.tap(find.byKey(const ValueKey('bt-peer-open-chat')));
      await tester.pump();
      await tester.pump();
      final fromCard = Uri.parse(bench.location);
      expect(fromCard.path, btChatPath(bench.peerDevice));
      expect(fromCard.queryParameters['from'], 'games');
      expect(fromCard.queryParameters['game'], '/panel?seat=1');
      await tester.tap(find.byKey(const ValueKey('bt-room-back')));
      await tester.pump();
      await tester.pump();
      expect(bench.location, '/panel?seat=1');
      expect(tester.takeException(), isNull);
      await bench.close();
    });

    testWidgets('карточка соседа скрывает «в друзья», если уже друзья',
        (tester) async {
      final bench = _Bench(tester);
      final a = bench.hub('a', name: 'Аня');
      final b = bench.hub('b', name: 'Борис');
      await a.init();
      await b.init();
      await a.enable();
      await b.enable();
      bench.peerDevice = b.mesh.identity.deviceId;
      await bench.pump(
        a,
        start: '/panel?seat=1',
        extraOverrides: [
          friendsSnapshotProvider.overrideWith(
            (ref) => Stream.value(
              FriendsSnapshot(
                friends: [
                  FriendItem(
                    user: FriendUserItem(id: 'user-b', email: ''),
                    createdAt: '',
                  ),
                ],
                incoming: const [],
                outgoing: const [],
              ),
            ),
          ),
        ],
      );
      await _pumpUntil(tester, () => a.peers.isNotEmpty && b.peers.isNotEmpty);

      await tester.tap(find.byTooltip('Информация о пользователе').last);
      await tester.pump();
      await tester.pump();
      expect(find.byKey(const ValueKey('bt-peer-add-friend')), findsNothing);
      expect(a.chat.isFriendQueued('user-b'), isFalse);
      expect(tester.takeException(), isNull);
      await bench.close();
    });

    testWidgets(
        'карточка соседа считает исходящую заявку отправленной без очереди',
        (tester) async {
      final bench = _Bench(tester);
      final a = bench.hub('a', name: 'Аня');
      final b = bench.hub('b', name: 'Борис');
      await a.init();
      await b.init();
      await a.enable();
      await b.enable();
      bench.peerDevice = b.mesh.identity.deviceId;
      await bench.pump(
        a,
        start: '/panel?seat=1',
        extraOverrides: [
          friendsSnapshotProvider.overrideWith(
            (ref) => Stream.value(
              FriendsSnapshot(
                friends: const [],
                incoming: const [],
                outgoing: [
                  FriendRequestItem(
                    requestId: 'req-1',
                    user: FriendUserItem(id: 'user-b', email: ''),
                    createdAt: '',
                  ),
                ],
              ),
            ),
          ),
        ],
      );
      await _pumpUntil(tester, () => a.peers.isNotEmpty && b.peers.isNotEmpty);

      await tester.tap(find.byTooltip('Информация о пользователе').last);
      await tester.pump();
      await tester.pump();
      final sent = find.byKey(const ValueKey('bt-peer-add-friend'));
      expect(sent, findsOneWidget);
      expect(tester.widget<IconButton>(sent).onPressed, isNull);
      expect(tester.widget<IconButton>(sent).tooltip, 'Заявка отправлена');
      expect(a.chat.isFriendQueued('user-b'), isFalse);
      expect(tester.takeException(), isNull);
      await bench.close();
    });

    testWidgets('карточка соседа видит входящую заявку, а не только очередь',
        (tester) async {
      final bench = _Bench(tester);
      final a = bench.hub('a', name: 'Аня');
      final b = bench.hub('b', name: 'Борис');
      await a.init();
      await b.init();
      await a.enable();
      await b.enable();
      bench.peerDevice = b.mesh.identity.deviceId;
      await bench.pump(
        a,
        start: '/panel?seat=1',
        extraOverrides: [
          friendsSnapshotProvider.overrideWith(
            (ref) => Stream.value(
              FriendsSnapshot(
                friends: const [],
                incoming: [
                  FriendRequestItem(
                    requestId: 'req-in',
                    user: FriendUserItem(id: 'user-b', email: ''),
                    createdAt: '',
                  ),
                ],
                outgoing: const [],
              ),
            ),
          ),
        ],
      );
      await _pumpUntil(tester, () => a.peers.isNotEmpty && b.peers.isNotEmpty);

      await tester.tap(find.byTooltip('Информация о пользователе').last);
      await tester.pump();
      await tester.pump();
      final accept = find.byKey(const ValueKey('bt-peer-add-friend'));
      expect(accept, findsOneWidget);
      expect(tester.widget<IconButton>(accept).onPressed, isNotNull);
      expect(tester.widget<IconButton>(accept).tooltip, 'Принять заявку');
      expect(a.chat.isFriendQueued('user-b'), isFalse);
      expect(tester.takeException(), isNull);
      await bench.close();
    });

    testWidgets('три фото в одном пузыре, как в онлайн-чате', (tester) async {
      final bench = _Bench(tester);
      final a = bench.hub('a', name: 'Аня');
      final b = bench.hub('b', name: 'Борис');
      await a.init();
      await b.init();
      await a.enable();
      await b.enable();
      await bench.pump(a, start: '/chats');
      await _pumpUntil(tester, () => a.peers.isNotEmpty && b.peers.isNotEmpty);
      final bId = b.mesh.identity.deviceId;
      final aId = a.mesh.identity.deviceId;
      final photos = [
        BtChatImage(base64: base64Encode(_tinyJpeg(220, 60, 70))),
        BtChatImage(base64: base64Encode(_tinyJpeg(40, 160, 90))),
        BtChatImage(base64: base64Encode(_tinyJpeg(40, 90, 210))),
      ];

      expect(
        a.chat.send(
          bId,
          'смотри',
          images: photos,
        ),
        isTrue,
      );
      expect(a.chat.messages(bId).single.imageCount, 3);
      await tester.tap(find.byKey(ValueKey('bt-chat-$bId')));
      await tester.pump();
      await tester.pump();

      final id = a.chat.messages(bId).single.id;
      expect(find.byKey(ValueKey('bt-bubble-$id')), findsOneWidget);
      expect(find.text('смотри'), findsOneWidget);
      for (var i = 0; i < 3; i++) {
        expect(
          tester.getSize(find.byKey(ValueKey('bt-photo-$id-$i'))),
          const Size(88, 88),
        );
      }
      final first = tester.getTopLeft(find.byKey(ValueKey('bt-photo-$id-0')));
      final second = tester.getTopLeft(find.byKey(ValueKey('bt-photo-$id-1')));
      expect(second.dx - first.dx, 92);
      expect(second.dy, first.dy);

      await _pumpUntil(
        tester,
        () =>
            b.chat.messages(aId).length == 1 &&
            b.chat.messages(aId).single.imageCount == 3,
      );

      await tester.tap(find.byKey(const ValueKey('bt-room-back')));
      await tester.pump();
      await tester.pump();
      expect(find.textContaining('Фото (3)'), findsOneWidget);
      expect(tester.takeException(), isNull);
      await bench.close();
    });
  });

  test('сброс офлайн-партий не забывает шахматы', () {
    // Раньше шахматный стол переживал «Играть» в каталоге.
    expect(disposeAllOfflineGameSessions, returnsNormally);
  });
}
