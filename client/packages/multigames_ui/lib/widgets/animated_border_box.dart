import 'package:flutter/material.dart';

import '../theme/app_theme.dart';

/// Контейнер с анимированной градиентной рамкой (белый фон внутри).
class AnimatedBorderBox extends StatefulWidget {
  const AnimatedBorderBox({
    super.key,
    required this.child,
    this.padding,
    this.margin,
    this.borderWidth = 2,
    this.borderRadius,
    this.animateBorder = false,
    this.expand = false,
  });

  final Widget child;
  final EdgeInsetsGeometry? padding;
  final EdgeInsetsGeometry? margin;
  final double borderWidth;
  final double? borderRadius;
  /// Включает циклическую анимацию градиентной рамки.
  final bool animateBorder;
  /// Растянуть карточку на всю доступную ширину/высоту родителя.
  final bool expand;

  @override
  State<AnimatedBorderBox> createState() => _AnimatedBorderBoxState();
}

class _AnimatedBorderBoxState extends State<AnimatedBorderBox>
    with SingleTickerProviderStateMixin {
  AnimationController? _controller;
  Animation<double>? _animation;

  static const _staticGradientStop = 0.22;

  @override
  void initState() {
    super.initState();
    _syncAnimation();
  }

  @override
  void didUpdateWidget(covariant AnimatedBorderBox oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.animateBorder != widget.animateBorder) {
      _syncAnimation();
    }
  }

  void _syncAnimation() {
    // Анимация рамки отключена — без «перелива» градиента.
    _controller?.dispose();
    _controller = null;
    _animation = null;
  }

  Widget _buildContainer(Gradient gradient, double r) {
    return Container(
      width: widget.expand ? double.infinity : null,
      height: widget.expand ? double.infinity : null,
      padding: EdgeInsets.all(widget.borderWidth),
      decoration: BoxDecoration(
        gradient: gradient,
        borderRadius: BorderRadius.circular(r + widget.borderWidth),
      ),
      child: Container(
        width: widget.expand ? double.infinity : null,
        height: widget.expand ? double.infinity : null,
        padding: widget.padding ?? const EdgeInsets.all(24),
        decoration: BoxDecoration(
          color: AppColors.surfaceCard,
          borderRadius: BorderRadius.circular(r),
        ),
        child: widget.child,
      ),
    );
  }

  @override
  void dispose() {
    _controller?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    dependOnAppTheme(context);
    final r = widget.borderRadius ?? AppRadius.card;
    final staticGradient = AppGradients.borderAt(_staticGradientStop);
    final animated = widget.animateBorder && _animation != null;
    return Container(
      margin: widget.margin,
      child: animated
          ? AnimatedBuilder(
              animation: _animation!,
              builder: (context, _) =>
                  _buildContainer(AppGradients.borderAt(_animation!.value), r),
            )
          : _buildContainer(staticGradient, r),
    );
  }
}
