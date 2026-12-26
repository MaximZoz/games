import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:multigames_client/bluetooth/bt_lobby.dart';
import 'package:multigames_client/bluetooth/bt_memory_radio.dart';
import 'package:multigames_client/bluetooth/bt_table.dart';

import 'support/bt_test_kit.dart';

class _Player {
  _Player(
    BtMemoryAir air,
    String id, {
    Duration joinTimeout = const Duration(milliseconds: 400),
  }) : device = BtTestDevice(air, id) {
    lobby = BtLobby(
      mesh: device.mesh,
      self: () => BtSeat(deviceId: id, authId: 'user-$id', name: 'User $id'),
      retryDelay: const Duration(milliseconds: 60),
      joinTimeout: joinTimeout,
    );
    sub = lobby.starts.listen(starts.add);
  }

  final BtTestDevice device;
  late final BtLobby lobby;
  late final StreamSubscription<BtLobbyStart> sub;
  final List<BtLobbyStart> starts = [];

  String get id => device.id;

  void open(String game, {int max = 2, Map<String, dynamic>? settings}) {
    lobby.open(
      game: game,
      settings: settings ?? const {},
      minPlayers: 2,
      maxPlayers: max,
    );
  }

  Future<void> dispose() async {
    await sub.cancel();
    lobby.dispose();
    await device.dispose();
  }
}

