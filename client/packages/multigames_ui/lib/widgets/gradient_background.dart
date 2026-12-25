import 'package:flutter/material.dart';

import '../theme/app_theme.dart';

/// Однородный фон приложения (без shimmer и облаков).
///
/// В теме «Неон» поверх почти чёрного фона лежит тонкая сетка и линии
/// сканирования. Светлых плашек и белых вспышек нет.
class GradientBackground extends StatelessWidget {
  const GradientBackground({
    super.key,
    required this.child,
    this.cloudIntensity = 0.7,
  });

  final Widget child;
  /// Устарело: оставлено для совместимости вызовов, игнорируется.
  final double cloudIntensity;

  @override
  Widget build(BuildContext context) {
    dependOnAppTheme(context);
    return ColoredBox(
      color: AppColors.surfaceUnified,
      child: child,
    );
  }
}
