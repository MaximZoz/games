import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:multigames_client/bluetooth/bt_table.dart';
import 'package:multigames_client/games/checkers/checkers_engine.dart';
import 'package:multigames_client/games/checkers/checkers_offline_session.dart';
import 'package:multigames_client/games/checkers/checkers_repository.dart';
import 'package:multigames_client/games/checkers/checkers_view_json.dart';
import 'package:multigames_client/games/games_repository.dart'
    show GamesException;

import 'support/bt_test_kit.dart';

void main() {
  late BtTestTables<OfflineCheckersSession> tables;

  Future<void> open() async {
    tables = await BtTestTables.open<OfflineCheckersSession>(
      checkersBtAdapter,
      settings: {'mode': CheckersEngine.modeRussian},
    );
  }

  tearDown(() => tables.dispose());

  OfflineCheckersSession host() => tables.tables[0];
  OfflineCheckersSession guest() => tables.tables[1];

  test('вид партии переживает дорогу до гостя и обратно', () async {
    await open();
    await host().move(host().view.legalMoves.first);
    await btWaitFor(() => guest().view.seq == host().view.seq);
    for (final seat in [0, 1]) {
      final json = host().toView(seat).toJson();
      final parsed = CheckersGameView.fromJson(
        jsonDecode(jsonEncode(json)) as Map<String, dynamic>,
      );
      expect(jsonEncode(parsed.toJson()), jsonEncode(json));
    }
  });

  test('каждый видит себя под своим аккаунтом, соперника — по Bluetooth',
      () async {
    await open();
    final hostView = host().view;
    final guestView = guest().view;

    expect(hostView.myIndex, 0);
    expect(hostView.playerIds, ['user-0', 'bt:dev1']);
    expect(hostView.opponent!.displayName, 'Player 1');
    expect(hostView.isMyTurn, isTrue);
    expect(hostView.hasBotOpponent, isFalse);

    expect(guestView.myIndex, 1);
    expect(guestView.playerIds, ['bt:dev0', 'user-1']);
    expect(guestView.opponent!.displayName, 'Player 0');
    expect(guestView.isMyTurn, isFalse);
    expect(guestView.legalMoves, isEmpty);
  });

  test('ходы идут в обе стороны, бот не вмешивается', () async {
    await open();
    await host().move(host().view.legalMoves.first);
    await btWaitFor(() => guest().view.isMyTurn);
    expect(host().view.isMyTurn, isFalse);

    // Бот в обычной партии ответил бы за полсекунды — здесь ходит человек.
    await btSettle(700);
    expect(host().view.turn, 1);

    final reply = guest().view.legalMoves.first;
    await guest().move(reply);
    await btWaitFor(() => host().view.isMyTurn);
    expect(host().view.seq, 2);
    await btWaitFor(() => guest().view.seq == 2);
    expect(guest().view.board, host().view.board);
  });

  test('чужой или невозможный ход хост отклоняет', () async {
    await open();
    // Сейчас ход хоста: гостю ходить нельзя.
    final stolen = host().view.legalMoves.first;
    await expectLater(
      guest().move(stolen),
      throwsA(isA<GamesException>()),
    );
    expect(host().view.seq, 0);
  });

  test('гость сдаётся — хост побеждает', () async {
    await open();
    guest().forfeit();
    await btWaitFor(() => host().view.isOver);
    expect(host().view.iWon, isTrue);
    expect(host().view.isForfeit, isTrue);
    await btWaitFor(() => guest().view.isOver);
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

  test('хост закрыл партию — гость узнаёт об этом', () async {
    await open();
    host().dispose();
    await btWaitFor(
      () => tables.notices.any((n) => n.kind == BtTableNoticeKind.hostLeft),
    );
    await expectLater(
      guest().move(guest().view.legalMoves.isEmpty
          ? const CheckersMove(
              from: CheckersSquare(0, 0),
              to: CheckersSquare(1, 1),
            )
          : guest().view.legalMoves.first),
      throwsA(isA<GamesException>()),
    );
  });

  test('связь моргнула — партия продолжается с того же места', () async {
    await open();
    await host().move(host().view.legalMoves.first);
    await btWaitFor(() => guest().view.isMyTurn);

    tables.air.setReachable('addr-dev0', 'addr-dev1', false);
    await btWaitFor(
      () => tables.notices
          .any((n) => n.kind == BtTableNoticeKind.playerWaiting),
    );
    tables.air.setReachable('addr-dev0', 'addr-dev1', true);
    await btWaitFor(
      () => tables.notices.any((n) => n.kind == BtTableNoticeKind.playerBack),
      timeout: const Duration(seconds: 8),
    );

    expect(host().view.isOver, isFalse);
    await guest().move(guest().view.legalMoves.first);
    await btWaitFor(() => host().view.isMyTurn);
  });

  test('сосед не вернулся — его место сдаётся', () async {
    await open();
    tables.air.setReachable('addr-dev0', 'addr-dev1', false);
    await btWaitFor(() => host().view.isOver);
    expect(host().view.iWon, isTrue);
    await btWaitFor(
      () => tables.notices.any((n) => n.kind == BtTableNoticeKind.hostLeft),
    );
  });

  test('ничья по согласию: предложение видят оба, принять может соперник',
      () async {
    await open();
    await guest().offerDraw();
    await btWaitFor(() => guest().view.drawOfferBy != null);
    // Каждый видит автора предложения под тем id, под которым знает его сам.
    expect(host().view.drawOfferBy, 'bt:dev1');
    expect(guest().view.drawOfferBy, 'user-1');

    // Своё же предложение принять нельзя.
    await expectLater(guest().acceptDraw(), throwsA(isA<GamesException>()));
    expect(host().view.isOver, isFalse);

    await host().acceptDraw();
    await btWaitFor(() => guest().view.isOver);
    expect(host().view.isDraw, isTrue);
    expect(guest().view.isDraw, isTrue);
    expect(guest().view.drawReason, CheckersEngine.drawReasonAgreed);
    expect(guest().view.drawOfferBy, isNull);
  });

  test('ход снимает предложение ничьей', () async {
    await open();
    await guest().offerDraw();
    await btWaitFor(() => host().view.drawOfferBy != null);
    await host().move(host().view.legalMoves.first);
    await btWaitFor(() => guest().view.isMyTurn);
    expect(host().view.drawOfferBy, isNull);
    expect(guest().view.drawOfferBy, isNull);
    await expectLater(host().acceptDraw(), throwsA(isA<GamesException>()));
  });

  test('встречное предложение ничьей сразу её оформляет', () async {
    await open();
    await host().offerDraw();
    await guest().offerDraw();
    await btWaitFor(() => guest().view.isOver);
    expect(host().view.isDraw, isTrue);
  });

  test('боту ничью не предложить', () async {
    final solo = OfflineCheckersSession.create(
      humanUserId: 'user-solo',
      gameMode: CheckersEngine.modeRussian,
    );
    addTearDown(solo.dispose);
    await expectLater(solo.offerDraw(), throwsA(isA<GamesException>()));
    expect(solo.view.drawOfferBy, isNull);
  });

  test('«ещё раз» у гостя начинает новую партию у обоих', () async {
    await open();
    guest().forfeit();
    await btWaitFor(() => host().view.isOver && guest().view.isOver);
    guest().restart();
    await btWaitFor(() => !host().view.isOver && !guest().view.isOver);
    expect(host().view.seq, 0);
    expect(host().view.isMyTurn, isTrue);
  });
}
