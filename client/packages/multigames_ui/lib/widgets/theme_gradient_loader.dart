import 'package:flutter/material.dart';

import '../theme/app_theme.dart';
import 'border_animation_scope.dart';

/// Градиентный индикатор ожидания: цвета темы переливаются, как у рамок.
class ThemeGradientLoader extends StatefulWidget {
  const ThemeGradientLoader({
    super.key,
    this.size = 42,
    this.strokeWidth = 3,
  });

  final double size;
  final double strokeWidth;

  @override
  State<ThemeGradientLoader> createState() => _ThemeGradientLoaderState();
}

class _ThemeGradientLoaderState extends State<ThemeGradientLoader>
    with SingleTickerProviderStateMixin {
  AnimationController? _own;
  Animation<double> _t = const AlwaysStoppedAnimation(0);

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final shared = BorderAnimationScope.of(context);
    if (shared != null) {
      _own?.dispose();
      _own = null;
      _t = shared;
    } else if (_own == null) {
      _own = AnimationController(
        vsync: this,
        duration: const Duration(seconds: 3),
      )..repeat();
      _t = _own!;
    }
  }

  @override
  void dispose() {
    _own?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    dependOnAppTheme(context);
    final colors = AppColors.shimmerColors;
    return AnimatedBuilder(
      animation: _t,
      builder: (context, _) {
        final phase = _t.value;
        final shifted = [
          for (var i = 0; i < colors.length; i++)
            Color.lerp(
              colors[i],
              colors[(i + 1) % colors.length],
              phase,
            )!,
        ];
        return ShaderMask(
          blendMode: BlendMode.srcIn,
          shaderCallback: (bounds) {
            return SweepGradient(
              colors: [...shifted, shifted.first],
              transform: GradientRotation(phase * 6.283185307179586),
            ).createShader(bounds);
          },
          child: SizedBox(
            width: widget.size,
            height: widget.size,
            child: CircularProgressIndicator(
              strokeWidth: widget.strokeWidth,
              color: AppColors.textPrimary,
            ),
          ),
        );
      },
    );
  }
}