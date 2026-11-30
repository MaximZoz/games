import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:multigames_client/auth/auth_provider.dart';
import 'package:multigames_client/auth/auth_repository.dart';
import 'package:multigames_client/chats/chats_provider.dart';
import 'package:multigames_client/chats/chats_repository.dart';
import 'package:multigames_client/core/realtime_events_provider.dart';
import 'package:multigames_client/friends/friends_provider.dart';
import 'package:multigames_client/friends/friends_repository.dart';
import 'package:multigames_client/games/battleship/battleship_offline_session.dart';
import 'package:multigames_client/games/battleship/battleship_utils.dart';
import 'package:multigames_client/games/games_provider.dart';
import 'package:multigames_client/games/games_repository.dart';
import 'package:multigames_client/l10n/app_localizations.dart';
import 'package:multigames_client/screens/battleship_game_screen.dart';
import 'package:multigames_client/ui/widgets/game_screen_widgets.dart';

import 'support/bt_test_kit.dart';
import 'test_locale.dart';

class _Auth extends AuthStateNotifier {
  _Auth(super.ref, String id) {
    state = AsyncValue.data(AuthUser(id: id, email: '$id@test.com'));
  }
}

class _NoActiveGame extends ActiveGameNotifier {
  @override
  Future<ActiveGameItem?> build() async => null;

  @override
  Future<ActiveGameItem?> refresh() async => state.valueOrNull;
}

Future<void> _open(
  WidgetTester tester,
  OfflineBattleshipSession session,
  String me,
) async {
  tester.view.physicalSize = const Size(390, 844);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        authStateProvider.overrideWith((ref) => _Auth(ref, me)),
        activeGameProvider.overrideWith(_NoActiveGame.new),
        realtimeEventsProvider.overrideWith((ref) => const Stream.empty()),
        chatsListProvider
            .overrideWith((ref) => Stream.value(const <ChatPreviewItem>[])),
        friendsSnapshotProvider.overrideWith(
          (ref) => Stream.value(
            FriendsSnapshot(friends: [], incoming: [], outgoing: []),
          ),
        ),
      ],
      child: MaterialApp(
        locale: const Locale('ru'),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        // В приложении экран партии живёт внутри общего Scaffold оболочки.
        home: Scaffold(body: BattleshipGameScreen(gameId: session.gameId)),
      ),
    ),
  );
  await _settle(tester);
}

Future<void> _settle(WidgetTester tester, [int frames = 6]) async {
  for (var i = 0; i < frames; i++) {
    await tester.pump(const Duration(milliseconds: 100));
  }
}

Finder _byType(String name) =>
    find.byWidgetPredicate((w) => w.runtimeType.toString() == name);

/// Поле соперника, по которому сейчас можно стрелять.
dynamic _attackBoard(WidgetTester tester) {
  for (final dynamic board in tester.widgetList(_byType('_BattleshipBoard'))) {
    if (board.onTap != null) return board;
  }
  return null;
}

/// Сколько клеток на экране отмечено выстрелами.
int _marks(WidgetTester tester) => tester
    .widgetList(_byType('_CellPaint'))
    .where((dynamic cell) => (cell.mark as Enum).index != 0)
    .length;

