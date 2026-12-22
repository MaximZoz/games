import 'haptics.dart';
import 'sfx.dart';

/// Общий отклик интерфейса: нажатие, победа, раздача.
///
/// Звук и вибрация слушаются тех же выключателей, что и остальные эффекты.
abstract final class UiFeedback {
  static void tap() {
    playSfx(SfxId.uiTap);
    Haptics.play(HapticKind.tap);
  }

  static void win() {
    playSfx(SfxId.win);
    Haptics.play(HapticKind.win);
  }

  static void deal() {
    playSfx(SfxId.cardDraw);
    Haptics.play(HapticKind.deal);
  }
}
