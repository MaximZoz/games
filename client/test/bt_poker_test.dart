import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:multigames_client/bluetooth/bt_table.dart';
import 'package:multigames_client/games/games_repository.dart'
    show GamesException;
import 'package:multigames_client/games/poker/poker_offline_engine.dart';
import 'package:multigames_client/games/poker/poker_offline_session.dart';
import 'package:multigames_client/games/poker/poker_repository.dart';
import 'package:multigames_client/games/poker/poker_view_json.dart';

import 'support/bt_test_kit.dart';

void main() {
  late BtTestTables<OfflinePokerSession> tables;

  Future<void> open({int players = 2}) async {
    tables = await BtTestTables.open<OfflinePokerSession>(
      pokerBtAdapter,
      players: players,
      settings: {'players': '$players'},
    );
  }

  tearDown(() => tables.dispose());

  OfflinePokerSession host() => tables.tables[0];
  OfflinePokerSession guest([int seat = 1]) => tables.tables[seat];
  PokerEngine engine() => host().engine;

  /// Что видно всем: по этому сверяем, что вид гостя догнал хоста.
  String public(PokerGameView v) => jsonEncode([
        v.street,
        v.pot,
        v.actingIndex,
        v.handNumber,
        v.isHandOver,
        v.isOver,
        v.winners,
        v.community.length,
        [
          for (final p in v.players)
            [p.chips, p.bet, p.folded, p.allIn, p.shown],
        ],
      ]);

  Future<void> synced() => btWaitFor(
        () => tables.tables.every(
          (t) => public(t.view) == public(host().toView(0)),
        ),
      );

  OfflinePokerSession actor() => tables.tables[engine().actingIndex];

  /// Ход того, чья очередь: чек, если можно, иначе колл.
  Future<void> step() async {
    await synced();
    final who = actor();
    final view = who.view;
    expect(view.isMyTurn, isTrue);
    await who.applyMove(
      type: view.canDo(PokerActionType.check)
          ? PokerActionType.check
          : PokerActionType.call,
    );
    await synced();
  }

  /// Чеками и коллами до конца раздачи.
  Future<void> playHand() async {
    for (var i = 0; i < 40 && !engine().handOver; i++) {
      await step();
    }
    expect(engine().handOver, isTrue);
    await synced();
  }

  void expectRoundTrip() {
    for (var seat = 0; seat < tables.tables.length; seat++) {
      final json = host().toView(seat).toJson();
      final parsed = PokerGameView.fromJson(
        jsonDecode(jsonEncode(json)) as Map<String, dynamic>,
      );
      expect(jsonEncode(parsed.toJson()), jsonEncode(json));
    }
  }

  test('за столом люди: свои карты видны, чужие закрыты', () async {
    await open();
    final hostView = host().view;
    final guestView = guest().view;

    expect(hostView.playerIds, ['user-0', 'bt:dev1']);
    expect(guestView.playerIds, ['bt:dev0', 'user-1']);
    expect(guestView.players.map((p) => p.id), ['bt:dev0', 'user-1']);
    expect(
      guestView.players.map((p) => p.displayName),
      ['Player 0', 'Player 1'],
    );
    expect(hostView.players.any((p) => p.isBot), isFalse);
    expect(hostView.myIndex, 0);
    expect(guestView.myIndex, 1);
    expect(guestView.me!.id, 'user-1');

    expect(hostView.players[0].holeCards, hasLength(2));
    expect(hostView.players[1].holeCards, isNull);
    expect(guestView.players[1].holeCards, hasLength(2));
    expect(guestView.players[0].holeCards, isNull);
    expect(
      [for (final c in guestView.players[1].holeCards!) c.toPlayingCard()],
      engine().players[1].hole,
    );
    // Карт хоста в виде гостя нет вовсе.
    final wire = jsonEncode(host().btView(1));
    for (final card in engine().players[0].hole) {
      final json = jsonEncode(PokerApiCard.fromCard(card).toJson());
      expect(wire.contains(json), isFalse);
    }
    expect(hostView.pot, guestView.pot);
    expect(hostView.isMyTurn, isNot(guestView.isMyTurn));
    // Кнопки — только у того, чей ход.
    expect(actor().view.legalActions, isNotEmpty);
    expect(
      tables.tables[1 - engine().actingIndex].view.legalActions,
      isEmpty,
    );
    expectRoundTrip();
  });

  test('ходят по очереди, чужой ход хост отклоняет, бот не ходит', () async {
    await open();
    final first = engine().actingIndex;
    final other = tables.tables[1 - first];
    // Бот сходил бы меньше чем за секунду — человека ждём.
    await btSettle(1000);
    expect(engine().actingIndex, first);
    expect(engine().street, PokerStreet.preflop);

    for (final type in [
      PokerActionType.fold,
      PokerActionType.call,
      PokerActionType.check,
      PokerActionType.allIn,
    ]) {
      await expectLater(
        other.applyMove(type: type),
        throwsA(isA<GamesException>()),
      );
    }
    expect(engine().actingIndex, first);
    expect(engine().players[1 - first].folded, isFalse);

    await step();
    expect(engine().actingIndex, 1 - first);
    await btSettle(1000);
    expect(engine().actingIndex, 1 - first);
  });

  test('раздача до вскрытия: борд и карты видны всем, дальше — новая',
      () async {
    await open();
    await playHand();
    for (final table in tables.tables) {
      final view = table.view;
      expect(view.isShowdown, isTrue);
      expect(view.community, hasLength(5));
      expect(view.winners, engine().winners);
      expect(view.isOver, isFalse);
      expect(view.winnerHands, isNotEmpty);
      // На вскрытии карты открыты у обоих.
      for (final player in view.players) {
        expect(player.holeCards, hasLength(2));
      }
    }
    expect(
        host().view.winnerIds.contains('user-0'), engine().winners.contains(0));
    expect(guest().view.winnerIds.contains('user-1'),
        engine().winners.contains(1));
    expectRoundTrip();

    // Следующую раздачу начинает хост по таймеру.
    await btWaitFor(
      () => tables.tables.every(
        (t) => t.view.handNumber == 2 && !t.view.isHandOver,
      ),
      timeout: const Duration(seconds: 8),
    );
    expect(guest().view.community, isEmpty);
    expect(guest().view.players[0].holeCards, isNull);
    expect(guest().view.players[1].holeCards, hasLength(2));
  });

  test('фолд: победитель может показать карты, проигравший — нет', () async {
    await open();
    final folder = engine().actingIndex;
    final winner = 1 - folder;
    await actor().applyMove(type: PokerActionType.fold);
    await synced();
    final loserView = tables.tables[folder].view;
    final winnerView = tables.tables[winner].view;
    expect(loserView.isUncontestedWin, isTrue);
    expect(loserView.winners, [winner]);
    expect(loserView.players[winner].holeCards, isNull);
    expect(winnerView.canShowCards, isTrue);
    expect(loserView.canShowCards, isFalse);
    await expectLater(
      tables.tables[folder].showCards(),
      throwsA(isA<GamesException>()),
    );

    await tables.tables[winner].showCards();
    await synced();
    expect(tables.tables[folder].view.players[winner].holeCards, hasLength(2));
    expect(tables.tables[winner].view.canShowCards, isFalse);
  });

  test('олл-ин вдвоём: стол заканчивается у обоих', () async {
    await open();
    final first = engine().actingIndex;
    await actor().applyMove(type: PokerActionType.allIn);
    await synced();
    final second = tables.tables[1 - first];
    await second.applyMove(
      type: second.view.canDo(PokerActionType.call)
          ? PokerActionType.call
          : PokerActionType.allIn,
    );
    await synced();
    expect(engine().handOver, isTrue);
    if (!engine().tableOver) return; // поделили банк
    final winner = engine().winners.single;
    for (final table in tables.tables) {
      expect(table.view.isOver, isTrue);
      expect(table.view.isForfeit, isFalse);
      expect(table.btOver, isTrue);
    }
    expect(tables.tables[winner].view.iWon, isTrue);
    expect(tables.tables[winner].view.myPlace, 1);
    expect(tables.tables[1 - winner].view.iWon, isFalse);
    expect(tables.tables[winner].view.me!.chips, 2000);
    expectRoundTrip();
  });

  test('вдвоём: гость сдаётся — хост победил', () async {
    await open();
    await guest().forfeit();
    await btWaitFor(() => host().btOver && guest().btOver);
    for (final table in tables.tables) {
      expect(table.view.isOver, isTrue);
      expect(table.view.isForfeit, isTrue);
      expect(table.view.winners, [0]);
    }
    expect(host().view.iWon, isTrue);
    expect(guest().view.iWon, isFalse);
    expect(host().view.winnerIds, ['user-0']);
    expect(guest().view.winnerIds, ['bt:dev0']);
  });

  test('втроём: ушедший смотрит со стороны, остальные играют; места по вылету',
      () async {
    await open(players: 3);
    expect(guest(2).view.playerIds, ['bt:dev0', 'bt:dev1', 'user-2']);
    expect(guest(2).view.players[2].holeCards, hasLength(2));
    expect(guest(2).view.players[0].holeCards, isNull);
    expect(guest(2).view.players[1].holeCards, isNull);

    await guest(1).forfeit();
    await btWaitFor(() => guest(1).view.iAmEliminated);
    await synced();
    expect(host().btOver, isFalse);
    expect(host().view.iAmEliminated, isFalse);
    expect(host().view.players[1].chips, 0);
    expect(host().view.players[1].folded, isTrue);
    expect(guest(1).view.myPlace, 3);
    expect(guest(1).view.isMyTurn, isFalse);
    expect(guest(2).view.eliminatedOrder, ['bt:dev1']);
    expect(guest(1).view.eliminatedOrder, ['user-1']);

    // Оставшиеся доигрывают раздачу; выбывший в очереди не стоит.
    for (var i = 0; i < 20 && !engine().handOver; i++) {
      expect(engine().actingIndex, isNot(1));
      await step();
    }

    await guest(2).forfeit();
    await btWaitFor(() => tables.tables.every((t) => t.btOver));
    expect(host().view.iWon, isTrue);
    expect(host().view.myPlace, 1);
    expect(guest(2).view.myPlace, 2);
    expect(guest(1).view.myPlace, 3);
    expect(guest(2).view.iWon, isFalse);
    // «Сдался» — только про самого ушедшего.
    expect(guest(2).view.isForfeit, isTrue);
    expect(host().view.isForfeit, isFalse);
    expect(host().view.eliminatedOrder, ['bt:dev1', 'bt:dev2']);
    expectRoundTrip();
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

  test('«ещё раз» у гостя начинает новый стол у обоих', () async {
    await open();
    await step();
    await host().forfeit();
    await btWaitFor(() => guest().btOver);
    guest().restart();
    await btWaitFor(() => !host().btOver && !guest().btOver);
    await synced();
    for (final table in tables.tables) {
      final view = table.view;
      expect(view.handNumber, 1);
      expect(view.isForfeit, isFalse);
      expect(view.eliminatedOrder, isEmpty);
      expect(view.myPlace, 0);
      expect(view.me!.holeCards, hasLength(2));
      expect(
        view.players.fold<int>(0, (sum, p) => sum + p.chips) + view.pot,
        2 * OfflinePokerSession.startingChips,
      );
    }
    await step();
  });

  test('число мест — из настроек, до шести', () async {
    await open();
    int seats(String? players) => pokerBtAdapter.maxPlayers({
          if (players != null) 'players': players,
        });
    expect(seats(null), 2);
    expect(seats('5'), 5);
    expect(seats('6'), 6);
    expect(seats('9'), 6);
    expect(
      pokerBtAdapter.route({'players': '6'}, players: 4),
      '/games/poker/offline?players=4',
    );
  });

  test('с ботом всё по-прежнему: бот ходит сам, мест и «выбыл» нет', () async {
    await open();
    final solo = OfflinePokerSession.create(humanUserId: 'user-solo');
    addTearDown(solo.dispose);
    solo.ensureStarted();
    expect(solo.isBtTable, isFalse);
    expect(solo.view.playerIds, ['user-solo', 'bot:poker:1']);
    expect(solo.view.players[1].isBot, isTrue);
    expect(solo.view.players[1].holeCards, isNull);
    if (solo.engine.actingIndex == 1) {
      await btWaitFor(
        () => solo.engine.actingIndex == 0 || solo.engine.handOver,
      );
    } else {
      await solo.applyMove(
        type: solo.view.canDo(PokerActionType.check)
            ? PokerActionType.check
            : PokerActionType.call,
      );
      await btWaitFor(
        () =>
            solo.engine.actingIndex == 0 ||
            solo.engine.handOver ||
            solo.engine.street != PokerStreet.preflop,
      );
    }
    await solo.forfeit();
    expect(solo.view.isOver, isTrue);
    expect(solo.view.isForfeit, isFalse);
    expect(solo.view.iAmEliminated, isFalse);
    expect(solo.view.myPlace, 0);
    expect(solo.view.eliminatedOrder, isEmpty);
  });
}
