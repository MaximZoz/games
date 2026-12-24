import 'package:flutter/material.dart';

import '../theme/app_theme.dart';
import 'gradient_border.dart';

/// Контейнер с градиентной рамкой, цвета которой едут по контуру.
class AnimatedBorderBox extends StatelessWidget {
  const AnimatedBorderBox({
    super.key,
    required this.child,
    this.padding,
    this.margin,
    this.borderWidth = 2,
    this.borderRadius,
    this.animateBorder = true,
    this.expand = false,
  });

  final Widget child;
  final EdgeInsetsGeometry? padding;
  final EdgeInsetsGeometry? margin;
  final double borderWidth;
  final double? borderRadius;

  /// Циклическая анимация градиентной рамки.
  final bool animateBorder;

  /// Растянуть карточку на всю доступную ширину/высоту родителя.
  final bool expand;

  @override
  Widget build(BuildContext context) {
    dependOnAppTheme(context);
    final r = borderRadius ?? AppRadius.card;
    final box = GradientBorder(
      margin: margin,
      padding: padding ?? const EdgeInsets.all(24),
      borderWidth: borderWidth,
      borderRadius: BorderRadius.circular(r + borderWidth),
      animate: animateBorder,
      child: child,
    );
    return expand ? SizedBox.expand(child: box) : box;
  }
}
