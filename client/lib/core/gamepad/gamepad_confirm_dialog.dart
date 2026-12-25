import 'package:flutter/material.dart';
import 'package:multigames_client/core/gamepad/gamepad_action.dart';
import 'package:multigames_client/core/gamepad/gamepad_buy_button.dart';
import 'package:multigames_client/core/gamepad/gamepad_focus_block.dart';
import 'package:multigames_client/core/gamepad/gamepad_scope.dart';
import 'package:multigames_client/core/gamepad/gamepad_ui.dart';
import 'package:multigames_client/l10n/l10n.dart';
import 'package:multigames_client/ui/app_theme.dart';
import 'package:multigames_client/ui/widgets/ui_kit.dart';

/// Диалог подтверждения: A — да, любая другая кнопка геймпада — закрыть.
Future<bool> showGamepadConfirmDialog({
  required BuildContext context,
  required String title,
  required String message,
  required String confirmLabel,
  String? cancelLabel,
}) async {
  final result = await showSeasonalDialog<bool>(
    context: context,
    builder: (dialogContext) {
      var closed = false;
      void close([bool ok = false]) {
        if (closed) return;
        closed = true;
        final nav = Navigator.of(dialogContext);
        WidgetsBinding.instance.addPostFrameCallback((_) {
          if (nav.canPop()) nav.pop(ok);
        });
      }

      return GamepadScope(
        exclusive: true,
        onAction: (action) {
          if (action == GamepadAction.confirm) {
            close(true);
          } else {
            close(false);
          }
          return true;
        },
        child: AlertDialog(
          title: Text(title),
          content: Text(message),
          actions: [
            AppTextLinkButton(
              onPressed: () => close(false),
              child: Text(cancelLabel ?? context.l10n.commonCancel),
            ),
            GamepadBuyButton(
              onPressed: () => close(true),
              label: confirmLabel,
            ),
          ],
        ),
      );
    },
  );
  return result == true;
}

/// Подтверждение со стиком: только «Отмена» / действие, без выхода из окна.
Future<bool> showGamepadChoiceDialog({
  required BuildContext context,
  required String title,
  required String message,
  required String confirmLabel,
  String? cancelLabel,
}) async {
  final future = showSeasonalDialog<bool>(
    context: context,
    builder: (dialogContext) {
      var closed = false;
      void close([bool ok = false]) {
        if (closed) return;
        closed = true;
        final nav = Navigator.of(dialogContext);
        if (nav.canPop()) nav.pop(ok);
      }

      return GamepadScope(
        exclusive: true,
        onAction: (action) {
          if (action == GamepadAction.cancel) {
            close(false);
            return true;
          }
          if (action == GamepadAction.confirm) {
            return handleGamepadUiAction(dialogContext, action);
          }
          if (action.isScroll) {
            final nav = action == GamepadAction.scrollLeft ||
                    action == GamepadAction.scrollUp
                ? GamepadAction.left
                : GamepadAction.right;
            return handleGamepadUiAction(dialogContext, nav);
          }
          if (action.isDirection) {
            return handleGamepadUiAction(dialogContext, action);
          }
          return true;
        },
        child: GamepadNavGroup(
          name: 'choice-popup',
          exclusive: true,
          child: AlertDialog(
            title: Text(title),
            content: Text(message),
            actions: [
              GamepadFocusBlock(
                autofocus: true,
                radius: AppRadius.button,
                onActivate: () => close(false),
                child: AppTextLinkButton(
                  onPressed: () => close(false),
                  child: Text(cancelLabel ?? context.l10n.commonCancel),
                ),
              ),
              GamepadFocusBlock(
                radius: AppRadius.button,
                onActivate: () => close(true),
                child: AppFilledButton(
                  onPressed: () => close(true),
                  child: Text(confirmLabel),
                ),
              ),
            ],
          ),
        ),
      );
    },
  );
  WidgetsBinding.instance.addPostFrameCallback((_) {
    focusFirstVisibleGamepadTarget();
  });
  return (await future) == true;
}

/// Информационная всплышка: любая кнопка геймпада закрывает.
Future<void> showGamepadMessageDialog({
  required BuildContext context,
  required String title,
  required String message,
}) {
  return showSeasonalDialog<void>(
    context: context,
    builder: (dialogContext) {
      void close() {
        final nav = Navigator.of(dialogContext);
        if (nav.canPop()) nav.pop();
      }

      return wrapGamepadDismissDialog(
        onDismiss: close,
        child: AlertDialog(
          title: Text(title),
          content: Text(message),
          actions: [
            GamepadFocusBlock(
              autofocus: true,
              radius: AppRadius.button,
              onActivate: close,
              child: AppTextLinkButton(
                onPressed: close,
                child: Text(dialogContext.l10n.commonClose),
              ),
            ),
          ],
        ),
      );
    },
  );
}

/// Всплышка «Куплено»: любая кнопка закрывает.
Future<void> showGamepadOwnedDialog({
  required BuildContext context,
  String? message,
}) {
  return showSeasonalDialog<void>(
    context: context,
    builder: (dialogContext) {
      void close() {
        final nav = Navigator.of(dialogContext);
        if (nav.canPop()) nav.pop();
      }

      return wrapGamepadDismissDialog(
        onDismiss: close,
        child: AlertDialog(
          title: Text(context.l10n.shopOwned),
          content:
              message == null || message.trim().isEmpty ? null : Text(message),
          actions: [
            GamepadFocusBlock(
              autofocus: true,
              radius: AppRadius.button,
              onActivate: close,
              child: AppTextLinkButton(
                onPressed: close,
                child: Text(context.l10n.commonClose),
              ),
            ),
          ],
        ),
      );
    },
  );
}

/// Обёртка диалога: любая кнопка геймпада закрывает только его.
Widget wrapGamepadDismissDialog({
  required VoidCallback onDismiss,
  required Widget child,
}) {
  var closed = false;
  return GamepadScope(
    exclusive: true,
    onAction: (_) {
      if (closed) return true;
      closed = true;
      WidgetsBinding.instance.addPostFrameCallback((_) => onDismiss());
      return true;
    },
    child: child,
  );
}
