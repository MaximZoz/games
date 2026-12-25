import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:multigames_client/core/graphics_quality.dart';
import 'package:multigames_client/ui/app_theme.dart';
import 'package:multigames_client/ui/widgets/seasonal_particles.dart';
import 'package:multigames_ui/motion/app_motion.dart';

/// Спокойный сезонный слой за контентом: снег, лепестки, блики, листья.
class SeasonalBackgroundLayer extends ConsumerStatefulWidget {
  const SeasonalBackgroundLayer({super.key});

  @override
  ConsumerState<SeasonalBackgroundLayer> createState() =>
      _SeasonalBackgroundLayerState();
}

class _SeasonalBackgroundLayerState
    extends ConsumerState<SeasonalBackgroundLayer>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 48),
    );
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    dependOnAppTheme(context);
    final enabled = watchSeasonalLayersEnabled(ref, context);
    if (!enabled || AppMotion.reduce(context)) {
      if (_controller.isAnimating) _controller.stop();
      return const SizedBox.expand();
    }
    if (!_controller.isAnimating) _controller.repeat();
    final season = SeasonalParticles.seasonForNow();
    return SizedBox.expand(
      child: IgnorePointer(
        child: RepaintBoundary(
          child: LayoutBuilder(
            builder: (context, constraints) {
              final size = Size(constraints.maxWidth, constraints.maxHeight);
              return AnimatedBuilder(
                animation: _controller,
                builder: (context, _) => CustomPaint(
                  painter: _SeasonPainter(
                    t: _controller.value,
                    season: season,
                    palette: AppThemeBinding.current,
                  ),
                  size: size,
                ),
              );
            },
          ),
        ),
      ),
    );
  }
}

class _SeasonPainter extends CustomPainter {
  _SeasonPainter({
    required this.t,
    required this.season,
    required this.palette,
  });

  final double t;
  final String season;
  final AppPalette palette;

  @override
  void paint(Canvas canvas, Size size) {
    final neon = palette.id == AppThemeId.neon;
    final baseAlpha =
        neon ? 0.16 : (palette.brightness == Brightness.dark ? 0.24 : 0.36);
    SeasonalParticles.paintSeason(
      canvas: canvas,
      size: size,
      t: t,
      season: season,
      palette: palette,
      baseAlpha: baseAlpha,
    );
  }

  @override
  bool shouldRepaint(covariant _SeasonPainter oldDelegate) =>
      oldDelegate.t != t ||
      oldDelegate.season != season ||
      oldDelegate.palette.id != palette.id;
}
