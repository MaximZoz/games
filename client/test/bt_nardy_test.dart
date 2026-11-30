import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:multigames_client/bluetooth/bt_table.dart';
import 'package:multigames_client/games/games_repository.dart'
    show GamesException;
import 'package:multigames_client/games/nardy/nardy_offline_session.dart';
import 'package:multigames_client/games/nardy/nardy_repository.dart';
import 'package:multigames_client/games/nardy/nardy_rules.dart';
import 'package:multigames_client/games/nardy/nardy_view_json.dart';

import 'support/bt_test_kit.dart';

void main() {
  late BtTestTables<OfflineNardySession> tables;

  Future<void> open([String mode = nardyModeLong]) async {
    tables = await BtTestTables.open<OfflineNardySession>(
      nardyBtAdapter,
      settings: {'mode': mode},
    );
  }

  tearDown(() => tables.dispose());

  OfflineNardySession host() => tables.tables[0];
  OfflineNardySession guest() => tables.tables[1];

  /// Действие и ожидание нового вида стола у того, кто его сделал.
  Future<void> act(OfflineNardySession who, Map<String, dynamic> body) async {
    final before = who.view.seq;
    await who.applyLocalAction(body);
    await btWaitFor(() => who.view.seq != before);
  }

  /// Доиграть свой ход: бросок, все возможные шашки, подтверждение.
  Future<void> playTurn(OfflineNardySession who) async {
    if (who.view.needsRoll) await act(who, {'action': 'roll'});
    while (who.view.isMyTurn && who.view.legalMoves.isNotEmpty) {
      final mv = who.view.legalMoves.first;
      await act(who, {'action': 'move', 'from': mv.from, 'die': mv.die});
    }
    if (who.view.isMyTurn && !who.view.isOver) {
      await act(who, {'action': 'end_turn'});
    }
  }

  test('вид партии переживает дорогу до гостя и обратно', () async {
    await open();
    await playTurn(host());
    await btWaitFor(() => guest().view.isMyTurn);
    await act(guest(), {'action': 'roll'});
    final mv = guest().view.legalMoves.first;
    await act(guest(), {'action': 'move', 'from': mv.from, 'die': mv.die});
    for (final seat in [0, 1]) {
      final json = host().toView(seat).toJson();
      final parsed = NardyGameView.fromJson(
        jsonDecode(jsonEncode(json)) as Map<String, dynamic>,
      );
      expect(jsonEncode(parsed.toJson()), jsonEncode(json));
    }
    // У гостя в виде есть сыгранная шашка — её можно вернуть.
    expect(guest().view.currentTurn, hasLength(1));
    expect(guest().view.canUndo, isTrue);
  });

  test('режим берётся из настроек лобби, соперник — сосед, не бот', () async {
    await open(nardyModeShort);
    final hostView = host().view;
    final guestView = guest().view;

    expect(hostView.gameMode, nardyModeShort);
    expect(guestView.gameMode, nardyModeShort);
    expect(hostView.playerIds, ['user-0', 'bt:dev1']);
    expect(hostView.opponent!.displayName, 'Player 1');
    expect(hostView.opponent!.isBot, isFalse);
    expect(hostView.hasBotOpponent, isFalse);
    expect(hostView.myIndex, 0);
    expect(hostView.isMyTurn, isTrue);
    expect(hostView.dice, isNotEmpty);

    expect(guestView.playerIds, ['bt:dev0', 'user-1']);
    expect(guestView.opponent!.displayName, 'Player 0');
    expect(guestView.myIndex, 1);
    expect(guestView.isMyTurn, isFalse);
    expect(guestView.legalMoves, isEmpty);
    // Кости хоста гость видит, но ходить ими не может.
    expect(guestView.dice, hostView.dice);
    expect(guestView.needsRoll, isFalse);
  });

  test('ход переходит к гостю: он сам бросает кости и ходит', () async {
    await open();
    await playTurn(host());
    await btWaitFor(() => guest().view.isMyTurn);

    // Бот бросил бы кости сам меньше чем за секунду — здесь ждут человека.
    await btSettle(900);
    expect(host().view.turn, 1);
    expect(host().view.dice, isEmpty);
    expect(guest().view.needsRoll, isTrue);
    expect(guest().view.lastTurnSeat, 0);

    await act(guest(), {'action': 'roll'});
    expect(guest().view.dice, isNotEmpty);
    await btWaitFor(() => host().view.dice.isNotEmpty);
    expect(host().view.dice, guest().view.dice);
    expect(host().view.isMyTurn, isFalse);

    await playTurn(guest());
    await btWaitFor(() => host().view.isMyTurn);
    expect(host().view.needsRoll, isTrue);
    expect(host().view.lastTurnSeat, 1);
    expect(host().view.board, guest().view.board);
  });

  test('гость может вернуть свою шашку', () async {
    await open();
    await playTurn(host());
    await btWaitFor(() => guest().view.isMyTurn);
    await act(guest(), {'action': 'roll'});
    final board = List<int>.of(guest().view.board);
    final mv = guest().view.legalMoves.first;
    await act(guest(), {'action': 'move', 'from': mv.from, 'die': mv.die});
    expect(guest().view.board, isNot(board));

    await act(guest(), {'action': 'undo'});
    expect(guest().view.board, board);
    expect(guest().view.currentTurn, isEmpty);
    expect(host().view.board, board);
  });

  test('чужое действие хост отклоняет', () async {
    await open();
    final seq = host().view.seq;
    // Ход хоста: гостю нельзя ни бросать, ни двигать, ни завершать ход.
    await expectLater(
      guest().applyLocalAction({'action': 'roll'}),
      throwsA(isA<GamesException>()),
    );
    final mv = host().view.legalMoves.first;
    await expectLater(
      guest().applyLocalAction(
        {'action': 'move', 'from': mv.from, 'die': mv.die},
      ),
      throwsA(isA<GamesException>()),
    );
    await expectLater(
      guest().applyLocalAction({'action': 'end_turn'}),
      throwsA(isA<GamesException>()),
    );
    expect(host().view.seq, seq);
  });

  test('гость сдаётся — хост побеждает', () async {
    await open();
    guest().forfeit();
    await btWaitFor(() => host().view.isOver && guest().view.isOver);
    expect(host().view.iWon, isTrue);
    expect(host().view.isForfeit, isTrue);
    expect(guest().view.iWon, isFalse);
  });

  test('гость ушёл из партии — хосту засчитана победа', () async {
    await open();
    guest().dispose();
    await btWaitFor(() => host().view.isOver);
    expect(host().view.iWon, isTrue);
    expect(
      tables.notices.map((n) => n.kind),
      contains(BtTableNoticeKind.playerLeft),
    );
  });

  test('«ещё раз» у гостя начинает новую партию у обоих', () async {
    await open();
    await playTurn(host());
    guest().forfeit();
    await btWaitFor(() => host().view.isOver && guest().view.isOver);
    guest().restart();
    await btWaitFor(() => !host().view.isOver && !guest().view.isOver);
    expect(host().view.turnNo, guest().view.turnNo);
    expect(host().view.isMyTurn, isTrue);
    expect(host().view.dice, isNotEmpty);
    expect(guest().view.lastTurn, isEmpty);
  });

  test('с ботом всё по-прежнему: бот доигрывает свой ход', () async {
    await open();
    final solo = OfflineNardySession.create(
      humanUserId: 'user-solo',
      gameMode: nardyModeLong,
    );
    addTearDown(solo.dispose);
    expect(solo.view.hasBotOpponent, isTrue);
    while (solo.view.isMyTurn && solo.view.legalMoves.isNotEmpty) {
      final mv = solo.view.legalMoves.first;
      await solo.applyLocalAction(
        {'action': 'move', 'from': mv.from, 'die': mv.die},
      );
    }
    if (solo.view.isMyTurn) {
      await solo.applyLocalAction({'action': 'end_turn'});
    }
    expect(solo.view.turn, 1);
    solo.debugRunBotTurn();
    expect(solo.view.turn, 0);
  });
}
