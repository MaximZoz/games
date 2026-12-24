import 'package:flutter/services.dart';
import 'package:multigames_client/core/gamepad/gamepad_action.dart';

/// Мёртвая зона стика: меньше — дребезг, больше — «тупой» стик.
const double kGamepadStickDeadzone = 0.42;

/// Стандартный W3C Gamepad mapping (Xbox / DualShock в режиме standard).
GamepadAction? gamepadActionFromStandardButton(int index) {
  switch (index) {
    case 0:
      return GamepadAction.confirm;
    case 1:
      return GamepadAction.cancel;
    case 2:
      return GamepadAction.actionX;
    case 3:
      return GamepadAction.actionY;
    case 4:
      return GamepadAction.shoulderL;
    case 5:
      return GamepadAction.shoulderR;
    case 6:
      return GamepadAction.triggerL;
    case 7:
      return GamepadAction.triggerR;
    case 8:
      return GamepadAction.select;
    case 9:
      return GamepadAction.menu;
    case 12:
      return GamepadAction.up;
    case 13:
      return GamepadAction.down;
    case 14:
      return GamepadAction.left;
    case 15:
      return GamepadAction.right;
    default:
      return null;
  }
}

/// Нестандартный HID: те же индексы, что у W3C, плюс запасные кнопки 1–16.
GamepadAction? gamepadActionFromGenericButton(int index) {
  final standard = gamepadActionFromStandardButton(index);
  if (standard != null) return standard;
  switch (index) {
    case 10:
      return GamepadAction.menu;
    case 11:
      return GamepadAction.select;
    default:
      return null;
  }
}

/// Крестовина через hat-оси, если кнопок D-pad нет.
GamepadAction? gamepadActionFromHat(double x, double y,
    {double deadzone = 0.5}) {
  if (x.abs() < deadzone && y.abs() < deadzone) return null;
  if (x.abs() >= y.abs()) {
    return x < 0 ? GamepadAction.left : GamepadAction.right;
  }
  return y < 0 ? GamepadAction.up : GamepadAction.down;
}

/// Стик → одно направление (берём большую ось, без диагоналей).
///
/// [y] в стандартном mapping: отрицательный — вверх.
GamepadAction? gamepadActionFromStick({
  required double x,
  required double y,
  double deadzone = kGamepadStickDeadzone,
}) {
  final ax = x.abs();
  final ay = y.abs();
  if (ax < deadzone && ay < deadzone) return null;
  if (ax >= ay) {
    return x < 0 ? GamepadAction.left : GamepadAction.right;
  }
  return y < 0 ? GamepadAction.up : GamepadAction.down;
}

/// Правый стик: страница / курсор в поле, не выбор карточек.
GamepadAction? gamepadScrollFromStick({
  required double x,
  required double y,
  double deadzone = kGamepadStickDeadzone,
}) {
  return switch (gamepadActionFromStick(x: x, y: y, deadzone: deadzone)) {
    GamepadAction.up => GamepadAction.scrollUp,
    GamepadAction.down => GamepadAction.scrollDown,
    GamepadAction.left => GamepadAction.scrollLeft,
    GamepadAction.right => GamepadAction.scrollRight,
    _ => null,
  };
}

/// Правый стик, если оси не копируют левый (на части Android AXIS_Z = AXIS_X).
GamepadAction? gamepadIndependentScroll({
  required double leftX,
  required double leftY,
  required double rightX,
  required double rightY,
  double deadzone = kGamepadStickDeadzone,
}) {
  final left = gamepadActionFromStick(
    x: leftX,
    y: leftY,
    deadzone: deadzone,
  );
  final scroll = gamepadScrollFromStick(
    x: rightX,
    y: rightY,
    deadzone: deadzone,
  );
  if (left == null || scroll == null) return scroll;
  final mirrored = switch (left) {
    GamepadAction.left => scroll == GamepadAction.scrollLeft,
    GamepadAction.right => scroll == GamepadAction.scrollRight,
    GamepadAction.up => scroll == GamepadAction.scrollUp,
    GamepadAction.down => scroll == GamepadAction.scrollDown,
    _ => false,
  };
  return mirrored ? null : scroll;
}

