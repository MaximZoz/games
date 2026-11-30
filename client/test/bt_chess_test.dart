import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:multigames_client/bluetooth/bt_games.dart';
import 'package:multigames_client/bluetooth/bt_table.dart';
import 'package:multigames_client/games/chess/chess_engine.dart';
import 'package:multigames_client/games/chess/chess_offline_session.dart';
import 'package:multigames_client/games/chess/chess_repository.dart';
import 'package:multigames_client/games/chess/chess_rules.dart';
import 'package:multigames_client/games/chess/chess_view_json.dart';
import 'package:multigames_client/games/games_repository.dart'
    show GamesException;

import 'support/bt_test_kit.dart';

void main() {
  late BtTestTables<OfflineChessSession> tables;
  late DateTime now;

  // Часы партии ведёт хост — в тестах двигаем их сами.
  final adapter = BtGameAdapter(
    game: 'chess',
    create: (setup) => OfflineChessSession.bluetooth(setup, now: () => now),
  );

  Future<void> open([String mode = chessModeBullet]) async {
    now = DateTime.utc(2026, 1, 1);
    tables = await BtTestTables.open<OfflineChessSession>(
      adapter,
      settings: {'mode': mode},
    );
  }

  tearDown(() => tables.dispose());

  OfflineChessSession host() => tables.tables[0];
  OfflineChessSession guest() => tables.tables[1];

  const e4 = ChessMove(from: ChessSquare(1, 4), to: ChessSquare(3, 4));

  test('вид партии переживает дорогу до гостя и обратно', () async {
    await open();
    await host().move(e4);
    await btWaitFor(() => guest().view.seq == host().view.seq);
    for (final seat in [0, 1]) {
      final json = host().toView(seat).toJson();
      final parsed = ChessGameView.fromJson(
        jsonDecode(jsonEncode(json)) as Map<String, dynamic>,
      );
      expect(jsonEncode(parsed.toJson()), jsonEncode(json));
    }
  });

  test('режим берётся из настроек лобби, соперник — сосед, не бот', () async {
    await open(chessModeBlitz);
    final hostView = host().view;
    final guestView = guest().view;

    expect(hostView.gameMode, chessModeBlitz);
    expect(guestView.gameMode, chessModeBlitz);
    expect(hostView.myIndex, 0);
    expect(hostView.playerIds, ['user-0', 'bt:dev1']);
    expect(hostView.opponent!.displayName, 'Player 1');
    expect(hostView.hasBotOpponent, isFalse);
    expect(hostView.isMyTurn, isTrue);

    expect(guestView.myIndex, 1);
    expect(guestView.playerIds, ['bt:dev0', 'user-1']);
    expect(guestView.opponent!.displayName, 'Player 0');
    expect(guestView.isMyTurn, isFalse);
    expect(guestView.legalMoves, isEmpty);
  });

  test('ходы идут в обе стороны, бот не вмешивается', () async {
    await open();
    await host().move(e4);
    await btWaitFor(() => guest().view.isMyTurn);

    // Бот ответил бы меньше чем за секунду — здесь ходит человек.
    await btSettle(700);
    expect(host().view.turn, 1);

    await guest().move(guest().view.legalMoves.first);
    await btWaitFor(() => host().view.isMyTurn);
    expect(host().view.seq, 2);
    await btWaitFor(() => guest().view.seq == 2);
    expect(guest().view.board, host().view.board);
  });

  test('чужой ход хост отклоняет', () async {
    await open();
    await expectLater(guest().move(e4), throwsA(isA<GamesException>()));
    expect(host().view.seq, 0);
  });

  test('часы: время списывается у того, кто ходил, гость видит остаток',
      () async {
    await open();
    expect(guest().view.hasClock, isTrue);
    expect(guest().view.clockRunning, 0);
    expect(guest().view.clockMs1, 3 * 60 * 1000);

    now = now.add(const Duration(seconds: 5));
    await host().move(e4);
    await btWaitFor(() => guest().view.isMyTurn);
    // 180000 - 5000 + 2000 прибавки.
    expect(guest().view.clockMs0, 177000);
    expect(guest().view.clockRunning, 1);
    expect(guest().view.clockIncMs, 2000);

    now = now.add(const Duration(seconds: 7));
    await guest().move(guest().view.legalMoves.first);
    await btWaitFor(() => host().view.isMyTurn);
    expect(host().view.clockMs1, 175000);
    expect(host().view.clockRunning, 0);
  });

  test('у гостя кончилось время — победа хоста по времени', () async {
    await open();
    await host().move(e4);
    await btWaitFor(() => guest().view.isMyTurn);

    now = now.add(const Duration(minutes: 4));
    await guest().move(guest().view.legalMoves.first);
    await btWaitFor(() => guest().view.isOver);
    expect(host().view.isTimeout, isTrue);
    expect(host().view.iWon, isTrue);
    expect(guest().view.iWon, isFalse);
    expect(guest().view.clockMs1, 0);
    // Просроченный ход на доску не попал.
    expect(host().view.seq, guest().view.seq);
    expect(host().engine.turn, 1);
  });

  test('ничья по согласию останавливает часы', () async {
    await open();
    now = now.add(const Duration(seconds: 3));
    await guest().offerDraw();
    await btWaitFor(() => guest().view.drawOfferBy != null);
    expect(host().view.drawOfferBy, 'bt:dev1');
    expect(guest().view.drawOfferBy, 'user-1');
    await expectLater(guest().acceptDraw(), throwsA(isA<GamesException>()));

    await host().acceptDraw();
    await btWaitFor(() => guest().view.isOver);
    expect(guest().view.isDraw, isTrue);
    expect(guest().view.drawReason, ChessEngine.drawReasonAgreed);
    expect(guest().view.clockRunning, -1);
    expect(guest().view.clockMs0, 177000);
    expect(guest().view.drawOfferBy, isNull);
  });

  test('ход снимает предложение ничьей', () async {
    await open();
    await guest().offerDraw();
    await btWaitFor(() => host().view.drawOfferBy != null);
    await host().move(e4);
    await btWaitFor(() => guest().view.isMyTurn);
    expect(guest().view.drawOfferBy, isNull);
    await expectLater(host().acceptDraw(), throwsA(isA<GamesException>()));
  });

  test('гость сдаётся — хост побеждает', () async {
    await open();
    guest().forfeit();
    await btWaitFor(() => host().view.isOver && guest().view.isOver);
    expect(host().view.iWon, isTrue);
    expect(host().view.isForfeit, isTrue);
    expect(guest().view.iWon, isFalse);
    expect(guest().view.clockRunning, -1);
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

  test('«ещё раз» у гостя начинает новую партию с полными часами', () async {
    await open();
    now = now.add(const Duration(seconds: 9));
    guest().forfeit();
    await btWaitFor(() => host().view.isOver && guest().view.isOver);
    guest().restart();
    await btWaitFor(() => !host().view.isOver && !guest().view.isOver);
    expect(guest().view.seq, 0);
    expect(guest().view.clockMs0, 3 * 60 * 1000);
    expect(guest().view.clockRunning, 0);
    expect(host().view.isMyTurn, isTrue);
  });

  test('с ботом всё по-прежнему: бот отвечает, ничью ему не предложить',
      () async {
    await open();
    final solo = OfflineChessSession.create(
      humanUserId: 'user-solo',
      gameMode: chessModeBlitz,
    );
    addTearDown(solo.dispose);
    expect(solo.view.hasBotOpponent, isTrue);
    await solo.move(e4);
    solo.debugRunBotTurn();
    expect(solo.view.seq, 2);
    expect(solo.view.isMyTurn, isTrue);
    await expectLater(solo.offerDraw(), throwsA(isA<GamesException>()));
  });
}
