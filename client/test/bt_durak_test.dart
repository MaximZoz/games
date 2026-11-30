import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:multigames_client/bluetooth/bt_table.dart';
import 'package:multigames_client/games/durak/durak_engine.dart';
import 'package:multigames_client/games/durak/durak_offline_session.dart';
import 'package:multigames_client/games/durak/durak_repository.dart';
import 'package:multigames_client/games/durak/durak_view_json.dart';
import 'package:multigames_client/games/games_repository.dart'
    show GamesException;

import 'support/bt_test_kit.dart';

void main() {
  late BtTestTables<OfflineDurakSession> tables;

  Future<void> open({
    int players = 2,
    String mode = durakModePodkidnoi,
    int deck = 36,
  }) async {
    tables = await BtTestTables.open<OfflineDurakSession>(
      durakBtAdapter,
      players: players,
      settings: {'players': '$players', 'mode': mode, 'deck': '$deck'},
    );
  }

  tearDown(() => tables.dispose());

  OfflineDurakSession host() => tables.tables[0];
  OfflineDurakSession guest([int seat = 1]) => tables.tables[seat];
  DurakGame engine() => host().engine;

  /// Что видно всем: по этому сверяем, что вид гостя догнал хоста.
  String public(DurakGameView v) => jsonEncode([
        v.status,
        v.phase,
        v.attackerIndex,
        v.defenderIndex,
        v.throwerIndex,
        v.deckCount,
        v.bitoCount,
        v.loserIndex,
        v.lastWasTake,
        v.drawOfferBy.isEmpty,
        [for (final h in v.hands) h.count],
        [
          for (final p in v.table) [p.attack.toJson(), p.defense?.toJson()],
        ],
      ]);

  Future<void> synced() => btWaitFor(
        () => tables.tables.every(
          (t) => public(t.view) == public(host().toView(0)),
        ),
      );

  Future<void> revealDone() async {
    await btWaitFor(
      () => !host().view.isTableReveal || engine().isOver,
      timeout: const Duration(seconds: 4),
    );
    await synced();
  }

  /// Один ход того, чья очередь: карта, «бито», «беру» или «готово».
  Future<void> step({bool defend = true}) async {
    await revealDone();
    // Последняя взятка могла закончить партию.
    if (engine().isOver) return;
    final view = host().view;
    final who = tables.tables[view.turnActorIdx];
    final mine = who.view;
    switch (mine.phase) {
      case 'attack':
        await who.applyMove(
          type: 'attack',
          card: mine.legalAttack.first.toPlayingCard(),
        );
      case 'defend':
        if (defend && mine.legalDefend.isNotEmpty) {
          await who.applyMove(
            type: 'defend',
            card: mine.legalDefend.first.toPlayingCard(),
          );
        } else {
          await who.applyMove(type: 'take');
        }
      case 'attack_follow':
        await who.applyMove(type: 'bito');
      case 'throw_in':
      case 'take_follow':
        await who.applyMove(type: 'done');
      default:
        fail('unexpected phase ${mine.phase}');
    }
    await synced();
  }

  void expectRoundTrip() {
    for (var seat = 0; seat < tables.tables.length; seat++) {
      final json = host().toView(seat).toJson();
      final parsed = DurakGameView.fromJson(
        jsonDecode(jsonEncode(json)) as Map<String, dynamic>,
      );
      expect(jsonEncode(parsed.toJson()), jsonEncode(json));
    }
  }

  test('за столом люди: своя рука видна, чужие закрыты', () async {
    await open();
    final hostView = host().view;
    final guestView = guest().view;

    expect(hostView.playerIds, ['user-0', 'bt:dev1']);
    expect(guestView.playerIds, ['bt:dev0', 'user-1']);
    expect(hostView.players.map((p) => p.id), ['user-0', 'bt:dev1']);
    expect(guestView.players.map((p) => p.id), ['bt:dev0', 'user-1']);
    expect(
      guestView.players.map((p) => p.displayName),
      ['Player 0', 'Player 1'],
    );
    expect(hostView.hasBotOpponent, isFalse);
    expect(hostView.myIndex, 0);
    expect(guestView.myIndex, 1);

    // Стартовая раздача бывает и больше шести карт — сверяем с движком.
    final dealt = [for (final hand in engine().hands) hand.length];
    expect(hostView.hands[0].cards, hasLength(dealt[0]));
    expect(hostView.hands[1].cards, isNull);
    expect(hostView.hands[1].count, dealt[1]);
    expect(guestView.hands[1].cards, hasLength(dealt[1]));
    expect(guestView.hands[0].cards, isNull);
    expect(
      [for (final c in guestView.hands[1].cards!) c.toPlayingCard()],
      engine().hands[1],
    );
    // Чужих карт в виде гостя нет вовсе.
    final wire = jsonEncode(host().btView(1));
    for (final card in engine().hands[0]) {
      final json = jsonEncode(DurakApiCard.fromCard(card).toJson());
      final own = engine().hands[1].contains(card);
      final open = engine().openTrumpCard == card;
      final lead = hostView.leadTrump?.toPlayingCard() == card;
      if (!own && !open && !lead) expect(wire.contains(json), isFalse);
    }
    expect(guestView.trumpSuit, hostView.trumpSuit);
    expect(guestView.deckCount, 36 - dealt[0] - dealt[1]);
    expect(hostView.isMyTurn, isNot(guestView.isMyTurn));
    expectRoundTrip();
  });

  test('настройки стола: режим, колода и число мест', () async {
    await open(players: 3, mode: durakModePerevodnoi, deck: 52);
    for (final table in tables.tables) {
      expect(table.view.mode, durakModePerevodnoi);
      expect(table.view.deckSize, 52);
      expect(table.view.playerIds, hasLength(3));
    }
    expect(guest(2).view.playerIds, ['bt:dev0', 'bt:dev1', 'user-2']);
    expect(guest(2).view.myIndex, 2);
    expect(guest(2).view.hands[2].cards, hasLength(engine().hands[2].length));
    expect(guest(2).view.hands[1].cards, isNull);

    int seats(String? players) => durakBtAdapter.maxPlayers({
          if (players != null) 'players': players,
        });
    expect(seats(null), 2);
    expect(seats('4'), 4);
    expect(seats('6'), 4);
    expect(
      durakBtAdapter.route({'players': '4', 'deck': '36'}, players: 3),
      '/games/durak/offline?players=3&deck=36',
    );
  });

  test('колода не под число игроков — берём 36', () async {
    // 24 карты — только вдвоём.
    await open(players: 3, deck: 24);
    expect(host().view.deckSize, 36);
    expect(guest().view.deckSize, 36);
  });

  test('ход, отбой, «бито»: стол у всех один, бот за соседа не ходит',
      () async {
    await open();
    final attacker = engine().attackerIndex;
    final defender = engine().defenderIndex;
    // Бот сходил бы меньше чем за секунду — человека ждём.
    await btSettle(900);
    expect(engine().table, isEmpty);

    await step();
    expect(engine().table, hasLength(1));
    expect(host().view.table, hasLength(1));
    expect(guest().view.table, hasLength(1));
    expect(guest().view.phase, 'defend');
    expect(tables.tables[defender].view.isMyTurn, isTrue);
    expect(tables.tables[attacker].view.isMyTurn, isFalse);
    await btSettle(900);
    expect(engine().table.single.defense, isNull);

    // Защитник отбивается, если есть чем; иначе берёт.
    final canBeat = tables.tables[defender].view.legalDefend.isNotEmpty;
    await step();
    if (canBeat) {
      expect(guest().view.table.single.defense, isNotNull);
      // Атакующий больше не подкидывает.
      while (host().view.phase == 'attack_follow') {
        await step();
      }
      expect(host().view.phase, 'bito_reveal');
      expect(guest().view.phase, 'bito_reveal');
      expect(guest().view.table, hasLength(1));
      await revealDone();
      expect(guest().view.table, isEmpty);
      expect(guest().view.bitoCount, 2);
      expect(guest().view.attackerIndex, defender);
      expect(guest().view.lastWasTake, isFalse);
    } else {
      while (host().view.phase == 'take_follow') {
        await step();
      }
      await revealDone();
      expect(guest().view.table, isEmpty);
      expect(guest().view.lastWasTake, isTrue);
      expect(guest().view.attackerIndex, attacker);
    }
    for (final table in tables.tables) {
      expect(
        table.view.hands.map((h) => h.count),
        engine().hands.map((h) => h.length),
      );
      expect(
          table.view.hands.map((h) => h.count), everyElement(greaterThan(5)));
    }
    expectRoundTrip();
  });

  test('«беру»: стол уходит в руку защитника после паузы', () async {
    await open();
    final defender = engine().defenderIndex;
    await step();
    await step(defend: false);
    // Атакующий может подкинуть вдогонку; здесь он сразу говорит «готово».
    while (host().view.phase == 'take_follow') {
      expect(guest().view.table, isNotEmpty);
      await step();
    }
    expect(host().view.phase, 'take_reveal');
    expect(guest().view.phase, 'take_reveal');
    // Пауза показа: карта ещё на столе, в руку не ушла.
    final onTable = guest().view.table.length;
    expect(onTable, greaterThan(0));
    final before = engine().hands[defender].length;
    expect(guest().view.hands[defender].count, before);
    final after = await tables.tables[defender].waitUntilRevealDone();
    expect(after.isTableReveal, isFalse);
    await revealDone();
    expect(guest().view.table, isEmpty);
    expect(guest().view.lastWasTake, isTrue);
    expect(guest().view.hands[defender].count, before + onTable);
    expect(
      tables.tables[defender].view.hands[defender].cards,
      hasLength(before + onTable),
    );
  });

  test('чужой ход хост отклоняет', () async {
    await open();
    final attacker = engine().attackerIndex;
    final defender = engine().defenderIndex;
    final outsider = tables.tables[defender];
    final card = outsider.view.hands[defender].cards!.first.toPlayingCard();

    // Защитник не ходит первым и не может «взять» пустой стол.
    for (final type in ['attack', 'defend', 'take', 'bito', 'done']) {
      await expectLater(
        outsider.applyMove(type: type, card: card),
        throwsA(isA<GamesException>()),
      );
    }
    expect(engine().table, isEmpty);

    await step();
    // Теперь очередь защитника: «беру» и отбой — не дело атакующего.
    final other = tables.tables[attacker];
    final own = other.view.hands[attacker].cards!.first.toPlayingCard();
    for (final type in ['take', 'defend', 'bito', 'done']) {
      await expectLater(
        other.applyMove(type: type, card: own),
        throwsA(isA<GamesException>()),
      );
    }
    expect(engine().table, hasLength(1));
    expect(engine().table.single.defense, isNull);
    expect(engine().turn, DurakTurn.defender);
    // Чужой картой не сходить: её нет в руке этого места.
    await expectLater(
      outsider.applyMove(type: 'defend', card: own),
      throwsA(isA<GamesException>()),
    );
  });

  test('переводной: перевод меняет защитника у всех', () async {
    await open(players: 3, mode: durakModePerevodnoi);
    final game = engine();
    final attacker = game.attackerIndex;
    final defender = game.defenderIndex;
    await step();
    final rank = game.table.single.attack.rank;
    final transfer = tables.tables[defender].view.legalTransfer;
    final inHand = game.hands[defender].where((c) => c.rank == rank).toList();
    expect(transfer.map((c) => c.toPlayingCard()), inHand);
    if (inHand.isEmpty) return;
    // Перевести может только защитник.
    await expectLater(
      tables.tables[attacker].applyMove(type: 'transfer', card: inHand.first),
      throwsA(isA<GamesException>()),
    );
    await tables.tables[defender].applyMove(
      type: 'transfer',
      card: inHand.first,
    );
    await synced();
    for (final table in tables.tables) {
      expect(table.view.table, hasLength(2));
      expect(table.view.attackerIndex, defender);
      expect(table.view.defenderIndex, game.nextAliveAfter(defender));
    }
  });

  test('партия доигрывается до конца без ботов', () async {
    await open(deck: 24);
    for (var i = 0; i < 400 && !engine().isOver; i++) {
      await step();
    }
    await synced();
    expect(engine().isOver, isTrue);
    expect(host().btOver, isTrue);
    expect(guest().btOver, isTrue);
    final view = guest().view;
    expect(view.isOver, isTrue);
    if (view.isDraw) {
      expect(host().view.isDraw, isTrue);
    } else {
      expect(view.loserIndex, engine().loserIndex);
      expect(host().view.myPlace == 1, isNot(guest().view.myPlace == 1));
    }
    expectRoundTrip();
  }, timeout: const Timeout(Duration(minutes: 3)));

  test('вдвоём: гость сдаётся — он и дурак', () async {
    await open();
    await step();
    await guest().forfeit();
    await btWaitFor(() => host().btOver && guest().btOver);
    for (final table in tables.tables) {
      expect(table.view.loserIndex, 1);
      expect(table.view.isForfeit, isTrue);
      expect(table.view.eliminated, [1]);
      expect(table.view.isDraw, isFalse);
    }
    expect(host().view.myPlace, 1);
    expect(guest().view.myPlace, 0);
    expect(guest().view.iAmEliminated, isTrue);
    // После конца партии ходов нет.
    await expectLater(
      host().applyMove(type: 'bito'),
      throwsA(isA<GamesException>()),
    );
  });

  test('втроём: сдавшийся — дурак, партия окончена для всех', () async {
    await open(players: 3);
    await host().forfeit();
    await btWaitFor(() => tables.tables.every((t) => t.btOver));
    for (final table in tables.tables) {
      expect(table.view.loserIndex, 0);
      expect(table.view.eliminated, [0]);
    }
    expect(host().view.myPlace, 0);
    expect({guest(1).view.myPlace, guest(2).view.myPlace}, {1, 2});
  });

  test('гость ушёл из партии — он проиграл', () async {
    await open();
    guest().dispose();
    await btWaitFor(() => host().btOver);
    expect(host().view.loserIndex, 1);
    expect(host().view.myPlace, 1);
    expect(
      tables.notices.map((n) => n.kind),
      contains(BtTableNoticeKind.playerLeft),
    );
  });

  test('ничья по согласию: предложил гость, принял хост', () async {
    await open();
    await guest().offerDraw();
    await btWaitFor(() => host().view.drawOfferBy.isNotEmpty);
    expect(host().view.drawOfferBy, 'bt:dev1');
    expect(guest().view.drawOfferBy, 'user-1');
    // Своё же предложение принять нельзя.
    await expectLater(guest().acceptDraw(), throwsA(isA<GamesException>()));

    await host().acceptDraw();
    await btWaitFor(() => guest().btOver);
    for (final table in tables.tables) {
      expect(table.view.isDraw, isTrue);
      expect(table.view.loserIndex, -1);
      expect(table.view.drawOfferBy, isEmpty);
      expect(table.view.isMyTurn, isFalse);
    }
  });

  test('ход снимает предложение ничьей; втроём ничьей нет', () async {
    await open();
    await host().offerDraw();
    await btWaitFor(() => guest().view.drawOfferBy == 'bt:dev0');
    await step();
    expect(host().view.drawOfferBy, isEmpty);
    expect(guest().view.drawOfferBy, isEmpty);
    await expectLater(host().acceptDraw(), throwsA(isA<GamesException>()));
    await tables.dispose();

    await open(players: 3);
    await expectLater(guest().offerDraw(), throwsA(isA<GamesException>()));
    await expectLater(host().offerDraw(), throwsA(isA<GamesException>()));
  });

  test('«ещё раз» у гостя начинает новую партию у всех', () async {
    await open();
    await step();
    await host().forfeit();
    await btWaitFor(() => guest().btOver);
    guest().restart();
    await btWaitFor(() => !host().btOver && !guest().btOver);
    await synced();
    for (final table in tables.tables) {
      final view = table.view;
      expect(view.table, isEmpty);
      expect(view.bitoCount, 0);
      expect(view.loserIndex, -1);
      expect(view.eliminated, isEmpty);
      expect(view.isForfeit, isFalse);
      expect(
        view.hands[view.myIndex].cards,
        hasLength(engine().hands[view.myIndex].length),
      );
    }
    await step();
    expect(guest().view.table, hasLength(1));
  });

  test('с ботом всё по-прежнему: бот ходит сам, ничьей и сдачи-флага нет',
      () async {
    await open();
    final solo = OfflineDurakSession.create(humanUserId: 'user-solo');
    addTearDown(solo.dispose);
    expect(solo.isBtTable, isFalse);
    expect(solo.view.hasBotOpponent, isTrue);
    expect(solo.view.playerIds, ['user-solo', 'bot:durak:1']);
    expect(solo.view.hands[1].cards, isNull);
    await expectLater(solo.offerDraw(), throwsA(isA<GamesException>()));

    solo.markDealReady();
    if (solo.engine.attackerIndex == 1) {
      await btWaitFor(() => solo.engine.table.isNotEmpty);
    } else {
      await solo.applyMove(
        type: 'attack',
        card: solo.view.legalAttack.first.toPlayingCard(),
      );
      await btWaitFor(
        () =>
            solo.engine.table.isEmpty ||
            solo.engine.table.first.defense != null ||
            solo.engine.turn != DurakTurn.defender,
      );
    }
    await solo.forfeit();
    expect(solo.view.isOver, isTrue);
    expect(solo.view.loserIndex, 0);
    expect(solo.view.isForfeit, isFalse);
    expect(solo.view.eliminated, isEmpty);
  });
}