/// Настоящие кнопки геймпада, не стрелки/Enter клавиатуры.
bool isDedicatedGamepadKey(LogicalKeyboardKey key) {
  return key == LogicalKeyboardKey.gameButtonA ||
      key == LogicalKeyboardKey.gameButtonB ||
      key == LogicalKeyboardKey.gameButtonC ||
      key == LogicalKeyboardKey.gameButtonX ||
      key == LogicalKeyboardKey.gameButtonY ||
      key == LogicalKeyboardKey.gameButtonZ ||
      key == LogicalKeyboardKey.gameButtonLeft1 ||
      key == LogicalKeyboardKey.gameButtonLeft2 ||
      key == LogicalKeyboardKey.gameButtonRight1 ||
      key == LogicalKeyboardKey.gameButtonRight2 ||
      key == LogicalKeyboardKey.gameButtonThumbLeft ||
      key == LogicalKeyboardKey.gameButtonThumbRight ||
      key == LogicalKeyboardKey.gameButtonStart ||
      key == LogicalKeyboardKey.gameButtonSelect ||
      key == LogicalKeyboardKey.gameButtonMode ||
      key == LogicalKeyboardKey.gameButton1 ||
      key == LogicalKeyboardKey.gameButton2 ||
      key == LogicalKeyboardKey.gameButton3 ||
      key == LogicalKeyboardKey.gameButton4 ||
      key == LogicalKeyboardKey.gameButton5 ||
      key == LogicalKeyboardKey.gameButton6 ||
      key == LogicalKeyboardKey.gameButton7 ||
      key == LogicalKeyboardKey.gameButton8 ||
      key == LogicalKeyboardKey.gameButton9 ||
      key == LogicalKeyboardKey.gameButton10 ||
      key == LogicalKeyboardKey.gameButton11 ||
      key == LogicalKeyboardKey.gameButton12 ||
      key == LogicalKeyboardKey.gameButton13 ||
      key == LogicalKeyboardKey.gameButton14 ||
      key == LogicalKeyboardKey.gameButton15 ||
      key == LogicalKeyboardKey.gameButton16;
}

/// Клавиши и кнопки геймпада, которые Android/десктоп шлют как [KeyEvent].
GamepadAction? gamepadActionFromKey(LogicalKeyboardKey key) {
  if (key == LogicalKeyboardKey.arrowUp) {
    return GamepadAction.up;
  }
  if (key == LogicalKeyboardKey.arrowDown) {
    return GamepadAction.down;
  }
  if (key == LogicalKeyboardKey.arrowLeft) {
    return GamepadAction.left;
  }
  if (key == LogicalKeyboardKey.arrowRight) {
    return GamepadAction.right;
  }
  if (key == LogicalKeyboardKey.enter ||
      key == LogicalKeyboardKey.numpadEnter ||
      key == LogicalKeyboardKey.gameButtonA ||
      key == LogicalKeyboardKey.select) {
    return GamepadAction.confirm;
  }
  if (key == LogicalKeyboardKey.escape ||
      key == LogicalKeyboardKey.gameButtonB ||
      key == LogicalKeyboardKey.goBack) {
    return GamepadAction.cancel;
  }
  if (key == LogicalKeyboardKey.gameButtonX ||
      key == LogicalKeyboardKey.gameButtonC ||
      key == LogicalKeyboardKey.gameButton3) {
    return GamepadAction.actionX;
  }
  if (key == LogicalKeyboardKey.gameButtonY ||
      key == LogicalKeyboardKey.gameButtonZ ||
      key == LogicalKeyboardKey.gameButton4) {
    return GamepadAction.actionY;
  }
  if (key == LogicalKeyboardKey.gameButton1) {
    return GamepadAction.confirm;
  }
  if (key == LogicalKeyboardKey.gameButton2) {
    return GamepadAction.cancel;
  }
  if (key == LogicalKeyboardKey.gameButton7) {
    return GamepadAction.triggerL;
  }
  if (key == LogicalKeyboardKey.gameButton8) {
    return GamepadAction.triggerR;
  }
  if (key == LogicalKeyboardKey.gameButton9) {
    return GamepadAction.select;
  }
  if (key == LogicalKeyboardKey.gameButton10) {
    return GamepadAction.menu;
  }
  if (key == LogicalKeyboardKey.gameButton11 ||
      key == LogicalKeyboardKey.gameButton12 ||
      key == LogicalKeyboardKey.gameButton13 ||
      key == LogicalKeyboardKey.gameButton14 ||
      key == LogicalKeyboardKey.gameButton15 ||
      key == LogicalKeyboardKey.gameButton16) {
    return GamepadAction.select;
  }
  if (key == LogicalKeyboardKey.gameButtonLeft1 ||
      key == LogicalKeyboardKey.gameButton5 ||
      key == LogicalKeyboardKey.pageUp) {
    return GamepadAction.shoulderL;
  }
  if (key == LogicalKeyboardKey.gameButtonRight1 ||
      key == LogicalKeyboardKey.gameButton6 ||
      key == LogicalKeyboardKey.pageDown) {
    return GamepadAction.shoulderR;
  }
  if (key == LogicalKeyboardKey.gameButtonLeft2) {
    return GamepadAction.triggerL;
  }
  if (key == LogicalKeyboardKey.gameButtonRight2) {
    return GamepadAction.triggerR;
  }
  if (key == LogicalKeyboardKey.gameButtonStart) {
    return GamepadAction.menu;
  }
  if (key == LogicalKeyboardKey.gameButtonSelect) {
    return GamepadAction.select;
  }
  return null;
}

