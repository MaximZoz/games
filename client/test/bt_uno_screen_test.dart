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
import 'package:multigames_client/games/uno/uno_card.dart';
import 'package:multigames_client/games/uno/uno_engine.dart';
import 'package:multigames_client/games/uno/uno_offline_session.dart';
import 'package:multigames_client/l10n/app_localizations.dart';
import 'package:multigames_client/screens/uno_game_screen.dart';
import 'package:multigames_client/ui/uno/uno_card_widget.dart';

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

Future<void> _settle(WidgetTester tester, [int frames = 40]) async {
  for (var i = 0; i < frames; i++) {
    await tester.pump(const Duration(milliseconds: 100));
  }
}

Future<void> _open(
  WidgetTester tester,
  OfflineUnoSession session,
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
        home: Scaffold(body: UnoGameScreen(gameId: session.gameId)),
      ),
    ),
  );
  // Раздача: карты летят по одной.
  await _settle(tester, 50);
}

/// Карты, нарисованные лицом вверх.
Set<String> _faces(WidgetTester tester) => {
      for (final card in tester.widgetList<UnoCardWidget>(
        find.byType(UnoCardWidget),
      ))
        if (!card.faceDown) card.card.id,
    };

void main() {
  late BtDirectTables<OfflineUnoSession> tables;

  setUp(() {
    setUpTestLocaleRu();
    tables = BtDirectTables<OfflineUnoSession>(
      unoBtAdapter,
      gameId: 'offline:uno:bt1',
    );
    tables.host.ensureStarted();
  });

  tearDown(() => tables.dispose());

  UnoEngine engine() => tables.host.engine;

  /// Ход у места [seat], в руке две карты под цвет стола.
  void stage(int seat) {
    final game = engine();
    if (!game.currentColor.isPlayableColor) game.currentColor = UnoColor.red;
    game
      ..status = UnoStatus.active
      ..pendingDraw = 0
      ..drawnCardId = null
      ..colorChooserIndex = -1
      ..currentIndex = seat;
    game.players[seat].hand
      ..clear()
      ..addAll([
        for (final (id, number) in [('stage-a', 5), ('stage-b', 6)])
          UnoCard(
            id: id,
            color: game.currentColor,
            kind: UnoCardKind.number,
            number: number,
          ),
      ]);
    game.eventSeq++;
    // ignore: invalid_use_of_protected_member
    tables.host.notifyListeners();
  }

  testWidgets('гость: видит свою руку и соседа, его ход уходит хосту',
      (tester) async {
    final guest = tables.guest();
    await _open(tester, guest, 'user-1');
    expect(tester.takeException(), isNull);
    expect(find.text('Player 0'), findsWidgets);
    expect(_faces(tester), containsAll(guest.view.myHand.map((c) => c.id)));
    // Рука хоста на экране гостя — рубашками.
    for (final card in engine().players[0].hand) {
      expect(_faces(tester), isNot(contains(card.id)));
    }

    stage(1);
    await _settle(tester);
    expect(_faces(tester), containsAll(['stage-a', 'stage-b']));
    await tester.tap(
      find.byWidgetPredicate(
        (w) => w is UnoCardWidget && !w.faceDown && w.card.id == 'stage-a',
      ),
    );
    await _settle(tester);
    expect(tester.takeException(), isNull);
    expect(engine().topDiscard!.id, 'stage-a');
    expect(engine().players[1].hand.map((c) => c.id), ['stage-b']);
    expect(tables.host.view.topDiscard!.id, 'stage-a');
    // Сосед — человек: бот за него не сходил.
    await _settle(tester, 20);
    expect(engine().currentIndex, 0);
    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pump(const Duration(seconds: 1));
  });

  testWidgets('«ещё раз» нажал хост — у гостя стол новой партии',
      (tester) async {
    final guest = tables.guest();
    await _open(tester, guest, 'user-1');
    stage(0);
    await _settle(tester, 10);
    await tables.host.applyMove(type: UnoActionType.play, cardId: 'stage-a');
    await _settle(tester);
    expect(_faces(tester), contains('stage-a'));

    await tables.host.forfeit();
    await _settle(tester);
    expect(tester.takeException(), isNull);
    expect(guest.view.isOver, isTrue);
    expect(find.text('Новая игра'), findsOneWidget);

    tables.host.restart();
    // Новая партия начинается с раздачи: рука появляется по карте.
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 60));
    final dealt = guest.view.myHand.map((c) => c.id).toSet();
    expect(_faces(tester).intersection(dealt).length, lessThan(dealt.length));
    await _settle(tester, 60);
    expect(tester.takeException(), isNull);
    expect(guest.view.isOver, isFalse);
    expect(find.text('Новая игра'), findsNothing);
    final faces = _faces(tester);
    // Сброс прошлой партии со стола убран, лежит карта новой.
    expect(faces, isNot(contains('stage-a')));
    expect(faces, contains(guest.view.topDiscard!.id));
    expect(faces, containsAll(guest.view.myHand.map((c) => c.id)));
    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pump(const Duration(seconds: 1));
  });
}
