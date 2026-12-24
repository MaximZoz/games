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
import 'package:multigames_client/game_engine/game_engine.dart';
import 'package:multigames_client/games/games_provider.dart';
import 'package:multigames_client/games/games_repository.dart';
import 'package:multigames_client/games/offline_ttt_session.dart';
import 'package:multigames_client/l10n/app_localizations.dart';
import 'package:multigames_client/screens/tictactoe_game_screen.dart';
import 'package:multigames_client/ui/widgets/game_screen_widgets.dart';

import 'support/bt_test_kit.dart';
import 'test_locale.dart';

const _gameId = 'offline:tictactoe:bt1';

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
  OfflineTttSession session,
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
        home: Scaffold(body: TicTacToeGameScreen(gameId: session.gameId)),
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

Finder _cells() => find.byWidgetPredicate(
      (w) => w.runtimeType.toString() == '_AnimatedGameCell',
    );

/// Клетка доски: её символ и можно ли в неё сходить.
({String symbol, bool canTap}) _cell(WidgetTester tester, int index) {
  final dynamic cell = tester.widget(_cells().at(index));
  return (symbol: cell.symbol as String, canTap: cell.onTap != null);
}

Future<void> _tapCell(WidgetTester tester, int index) async {
  await tester.tap(_cells().at(index), warnIfMissed: false);
  await _settle(tester);
}

void main() {
  late BtDirectTables<OfflineTttSession> tables;

  setUp(() {
    setUpTestLocaleRu();
    tables = BtDirectTables<OfflineTttSession>(
      tictactoeBtAdapter,
      gameId: _gameId,
      settings: const {'variant': variantClassic, 'swap': '1'},
    );
  });

  tearDown(() => tables.dispose());

  testWidgets('хост: соперник — сосед, после хода ждём его, а не бота',
      (tester) async {
    await _open(tester, tables.host, 'user-0');
    expect(tester.takeException(), isNull);
    expect(find.text('Player 1'), findsWidgets);
    expect(_cells(), findsNWidgets(9));
    // Вдвоём с человеком можно предложить ничью — с ботом её нет.
    final rail = tester.widget<GameActionsOverlay>(
      find.byKey(const ValueKey('game-chrome-rail')),
    );
    expect(rail.canDraw, isTrue);

    await _tapCell(tester, 4);
    expect(_cell(tester, 4).symbol, 'x');
    expect(tables.guest().view.board[4], 'x');

    // Бот ответил бы за 400 мс — человека ждём сколько нужно.
    await _settle(tester, 30);
    expect(tables.host.view.filledCellCount, 1);
    expect(_cell(tester, 0).canTap, isFalse);

    await tables.guest().makeMove(0);
    await _settle(tester);
    expect(_cell(tester, 0).symbol, 'o');
    expect(_cell(tester, 8).canTap, isTrue);

    // Экран не застрял в «делаю ход»: следующий ход проходит.
    await _tapCell(tester, 8);
    expect(tables.host.view.board[8], 'x');
    await tester.pumpWidget(const SizedBox.shrink());
  });

  testWidgets('гость: ход уходит хосту и появляется на доске', (tester) async {
    final guest = tables.guest();
    await _open(tester, guest, 'user-1');
    expect(tester.takeException(), isNull);
    expect(find.text('Player 0'), findsWidgets);
    // Ходит хост — клетки гостю недоступны.
    expect(_cell(tester, 0).canTap, isFalse);

    await tables.host.makeMove(4);
    await _settle(tester);
    expect(_cell(tester, 4).symbol, 'x');
    expect(_cell(tester, 0).canTap, isTrue);

    await _tapCell(tester, 0);
    expect(tables.host.view.board[0], 'o');
    expect(_cell(tester, 0).symbol, 'o');
    expect(_cell(tester, 1).canTap, isFalse);

    await tables.host.makeMove(8);
    await _settle(tester);
    expect(_cell(tester, 8).symbol, 'x');
    await _tapCell(tester, 2);
    expect(tables.host.view.board[2], 'o');
    await tester.pumpWidget(const SizedBox.shrink());
  });

  testWidgets('конец партии и «Играть снова» — у обоих новая партия',
      (tester) async {
    final guest = tables.guest();
    await _open(tester, guest, 'user-1');
    // x: 0 1 2, o: 3 4 — побеждает хост.
    await tables.host.makeMove(0);
    await _settle(tester);
    await _tapCell(tester, 3);
    await tables.host.makeMove(1);
    await _settle(tester);
    await _tapCell(tester, 4);
    await tables.host.makeMove(2);
    await _settle(tester, 30);
    expect(tester.takeException(), isNull);
    expect(guest.view.status, 'x_won');

    final again = find.text('Новая игра');
    expect(again, findsOneWidget);
    await tester.ensureVisible(again);
    await tester.tap(again);
    await _settle(tester, 10);
    expect(tables.host.btRematchIncoming, isTrue);
    await tables.host.btAcceptRematch(
      restartNow: () async => tables.host.restart(),
    );
    await _settle(tester, 10);

    expect(tables.host.view.status, 'active');
    expect(tables.host.view.filledCellCount, 0);
    // Первый ход перешёл к гостю.
    expect(guest.view.isTurnOf('user-1'), isTrue);
    expect(_cell(tester, 4).canTap, isTrue);
    await _tapCell(tester, 4);
    expect(tables.host.view.board[4], 'x');
    await tester.pumpWidget(const SizedBox.shrink());
  });

  testWidgets('гость: хост отклонил ход — остаёмся за столом', (tester) async {
    final guest = tables.guest();
    await tables.host.makeMove(4);
    await _open(tester, guest, 'user-1');
    // Пока гость думал, хост закончил партию: ход уже не примут.
    await tables.host.forfeit();
    final stale = _cells().at(0);
    await tester.tap(stale, warnIfMissed: false);
    await _settle(tester);
    expect(tester.takeException(), isNull);
    expect(find.byType(TicTacToeGameScreen), findsOneWidget);
    expect(find.byType(SnackBar), findsOneWidget);
    expect(tables.host.view.filledCellCount, 1);
    // Снимок с концом партии всё равно дошёл.
    expect(guest.view.status, 'o_won');
    await _settle(tester, 60);
    await tester.pumpWidget(const SizedBox.shrink());
  });
}
