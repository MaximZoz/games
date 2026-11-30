import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:multigames_client/bluetooth/bt_table.dart';
import 'package:multigames_client/games/games_repository.dart'
    show GamesException;
import 'package:multigames_client/games/uno/uno_card.dart';
import 'package:multigames_client/games/uno/uno_engine.dart';
import 'package:multigames_client/games/uno/uno_offline_session.dart';
import 'package:multigames_client/games/uno/uno_repository.dart';
import 'package:multigames_client/games/uno/uno_view_json.dart';

import 'support/bt_test_kit.dart';

void main() {
  late BtTestTables<OfflineUnoSession> tables;

  Future<void> open({int players = 2}) async {
    tables = await BtTestTables.open<OfflineUnoSession>(
      unoBtAdapter,
      players: players,
      settings: {'players': '$players'},
    );
  }

  tearDown(() => tables.dispose());

  OfflineUnoSession host() => tables.tables[0];
  OfflineUnoSession guest([int seat = 1]) => tables.tables[seat];
  UnoEngine engine() => host().engine;

  /// Все увидели то же событие, что и хост.
  Future<void> synced() => btWaitFor(
        () => tables.tables.every(
          (t) =>
              t.view.eventSeq == engine().eventSeq &&
              t.view.status == engine().status &&
              t.view.currentIndex == engine().currentIndex,
        ),
      );

  OfflineUnoSession current() => tables.tables[engine().currentIndex];

  /// Один ход того, чья очередь: цвет, карта или добор.
  Future<void> step() async {
    await synced();
    final who = current();
    final view = who.view;
    if (view.mustChooseColor) {
      await who.applyMove(
        type: UnoActionType.chooseColor,
        color: UnoColor.red,
      );
    } else if (view.canKeepOrPlayDrawn) {
      await who.applyMove(type: UnoActionType.keep);
    } else {
      final top = view.topDiscard!;
      final card = view.stackOpen
          ? null
          : view.myHand
              .where((c) => c.matches(top, view.currentColor))
              .firstOrNull;
      if (card == null) {
        await who.applyMove(type: UnoActionType.draw);
      } else {
        await who.applyMove(type: UnoActionType.play, cardId: card.id);
      }
    }
    await synced();
  }

  /// Подстроить стол: ход у места [seat], в руке две карты, первая подходит.
  Future<UnoCard> stageTwoCards(int seat) async {
    final game = engine();
    if (!game.currentColor.isPlayableColor) game.currentColor = UnoColor.red;
    final playable = UnoCard(
      id: 'stage-a',
      color: game.currentColor,
      kind: UnoCardKind.number,
      number: 5,
    );
    final spare = UnoCard(
      id: 'stage-b',
      color: game.currentColor,
      kind: UnoCardKind.number,
      number: 6,
    );
    game
      ..status = UnoStatus.active
      ..pendingDraw = 0
      ..drawnCardId = null
      ..colorChooserIndex = -1
      ..currentIndex = seat;
    game.players[seat].hand
      ..clear()
      ..addAll([playable, spare]);
    game.players[seat].saidUno = false;
    game.eventSeq++;
    // ignore: invalid_use_of_protected_member
    host().notifyListeners();
    await synced();
    return playable;
  }

  /// У места [seat] в руке одна дешёвая карта: раунд не закончит партию.
  void cheapHand(int seat) {
    engine().players[seat].hand
      ..clear()
      ..add(const UnoCard(
        id: 'cheap',
        color: UnoColor.green,
        kind: UnoCardKind.number,
        number: 1,
      ));
  }

  void expectRoundTrip() {
    for (var seat = 0; seat < tables.tables.length; seat++) {
      final json = host().toView(seat).toJson();
      final parsed = UnoGameView.fromJson(
        jsonDecode(jsonEncode(json)) as Map<String, dynamic>,
      );
      expect(jsonEncode(parsed.toJson()), jsonEncode(json));
    }
  }

  test('за столом люди: своя рука видна, чужие закрыты', () async {
    await open();
    final hostView = host().view;
    final guestView = guest().view;

    expect(hostView.players.map((p) => p.id), ['user-0', 'bt:dev1']);
    expect(guestView.players.map((p) => p.id), ['bt:dev0', 'user-1']);
    expect(
        hostView.players.map((p) => p.displayName), ['Player 0', 'Player 1']);
    expect(hostView.players.any((p) => p.isBot), isFalse);
    expect(hostView.myIndex, 0);
    expect(guestView.myIndex, 1);
    expect(guestView.viewerUserId, 'user-1');

    expect(hostView.myHand, hasLength(UnoEngine.cardsPerHand));
    expect(hostView.players[1].hand, isEmpty);
    expect(hostView.players[1].handCount, UnoEngine.cardsPerHand);
    expect(guestView.myHand, hasLength(UnoEngine.cardsPerHand));
    expect(guestView.players[0].hand, isEmpty);
    expect(guestView.myHand, engine().players[1].hand);
    expect(guestView.currentUserId, anyOf('bt:dev0', 'user-1'));
    expect(hostView.isMyTurn, isNot(guestView.isMyTurn));
    expectRoundTrip();
  });

  test('ходят по очереди, бот за соседа не ходит', () async {
    await open();
    final first = engine().currentIndex;
    final seq = engine().eventSeq;
    // Бот сходил бы меньше чем за секунду — человека ждём.
    await btSettle(900);
    expect(engine().eventSeq, seq);
    expect(engine().currentIndex, first);

    await step();
    expect(engine().eventSeq, greaterThan(seq));
    for (var i = 0; i < 12 && !engine().isOver; i++) {
      await step();
    }
    expect(guest().view.topDiscard, host().view.topDiscard);
    expect(guest().view.drawCount, host().view.drawCount);
    expect(guest().view.players[0].handCount, host().view.myHand.length);
    expect(host().view.players[1].handCount, guest().view.myHand.length);
    expectRoundTrip();
  });

  test('чужой ход хост отклоняет', () async {
    await open();
    await stageTwoCards(0);
    final seq = engine().eventSeq;
    final card = guest().view.myHand.first;
    for (final type in [
      UnoActionType.play,
      UnoActionType.draw,
      UnoActionType.keep,
      UnoActionType.chooseColor,
      UnoActionType.challengeWd4,
    ]) {
      await expectLater(
        guest().applyMove(type: type, cardId: card.id, color: UnoColor.red),
        throwsA(isA<GamesException>()),
      );
    }
    // Раунд ещё идёт — «продолжить» нечего.
    await expectLater(
      guest().applyMove(type: UnoActionType.nextRound),
      throwsA(isA<GamesException>()),
    );
    expect(engine().eventSeq, seq);
    expect(engine().currentIndex, 0);
  });

  test('взятую соседом карту остальным не видно', () async {
    await open();
    final game = engine();
    // Гость берёт карту, которой можно сходить: её id знает только он.
    await stageTwoCards(1);
    game.players[1].hand.clear();
    game.players[1].hand.add(UnoCard(
      id: 'stage-far',
      color: game.currentColor == UnoColor.red ? UnoColor.blue : UnoColor.red,
      kind: UnoCardKind.skip,
    ));
    game.drawPile.add(UnoCard(
      id: 'stage-drawn',
      color: game.currentColor,
      kind: UnoCardKind.number,
      number: 9,
    ));
    game.eventSeq++;
    // ignore: invalid_use_of_protected_member
    host().notifyListeners();
    await synced();

    await guest().applyMove(type: UnoActionType.draw);
    await synced();
    expect(guest().view.canKeepOrPlayDrawn, isTrue);
    expect(guest().view.drawnCardId, 'stage-drawn');
    expect(host().view.drawnCardId, isNull);
    expect(host().view.canKeepOrPlayDrawn, isFalse);
    expect(jsonEncode(host().btView(0)).contains('stage-drawn'), isFalse);
    expect(host().view.players[1].handCount, 2);
    expect(host().view.lastDrawUserId, 'bt:dev1');
    expect(guest().view.lastDrawUserId, 'user-1');

    await guest().applyMove(type: UnoActionType.play, cardId: 'stage-drawn');
    await synced();
    expect(host().view.topDiscard!.id, 'stage-drawn');
    expect(host().view.isMyTurn, isTrue);
  });

  test('«Уно!» гостя доходит до хоста', () async {
    await open();
    final card = await stageTwoCards(1);
    await guest().applyMove(type: UnoActionType.play, cardId: card.id);
    await synced();
    expect(guest().view.canCallUno, isTrue);
    expect(guest().view.unoCallReady, isTrue);
    expect(host().view.canCallUno, isFalse);

    await guest().applyMove(type: UnoActionType.callUno);
    await synced();
    expect(engine().players[1].saidUno, isTrue);
    expect(host().view.players[1].saidUno, isTrue);
    expect(host().view.lastEventType, UnoActionType.callUno);
    expect(host().view.lastEventActor, 'bt:dev1');
    expect(guest().view.lastEventActor, 'user-1');
    // Сказал — ловить уже нельзя.
    await btSettle(1200);
    expect(host().view.unoCatchReady, isFalse);
  });

  test('гость ловит хоста без «Уно»: фору считает хост, не часы гостя',
      () async {
    await open();
    final card = await stageTwoCards(0);
    await host().applyMove(type: UnoActionType.play, cardId: card.id);
    await synced();
    // Часы телефонов могут расходиться — абсолютное время гостю не шлём.
    expect(guest().view.unoVulnerableAtMs, 0);
    expect(guest().view.unoCatchReady, isFalse);
    final target = guest().view.players[0].id;
    expect(target, 'bt:dev0');
    await expectLater(
      guest().applyMove(
        type: UnoActionType.challengeUno,
        targetUserId: target,
      ),
      throwsA(isA<GamesException>()),
    );

    // Секунда форы прошла — хост сам прислал вид с «Поймать».
    await btWaitFor(() => guest().view.unoCatchReady);
    expect(host().view.unoCatchReady, isFalse);
    await guest().applyMove(
      type: UnoActionType.challengeUno,
      targetUserId: target,
    );
    await synced();
    expect(engine().players[0].hand, hasLength(3));
    expect(guest().view.players[0].handCount, 3);
    expect(guest().view.lastDrawUserId, 'bt:dev0');
    expect(guest().view.unoCatchReady, isFalse);
  });

  test('хост ловит гостя без «Уно»', () async {
    await open();
    final card = await stageTwoCards(1);
    await guest().applyMove(type: UnoActionType.play, cardId: card.id);
    await btWaitFor(() => host().view.unoCatchReady);
    await host().applyMove(
      type: UnoActionType.challengeUno,
      targetUserId: host().view.players[1].id,
    );
    await synced();
    expect(guest().view.myHand, hasLength(3));
  });

  test('раунд выигран: счёт у всех, следующий раунд начинает хост', () async {
    await open();
    final card = await stageTwoCards(1);
    await guest().applyMove(type: UnoActionType.play, cardId: card.id);
    await guest().applyMove(type: UnoActionType.callUno);
    await synced();
    // Последняя карта гостя подходит — раунд его.
    cheapHand(0);
    engine().currentIndex = 1;
    engine().eventSeq++;
    // ignore: invalid_use_of_protected_member
    host().notifyListeners();
    await synced();
    await guest().applyMove(type: UnoActionType.play, cardId: 'stage-b');
    await synced();
    final view = host().view;
    expect(view.isBetweenRounds, isTrue);
    expect(view.lastRoundWinnerUserId, 'bt:dev1');
    expect(guest().view.lastRoundWinnerUserId, 'user-1');
    expect(guest().view.me!.score, greaterThan(0));
    expectRoundTrip();
    expect(view.isOver, isFalse);
    // Никто не нажал «Продолжить» — раунд сменит хост сам.
    await btWaitFor(
      () => tables.tables.every(
        (t) => t.view.roundNumber == 2 && t.view.status == UnoStatus.active,
      ),
      timeout: const Duration(seconds: 6),
    );
    expect(guest().view.myHand, hasLength(UnoEngine.cardsPerHand));
  });

  test('«Продолжить» между раундами может нажать и гость', () async {
    await open();
    final game = engine();
    await stageTwoCards(0);
    game.players[0].hand.removeLast();
    game.players[0].saidUno = true;
    cheapHand(1);
    await host().applyMove(type: UnoActionType.play, cardId: 'stage-a');
    await synced();
    expect(guest().view.isBetweenRounds, isTrue);
    await guest().applyMove(type: UnoActionType.nextRound);
    await synced();
    expect(game.roundNumber, 2);
    expect(host().view.status, UnoStatus.active);
    expect(host().view.myHand, hasLength(UnoEngine.cardsPerHand));
  });

  test('вдвоём: гость сдаётся — хост побеждает', () async {
    await open();
    await guest().forfeit();
    await btWaitFor(() => host().btOver && guest().btOver);
    expect(host().view.iWon, isTrue);
    expect(guest().view.iWon, isFalse);
    expect(guest().view.iAmEliminated, isTrue);
    expect(guest().view.winnerUserIds, ['bt:dev0']);
  });

  test('втроём: сдавшийся выбывает, остальные доигрывают', () async {
    await open(players: 3);
    expect(guest(2).view.players.map((p) => p.id),
        ['bt:dev0', 'bt:dev1', 'user-2']);
    expect(guest(2).view.myIndex, 2);
    expect(guest(2).view.myHand, hasLength(UnoEngine.cardsPerHand));
    expect(guest(2).view.players[1].hand, isEmpty);
    expect(host().view.targetScore, UnoEngine.multiplayerTargetScore);

    await guest(1).forfeit();
    await btWaitFor(() => host().view.players[1].forfeited);
    expect(host().btOver, isFalse);
    expect(host().view.eliminatedOrder, ['bt:dev1']);
    expect(guest(1).view.iAmEliminated, isTrue);
    for (var i = 0; i < 8 && !engine().isOver; i++) {
      expect(engine().currentIndex, isNot(1));
      await step();
    }
  });

  test('гость ушёл из партии — вдвоём это победа хоста', () async {
    await open();
    guest().dispose();
    await btWaitFor(() => host().btOver);
    expect(host().view.iWon, isTrue);
    expect(
      tables.notices.map((n) => n.kind),
      contains(BtTableNoticeKind.playerLeft),
    );
  });

  test('«ещё раз» у гостя начинает новую партию у обоих', () async {
    await open();
    await step();
    await host().forfeit();
    await btWaitFor(() => guest().btOver);
    guest().restart();
    await btWaitFor(() => !host().btOver && !guest().btOver);
    await synced();
    for (final view in [host().view, guest().view]) {
      expect(view.roundNumber, 1);
      expect(view.myHand, hasLength(UnoEngine.cardsPerHand));
      expect(view.me!.forfeited, isFalse);
      expect(view.winnerUserIds, isEmpty);
    }
    await step();
  });

  test('число мест — из настроек', () async {
    await open();
    int seats(String? players) => unoBtAdapter.maxPlayers({
          if (players != null) 'players': players,
        });
    expect(seats(null), 2);
    expect(seats('3'), 3);
    expect(seats('4'), 4);
    expect(seats('7'), 4);
    expect(unoBtAdapter.route({'players': '4'}, players: 2),
        '/games/uno/offline?players=2');
  });

  test('с ботом всё по-прежнему: бот ходит сам, фора считается на месте',
      () async {
    await open();
    final solo = OfflineUnoSession.create(humanUserId: 'user-solo');
    addTearDown(solo.dispose);
    solo.ensureStarted();
    expect(solo.isBtTable, isFalse);
    expect(solo.view.players[1].isBot, isTrue);
    expect(solo.view.players[1].hand, isEmpty);
    expect(solo.view.myIndex, 0);
    final game = solo.engine;
    if (game.currentIndex != 0) {
      await btWaitFor(() => game.currentIndex == 0 || game.isOver);
    } else {
      final seq = game.eventSeq;
      await solo.applyMove(type: UnoActionType.draw);
      if (solo.view.canKeepOrPlayDrawn) {
        await solo.applyMove(type: UnoActionType.keep);
      }
      await btWaitFor(() => game.eventSeq > seq + 1 || game.isOver);
    }
  });
}
