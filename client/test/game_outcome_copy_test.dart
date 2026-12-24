import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:multigames_client/games/framework/game_outcome_copy.dart';
import 'package:multigames_client/l10n/app_localizations.dart';

void main() {
  final l10n = lookupAppLocalizations(const Locale('ru'));

  test('победа, поражение и ничья звучат одинаково', () {
    expect(
      sharedGameOutcomeText(l10n, isDraw: false, iWon: true),
      'Вы победили!',
    );
    expect(
      sharedGameOutcomeText(l10n, isDraw: false, iWon: false),
      'Вы проиграли',
    );
    expect(
      sharedGameOutcomeText(l10n, isDraw: true, iWon: false),
      'Ничья',
    );
    expect(
      sharedGameOutcomeText(l10n, isDraw: true, iWon: false, spectator: true),
      l10n.gameOverNeutral,
    );
  });

  test('последнее место за столом на троих — поражение', () {
    expect(
      sharedGamePlaceText(l10n, place: 1, playerCount: 4),
      'Вы победили!',
    );
    expect(
      sharedGamePlaceText(l10n, place: 2, playerCount: 4),
      l10n.gameYouPlaced(2),
    );
    expect(
      sharedGamePlaceText(l10n, place: 4, playerCount: 4),
      'Вы проиграли',
    );
  });
}
