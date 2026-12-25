import 'package:flutter/material.dart';

import '../motion/app_motion.dart';
import '../theme/app_theme.dart';
import 'border_animation_scope.dart';

/// Рамка с градиентом темы: цвета едут по контуру, пока включена анимация.
/// Градиент рисуется только кольцом рамки, внутрь карточки не заливается.
class GradientBorder extends StatelessWidget {
  const GradientBorder({
    super.key,
    required this.child,
    this.borderWidth = 2,
    this.borderRadius,
    this.color,
    this.padding,
    this.margin,
    this.animate = true,
    this.opacity = 1,
    this.expand = false,
    this.shape = BoxShape.rectangle,
  });

  final Widget child;
  final double borderWidth;
  final BorderRadius? borderRadius;
  final Color? color;
  final EdgeInsetsGeometry? padding;
  final EdgeInsetsGeometry? margin;
  final bool animate;
  final double opacity;
  final bool expand;
  final BoxShape shape;

  @override
  Widget build(BuildContext context) {
    dependOnAppTheme(context);
    final radius = borderRadius ?? BorderRadius.circular(AppRadius.card);
    final fill = color ?? AppColors.surfaceCardTranslucent;
    final fade = opacity.clamp(0.0, 1.0);
    final shared = BorderAnimationScope.of(context);
    final reduce = AppMotion.reduce(context);
    final live = animate &&
        fade > 0 &&
        !reduce &&
        shared != null &&
        borderAnimationEnabled();

    Widget frame(double t) {
      final innerRadius = shape == BoxShape.circle
          ? null
          : BorderRadius.circular(
              (radius.topLeft.x - borderWidth).clamp(0.0, radius.topLeft.x),
            );
      final painted = RepaintBoundary(
        child: Container(
          margin: margin,
          child: Stack(
            fit: StackFit.passthrough,
            children: [
              if (fade > 0)
                Positioned.fill(
                  child: ClipPath(
                    clipper: _GradientBorderRingClipper(
                      borderWidth: borderWidth,
                      borderRadius: radius,
                      shape: shape,
                    ),
                    child: Container(
                      decoration: BoxDecoration(
                        shape: shape,
                        borderRadius: shape == BoxShape.circle ? null : radius,
                        gradient: AppGradients.borderSweep(t, opacity: fade),
                      ),
                    ),
                  ),
                ),
              Padding(
                padding: EdgeInsets.all(borderWidth),
                child: Container(
                  padding: padding,
                  clipBehavior: Clip.antiAlias,
                  alignment: expand ? Alignment.center : null,
                  decoration: BoxDecoration(
                    color: fill,
                    shape: shape,
                    borderRadius: shape == BoxShape.circle ? null : innerRadius,
                  ),
                  child: child,
                ),
              ),
            ],
          ),
        ),
      );
      // Без LayoutBuilder: AlertDialog считает intrinsic-ширину кнопок.
      return expand
          ? SizedBox(width: double.infinity, child: painted)
          : painted;
    }

    if (!live) return frame(shared?.value ?? 0);
    return AnimatedBuilder(
      animation: shared,
      builder: (context, _) => frame(shared.value),
    );
  }
}

/// Кольцо рамки: внешний контур минус внутренность, чтобы градиент не заливал карточку.
class _GradientBorderRingClipper extends CustomClipper<Path> {
  const _GradientBorderRingClipper({
    required this.borderWidth,
    required this.borderRadius,
    required this.shape,
  });

  final double borderWidth;
  final BorderRadius borderRadius;
  final BoxShape shape;

  @override
  Path getClip(Size size) {
    final outerRect = Offset.zero & size;
    final innerRect = outerRect.deflate(borderWidth);
    final path = Path()..fillType = PathFillType.evenOdd;
    if (shape == BoxShape.circle) {
      path.addOval(outerRect);
      if (innerRect.width > 0 && innerRect.height > 0) {
        path.addOval(innerRect);
      }
      return path;
    }
    path.addRRect(borderRadius.toRRect(outerRect));
    if (innerRect.width > 0 && innerRect.height > 0) {
      final innerRadius = BorderRadius.circular(
        (borderRadius.topLeft.x - borderWidth)
            .clamp(0.0, borderRadius.topLeft.x),
      );
      path.addRRect(innerRadius.toRRect(innerRect));
    }
    return path;
  }

  @override
  bool shouldReclip(covariant _GradientBorderRingClipper oldClipper) {
    return oldClipper.borderWidth != borderWidth ||
        oldClipper.borderRadius != borderRadius ||
        oldClipper.shape != shape;
  }
}
