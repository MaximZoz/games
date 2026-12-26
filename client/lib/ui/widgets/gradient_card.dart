import 'package:flutter/material.dart';
import 'package:multigames_client/core/gamepad/gamepad_focus_block.dart';
import 'package:multigames_ui/widgets/gradient_border.dart';

import '../app_theme.dart';
import 'seasonal_glass_scope.dart';

/// Карточка с градиентной рамкой: цвета темы едут по контуру.
class GradientCard extends StatefulWidget {
  const GradientCard({
    super.key,
    required this.child,
    this.padding,
    this.margin,
    this.borderWidth = 2,
    this.borderOpacity = 1,
    this.animate = true,
    this.animateBorder = true,
    this.opaque = false,
  });

  final Widget child;
  final EdgeInsetsGeometry? padding;
  final EdgeInsetsGeometry? margin;
  final double borderWidth;

  /// 0 — рамка невидима (splash рисует её стрелками), 1 — обычный вид.
  final double borderOpacity;
  final bool animate;

  /// Циклическая анимация рамки.
  final bool animateBorder;

  /// Непрозрачная заливка для окон поверх экрана. Карточки списка остаются лёгкими.
  final bool opaque;

  @override
  State<GradientCard> createState() => _GradientCardState();
}

class _GradientCardState extends State<GradientCard>
    with SingleTickerProviderStateMixin {
  late AnimationController _appearController;
  late Animation<double> _scale;
  late Animation<double> _opacity;

  @override
  void initState() {
    super.initState();
    _appearController = AnimationController(
      vsync: this,
      duration: AppDurations.medium,
    );
    _scale = Tween<double>(begin: 0.96, end: 1).animate(
      CurvedAnimation(parent: _appearController, curve: Curves.easeOutCubic),
    );
    _opacity = Tween<double>(begin: 0, end: 1).animate(
      CurvedAnimation(parent: _appearController, curve: Curves.easeOut),
    );
    if (widget.animate) _appearController.forward();
  }

  @override
  void dispose() {
    _appearController.dispose();
    super.dispose();
  }

  Widget _buildCard() {
    final hideFrame = GamepadFocusBlock.watchOf(context)?.highlighted ?? false;
    final borderOpacity =
        hideFrame ? 0.0 : widget.borderOpacity.clamp(0.0, 1.0);
    return GradientBorder(
      borderWidth: widget.borderWidth,
      borderRadius: BorderRadius.circular(AppRadius.card + widget.borderWidth),
      animate: widget.animateBorder,
      opacity: borderOpacity,
      padding: widget.padding ?? const EdgeInsets.all(24),
      color: widget.opaque ? AppColors.surfaceCardOpaque : null,
      child: widget.child,
    );
  }

  @override
  Widget build(BuildContext context) {
    dependOnAppTheme(context);
    final card = SeasonalGlassReporter(child: _buildCard());
    if (!widget.animate) {
      return widget.margin != null
          ? Container(margin: widget.margin, child: card)
          : card;
    }
    final animated = AnimatedBuilder(
      animation: _appearController,
      builder: (context, _) => Opacity(
        opacity: _opacity.value,
        child: Transform.scale(scale: _scale.value, child: card),
      ),
    );
    return widget.margin != null
        ? Container(margin: widget.margin, child: animated)
        : animated;
  }
}