void main() {
  late BtMemoryAir air;
  final players = <_Player>[];

  Future<_Player> join(String id) async {
    final player = _Player(air, id);
    players.add(player);
    await player.device.mesh.start();
    return player;
  }

  setUp(() => air = BtMemoryAir());

  tearDown(() async {
    for (final player in players) {
      await player.dispose();
    }
    players.clear();
  });

  test('двое нажали «По Bluetooth» в одной игре — партия начинается сама',
      () async {
    final a = await join('a');
    final b = await join('b');
    a.open('checkers', settings: {'mode': 'russian'});
    b.open('checkers', settings: {'mode': 'russian'});

    await btWaitFor(() => a.starts.isNotEmpty && b.starts.isNotEmpty);
    final host = a.starts.single.isHost ? a : b;
    final guest = identical(host, a) ? b : a;
    final hostStart = host.starts.single;
    final guestStart = guest.starts.single;

    expect(guestStart.isHost, isFalse);
    expect(guestStart.gameId, hostStart.gameId);
    expect(hostStart.gameId, startsWith('offline:checkers:'));
    expect(hostStart.seats.map((s) => s.deviceId), [host.id, guest.id]);
    expect(guestStart.seats.map((s) => s.deviceId), [host.id, guest.id]);
    expect(guestStart.mySeat, 1);
    // Играем по настройкам того лобби, в которое вошли.
    expect(guestStart.settings, hostStart.settings);
    expect(hostStart.settings['mode'], 'russian');
    expect(a.lobby.active, isFalse);
    expect(b.lobby.active, isFalse);
    expect(a.device.mesh.status, isEmpty);
  });

  test('разные режимы не сводят лобби и не дают смешанную партию', () async {
    final a = await join('a');
    final b = await join('b');
    a.open('checkers', settings: {'mode': 'russian'});
    b.open('checkers', settings: {'mode': 'giveaway'});
    await btSettle(250);

    expect(a.starts, isEmpty);
    expect(b.starts, isEmpty);
    expect(a.lobby.members, hasLength(1));
    expect(b.lobby.members, hasLength(1));
    expect(a.lobby.mismatchedLobbies.keys, contains('b'));
    expect(b.lobby.mismatchedLobbies.keys, contains('a'));
  });

  test('дурак на 24 и 36 карт не начинает партию', () async {
    final a = await join('a');
    final b = await join('b');
    a.open('durak', settings: {'deck': '24', 'players': '2'});
    b.open('durak', settings: {'deck': '36', 'players': '2'});
    await btSettle(250);

    expect(a.starts, isEmpty);
    expect(b.starts, isEmpty);
    expect(a.lobby.settings['deck'], '24');
    expect(b.lobby.settings['deck'], '36');
  });

  test('разные игры не сводятся, но видно, во что хочет играть сосед',
      () async {
    final a = await join('a');
    final b = await join('b');
    a.open('checkers');
    b.open('chess');
    await btWaitFor(() => a.lobby.otherGames.isNotEmpty);
    await btSettle(200);

    expect(a.starts, isEmpty);
    expect(b.starts, isEmpty);
    expect(a.lobby.members, hasLength(1));
    expect(a.lobby.otherGames, {'b': 'chess'});
  });

  test('стол на троих: ждём всех, без кнопки хост не стартует', () async {
    final a = await join('a');
    final b = await join('b');
    a.open('durak', max: 3);
    b.open('durak', max: 3);

    await btWaitFor(
      () => a.lobby.members.length == 2 && b.lobby.members.length == 2,
    );
    await btSettle(150);
    expect(a.starts, isEmpty, reason: 'стол ещё не полон');

    final host = a.lobby.isHost ? a : b;
    expect(host.lobby.canStart, isFalse);
    expect(await host.lobby.start(), isFalse);
  });

  test('трое собираются за одним столом и стартуют, когда он полон',
      () async {
    final a = await join('a');
    final b = await join('b');
    final c = await join('c');
    for (final player in [a, b, c]) {
      player.open('uno', max: 3);
    }
    await btWaitFor(
      () => [a, b, c].every((p) => p.starts.isNotEmpty),
      timeout: const Duration(seconds: 8),
    );
    final ids = a.starts.single.seats.map((s) => s.deviceId).toList();
    expect(ids.toSet(), {'a', 'b', 'c'});
    for (final player in [a, b, c]) {
      final start = player.starts.single;
      expect(start.seats.map((s) => s.deviceId), ids);
      expect(start.seats[start.mySeat].deviceId, player.id);
      expect(start.gameId, a.starts.single.gameId);
    }
  });

  test('гость вышел из лобби — хост снова ждёт игрока', () async {
    final a = await join('a');
    final b = await join('b');
    a.open('durak', max: 3);
    b.open('durak', max: 3);
    await btWaitFor(
      () => a.lobby.members.length == 2 && b.lobby.members.length == 2,
    );
    final host = a.lobby.isHost ? a : b;
    final guest = identical(host, a) ? b : a;

    guest.lobby.leave();
    await btWaitFor(() => host.lobby.members.length == 1);
    expect(host.lobby.canStart, isFalse);
    expect(guest.lobby.active, isFalse);

    // Вернулся — снова вдвоём.
    guest.open('durak', max: 3);
    await btWaitFor(
      () => host.lobby.members.length == 2 || guest.lobby.members.length == 2,
    );
  });

  test('хост закрыл лобби — гость остаётся искать сам', () async {
    final a = await join('a');
    final b = await join('b');
    a.open('durak', max: 3);
    b.open('durak', max: 3);
    await btWaitFor(
      () => a.lobby.members.length == 2 && b.lobby.members.length == 2,
    );
    final host = a.lobby.isHost ? a : b;
    final guest = identical(host, a) ? b : a;

    host.lobby.leave();
    await btWaitFor(() => guest.lobby.isHost);
    expect(guest.lobby.active, isTrue);
    expect(guest.lobby.members.single.deviceId, guest.id);
  });

  test('сосед пропал из эфира — его место в лобби освобождается', () async {
    final a = await join('a');
    final b = await join('b');
    a.open('durak', max: 3);
    b.open('durak', max: 3);
    await btWaitFor(
      () => a.lobby.members.length == 2 && b.lobby.members.length == 2,
    );

    air.setReachable('addr-a', 'addr-b', false);
    await btWaitFor(
      () => a.lobby.members.length == 1 && b.lobby.members.length == 1,
    );
    expect(a.lobby.isHost, isTrue);
    expect(b.lobby.isHost, isTrue);
  });

  test('гость вошёл через лобби — оба видят полный состав', () async {
    final a = await join('a');
    final b = await join('b');
    a.open('durak', max: 3);
    await btWaitFor(() => nearbyLobbiesOf(b.device.mesh).isNotEmpty);
    b.open('durak', max: 3);
    if (b.lobby.isHost) expect(b.lobby.joinHost('a'), isTrue);
    await btWaitFor(
      () => a.lobby.members.length == 2 && b.lobby.members.length == 2,
    );
    expect(a.lobby.members.map((s) => s.deviceId), ['a', 'b']);
    expect(b.lobby.members.map((s) => s.deviceId), ['a', 'b']);
    expect(a.lobby.isHost, isTrue);
    expect(b.lobby.isHost, isFalse);
  });

  test('вход в лобби ждёт статус хозяина и не срывается по короткому сроку',
      () async {
    air = BtMemoryAir(chunkDelay: const Duration(milliseconds: 3));
    final a = await join('a');
    final b = _Player(
      air,
      'b',
      joinTimeout: const Duration(milliseconds: 40),
    );
    players.add(b);
    await b.device.mesh.start();
    b.open('durak', max: 3);
    expect(b.lobby.joinHost('a'), isTrue);
    a.open('durak', max: 3);
    await btWaitFor(
      () => a.lobby.members.length == 2 && b.lobby.members.length == 2,
      timeout: const Duration(seconds: 8),
    );
    expect(b.lobby.members.map((s) => s.deviceId).toSet(), {'a', 'b'});
  });

  test('полный стол не зовёт третьего', () async {
    final a = await join('a');
    final b = await join('b');
    a.open('checkers');
    b.open('checkers');
    await btWaitFor(() => a.starts.isNotEmpty && b.starts.isNotEmpty);

    final c = await join('c');
    c.open('checkers');
    await btSettle(300);
    expect(c.starts, isEmpty);
    expect(c.lobby.members, hasLength(1));
  });
}
