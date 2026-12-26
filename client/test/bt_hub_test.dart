import 'package:flutter_test/flutter_test.dart';
import 'package:multigames_client/bluetooth/bt_game_list.dart';
import 'package:multigames_client/bluetooth/bt_games.dart';
import 'package:multigames_client/bluetooth/bt_group_chat.dart';
import 'package:multigames_client/bluetooth/bt_hub.dart';
import 'package:multigames_client/bluetooth/bt_lobby.dart';
import 'package:multigames_client/bluetooth/bt_memory_radio.dart';
import 'package:multigames_client/bluetooth/bt_radio.dart';
import 'package:multigames_client/bluetooth/bt_table.dart';
import 'package:multigames_client/games/checkers/checkers_offline_session.dart';
import 'package:multigames_client/games/framework/game_registry.dart';

import 'support/bt_test_kit.dart';

void main() {
  late BtMemoryAir air;
  final hubs = <BtHub>[];

  BtHub hub(
    String address, {
    BtMemoryStore? store,
    BtRadioState state = BtRadioState.ready,
    bool supported = true,
    String name = '',
  }) {
    final result = BtHub(
      radio: air.join(address, state: state),
      supported: supported,
      store: store ?? BtMemoryStore(),
      meshBuilder: btFastMesh,
      games: (game) => game == 'checkers' ? checkersBtAdapter : null,
      resetSessions: () {},
      tableGrace: const Duration(milliseconds: 300),
    )..setProfile(BtProfile(authId: 'user-$address', name: name));
    hubs.add(result);
    return result;
  }

  setUp(() => air = BtMemoryAir());

  tearDown(() async {
    for (final item in hubs) {
      item.dispose();
    }
    hubs.clear();
    OfflineCheckersRegistry.instance.disposeAll();
    await btSettle(30);
  });

  test('номер установки создаётся один раз и переживает перезапуск', () async {
    final store = BtMemoryStore();
    final first = hub('a', store: store);
    await first.init();
    final id = first.mesh.identity.deviceId;
    expect(id, hasLength(16));
    expect(store.values[btKeyDeviceId], id);

    final second = hub('a2', store: store);
    await second.init();
    expect(second.mesh.identity.deviceId, id);
  });

  test('сам Bluetooth не включается: нужен офлайн и нажатие пользователя',
      () async {
    final radio = air.join('a');
    final a = BtHub(
      radio: radio,
      supported: true,
      store: BtMemoryStore(),
      meshBuilder: btFastMesh,
    );
    hubs.add(a);
    await a.init();
    a.setOffline(true);
    await btSettle();
    expect(a.phase, BtHubPhase.off);
    expect(radio.prepareCalls, 0, reason: 'разрешения не спрашиваем сами');

    expect(await a.enable(), BtHubPhase.on);
    expect(a.wanted, isTrue);
    expect(radio.prepareCalls, 1);
  });

  test('Bluetooth работает и в онлайне, если пользователь его включил', () async {
    final a = hub('a');
    await a.init();
    expect(a.phase, BtHubPhase.off);
    expect(a.mesh.running, isFalse);

    expect(await a.enable(), BtHubPhase.on);
    expect(a.mesh.running, isTrue);

    a.setOffline(true);
    await btWaitFor(() => a.phase == BtHubPhase.on);

    a.setOffline(false);
    await btSettle();
    expect(a.phase, BtHubPhase.on, reason: 'выход в онлайн радио не гасит');
    expect(a.wanted, isTrue, reason: 'выбор пользователя сохраняется');
  });

  test('выбор «включено» переживает перезапуск приложения', () async {
    final store = BtMemoryStore();
    final first = hub('a', store: store)..setOffline(true);
    await first.enable();
    first.dispose();
    hubs.remove(first);

    final second = hub('a2', store: store)..setOffline(true);
    await second.init();
    await btWaitFor(() => second.phase == BtHubPhase.on);
  });

  test('нет разрешения — режим заблокирован, после выдачи заработал', () async {
    final radio = air.join('a', state: BtRadioState.unauthorized);
    final a = BtHub(
      radio: radio,
      supported: true,
      store: BtMemoryStore(),
      meshBuilder: btFastMesh,
    )..setOffline(true);
    hubs.add(a);
    expect(await a.enable(), BtHubPhase.blocked);
    expect(a.radioState, BtRadioState.unauthorized);

    await a.openSettings();
    expect(radio.settingsOpened, isTrue);

    radio.setState(BtRadioState.ready);
    await btWaitFor(() => a.phase == BtHubPhase.on);
    expect(radio.isAdvertising, isTrue);
  });

  test('на платформе без Bluetooth режим не включается', () async {
    final a = hub('a', supported: false)..setOffline(true);
    expect(await a.enable(), BtHubPhase.off);
    expect(a.mesh.running, isFalse);
  });

  test('соседи видят имя из профиля, фото заменяет буква', () async {
    final a = hub('a')..setOffline(true);
    final b = hub('b')..setOffline(true);
    a.setProfile(const BtProfile(
      authId: 'user-a',
      name: 'Аня',
      avatarKind: 'file',
      avatarValue: 'https://example.test/a.jpg',
      frameCode: 'frame_gold',
    ));
    b.setProfile(const BtProfile(
      authId: 'user-b',
      name: 'Боря',
      avatarKind: 'preset',
      avatarValue: '3',
      frameCode: 'frame_silver',
      frameColor: '#9CA3AF',
    ));
    await a.enable();
    await b.enable();
    await btWaitFor(() => a.peers.isNotEmpty && b.peers.isNotEmpty);

    expect(b.peers.single.name, 'Аня');
    expect(b.peers.single.avatarKind, 'letter');
    expect(b.peers.single.avatarValue, isNull);
    expect(b.peers.single.frameCode, 'frame_gold');
    expect(a.peers.single.name, 'Боря');
    expect(a.peers.single.avatarKind, 'preset');
    expect(a.peers.single.avatarValue, '3');
    expect(a.peers.single.frameCode, 'frame_silver');
    expect(a.peers.single.frameColor, '#9CA3AF');

    // Имя сменили — сосед узнаёт без переподключения.
    b.setProfile(const BtProfile(
      authId: 'user-b',
      name: 'Борис',
      frameCode: 'frame_bronze',
    ));
    await btWaitFor(() => a.peers.single.name == 'Борис');
    expect(a.peers.single.frameCode, 'frame_bronze');
  });

  test('без аккаунта игрок садится за стол как локальный', () async {
    final a = hub('a');
    a.setProfile(const BtProfile());
    await a.init();
    expect(a.selfSeat.authId, btLocalPlayerId);
    expect(a.selfSeat.name, isNotEmpty);
  });

  test('лобби → стол: оба получают адрес партии и играют', () async {
    final a = hub('a', name: 'Аня')..setOffline(true);
    final b = hub('b', name: 'Боря')..setOffline(true);
    await a.enable();
    await b.enable();
    await btWaitFor(() => a.peers.isNotEmpty && b.peers.isNotEmpty);

    final starts = <BtHub, BtLobbyStart>{};
    final subs = [
      a.lobby.starts.listen((s) => starts[a] = s),
      b.lobby.starts.listen((s) => starts[b] = s),
    ];
    for (final item in [a, b]) {
      item.lobby.open(
        game: 'checkers',
        settings: const {'mode': 'russian'},
        minPlayers: 2,
        maxPlayers: 2,
      );
    }
    await btWaitFor(() => starts.length == 2);
    final host = starts[a]!.isHost ? a : b;
    final guest = identical(host, a) ? b : a;

    final hostRoute = await host.openTable(starts[host]!);
    final guestRoute = await guest.openTable(starts[guest]!);
    expect(hostRoute, '/games/checkers/offline?mode=russian');
    expect(guestRoute, hostRoute);
    expect(host.inTable, isTrue);
    expect(guest.inTable, isTrue);

    // В одном процессе реестр общий: последним в нём лежит стол гостя.
    final guestSession = OfflineCheckersRegistry.instance.current!;
    expect(guestSession.isBtGuest, isTrue);
    expect(guestSession.view.myIndex, 1);
    expect(guestSession.view.opponent!.displayName, isNotEmpty);

    final notices = <BtTableNotice>[];
    final noticeSub = host.notices.listen(notices.add);
    guestSession.dispose();
    await btWaitFor(
      () => notices.any((n) => n.kind == BtTableNoticeKind.playerLeft),
    );
    await noticeSub.cancel();
    for (final sub in subs) {
      await sub.cancel();
    }
  });

  test('игра без поддержки Bluetooth стол не открывает', () async {
    final a = hub('a')..setOffline(true);
    await a.enable();
    final route = await a.openTable(BtLobbyStart(
      game: 'unknown',
      gameId: 'offline:unknown:bt1',
      settings: const {},
      seats: [a.selfSeat],
      mySeat: 0,
    ));
    expect(route, isNull);
    expect(a.inTable, isFalse);
  });

  test('выключение Bluetooth закрывает лобби и отпускает соседей', () async {
    final a = hub('a')..setOffline(true);
    final b = hub('b')..setOffline(true);
    await a.enable();
    await b.enable();
    await btWaitFor(() => a.peers.isNotEmpty && b.peers.isNotEmpty);
    a.lobby.open(
      game: 'durak',
      settings: const {},
      minPlayers: 2,
      maxPlayers: 4,
    );

    await a.disable();
    expect(a.phase, BtHubPhase.off);
    expect(a.lobby.active, isFalse);
    await btWaitFor(() => b.peers.isEmpty);
  });

  test('у каждой игры из реестра есть стол по Bluetooth', () {
    for (final id in gameRegistry.ids) {
      final adapter = btGameAdapter(id);
      expect(adapter, isNotNull, reason: 'нет Bluetooth-адаптера для $id');
      expect(adapter!.game, id);
      // Лобби открывает обычный офлайн-экран игры — он должен существовать.
      expect(
        gameRegistry[id]!.buildOfflineScreen(),
        isNotNull,
        reason: 'нет офлайн-экрана для $id',
      );
      final seats = adapter.maxPlayers(const {});
      expect(seats, greaterThanOrEqualTo(adapter.minPlayers));
      // Игры на троих и больше передают экрану число собравшихся.
      if (adapter.maxPlayers(const {'players': '4'}) > 2) {
        expect(adapter.playersKey, 'players', reason: id);
      }
    }
    expect(btGameAdapters.map((a) => a.game).toSet(), gameRegistry.ids.toSet());
  });

  test('непрочитанное группового чата входит в totalUnread', () async {
    final a = hub('a', name: 'Аня');
    final b = hub('b', name: 'Борис');
    final c = hub('c', name: 'Вера');
    await a.init();
    await b.init();
    await c.init();
    await a.enable();
    await b.enable();
    await c.enable();
    await btWaitFor(
      () =>
          a.peers.length >= 2 && b.peers.length >= 2 && c.peers.length >= 2,
    );
    const gameId = 'offline:uno:group-unread';
    final seats = [a.selfSeat, b.selfSeat, c.selfSeat];
    for (final item in [a, b, c]) {
      item.groupChat.openLive(gameId: gameId, seats: seats);
    }

    expect(b.groupChat.send(gameId, 'привет'), isTrue);
    await btWaitFor(() => a.groupChat.chat(gameId)?.unread == 1);
    expect(a.chat.totalUnread, 0);
    expect(a.totalUnread, 1);

    a.groupChat.open(gameId);
    expect(a.totalUnread, 0);
    a.groupChat.close(gameId);

    expect(b.groupChat.send(gameId, 'ещё'), isTrue);
    await btWaitFor(() => a.totalUnread == 1);
    expect(a.groupChat.chat(gameId)?.chatId, btGroupChatIdFor(gameId));
  });

  test('открытый канал сразу запрашивает снимок профиля соседа', () async {
    final a = hub('a', name: 'Аня')..setOffline(true);
    final b = hub('b', name: 'Боря')..setOffline(true);
    await a.enable();
    await b.enable();
    await btWaitFor(() => a.peers.isNotEmpty && b.peers.isNotEmpty);
    await btWaitFor(
      () =>
          a.hasProfileSnap(b.mesh.identity.deviceId) &&
          b.hasProfileSnap(a.mesh.identity.deviceId),
      reason: 'снимок профиля должен прийти без открытия «Сообщений»',
    );
    expect(a.chat.entry(b.mesh.identity.deviceId).name, 'Боря');
  });

  test('адаптер строит адрес офлайн-экрана с числом игроков', () {
    final adapter = BtGameAdapter(
      game: 'durak',
      create: (_) => throw UnimplementedError(),
      maxPlayers: (settings) => int.tryParse(settings['players'] ?? '') ?? 2,
      playersKey: 'players',
    );
    expect(adapter.maxPlayers({'players': '4'}), 4);
    expect(
      adapter.route({'players': '4', 'deck': '36'}, players: 3),
      '/games/durak/offline?players=3&deck=36',
    );
    expect(checkersBtAdapter.route(const {}), '/games/checkers/offline');
  });
}
