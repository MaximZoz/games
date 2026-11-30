import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:multigames_client/bluetooth/bt_table.dart';
import 'package:multigames_client/games/domino/domino_engine.dart';
import 'package:multigames_client/games/domino/domino_mode.dart';
import 'package:multigames_client/games/domino/domino_offline_session.dart';
import 'package:multigames_client/games/domino/domino_repository.dart';
import 'package:multigames_client/games/domino/domino_view_json.dart';
import 'package:multigames_client/games/games_repository.dart'
    show GamesException;

import 'support/bt_test_kit.dart';

void main() {
  late BtTestTables<OfflineDominoSession> tables;

  Future<void> open({int players = 2, String mode = dominoModeKozel}) async {
    tables = await BtTestTables.open<OfflineDominoSession>(
      dominoBtAdapter,
      players: players,
      settings: {'players': '$players', 'mode': mode},
    );
  }

  tearDown(() => tables.dispose());

  OfflineDominoSession host() => tables.tables[0];
  OfflineDominoSession guest([int seat = 1]) => tables.tables[seat];

  OfflineDominoSession current() =>
      tables.tables.firstWhere((t) => t.view.isMyTurn);

  /// Дождаться, пока все увидят событие новее [seq].
  Future<void> seen(int seq) => btWaitFor(
        () => tables.tables.every((t) => t.view.eventSeq > seq),
      );

  /// Один ход того, чья очередь: кость, добор или пас.
  Future<void> step() async {
    final who = current();
    final view = who.view;
    if (view.legal.isNotEmpty) {
      final move = view.legal.first;
      await who.applyMove(
        type: dominoActionPlay,
        tile: move.tile,
        end: move.end,
      );
    } else if (view.canDraw) {
      await who.applyMove(type: dominoActionDraw);
    } else {
      await who.applyMove(type: dominoActionPass);
    }
    await seen(view.eventSeq);
  }

  void expectRoundTrip() {
    for (var seat = 0; seat < tables.tables.length; seat++) {
      final json = host().toView(seat).toJson();
      final parsed = DominoGameView.fromJson(
        jsonDecode(jsonEncode(json)) as Map<String, dynamic>,
      );
      expect(jsonEncode(parsed.toJson()), jsonEncode(json));
    }
  }

  test('за столом люди: свои кости видны, чужие закрыты', () async {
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
    expect(hostView.mode, dominoModeKozel);

    expect(hostView.players[0].hand, hasLength(dominoHandSize));
    expect(hostView.players[1].hand, isEmpty);
    expect(hostView.players[1].handCount, dominoHandSize);
    expect(guestView.players[1].hand, hasLength(dominoHandSize));
    expect(guestView.players[0].hand, isEmpty);
    // Кости гостя по эфиру хосту не уходят, и наоборот.
    expect(
      guestView.players[1].hand.toSet().intersection(
            hostView.players[0].hand.toSet(),
          ),
      isEmpty,
    );
    expect(hostView.isMyTurn, isNot(guestView.isMyTurn));
    expectRoundTrip();
  });

  test('режим берётся из настроек лобби', () async {
    await open(mode: dominoModeClassic);
    expect(host().view.mode, dominoModeClassic);
    expect(guest().view.mode, dominoModeClassic);
  });

  test('ходят по очереди, бот за соседа не ходит', () async {
    await open();
    final first = current();
    final second = identical(first, host()) ? guest() : host();
    expect(second.view.legal, isEmpty);
    await step();
    expect(host().view.chain, hasLength(1));
    expect(guest().view.chain, hasLength(1));
    expect(second.view.isMyTurn, isTrue);
    expect(first.view.legal, isEmpty);

    // Бот сходил бы меньше чем за секунду — человека ждём.
    final seq = host().view.eventSeq;
    await btSettle(1000);
    expect(host().view.eventSeq, seq);

    await step();
    expect(host().view.eventSeq, greaterThan(seq));
    expect(host().view.chain.length + host().view.boneyardCount, isNot(1));
    expectRoundTrip();
  });

  test('чужой ход хост отклоняет', () async {
    await open();
    final first = current();
    final second = identical(first, host()) ? guest() : host();
    final seq = host().view.eventSeq;
    final tile = second.view.me!.hand.first;
    for (final type in [dominoActionPlay, dominoActionDraw, dominoActionPass]) {
      await expectLater(
        second.applyMove(type: type, tile: tile, end: 'right'),
        throwsA(isA<GamesException>()),
      );
    }
    // Сменить раунд или сходить «за стол» игрок не может.
    await expectLater(
      first.applyMove(type: dominoActionNextRound),
      throwsA(isA<GamesException>()),
    );
    expect(host().view.eventSeq, seq);
  });

  test('добранную соперником кость не видно, свою — видно', () async {
    await open();
    // Играем, пока кому-то не придётся брать из базара.
    for (var i = 0; i < 60 && !current().view.canDraw; i++) {
      if (host().view.isRoundEnd || host().view.isOver) break;
      await step();
    }
    if (!host().view.isPlaying || !current().view.canDraw) return;
    final who = current();
    final other = identical(who, host()) ? guest() : host();
    final seq = who.view.eventSeq;
    await who.applyMove(type: dominoActionDraw);
    await seen(seq);
    expect(who.view.lastAction, dominoActionDraw);
    expect(who.view.lastTile, isNot(-1));
    expect(who.view.me!.hand, contains(who.view.lastTile));
    expect(other.view.lastAction, dominoActionDraw);
    expect(other.view.lastTile, -1);
  });

  test('раунд доигран: кости открыты, следующий раунд начинает хост', () async {
    await open();
    for (var i = 0; i < 200 && host().view.isPlaying; i++) {
      await step();
    }
    await btWaitFor(() => tables.tables.every((t) => !t.view.isPlaying));
    final view = guest().view;
    expect(view.isRoundEnd || view.isOver, isTrue);
    // В конце раунда руки открыты всем.
    expect(view.players[0].hand, hasLength(view.players[0].handCount));
    expectRoundTrip();
    if (view.isOver) return;
    await btWaitFor(
      () => tables.tables.every((t) => t.view.isPlaying && t.view.round == 2),
      timeout: const Duration(seconds: 6),
    );
    expect(guest().view.players[1].hand, hasLength(dominoHandSize));
    expect(guest().view.players[0].hand, isEmpty);
  });

  test('вдвоём: гость сдаётся — хост побеждает', () async {
    await open();
    await step();
    await guest().forfeit();
    await btWaitFor(() => host().btOver && guest().btOver);
    expect(host().view.iWon, isTrue);
    expect(guest().view.iWon, isFalse);
    expect(guest().view.iForfeited, isTrue);
    expect(host().view.winnerUserIds, ['user-0']);
    expect(guest().view.winnerUserIds, ['bt:dev0']);
  });

  test('втроём: сдавшийся выбывает, остальные доигрывают', () async {
    await open(players: 3);
    expect(
        host().view.players.map((p) => p.id), ['user-0', 'bt:dev1', 'bt:dev2']);
    expect(guest(2).view.players.map((p) => p.id),
        ['bt:dev0', 'bt:dev1', 'user-2']);
    expect(guest(2).view.myIndex, 2);
    expect(guest(2).view.players[2].hand, hasLength(dominoHandSize));
    expect(guest(2).view.players[1].hand, isEmpty);

    await step();
    await guest(1).forfeit();
    await btWaitFor(() => host().view.players[1].forfeited);
    expect(host().btOver, isFalse);
    expect(guest(1).view.iForfeited, isTrue);
    // Очередь идёт мимо выбывшего.
    for (var i = 0; i < 6 && host().view.isPlaying; i++) {
      expect(current(), isNot(same(guest(1))));
      await step();
    }
    await expectLater(
      guest(1).applyMove(type: dominoActionPass),
      throwsA(isA<GamesException>()),
    );
  });

  test('гость ушёл из партии — он выбыл, вдвоём это победа хоста', () async {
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
    for (final view in [host().view, guest().view]) {
      expect(view.isPlaying, isTrue);
      expect(view.chain, isEmpty);
      expect(view.round, 1);
      expect(view.me!.hand, hasLength(dominoHandSize));
      expect(view.me!.forfeited, isFalse);
    }
    await step();
    expect(guest().view.chain, hasLength(1));
  });

  test('число мест — из настроек, за стол садятся те, кто пришёл', () async {
    await open();
    int seats(String? players) => dominoBtAdapter.maxPlayers({
          if (players != null) 'players': players,
        });
    expect(seats(null), 2);
    expect(seats('3'), 3);
    expect(seats('4'), 4);
    expect(seats('9'), 4);
    expect(
      dominoBtAdapter.route({'players': '4', 'mode': 'sea'}, players: 3),
      '/games/domino/offline?players=3&mode=sea',
    );
  });

  test('с ботом всё по-прежнему: бот ходит сам', () async {
    await open();
    final solo = OfflineDominoSession.create(humanUserId: 'user-solo');
    addTearDown(solo.dispose);
    solo.ensureStarted();
    expect(solo.isBtTable, isFalse);
    expect(solo.view.players[1].isBot, isTrue);
    expect(solo.view.players[1].hand, isEmpty);
    expect(solo.view.myIndex, 0);
    if (!solo.view.isMyTurn) {
      await btWaitFor(() => solo.view.isMyTurn || !solo.view.isPlaying);
    } else {
      final move = solo.view.legal.first;
      final seq = solo.view.eventSeq;
      await solo.applyMove(
        type: dominoActionPlay,
        tile: move.tile,
        end: move.end,
      );
      await btWaitFor(() => solo.view.eventSeq > seq + 1);
    }
  });
}
