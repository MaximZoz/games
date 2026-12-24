import 'dart:async';
import 'dart:js_interop';

import 'package:web/web.dart' as web;

import 'package:multigames_client/core/gamepad/gamepad_action.dart';
import 'package:multigames_client/core/gamepad/gamepad_mapping.dart';
import 'package:multigames_client/core/gamepad/gamepad_poller.dart';
import 'package:multigames_client/core/gamepad/gamepad_repeat.dart';

/// Опрос `navigator.getGamepads()` (~60 Гц).
class WebGamepadPoller implements GamepadPoller {
  Timer? _timer;
  final Map<int, List<bool>> _prevButtons = {};
  final Map<int, GamepadRepeatTracker> _repeat = {};
  List<GamepadDevice> _lastDevices = const [];

  @override
  void start({
    required void Function(GamepadActionEvent event) onEvent,
    required void Function(List<GamepadDevice> devices) onDevices,
  }) {
    stop();
    _timer = Timer.periodic(const Duration(milliseconds: 16), (_) {
      _tick(onEvent, onDevices);
    });
  }

  @override
  void stop() {
    _timer?.cancel();
    _timer = null;
    _prevButtons.clear();
    _repeat.clear();
  }

  void _tick(
    void Function(GamepadActionEvent event) onEvent,
    void Function(List<GamepadDevice> devices) onDevices,
  ) {
    List<web.Gamepad?> pads;
    try {
      pads = web.window.navigator.getGamepads().toDart;
    } catch (_) {
      return;
    }

    final devices = <GamepadDevice>[];
    final now = DateTime.now();
    for (final pad in pads) {
      if (pad == null || !pad.connected) continue;
      final index = pad.index;
      final name = pad.id.trim().isEmpty ? 'Gamepad ${index + 1}' : pad.id;
      final id = '$index:$name';
      devices.add(GamepadDevice(id: id, name: _shortName(name), index: index));

      final buttons = pad.buttons.toDart;
      final prev = _prevButtons[index] ??
          List<bool>.filled(buttons.length, false, growable: true);
      if (prev.length < buttons.length) {
        prev.addAll(List<bool>.filled(buttons.length - prev.length, false));
      }

      final pressedNow = <GamepadAction>{};
      final heldDirections = <GamepadAction>{};
      final standard = pad.mapping == 'standard';
      for (var i = 0; i < buttons.length; i++) {
        final down = buttons[i].pressed || buttons[i].value > 0.5;
        final was = i < prev.length && prev[i];
        final action = standard
            ? gamepadActionFromStandardButton(i)
            : gamepadActionFromGenericButton(i);
        if (action != null && down) {
          if (action.isDirection) {
            heldDirections.add(action);
          } else if (!was) {
            pressedNow.add(action);
          }
        }
        if (i < prev.length) prev[i] = down;
      }
      _prevButtons[index] = prev;

      final axes = pad.axes.toDart;
      var leftX = 0.0;
      var leftY = 0.0;
      if (axes.length >= 2) {
        leftX = axes[0].toDartDouble;
        leftY = axes[1].toDartDouble;
        final stick = gamepadActionFromStick(x: leftX, y: leftY);
        if (stick != null) heldDirections.add(stick);
      }
      if (axes.length >= 4) {
        final rightX = standard || axes.length < 5
            ? axes[2].toDartDouble
            : axes[axes.length >= 6 ? 3 : 2].toDartDouble;
        final rightY = standard || axes.length < 5
            ? axes[3].toDartDouble
            : axes[axes.length >= 6 ? 4 : 3].toDartDouble;
        final scroll = gamepadIndependentScroll(
          leftX: leftX,
          leftY: leftY,
          rightX: rightX,
          rightY: rightY,
        );
        if (scroll != null) heldDirections.add(scroll);
      }
      if (!standard) {
        double trigger(int axisIndex, int buttonIndex) {
          var value = 0.0;
          if (axisIndex < axes.length) {
            final raw = axes[axisIndex].toDartDouble;
            value = raw < 0 ? (raw + 1) / 2 : raw;
          }
          if (buttonIndex < buttons.length) {
            value = value > buttons[buttonIndex].value
                ? value
                : buttons[buttonIndex].value;
          }
          return value;
        }

        if (trigger(axes.length > 5 ? 4 : 2, 6) > 0.55) {
          pressedNow.add(GamepadAction.triggerL);
        }
        if (trigger(axes.length > 5 ? 5 : 3, 7) > 0.55) {
          pressedNow.add(GamepadAction.triggerR);
        }
      }
      if (!standard && axes.length >= 10) {
        final hat = gamepadActionFromHat(
          axes[9].toDartDouble,
          axes.length > 10 ? axes[10].toDartDouble : 0,
        );
        if (hat != null) heldDirections.add(hat);
      } else if (!standard && axes.length >= 8) {
        final hat = gamepadActionFromHat(
          axes[6].toDartDouble,
          axes[7].toDartDouble,
        );
        if (hat != null) heldDirections.add(hat);
      }

      final tracker = _repeat.putIfAbsent(index, GamepadRepeatTracker.new);
      final emits = tracker.tick(
        heldDirections: heldDirections,
        pressedNow: pressedNow,
        now: now,
      );
      for (final action in emits) {
        onEvent(
          GamepadActionEvent(
            action: action,
            source: 'pad',
            deviceId: id,
            deviceName: _shortName(name),
          ),
        );
      }
    }

    if (!_sameDevices(devices, _lastDevices)) {
      _lastDevices = List<GamepadDevice>.from(devices);
      onDevices(_lastDevices);
    }
  }

  static bool _sameDevices(List<GamepadDevice> a, List<GamepadDevice> b) {
    if (a.length != b.length) return false;
    for (var i = 0; i < a.length; i++) {
      if (a[i] != b[i]) return false;
    }
    return true;
  }

  static String _shortName(String raw) {
    final cut = raw.split('(').first.trim();
    if (cut.length <= 42) return cut;
    return '${cut.substring(0, 41)}…';
  }
}

GamepadPoller createGamepadPoller() => WebGamepadPoller();
