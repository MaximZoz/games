import 'package:flutter/material.dart';
import 'package:multigames_ui/theme/app_theme.dart';
import 'package:multigames_ui/widgets/ui_shaders.dart';

import '../theme/game_palette.dart';

/// Поверхность игрового стола — одна на все игры.
///
/// Скруглённая панель в палитре приложения: игра кладёт на неё фишки и не
/// выбирает свой цвет «сукна». Радиус совпадает с карточкой игры в списке.
class GameTableSurface extends StatelessWidget {
  const GameTableSurface({
    super.key,
    required this.child,
    this.radius = AppRadius.card,
    this.padding = EdgeInsets.zero,
  });

  final Widget child;
  final double radius;
  final EdgeInsetsGeometry padding;

  @override
  Widget build(BuildContext context) {
    dependOnAppTheme(context);
    return DecoratedBox(
      decoration: BoxDecoration(
        gradient: GamePalette.tableGradient,
        borderRadius: BorderRadius.circular(radius),
        border: Border.all(color: GamePalette.tableBorder, width: 1.2),
        boxShadow: [
          BoxShadow(
            color: GamePalette.shadow,
            blurRadius: 18,
            offset: Offset(0, 8),
          ),
          if (AppThemeBinding.current.id == AppThemeId.neon)
            BoxShadow(
              color: AppColors.accentStart.withValues(alpha: 0.28),
              blurRadius: 16,
            ),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(radius),
        child: TableGrain(
          borderRadius: BorderRadius.circular(radius),
          child: Padding(padding: padding, child: child),
        ),
      ),
    );
  }
}