void main() {
  late BtDirectTables<OfflineBattleshipSession> tables;
  final hostFleet = generateRandomBattleshipShips(1);
  final guestFleet = generateRandomBattleshipShips(2);

  setUp(() {
    setUpTestLocaleRu();
    tables = BtDirectTables<OfflineBattleshipSession>(
      battleshipBtAdapter,
      gameId: 'offline:battleship:bt1',
    );
  });

  tearDown(() => tables.dispose());

  int waterOf(List<List<int>> fleet, List<int> shots) {
    final decks = fleet.expand((s) => s).toSet();
    return [
      for (var c = 0; c < kBattleshipCellCount; c++)
        if (!decks.contains(c) && !shots.contains(c)) c,
    ].first;
  }

  /// Бой идёт, ход у хоста.
  Future<void> battleOnHostTurn(WidgetTester tester) async {
    await tables.host.placeShips(hostFleet);
    await tables.guest().placeShips(guestFleet);
    if (!tables.host.view.isMyTurn) {
      await tables.guest().shoot(
            waterOf(hostFleet, tables.guest().view.myShots),
          );
    }
    await _settle(tester, 40);
    expect(tables.host.view.isMyTurn, isTrue);
  }

  testWidgets('хост: расстановка, бой с соседом, ничья доступна',
      (tester) async {
    await _open(tester, tables.host, 'user-0');
    expect(tester.takeException(), isNull);
    expect(find.text('Player 1'), findsWidgets);
    expect(_byType('_BattleshipSetupBoard'), findsOneWidget);

    await battleOnHostTurn(tester);
    expect(tester.takeException(), isNull);
    expect(_byType('_BattleshipSetupBoard'), findsNothing);
    final rail = tester.widget<GameActionsOverlay>(
      find.byKey(const ValueKey('game-chrome-rail')),
    );
    expect(rail.canDraw, isTrue);

    final deck = guestFleet.first.first;
    final board = _attackBoard(tester);
    expect(board, isNotNull);
    board.onTap(deck);
    await _settle(tester, 40);
    expect(tester.takeException(), isNull);
    expect(tables.guest().view.opponentShots, contains(deck));
    expect(tables.host.view.isMyTurn, isTrue);

    // Промах — ход у гостя; бот выстрелил бы через секунду, человека ждём.
    final guestShots = tables.host.view.opponentShots.length;
    _attackBoard(tester).onTap(
      waterOf(guestFleet, tables.host.view.myShots),
    );
    await _settle(tester, 50);
    expect(tester.takeException(), isNull);
    expect(tables.guest().view.isMyTurn, isTrue);
    expect(tables.host.view.opponentShots, hasLength(guestShots));
    await tester.pumpWidget(const SizedBox.shrink());
  });

  testWidgets('гость: его выстрел уходит хосту и рисуется на поле',
      (tester) async {
    final guest = tables.guest();
    await _open(tester, guest, 'user-1');
    expect(find.text('Player 0'), findsWidgets);
    await tables.host.placeShips(hostFleet);
    await guest.placeShips(guestFleet);
    if (!guest.view.isMyTurn) {
      await tables.host.shoot(waterOf(guestFleet, tables.host.view.myShots));
    }
    await _settle(tester, 40);
    expect(tester.takeException(), isNull);

    final deck = hostFleet.first.first;
    final before = _marks(tester);
    _attackBoard(tester).onTap(deck);
    await _settle(tester, 40);
    expect(tester.takeException(), isNull);
    expect(tables.host.view.opponentShots, contains(deck));
    expect(guest.view.myHits, contains(deck));
    expect(_marks(tester), greaterThan(before));
    await tester.pumpWidget(const SizedBox.shrink());
  });

  testWidgets('«ещё раз» нажал соперник — на экране чистая расстановка',
      (tester) async {
    await _open(tester, tables.host, 'user-0');
    await battleOnHostTurn(tester);
    _attackBoard(tester).onTap(guestFleet.first.first);
    await _settle(tester, 40);
    expect(_marks(tester), greaterThan(0));

    await tables.guest().forfeit();
    await _settle(tester, 40);
    expect(tester.takeException(), isNull);
    expect(tables.host.view.isOver, isTrue);

    tables.guest().restart();
    await _settle(tester, 20);
    expect(tester.takeException(), isNull);
    expect(_byType('_BattleshipSetupBoard'), findsOneWidget);

    await battleOnHostTurn(tester);
    expect(tester.takeException(), isNull);
    // От прошлой партии не осталось ни одного выстрела.
    final shots =
        tables.host.view.myShots.length + tables.host.view.opponentShots.length;
    expect(_marks(tester), lessThanOrEqualTo(shots));
    expect(_attackBoard(tester), isNotNull);
    await tester.pumpWidget(const SizedBox.shrink());
  });
}