/// Android [KeyEvent] keyCode → действие. Дубль HardwareKeyboard.
GamepadAction? gamepadActionFromAndroidKeyCode(int keyCode) {
  switch (keyCode) {
    case 19: // KEYCODE_DPAD_UP
      return GamepadAction.up;
    case 20: // KEYCODE_DPAD_DOWN
      return GamepadAction.down;
    case 21: // KEYCODE_DPAD_LEFT
      return GamepadAction.left;
    case 22: // KEYCODE_DPAD_RIGHT
      return GamepadAction.right;
    case 23: // KEYCODE_DPAD_CENTER
    case 66: // KEYCODE_ENTER
    case 96: // KEYCODE_BUTTON_A
      return GamepadAction.confirm;
    case 4: // KEYCODE_BACK
    case 97: // KEYCODE_BUTTON_B
      return GamepadAction.cancel;
    case 99: // KEYCODE_BUTTON_X
      return GamepadAction.actionX;
    case 100: // KEYCODE_BUTTON_Y
      return GamepadAction.actionY;
    case 102: // KEYCODE_BUTTON_L1
    case 192: // KEYCODE_BUTTON_5
      return GamepadAction.shoulderL;
    case 103: // KEYCODE_BUTTON_R1
    case 193: // KEYCODE_BUTTON_6
      return GamepadAction.shoulderR;
    case 104: // KEYCODE_BUTTON_L2
      return GamepadAction.triggerL;
    case 105: // KEYCODE_BUTTON_R2
      return GamepadAction.triggerR;
    case 108: // KEYCODE_BUTTON_START
      return GamepadAction.menu;
    case 109: // KEYCODE_BUTTON_SELECT
      return GamepadAction.select;
    case 188: // KEYCODE_BUTTON_1
      return GamepadAction.confirm;
    case 189: // KEYCODE_BUTTON_2
      return GamepadAction.cancel;
    case 190: // KEYCODE_BUTTON_3
      return GamepadAction.actionX;
    case 191: // KEYCODE_BUTTON_4
      return GamepadAction.actionY;
    case 194: // KEYCODE_BUTTON_7
      return GamepadAction.triggerL;
    case 195: // KEYCODE_BUTTON_8
      return GamepadAction.triggerR;
    case 196: // KEYCODE_BUTTON_9
      return GamepadAction.select;
    case 197: // KEYCODE_BUTTON_10
      return GamepadAction.menu;
    case 198: // KEYCODE_BUTTON_11
    case 199: // KEYCODE_BUTTON_12
    case 200: // KEYCODE_BUTTON_13
    case 201: // KEYCODE_BUTTON_14
    case 202: // KEYCODE_BUTTON_15
    case 203: // KEYCODE_BUTTON_16
      return GamepadAction.select;
    case 98: // KEYCODE_BUTTON_C
      return GamepadAction.actionX;
    case 101: // KEYCODE_BUTTON_Z
      return GamepadAction.actionY;
    default:
      return null;
  }
}
