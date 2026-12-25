import 'package:flutter/material.dart';
import 'package:multigames_client/ui/app_theme.dart';

import 'seasonal_glass_scope.dart';

/// Интерактивная зона на [InkWell] / чипе вне Material Button API — лупа для снежинок.
class AppMagnifySurface extends StatelessWidget {
  const AppMagnifySurface({
    super.key,
    required this.child,
    this.fillColor,
  });

  final Widget child;
  final Color? fillColor;

  @override
  Widget build(BuildContext context) {
    if (!AppGraphicsBinding.seasonalGlass) return child;
    return SeasonalGlassReporter(
      magnify: true,
      fillColor: fillColor ?? AppColors.surfaceCard,
      child: child,
    );
  }
}
