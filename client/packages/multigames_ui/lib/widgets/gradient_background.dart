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
    final fill = ColoredBox(
      color: AppColors.surfaceUnified,
      child: child,
    );
    if (!AppThemeBinding.current.scanlines) return fill;
    return Stack(
      fit: StackFit.passthrough,
      children: [
        fill,
        const Positioned.fill(
          child: IgnorePointer(child: CustomPaint(painter: _NeonScanPainter())),
        ),
      ],
    );
  }
}

class _NeonScanPainter extends CustomPainter {
  const _NeonScanPainter();

  @override
  void paint(Canvas canvas, Size size) {
    final grid = Paint()
      ..color = AppColors.accentStart.withValues(alpha: 0.07)
      ..strokeWidth = 1;
    const step = 28.0;
    for (var x = 0.0; x <= size.width; x += step) {
      canvas.drawLine(Offset(x, 0), Offset(x, size.height), grid);
    }
    for (var y = 0.0; y <= size.height; y += step) {
      canvas.drawLine(Offset(0, y), Offset(size.width, y), grid);
    }
    final scan = Paint()
      ..color = AppColors.accentEnd.withValues(alpha: 0.045)
      ..strokeWidth = 1;
    for (var y = 0.0; y <= size.height; y += 4) {
      canvas.drawLine(Offset(0, y), Offset(size.width, y), scan);
    }
  }

  @override
  bool shouldRepaint(covariant _NeonScanPainter oldDelegate) => false;
}
