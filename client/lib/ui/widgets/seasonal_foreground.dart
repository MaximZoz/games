import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:multigames_client/core/settings_provider.dart';
import 'package:multigames_client/ui/app_theme.dart';
import 'package:multigames_client/ui/widgets/seasonal_glass_scope.dart';
import 'package:multigames_client/ui/widgets/seasonal_particles.dart';
import 'package:multigames_ui/motion/app_motion.dart';

/// Сезонные частицы поверх интерфейса (сквозь кнопки и карточки).
class SeasonalForegroundLayer extends ConsumerStatefulWidget {
  const SeasonalForegroundLayer({super.key});

  @override
  ConsumerState<SeasonalForegroundLayer> createState() =>
      _SeasonalForegroundLayerState();
}

class _SeasonalForegroundLayerState extends ConsumerState<SeasonalForegroundLayer>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 48),
    )..repeat();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    dependOnAppTheme(context);
    final enabled = ref.watch(seasonalBackgroundEffectsProvider);
    if (!enabled || AppMotion.reduce(context)) {
      return const SizedBox.expand();
    }
    final scope = SeasonalGlassScope.of(context);
    final season = SeasonalParticles.seasonForNow();
    final palette = AppThemeBinding.current;
    return SizedBox.expand(
      child: IgnorePointer(
        child: RepaintBoundary(
          child: AnimatedBuilder(
            animation: Listenable.merge([_controller, scope]),
            builder: (context, _) {
              return LayoutBuilder(
                builder: (context, constraints) {
                  final size =
                      Size(constraints.maxWidth, constraints.maxHeight);
                  return CustomPaint(
                    painter: _ForegroundPainter(
                      t: _controller.value,
                      season: season,
                      palette: palette,
                      glass: scope.regions,
                    ),
                    size: size,
                  );
                },
              );
            },
          ),
        ),
      ),
    );
  }
}

class _ForegroundPainter extends CustomPainter {
  _ForegroundPainter({
    required this.t,
    required this.season,
    required this.palette,
    required this.glass,
  });

  final double t;
  final String season;
  final AppPalette palette;
  final List<SeasonalGlassRegion> glass;

  @override
  void paint(Canvas canvas, Size size) {
    SeasonalParticles.paintSeason(
      canvas: canvas,
      size: size,
      t: t,
      season: season,
      palette: palette,
      baseAlpha: palette.id == AppThemeId.neon ? 0.2 : 0.26,
      glassRegions: glass,
      foreground: true,
    );
  }

  @override
  bool shouldRepaint(covariant _ForegroundPainter oldDelegate) =>
      oldDelegate.t != t ||
      oldDelegate.season != season ||
      oldDelegate.palette.id != palette.id ||
      oldDelegate.glass.length != glass.length;
}