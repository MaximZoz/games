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
import 'package:multigames_client/l10n/app_localizations.dart';
import 'package:multigames_client/pets/pets_provider.dart';
import 'package:multigames_client/pets/pets_repository.dart';
import 'package:multigames_client/screens/tictactoe_game_screen.dart';

import 'test_locale.dart';

class _Auth extends AuthStateNotifier {
  _Auth(super.ref) {
    state = AsyncValue.data(AuthUser(id: 'me', email: 'me@test.com'));
  }
}

class _NoActiveGame extends ActiveGameNotifier {
  @override
  Future<ActiveGameItem?> build() async => null;

  @override
  Future<ActiveGameItem?> refresh() async => state.valueOrNull;
}

class _FixedTtt extends GameStateNotifier {
  _FixedTtt(this.item);

  final GameStateItem item;

  @override
  Future<GameStateItem> build(String arg) async => item;

  @override
  Future<void> reconcile() async {}
}

void main() {
  setUp(setUpTestLocaleRu);

  testWidgets('победа в крестиках-ноликах показывает строку бонуса питомца',
      (tester) async {
    final pet = PetSnapshot(
      petClass: 'base',
      appearance: 'base',
      stage: 'chick',
      health: 90,
      hunger: 10,
      maxHealth: 100,
      gamesPlayed: 20,
      goldFed: 0,
      progress: 20,
      bonusPercent: 20,
      effectiveBonus: 20,
      gamesProgress: 20,
      goldProgress: 0,
      lastWinBonusBronze: 1,
      lastWinAt: DateTime.now().toUtc().toIso8601String(),
    );
    final game = GameStateItem(
      id: 'g-win',
      board: const ['x', 'x', 'x', 'o', 'o', '', '', '', ''],
      gridSize: 3,
      turn: 'x',
      winner: 'x',
      status: 'x_won',
      turnTimeSec: 60,
      maxPlayers: 2,
      xUserId: 'me',
      oUserId: 'opp',
      xDisplayName: 'Me',
      oDisplayName: 'Opp',
      stakeBronze: 2,
    );

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          authStateProvider.overrideWith((ref) => _Auth(ref)),
          activeGameProvider.overrideWith(_NoActiveGame.new),
          realtimeEventsProvider.overrideWith((ref) => const Stream.empty()),
          chatsListProvider
              .overrideWith((ref) => Stream.value(const <ChatPreviewItem>[])),
          friendsSnapshotProvider.overrideWith(
            (ref) => Stream.value(
              FriendsSnapshot(friends: [], incoming: [], outgoing: []),
            ),
          ),
          gameStateProvider.overrideWith(() => _FixedTtt(game)),
          myPetProvider.overrideWith((ref) async => pet),
        ],
        child: const MaterialApp(
          locale: Locale('ru'),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: TicTacToeGameScreen(gameId: 'g-win'),
        ),
      ),
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 80));

    expect(find.text('Вы победили!'), findsOneWidget);
    expect(find.textContaining('Питомец:'), findsOneWidget);

    await tester.pumpWidget(const SizedBox.shrink());
  });
}
