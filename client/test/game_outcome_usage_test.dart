import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

/// Экраны партий берут итог и «Новую игру» из общего каркаса.
void main() {
  const screens = [
    'tictactoe_game_screen.dart',
    'durak_game_screen.dart',
    'uno_game_screen.dart',
    'poker_game_screen.dart',
    'checkers_game_screen.dart',
    'chess_game_screen.dart',
    'domino_game_screen.dart',
    'nardy_game_screen.dart',
    'battleship_game_screen.dart',
  ];

  test('каждый экран партии подключает общий итог и кнопку новой игры', () {
    for (final name in screens) {
      final src = File('lib/screens/$name').readAsStringSync();
      expect(src.contains('sharedGameOutcomeText') || src.contains('sharedGamePlaceText') || src.contains('gameYouWon'),
          isTrue,
          reason: '$name должен брать итог из общего каркаса');
      expect(
          src.contains('GameNewGameButton') ||
              src.contains('OfflineGameFinishBar'),
          isTrue,
          reason: '$name должен ставить общие кнопки после партии');
      expect(src.contains('offlinePlayAgain'), isFalse,
          reason: '$name не должен оставлять свою подпись повтора');
      expect(src.contains('lossReasonFool'), isFalse,
          reason: '$name не должен писать «Вы дурак» вместо поражения');
      expect(src.contains('gameYouWonShort'), isFalse,
          reason: '$name не должен оставлять свою короткую победу');
    }
  });

  test('крестики-нолики показывают строку бонуса питомца в итоге победы', () {
    final src =
        File('lib/screens/tictactoe_game_screen.dart').readAsStringSync();
    expect(src.contains('PetWinBonusLine'), isTrue);
  });
}
