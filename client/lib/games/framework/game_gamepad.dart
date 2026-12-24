import 'package:flutter/material.dart';
import 'package:multigames_client/core/gamepad/gamepad_action.dart';
import 'package:multigames_client/core/gamepad/gamepad_family.dart';
import 'package:multigames_client/core/gamepad/gamepad_focus_block.dart';
import 'package:multigames_client/core/gamepad/gamepad_glyph.dart';
import 'package:multigames_client/core/gamepad/gamepad_scope.dart';
import 'package:multigames_client/core/gamepad/gamepad_service.dart';
import 'package:multigames_client/core/gamepad/gamepad_ui.dart';

/// LB/RB в партии уходят оболочке — вкладки нижнего меню.
bool gamepadShouldersPassToShell(GamepadAction action) =>
    action == GamepadAction.shoulderL || action == GamepadAction.shoulderR;

/// B в партии: снять выделение, иначе то же, что крестик выхода.
bool handleGameCancel({
  required bool hasSelection,
  required VoidCallback clearSelection,
  required VoidCallback onLeave,
}) {
  if (hasSelection) {
    clearSelection();
    return true;
  }
  onLeave();
  return true;
}

/// После конца партии фокус встаёт на первую кнопку итога.
void scheduleFocusGameFinishActions() {
  scheduleFocusFirstVisibleGamepadTarget();
}

/// Цель геймпада с общей фиолетовой обводкой.
Widget gamepadFocusTarget({
  required Widget child,
  VoidCallback? onActivate,
  bool autofocus = false,
  double radius = 16,
  bool includeInEdgeFocus = true,
}) {
  return GamepadFocusBlock(
    autofocus: autofocus,
    radius: radius,
    includeInEdgeFocus: includeInEdgeFocus,
    onActivate: onActivate,
    child: child,
  );
}

/// Подсказки A/B у доски, когда контроллер подключён.
class GameBoardGamepadHints extends StatelessWidget {
  const GameBoardGamepadHints({super.key});

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: Listenable.merge([
        GamepadService.instance.devices,
        GamepadService.instance.activityTick,
      ]),
      builder: (context, _) {
        if (!gamepadHintsWanted()) return const SizedBox.shrink();
        return const Padding(
          padding: EdgeInsets.only(top: 6),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              GamepadGlyph(action: GamepadAction.confirm, size: 18),
              SizedBox(width: 10),
              GamepadGlyph(action: GamepadAction.cancel, size: 18),
            ],
          ),
        );
      },
    );
  }
}

/// Лобби: B — выход с тем же подтверждением, что крестик.
Widget wrapLobbyGamepad({
  required VoidCallback onCancel,
  required Widget child,
}) {
  return GamepadScope(
    onAction: (action) {
      if (action == GamepadAction.cancel) {
        onCancel();
        return true;
      }
      return false;
    },
    child: child,
  );
}
