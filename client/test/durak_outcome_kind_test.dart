import 'package:flutter_test/flutter_test.dart';
import 'package:multigames_client/screens/durak_game_screen.dart';
import 'package:multigames_client/ui/widgets/game_outcome_panel.dart';

void main() {
  test('ничья партии даёт плашку ничьей', () {
    expect(
      durakOutcomeKind(
        isDraw: true,
        myPlace: 0,
        tiedLeaders: 0,
        playerCount: 2,
      ),
      GameOutcomeKind.draw,
    );
  });

  test('первое место — победа, в том числе при одновременном выходе', () {
    expect(
      durakOutcomeKind(
        isDraw: false,
        myPlace: 1,
        tiedLeaders: 0,
        playerCount: 4,
      ),
      GameOutcomeKind.win,
    );
    expect(
      durakOutcomeKind(
        isDraw: false,
        myPlace: 1,
        tiedLeaders: 2,
        playerCount: 3,
      ),
      GameOutcomeKind.win,
    );
  });

  test('любое место кроме первого — поражение', () {
    expect(
      durakOutcomeKind(
        isDraw: false,
        myPlace: 2,
        tiedLeaders: 2,
        playerCount: 3,
      ),
      GameOutcomeKind.lose,
    );
    expect(
      durakOutcomeKind(
        isDraw: false,
        myPlace: 2,
        tiedLeaders: 0,
        playerCount: 3,
      ),
      GameOutcomeKind.lose,
    );
    expect(
      durakOutcomeKind(
        isDraw: false,
        myPlace: 3,
        tiedLeaders: 0,
        playerCount: 4,
      ),
      GameOutcomeKind.lose,
    );
    expect(
      durakOutcomeKind(
        isDraw: false,
        myPlace: 2,
        tiedLeaders: 0,
        playerCount: 2,
      ),
      GameOutcomeKind.lose,
    );
    expect(
      durakOutcomeKind(
        isDraw: false,
        myPlace: 0,
        tiedLeaders: 0,
        playerCount: 4,
      ),
      GameOutcomeKind.lose,
    );
    expect(
      durakOutcomeKind(
        isDraw: false,
        myPlace: 4,
        tiedLeaders: 0,
        playerCount: 4,
      ),
      GameOutcomeKind.lose,
    );
  });
}
