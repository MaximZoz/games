import 'package:flutter/material.dart';
import 'package:multigames_client/ui/app_theme.dart';
import 'package:multigames_client/ui/widgets/rive_scene.dart';
import 'package:multigames_game_kit/theme/game_palette.dart';
import 'package:multigames_ui/widgets/app_appear.dart';
import 'package:multigames_ui/widgets/ui_shaders.dart';

/// Итог партии на столе: победа, поражение или ничья.
enum GameOutcomeKind { win, lose, draw, neutral }

/// Победа, поражение и ничья как часть стола, не случайный диалог.
class GameOutcomePanel extends StatelessWidget {
  const GameOutcomePanel({
    super.key,
    required this.kind,
    required this.child,
  });

  final GameOutcomeKind kind;
  final Widget child;

  factory GameOutcomePanel.fromStatus({
    Key? key,
    required String statusText,
    required Widget child,
  }) {
    return GameOutcomePanel(
      key: key,
      kind: gameOutcomeKindOf(statusText),
      child: child,
    );
  }

  @override
  Widget build(BuildContext context) {
    dependOnAppTheme(context);
    final dark = AppThemeBinding.current.brightness == Brightness.dark;
    final accent = switch (kind) {
      GameOutcomeKind.win => GamePalette.amber,
      GameOutcomeKind.lose => AppColors.danger,
      GameOutcomeKind.draw => AppColors.accentStart,
      GameOutcomeKind.neutral => AppColors.buttonBorder,
    };
    final body = Container(
      width: double.infinity,
      padding: const EdgeInsets.fromLTRB(12, 10, 12, 12),
      decoration: BoxDecoration(
        color: AppColors.surfaceCard,
        borderRadius: BorderRadius.circular(AppRadius.card),
        border: Border.all(color: accent.withValues(alpha: dark ? 0.7 : 0.55)),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (kind == GameOutcomeKind.win) ...[
            const RiveScene(kind: RiveSceneKind.victory, size: 72),
            const SizedBox(height: 6),
          ],
          child,
        ],
      ),
    );
    return AppAppear(
      child: kind == GameOutcomeKind.win ? AccentGlow(child: body) : body,
    );
  }
}

/// По тексту статуса понимаем, какой итог показать.
GameOutcomeKind gameOutcomeKindOf(String statusText) {
  final text = statusText.toLowerCase();
  if (text.contains('ничь') ||
      text.contains('draw') ||
      text.contains('ничия')) {
    return GameOutcomeKind.draw;
  }
  if (text.contains('побед') ||
      text.contains('выиграл') ||
      text.contains('won') ||
      text.contains('victory')) {
    return GameOutcomeKind.win;
  }
  if (text.contains('проигр') ||
      text.contains('lost') ||
      text.contains('пораж')) {
    return GameOutcomeKind.lose;
  }
  return GameOutcomeKind.neutral;
}
