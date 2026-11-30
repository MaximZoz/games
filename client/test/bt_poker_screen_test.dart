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
import 'package:multigames_client/games/games_provider.dart';
import 'package:multigames_client/games/games_repository.dart';
import 'package:multigames_client/games/poker/poker_offline_engine.dart';
import 'package:multigames_client/games/poker/poker_offline_session.dart';
import 'package:multigames_client/l10n/app_localizations.dart';
import 'package:multigames_client/screens/poker_game_screen.dart';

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

Future<void> _settle(WidgetTester tester, [int frames = 30]) async {
  for (var i = 0; i < frames; i++) {
    await tester.pump(const Duration(milliseconds: 100));
  }
}

Future<void> _open(
  WidgetTester tester,
  OfflinePokerSession session,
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
        home: Scaffold(body: PokerGameScreen(gameId: session.gameId)),
      ),
    ),
  );
  await _settle(tester, 40);
}

Future<void> _close(WidgetTester tester) async {
  await tester.pumpWidget(const SizedBox.shrink());
  await tester.pump(const Duration(seconds: 6));
}

void main() {
  late BtDirectTables<OfflinePokerSession> tables;

  setUp(() {
    setUpTestLocaleRu();
    tables = BtDirectTables<OfflinePokerSession>(
      pokerBtAdapter,
      gameId: 'offline:poker:bt1',
    );
  });

  tearDown(() => tables.dispose());

  PokerEngine engine() => tables.host.engine;

  /// Хост чекает или коллирует, пока ход не перейдёт гостю.
  Future<void> giveTurnToGuest(WidgetTester tester) async {
    for (var i = 0; i < 4 && engine().actingIndex == 0; i++) {
      final view = tables.host.view;
      await tables.host.applyMove(
        type: view.canDo(PokerActionType.check)
            ? PokerActionType.check
            : PokerActionType.call,
      );
      await _settle(tester);
    }
    expect(engine().actingIndex, 1);
  }

  testWidgets('гость: сосед под своим именем, кнопка хода уходит хосту',
      (tester) async {
    final guest = tables.guest();
    await _open(tester, guest, 'user-1');
    expect(tester.takeException(), isNull);
    expect(find.text('Player 0'), findsWidgets);
    expect(find.text('Бот'), findsNothing);

    await giveTurnToGuest(tester);
    expect(tester.takeException(), isNull);
    final street = engine().street;
    final pot = engine().pot;
    final check = find.text('Чек');
    final call = find.textContaining('Колл');
    expect(
      check.evaluate().isNotEmpty || call.evaluate().isNotEmpty,
      isTrue,
      reason: 'в свой ход у гостя есть кнопка',
    );
    await tester.tap(check.evaluate().isNotEmpty ? check.first : call.first);
    await _settle(tester);
    expect(tester.takeException(), isNull);
    // Ход принят хостом: очередь ушла или открылась следующая улица.
    expect(
      engine().actingIndex != 1 ||
          engine().street != street ||
          engine().pot != pot,
      isTrue,
    );
    // Сосед — человек: бот за него не сходил.
    final acting = engine().actingIndex;
    final now = engine().street;
    await _settle(tester, 20);
    if (acting == 0) {
      expect(engine().actingIndex, 0);
      expect(engine().street, now);
    }
    await _close(tester);
  });

  testWidgets('хост сдался, потом нажал «ещё раз» — у гостя новый стол',
      (tester) async {
    final guest = tables.guest();
    await _open(tester, guest, 'user-1');
    await tables.host.forfeit();
    await _settle(tester, 60);
    expect(tester.takeException(), isNull);
    expect(guest.view.isOver, isTrue);
    expect(find.text('Ещё раз'), findsOneWidget);
    expect(find.text('Соперник сдался. Вы победили!'), findsOneWidget);

    tables.host.restart();
    await _settle(tester, 40);
    expect(tester.takeException(), isNull);
    expect(guest.view.isOver, isFalse);
    expect(find.text('Ещё раз'), findsNothing);
    expect(find.text('Соперник сдался. Вы победили!'), findsNothing);
    expect(guest.view.handNumber, 1);
    await _close(tester);
  });
}
