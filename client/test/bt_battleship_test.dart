import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:multigames_client/bluetooth/bt_table.dart';
import 'package:multigames_client/games/battleship/battleship_offline_session.dart';
import 'package:multigames_client/games/battleship/battleship_repository.dart';
import 'package:multigames_client/games/battleship/battleship_utils.dart';
import 'package:multigames_client/games/battleship/battleship_view_json.dart';
import 'package:multigames_client/games/games_repository.dart'
    show GamesException;

import 'support/bt_test_kit.dart';

void main() {
  late BtTestTables<OfflineBattleshipSession> tables;
  final hostFleet = generateRandomBattleshipShips(1);
  final guestFleet = generateRandomBattleshipShips(2);

  Future<void> open() async {
    tables = await BtTestTables.open<OfflineBattleshipSession>(
      battleshipBtAdapter,
    );
  }

  tearDown(() => tables.dispose());

  OfflineBattleshipSession host() => tables.tables[0];
  OfflineBattleshipSession guest() => tables.tables[1];

  /// Оба расставили флот — бой начался.
  Future<void> startBattle() async {
    await open();
    await host().placeShips(hostFleet);
    await guest().placeShips(guestFleet);
    await btWaitFor(() => host().view.isBattle && guest().view.isBattle);
  }

  OfflineBattleshipSession shooter() => host().view.isMyTurn ? host() : guest();

  List<List<int>> targetOf(OfflineBattleshipSession who) =>
      identical(who, host()) ? guestFleet : hostFleet;

  OfflineBattleshipSession other(OfflineBattleshipSession who) =>
      identical(who, host()) ? guest() : host();

  /// Выстрел и ожидание, пока его увидит соперник.
  Future<void> shoot(OfflineBattleshipSession who, int cell) async {
    final rival = other(who);
    final seen = rival.view.opponentShots.length;
    await who.shoot(cell);
    await btWaitFor(() => rival.view.opponentShots.length > seen);
  }

  int waterFor(OfflineBattleshipSession who) {
    final fleet = targetOf(who).expand((s) => s).toSet();
    return [
      for (var c = 0; c < kBattleshipCellCount; c++)
        if (!fleet.contains(c) && !who.view.myShots.contains(c)) c,
    ].first;
  }

  int deckFor(OfflineBattleshipSession who) => targetOf(who)
      .expand((s) => s)
      .firstWhere((c) => !who.view.myShots.contains(c));

  /// Передать ход нужному игроку промахом соперника.
  Future<void> giveTurnTo(OfflineBattleshipSession who) async {
    if (who.view.isMyTurn) return;
    final rival = other(who);
    await shoot(rival, waterFor(rival));
    await btWaitFor(() => who.view.isMyTurn);
  }

  void expectRoundTrip() {
    for (final seat in [0, 1]) {
      final json = host().toView(seat).toJson();
      final parsed = BattleshipGameView.fromJson(
        jsonDecode(jsonEncode(json)) as Map<String, dynamic>,
      );
      expect(jsonEncode(parsed.toJson()), jsonEncode(json));
    }
  }

  test('расстановка: бота нет, чужой флот скрыт, бой — когда готовы оба',
      () async {
    await open();
    expect(host().view.isSetup, isTrue);
    expect(host().view.hasBotOpponent, isFalse);
    expect(host().view.p1UserId, 'user-0');
    expect(host().view.p2UserId, 'bt:dev1');
    expect(host().view.p2DisplayName, 'Player 1');
    expect(host().view.p2Ready, isFalse);
    expect(guest().view.p1UserId, 'bt:dev0');
    expect(guest().view.p2UserId, 'user-1');
    expect(guest().view.p1DisplayName, 'Player 0');
    expectRoundTrip();

    final afterPlace = await host().placeShips(hostFleet);
    expect(afterPlace.myShips, hostFleet);
    await btWaitFor(() => guest().view.p1Ready);
    // Бот не расставляется за соседа: ждём его самого.
    await btSettle(200);
    expect(host().view.isSetup, isTrue);
    expect(guest().view.isSetup, isTrue);
    expect(guest().view.myShips, isEmpty);
    expect(guest().view.opponentShips, isEmpty);

    final guestPlaced = await guest().placeShips(guestFleet);
    // Ответ хоста приходит уже с новым видом стола.
    expect(guestPlaced.myShips, guestFleet);
    expect(guestPlaced.isBattle, isTrue);
    await btWaitFor(() => host().view.isBattle);
    expect(host().view.isMyTurn, isNot(guest().view.isMyTurn));
    expect(host().view.turn, host().view.isMyTurn ? 'user-0' : 'bt:dev1');
    expect(guest().view.turn, guest().view.isMyTurn ? 'user-1' : 'bt:dev0');
    expectRoundTrip();
  });

  test('неверную расстановку и повторную хост отклоняет', () async {
    await open();
    await expectLater(
      guest().placeShips([
        [0, 1, 2, 3],
      ]),
      throwsA(isA<GamesException>()),
    );
    expect(host().view.p2Ready, isFalse);
    await guest().placeShips(guestFleet);
    await expectLater(
      guest().placeShips(guestFleet),
      throwsA(isA<GamesException>()),
    );
  });

  test('попадание оставляет ход, промах передаёт — бот за соседа не стреляет',
      () async {
    await startBattle();
    await giveTurnTo(guest());
    final hostShots = guest().view.opponentShots.length;
    final guestShots = guest().view.myShots.length;

    final deck = deckFor(guest());
    final view = await guest().shoot(deck);
    // Гость сразу видит свой выстрел в ответе — экран рисует его без ожидания.
    expect(view.myShots, contains(deck));
    expect(view.myHits, contains(deck));
    expect(view.isMyTurn, isTrue);
    await btWaitFor(() => host().view.opponentShots.contains(deck));
    expect(host().view.opponentShipsHit, contains(deck));
    expect(host().view.lastShot, deck);
    expect(host().view.lastShotHit, isTrue);
    expect(host().view.lastShotBy, 'bt:dev1');
    expect(guest().view.lastShotBy, 'user-1');
    expect(host().view.isMyTurn, isFalse);

    // Бот выстрелил бы через секунду — человека ждём.
    await btSettle(1300);
    expect(host().view.opponentShots, guest().view.myShots);
    expect(guest().view.myShots, hasLength(guestShots + 1));
    expect(guest().view.myShots.last, deck);
    expect(guest().view.opponentShots, hasLength(hostShots));

    final water = waterFor(guest());
    final missed = await guest().shoot(water);
    expect(missed.myHits, isNot(contains(water)));
    expect(missed.isMyTurn, isFalse);
    await btWaitFor(() => host().view.isMyTurn);
    expect(host().view.lastShotHit, isFalse);
    expectRoundTrip();
  });

  test('чужой ход и повторный выстрел хост отклоняет', () async {
    await startBattle();
    await giveTurnTo(host());
    await expectLater(guest().shoot(0), throwsA(isA<GamesException>()));
    final hostShots = List.of(host().view.myShots);
    await giveTurnTo(guest());
    hostShots.addAll(host().view.myShots.skip(hostShots.length));
    final guestShots = List.of(guest().view.myShots);
    final deck = deckFor(guest());
    await shoot(guest(), deck);
    await expectLater(guest().shoot(deck), throwsA(isA<GamesException>()));
    await expectLater(guest().shoot(-1), throwsA(isA<GamesException>()));
    await expectLater(host().shoot(99), throwsA(isA<GamesException>()));
    expect(host().view.opponentShots, [...guestShots, deck]);
    expect(host().view.myShots, hostShots);
  });

  test('чужой флот до конца партии по эфиру не уходит', () async {
    await startBattle();
    await giveTurnTo(guest());
    final ship = guestFleet.first;
    final hostShip = hostFleet.firstWhere((s) => s.length == 1);
    await shoot(guest(), hostShip.single);

    final sent = host().btView(1);
    expect(sent['opponent_ships'], isEmpty);
    expect(sent['my_ships'], guestFleet);
    // Потопленный корабль виден, остальные — нет.
    expect(sent['opponent_sunk_ships'], [hostShip]);
    final leaked = jsonEncode({
      ...sent,
      'my_ships': null,
      'opponent_sunk_ships': null,
    });
    final hidden = hostFleet.where((s) => s != hostShip).toList();
    expect(leaked.contains(jsonEncode(hidden.first)), isFalse);
    expect(host().btView(0)['opponent_ships'], isEmpty);
    expect(jsonEncode(host().btView(0)).contains(jsonEncode(ship)), isFalse);
  });

  test('потоплен весь флот — победа, оба видят флот соперника', () async {
    await startBattle();
    await giveTurnTo(guest());
    final decks = hostFleet.expand((s) => s).toList();
    for (final cell in decks) {
      await shoot(guest(), cell);
    }
    await btWaitFor(() => host().view.isOver);
    expect(guest().view.isOver, isTrue);
    expect(guest().view.winner, 'user-1');
    expect(host().view.winner, 'bt:dev1');
    expect(host().view.forfeit, isFalse);
    expect(guest().view.opponentShips, hostFleet);
    expect(host().view.opponentShips, guestFleet);
    expect(guest().view.opponentSunkShips, hasLength(hostFleet.length));
    expect(host().btOver, isTrue);
    expect(guest().btOver, isTrue);
    expectRoundTrip();
    await expectLater(guest().shoot(99), throwsA(isA<GamesException>()));
  });

  test('ничья по согласию: только в бою, выстрел снимает предложение',
      () async {
    await open();
    await expectLater(guest().offerDraw(), throwsA(isA<GamesException>()));
    await host().placeShips(hostFleet);
    await guest().placeShips(guestFleet);
    await btWaitFor(() => host().view.isBattle);

    await guest().offerDraw();
    expect(guest().view.drawOfferBy, 'user-1');
    await btWaitFor(() => host().view.drawOfferBy == 'bt:dev1');
    expectRoundTrip();

    final who = shooter();
    await shoot(who, waterFor(who));
    await btWaitFor(
      () => host().view.drawOfferBy == null && guest().view.drawOfferBy == null,
    );
    await expectLater(host().acceptDraw(), throwsA(isA<GamesException>()));

    await host().offerDraw();
    await btWaitFor(() => guest().view.drawOfferBy == 'bt:dev0');
    await guest().acceptDraw();
    await btWaitFor(() => host().view.isOver);
    for (final view in [host().view, guest().view]) {
      expect(view.isOver, isTrue);
      expect(view.draw, isTrue);
      expect(view.isDraw, isTrue);
      expect(view.winner, isNull);
    }
  });

  test('гость сдаётся — хост побеждает', () async {
    await startBattle();
    final view = await guest().forfeit();
    expect(view.isOver, isTrue);
    expect(view.winner, 'bt:dev0');
    await btWaitFor(() => host().view.isOver);
    expect(host().view.winner, 'user-0');
    expect(host().view.forfeit, isTrue);
  });

  test('гость ушёл во время расстановки — хосту засчитана победа', () async {
    await open();
    await host().placeShips(hostFleet);
    guest().dispose();
    await btWaitFor(() => host().view.isOver);
    expect(host().view.winner, 'user-0');
    expect(
      tables.notices.map((n) => n.kind),
      contains(BtTableNoticeKind.playerLeft),
    );
  });

  test('«ещё раз» у гостя: у обоих снова расстановка с чистого листа',
      () async {
    await startBattle();
    final who = shooter();
    await shoot(who, deckFor(who));
    await host().forfeit();
    await btWaitFor(() => guest().view.isOver);

    guest().restart();
    await btWaitFor(() => host().view.isSetup && guest().view.isSetup);
    for (final view in [host().view, guest().view]) {
      expect(view.isOver, isFalse);
      expect(view.myShips, isEmpty);
      expect(view.myShots, isEmpty);
      expect(view.opponentShots, isEmpty);
      expect(view.p1Ready, isFalse);
      expect(view.p2Ready, isFalse);
      expect(view.winner, isNull);
      expect(view.lastShot, -1);
    }
    await guest().placeShips(hostFleet);
    await host().placeShips(guestFleet);
    await btWaitFor(() => guest().view.isBattle);
  });

  test('с ботом всё по-прежнему: флот бота готов, ничьей нет', () async {
    await open();
    final solo = OfflineBattleshipSession.create(humanUserId: 'user-solo');
    addTearDown(solo.dispose);
    expect(solo.isBtTable, isFalse);
    expect(solo.view.hasBotOpponent, isTrue);
    expect(solo.view.p2Ready, isTrue);
    expect(solo.view.p2DisplayName, 'Bot');
    final view = await solo.placeShips(hostFleet);
    expect(view.isBattle, isTrue);
    await expectLater(solo.offerDraw(), throwsA(isA<GamesException>()));
    await btWaitFor(
      () => solo.view.isMyTurn,
      timeout: const Duration(seconds: 30),
    );
    final lost = await solo.forfeit();
    expect(lost.winner, kBattleshipOfflineBotId);
    expect(lost.forfeit, isTrue);
  });
}
