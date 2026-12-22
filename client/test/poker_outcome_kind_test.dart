import 'package:flutter_test/flutter_test.dart';
import 'package:multigames_client/screens/poker_game_screen.dart';
import 'package:multigames_client/ui/widgets/game_outcome_panel.dart';

void main() {
  test('первое место — победа', () {
    expect(
      pokerOutcomeKind(iWon: true, myPlace: 0, playerCount: 4),
      GameOutcomeKind.win,
    );
    expect(
      pokerOutcomeKind(iWon: false, myPlace: 1, playerCount: 6),
      GameOutcomeKind.win,
    );
  });

  test('оплачиваемые места с возвратом ставки не считаются поражением', () {
    expect(
      pokerOutcomeKind(iWon: false, myPlace: 2, playerCount: 3),
      GameOutcomeKind.neutral,
    );
    expect(
      pokerOutcomeKind(iWon: false, myPlace: 2, playerCount: 4),
      GameOutcomeKind.neutral,
    );
    expect(
      pokerOutcomeKind(iWon: false, myPlace: 2, playerCount: 5),
      GameOutcomeKind.neutral,
    );
    expect(
      pokerOutcomeKind(iWon: false, myPlace: 3, playerCount: 5),
      GameOutcomeKind.neutral,
    );
    expect(
      pokerOutcomeKind(iWon: false, myPlace: 3, playerCount: 6),
      GameOutcomeKind.neutral,
    );
  });

  test('место без доли банка — поражение', () {
    expect(
      pokerOutcomeKind(iWon: false, myPlace: 2, playerCount: 2),
      GameOutcomeKind.lose,
    );
    expect(
      pokerOutcomeKind(iWon: false, myPlace: 3, playerCount: 3),
      GameOutcomeKind.lose,
    );
    expect(
      pokerOutcomeKind(iWon: false, myPlace: 3, playerCount: 4),
      GameOutcomeKind.lose,
    );
    expect(
      pokerOutcomeKind(iWon: false, myPlace: 4, playerCount: 5),
      GameOutcomeKind.lose,
    );
    expect(
      pokerOutcomeKind(iWon: false, myPlace: 4, playerCount: 6),
      GameOutcomeKind.lose,
    );
    expect(
      pokerOutcomeKind(iWon: false, myPlace: 0, playerCount: 4),
      GameOutcomeKind.lose,
    );
  });
}
