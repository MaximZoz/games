import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:multigames_client/bluetooth/bt_table.dart';
import 'package:multigames_client/game_engine/game_engine.dart';
import 'package:multigames_client/games/games_repository.dart';
import 'package:multigames_client/games/offline_ttt_session.dart';
import 'package:multigames_client/games/ttt_view_json.dart';

import 'support/bt_test_kit.dart';

void main() {
  late BtTestTables<OfflineTttSession> tables;

  Future<void> open({
    String variant = variantClassic,
    int players = 2,
    bool swap = true,
  }) async {
    tables = await BtTestTables.open<OfflineTttSession>(
      tictactoeBtAdapter,
      players: players,
      settings: {'variant': variant, if (swap) 'swap': '1'},
    );
  }

  tearDown(() => tables.dispose());

  OfflineTttSession host() => tables.tables[0];
  OfflineTttSession guest([int seat = 1]) => tables.tables[seat];

  int filled(OfflineTttSession who) => who.view.filledCellCount;

  /// Ход и ожидание, пока его увидят все за столом.
  Future<void> move(OfflineTttSession who, int cell) async {
    final target = filled(host()) + 1;
    await who.makeMove(cell);
    await btWaitFor(() => tables.tables.every((t) => filled(t) >= target));
  }

  test('вид партии переживает дорогу до гостя и обратно', () async {
    await open();
    await move(host(), 4);
    await move(guest(), 0);
    await guest().offerDraw();
    for (final seat in [0, 1]) {
      final json = host().toGameStateItem(seat).toJson();
      final parsed = GameStateItem.fromJson(
        jsonDecode(jsonEncode(json)) as Map<String, dynamic>,
      );
      expect(jsonEncode(parsed.toJson()), jsonEncode(json));
    }
  });

  test('за столом двое людей: хост — крестики, гость — нолики', () async {
    await open();
    final hostView = host().view;
    final guestView = guest().view;

    expect(hostView.xUserId, 'user-0');
    expect(hostView.oUserId, 'bt:dev1');
    expect(hostView.oDisplayName, 'Player 1');
    expect(hostView.xDisplayName, isNull);
    expect(hostView.isActivePvp, isTrue);
    expect(hostView.isTurnOf('user-0'), isTrue);

    expect(guestView.xUserId, 'bt:dev0');
    expect(guestView.oUserId, 'user-1');
    expect(guestView.xDisplayName, 'Player 0');
    expect(guestView.oDisplayName, isNull);
    expect(guestView.isActivePvp, isTrue);
    expect(guestView.isTurnOf('user-1'), isFalse);
  });

  test('ходят по очереди, бот за соседа не ходит', () async {
    await open();
    await move(host(), 4);
    expect(guest().view.board[4], 'x');
    expect(guest().view.isTurnOf('user-1'), isTrue);

    // Бот ответил бы меньше чем за полсекунды — здесь ждут человека.
    await btSettle(600);
    expect(filled(host()), 1);

    await move(guest(), 0);
    expect(host().view.board[0], 'o');
    expect(host().view.isTurnOf('user-0'), isTrue);
  });

  test('чужой ход и занятую клетку хост отклоняет', () async {
    await open();
    await expectLater(
      guest().makeMove(0),
      throwsA(isA<GamesException>()),
    );
    await move(host(), 4);
    await expectLater(host().makeMove(0), throwsA(isA<GamesException>()));
    await expectLater(
      guest().makeMove(4),
      throwsA(isA<GamesException>()),
    );
    expect(filled(host()), 1);
  });

  test('победу видят оба, с победной линией', () async {
    await open();
    // x: 0 1 2, o: 3 4
    await move(host(), 0);
    await move(guest(), 3);
    await move(host(), 1);
    await move(guest(), 4);
    await move(host(), 2);

    for (final view in [host().view, guest().view]) {
      expect(view.status, 'x_won');
      expect(view.winner, 'x');
      expect(view.winningCells, [0, 1, 2]);
      expect(view.forfeit, isFalse);
    }
    expect(host().btOver, isTrue);
    expect(guest().btOver, isTrue);
    await expectLater(guest().makeMove(5), throwsA(isA<GamesException>()));
  });

  test('ничья по согласию: предложение видно сопернику, ход его снимает',
      () async {
    await open();
    await host().offerDraw();
    await btWaitFor(() => guest().view.drawOfferBy != null);
    expect(host().view.drawOfferBy, 'user-0');
    expect(guest().view.drawOfferBy, 'bt:dev0');

    // Ход снимает предложение — принять его уже нельзя.
    await move(host(), 4);
    await btWaitFor(() => guest().view.drawOfferBy == null);
    await expectLater(guest().acceptDraw(), throwsA(isA<GamesException>()));

    await guest().offerDraw();
    await btWaitFor(() => host().view.drawOfferBy == 'bt:dev1');
    await host().acceptDraw();
    await btWaitFor(() => guest().view.status == 'draw');
    expect(host().view.status, 'draw');
    expect(host().view.winner, isNull);
  });

  test('встречное предложение ничьей — тоже согласие', () async {
    await open();
    await guest().offerDraw();
    await btWaitFor(() => host().view.drawOfferBy != null);
    await host().offerDraw();
    await btWaitFor(() => guest().view.status == 'draw');
    expect(host().view.status, 'draw');
  });

  test('гость сдаётся — хост побеждает', () async {
    await open();
    await move(host(), 4);
    await guest().forfeit();
    await btWaitFor(() => host().btOver && guest().btOver);
    expect(host().view.status, 'x_won');
    expect(host().view.forfeit, isTrue);
    expect(guest().view.winner, 'x');
  });

  test('хост сдаётся — побеждает гость', () async {
    await open();
    await host().forfeit();
    await btWaitFor(() => guest().btOver);
    expect(guest().view.status, 'o_won');
    expect(guest().view.markForUser('user-1'), 'o');
  });

  test('гость ушёл из партии — хосту засчитана победа', () async {
    await open();
    guest().dispose();
    await btWaitFor(() => host().btOver);
    expect(host().view.status, 'x_won');
    expect(
      tables.notices.map((n) => n.kind),
      contains(BtTableNoticeKind.playerLeft),
    );
  });

  test('«ещё раз» у гостя: новая партия у обоих, первый ход переходит',
      () async {
    await open();
    await move(host(), 4);
    await guest().forfeit();
    await btWaitFor(() => host().btOver && guest().btOver);

    await guest().restart();
    await btWaitFor(() => !host().btOver && !guest().btOver);
    expect(filled(host()), 0);
    expect(filled(guest()), 0);
    expect(host().view.forfeit, isFalse);
    // Теперь крестиками играет гость и ходит первым.
    expect(host().view.xUserId, 'bt:dev1');
    expect(host().view.oUserId, 'user-0');
    expect(guest().view.xUserId, 'user-1');
    expect(guest().view.isTurnOf('user-1'), isTrue);
    await move(guest(), 4);
    expect(host().view.board[4], 'x');
    expect(host().view.isTurnOf('user-0'), isTrue);
  });

  test('без чередования первый ход остаётся у хоста', () async {
    await open(swap: false);
    await host().forfeit();
    await btWaitFor(() => guest().btOver);
    await host().restart();
    await btWaitFor(() => !guest().btOver);
    expect(host().view.xUserId, 'user-0');
    expect(guest().view.xUserId, 'bt:dev0');
  });

  test('ультимейт: гость видит, на какой малой доске ходить', () async {
    await open(variant: variantUltimate);
    expect(guest().view.board, hasLength(81));
    // Клетка 4 малой доски 0 отправляет соперника на малую доску 4.
    await move(host(), 4);
    expect(guest().view.nextBoard, host().view.nextBoard);
    expect(guest().view.nextBoard, 4);
    expect(guest().view.metaBoard, host().view.metaBoard);
    final json = host().toGameStateItem(1).toJson();
    final parsed = GameStateItem.fromJson(
      jsonDecode(jsonEncode(json)) as Map<String, dynamic>,
    );
    expect(jsonEncode(parsed.toJson()), jsonEncode(json));
  });

  test('число мест в лобби — по варианту', () {
    tables = _NoTables();
    int seats(String variant) =>
        tictactoeBtAdapter.maxPlayers({'variant': variant});
    expect(seats(variantClassic), 2);
    expect(seats(variantGomoku), 2);
    expect(seats(variantMulti3), 3);
    expect(seats(variantMulti4), 4);
    expect(tictactoeBtAdapter.maxPlayers(const {}), 2);
  });

  test('на троих вдвоём: за третью метку ходит бот', () async {
    await open(variant: variantMulti3);
    final view = host().view;
    expect(view.maxPlayers, 3);
    expect(view.xUserId, 'user-0');
    expect(view.oUserId, 'bt:dev1');
    expect(view.tUserId, startsWith('bot:'));
    expect(view.isActivePvp, isFalse);
    expect(guest().view.tUserId, startsWith('bot:'));

    await move(host(), 0);
    await move(guest(), 1);
    // Третий ходит сам, и очередь возвращается к хосту.
    await btWaitFor(() => filled(host()) == 3 && filled(guest()) == 3);
    expect(host().view.board.where((c) => c == 't'), hasLength(1));
    expect(host().view.isTurnOf('user-0'), isTrue);
  });

  test('на троих втроём: ботов нет, каждый видит себя под своим id', () async {
    await open(variant: variantMulti3, players: 3);
    expect(host().view.playerUserIds, ['user-0', 'bt:dev1', 'bt:dev2']);
    expect(guest(1).view.playerUserIds, ['bt:dev0', 'user-1', 'bt:dev2']);
    expect(guest(2).view.playerUserIds, ['bt:dev0', 'bt:dev1', 'user-2']);
    expect(guest(2).view.xDisplayName, 'Player 0');
    expect(guest(2).view.tDisplayName, isNull);

    await move(host(), 0);
    await move(guest(1), 1);
    await btSettle(600);
    expect(filled(host()), 2);
    await move(guest(2), 2);
    expect(host().view.board.sublist(0, 3), ['x', 'o', 't']);
    expect(host().view.isTurnOf('user-0'), isTrue);
  });

  test('на троих: игрок сдался — за него доигрывает бот', () async {
    await open(variant: variantMulti3, players: 3);
    await move(host(), 0);
    await guest(1).forfeit();
    await btWaitFor(() => host().view.oUserId.startsWith('bot:'));
    expect(host().btOver, isFalse);
    // Бот сходил за ушедшего, очередь дошла до третьего игрока.
    await btWaitFor(() => guest(2).view.isTurnOf('user-2'));
    expect(filled(guest(2)), 2);
    // Сдавшийся больше не ходит.
    await move(guest(2), 2);
    await btWaitFor(() => host().view.isTurnOf('user-0'));
    await move(host(), 3);
    await btWaitFor(() => guest(2).view.isTurnOf('user-2'));
    await expectLater(
      guest(1).makeMove(8),
      throwsA(isA<GamesException>()),
    );
  });

  test('id партии по Bluetooth узнаётся как офлайн-партия', () {
    tables = _NoTables();
    final registry = OfflineTttRegistry.instance;
    expect(registry.isOffline('offline:tictactoe:bt123'), isTrue);
    expect(registry.isOffline('offline:ttt:123'), isTrue);
    expect(registry.isOffline('offline:checkers:bt123'), isFalse);
    expect(registry.isOffline('a1b2'), isFalse);
  });

  test('с ботом всё по-прежнему: бот отвечает на ход', () async {
    tables = _NoTables();
    final solo = await OfflineTttSession.create(
      humanUserId: 'user-solo',
      swapRule: false,
    );
    addTearDown(solo.dispose);
    expect(solo.isBtTable, isFalse);
    expect(solo.view.oUserId, startsWith('bot:'));
    expect(solo.view.isActivePvp, isFalse);
    await solo.makeMove(4);
    await btWaitFor(() => solo.view.filledCellCount == 2);
    expect(solo.view.isTurnOf('user-solo'), isTrue);
    await expectLater(solo.offerDraw(), throwsA(isA<GamesException>()));
  });
}

class _NoTables implements BtTestTables<OfflineTttSession> {
  @override
  Future<void> dispose() async {}

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}
