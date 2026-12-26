import 'package:flutter/material.dart';
import 'package:multigames_client/ui/app_theme.dart';
import 'package:multigames_client/ui/widgets/rive_scene.dart';
import 'package:multigames_game_kit/theme/game_palette.dart';
import 'package:multigames_ui/widgets/app_appear.dart';
import 'package:multigames_ui/widgets/ui_shaders.dart';

/// Итог партии на столе: победа, поражение или ничья.
enum GameOutcomeKind { win, lose, draw, neutral }

/// Итог по флагам партии, без разбора текста статуса.
GameOutcomeKind gameOutcomeKind({
  required bool isDraw,
  required bool iWon,
  bool neutral = false,
}) {
  if (neutral) return GameOutcomeKind.neutral;
  if (isDraw) return GameOutcomeKind.draw;
  if (iWon) return GameOutcomeKind.win;
  return GameOutcomeKind.lose;
}

/// Победа, поражение и ничья как часть стола, не случайный диалог.
class GameOutcomePanel extends StatelessWidget {
  const GameOutcomePanel({
    super.key,
    required this.kind,
    required this.child,
  });

  final GameOutcomeKind kind;
  final Widget child;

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
        color: AppColors.surfaceCardOpaque,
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
