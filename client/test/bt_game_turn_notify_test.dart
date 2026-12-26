import 'package:flutter_test/flutter_test.dart';
import 'package:multigames_client/bluetooth/bt_game_turn_notify.dart';

void main() {
  test('повтор того же хода не даёт второй баннер', () {
    final memory = BtGameTurnNotifyMemory();
    expect(memory.note(isMyTurn: true, gameId: 'offline:checkers:1'), isTrue);
    expect(memory.note(isMyTurn: true, gameId: 'offline:checkers:1'), isFalse);
    expect(
      shouldShowBtGameTurnNotification(
        becameMyTurn: false,
        watchingBoard: false,
        background: true,
      ),
      isFalse,
    );
  });

  test('новый ход после хода соперника снова даёт баннер', () {
    final memory = BtGameTurnNotifyMemory();
    expect(memory.note(isMyTurn: true, gameId: 'g1'), isTrue);
    expect(memory.note(isMyTurn: false, gameId: 'g1'), isFalse);
    expect(memory.note(isMyTurn: true, gameId: 'g1'), isTrue);
  });
}
