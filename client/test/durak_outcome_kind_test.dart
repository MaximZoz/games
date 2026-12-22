import 'package:flutter_test/flutter_test.dart';
import 'package:multigames_client/screens/durak_game_screen.dart';
import 'package:multigames_client/ui/widgets/game_outcome_panel.dart';

void main() {
  test('ничья партии и ничья лидеров дают плашку ничьей', () {
    expect(
      durakOutcomeKind(
        isDraw: true,
        myPlace: 0,
        tiedLeaders: 0,
        playerCount: 2,
      ),
      GameOutcomeKind.draw,
    );
    expect(
      durakOutcomeKind(
        isDraw: false,
        myPlace: 1,
        tiedLeaders: 2,
        playerCount: 3,
      ),
      GameOutcomeKind.draw,
    );
    expect(
      durakOutcomeKind(
        isDraw: false,
        myPlace: 2,
        tiedLeaders: 2,
        playerCount: 3,
      ),
      GameOutcomeKind.draw,
    );
  });

  test('первое место без ничьей — победа', () {
    expect(
      durakOutcomeKind(
        isDraw: false,
        myPlace: 1,
        tiedLeaders: 0,
        playerCount: 4,
      ),
      GameOutcomeKind.win,
    );
  });

  test('оплачиваемые места 3–4 игроков не считаются поражением', () {
    expect(
      durakOutcomeKind(
        isDraw: false,
        myPlace: 2,
        tiedLeaders: 0,
        playerCount: 3,
      ),
      GameOutcomeKind.neutral,
    );
    expect(
      durakOutcomeKind(
        isDraw: false,
        myPlace: 3,
        tiedLeaders: 0,
        playerCount: 4,
      ),
      GameOutcomeKind.neutral,
    );
  });

  test('дурак и последнее место без доли банка — поражение', () {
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
