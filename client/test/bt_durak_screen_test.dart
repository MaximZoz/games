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
import 'package:multigames_client/games/durak/card.dart';
import 'package:multigames_client/games/durak/durak_offline_session.dart';
import 'package:multigames_client/games/games_provider.dart';
import 'package:multigames_client/games/games_repository.dart';
import 'package:multigames_client/l10n/app_localizations.dart';
import 'package:multigames_client/screens/durak_game_screen.dart';
import 'package:multigames_client/ui/durak/card_fan.dart';
import 'package:multigames_client/ui/durak/playing_card_widget.dart';
import 'package:multigames_client/ui/widgets/game_screen_widgets.dart';
import 'package:shared_preferences/shared_preferences.dart';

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
  OfflineDurakSession session,
  String me,
) async {
  SharedPreferences.setMockInitialValues(const {});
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
        home: Scaffold(body: DurakGameScreen(gameId: session.gameId)),
      ),
    ),
  );
  // Раздача долетает: её анимация не рассчитана на снятие экрана.
  await _settle(tester, 90);
}

/// Карты в веере игрока.
Set<PlayingCard> _fan(WidgetTester tester) => {
      for (final card in tester.widgetList<PlayingCardWidget>(
        find.descendant(
          of: find.byType(CardFan),
          matching: find.byType(PlayingCardWidget),
        ),
      ))
        card.card,
    };

Set<PlayingCard> _hand(OfflineDurakSession session) => {
      for (final card in session.view.hands[session.view.myIndex].cards!)
        card.toPlayingCard(),
    };

Future<void> _close(WidgetTester tester) async {
  await tester.pumpWidget(const SizedBox.shrink());
  await tester.pump(const Duration(seconds: 3));
}

void main() {
  late BtDirectTables<OfflineDurakSession> tables;

  setUp(() {
    setUpTestLocaleRu();
    tables = BtDirectTables<OfflineDurakSession>(
      durakBtAdapter,
      gameId: 'offline:durak:bt1',
    );
  });

  tearDown(() => tables.dispose());

  OfflineDurakSession seat(int index) =>
      index == 0 ? tables.host : tables.guest(index);

  /// Ход того, чья очередь, — мимо экрана, как сделал бы сосед.
  Future<void> play(WidgetTester tester) async {
    final host = tables.host;
    final actor = host.view.turnActorIdx;
    final who = seat(actor);
    final view = who.view;
    switch (view.phase) {
      case 'attack':
        await who.applyMove(
          type: 'attack',
          card: view.legalAttack.first.toPlayingCard(),
        );
      case 'defend':
        await who.applyMove(type: 'take');
      case 'attack_follow':
        await who.applyMove(type: 'bito');
      default:
        await who.applyMove(type: 'done');
    }
    await _settle(tester);
  }

  testWidgets('гость: сосед под своим именем, стол обновляется от хоста',
      (tester) async {
    final guest = tables.guest();
    await _open(tester, guest, 'user-1');
    expect(tester.takeException(), isNull);
    expect(_fan(tester), _hand(guest));
    expect(find.text('Player 0'), findsWidgets);
    expect(find.text('Бот'), findsNothing);
    // С человеком вдвоём можно договориться о ничьей.
    final rail = tester.widget<GameActionsOverlay>(
      find.byKey(const ValueKey('game-chrome-rail')),
    );
    expect(rail.canDraw, isTrue);

    await play(tester);
    expect(tester.takeException(), isNull);
    expect(guest.view.table, hasLength(1));
    await play(tester);
    while (tables.host.view.phase == 'take_follow') {
      await play(tester);
    }
    // Пауза показа и раздача после взятия.
    await _settle(tester, 40);
    expect(tester.takeException(), isNull);
    expect(guest.view.table, isEmpty);
    expect(guest.view.lastWasTake, isTrue);
    expect(_fan(tester), _hand(guest));
    // Сосед — человек: бот за него не сходил.
    final hands = [for (final h in guest.view.hands) h.count];
    await _settle(tester, 20);
    expect([for (final h in guest.view.hands) h.count], hands);
    await _close(tester);
  });

  testWidgets('«ещё раз» нажал хост — у гостя новая раздача без итогов',
      (tester) async {
    final guest = tables.guest();
    await _open(tester, guest, 'user-1');
    await play(tester);
    await tables.host.forfeit();
    await _settle(tester, 60);
    expect(tester.takeException(), isNull);
    expect(guest.view.isOver, isTrue);
    expect(find.text('Ещё раз'), findsOneWidget);
    expect(find.text('Соперник сдался. Вы победили!'), findsOneWidget);

    tables.host.restart();
    await _settle(tester, 90);
    expect(tester.takeException(), isNull);
    expect(guest.view.isOver, isFalse);
    expect(find.text('Ещё раз'), findsNothing);
    // В веере — карты новой раздачи, а не прошлой партии.
    expect(_fan(tester), _hand(guest));
    final rail = tester.widget<GameActionsOverlay>(
      find.byKey(const ValueKey('game-chrome-rail')),
    );
    expect(rail.canDraw, isTrue);
    // Вторая партия заканчивается как первая: итог выходит после паузы,
    // а не сразу, будто конец уже показывали.
    await play(tester);
    await tables.host.forfeit();
    await _settle(tester, 2);
    expect(find.text('Ещё раз'), findsNothing);
    await _settle(tester, 30);
    expect(tester.takeException(), isNull);
    expect(find.text('Ещё раз'), findsOneWidget);
    expect(find.text('Соперник сдался. Вы победили!'), findsOneWidget);
    await _close(tester);
  });
}
