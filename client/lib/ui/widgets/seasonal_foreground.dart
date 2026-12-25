import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:multigames_client/core/graphics_quality.dart';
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

class _SeasonalForegroundLayerState
    extends ConsumerState<SeasonalForegroundLayer>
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

/// Маршрут или диалог поверх [AppShell]: свой glass scope и передние снежинки.
class SeasonalOverlayHost extends StatefulWidget {
  const SeasonalOverlayHost({super.key, required this.child});

  final Widget child;

  @override
  State<SeasonalOverlayHost> createState() => _SeasonalOverlayHostState();
}

class _SeasonalOverlayHostState extends State<SeasonalOverlayHost> {
  final SeasonalGlassScopeData _glassScope = SeasonalGlassScopeData();

  @override
  Widget build(BuildContext context) {
    return SeasonalGlassScope(
      notifier: _glassScope,
      child: Stack(
        fit: StackFit.expand,
        children: [
          Positioned.fill(child: widget.child),
          const Positioned.fill(child: SeasonalForegroundLayer()),
        ],
      ),
    );
  }
}

/// `showDialog` с [SeasonalOverlayHost] — лупа на кнопках поверх оболочки.
Future<T?> showSeasonalDialog<T>({
  required BuildContext context,
  required WidgetBuilder builder,
  bool barrierDismissible = true,
  Color? barrierColor,
  bool useRootNavigator = true,
  RouteSettings? routeSettings,
  String? barrierLabel,
}) {
  return showDialog<T>(
    context: context,
    barrierDismissible: barrierDismissible,
    barrierColor: barrierColor,
    useRootNavigator: useRootNavigator,
    routeSettings: routeSettings,
    barrierLabel: barrierLabel,
    builder: (ctx) => SeasonalOverlayHost(child: builder(ctx)),
  );
}

/// `showGeneralDialog` с [SeasonalOverlayHost] (контекстные меню и т.п.).
Future<T?> showSeasonalGeneralDialog<T>({
  required BuildContext context,
  required RoutePageBuilder pageBuilder,
  bool barrierDismissible = false,
  String? barrierLabel,
  Color barrierColor = const Color(0x80000000),
  Duration transitionDuration = const Duration(milliseconds: 200),
  RouteTransitionsBuilder? transitionBuilder,
  bool useRootNavigator = true,
  RouteSettings? routeSettings,
  Offset? anchorPoint,
}) {
  return showGeneralDialog<T>(
    context: context,
    pageBuilder: (ctx, animation, secondaryAnimation) => SeasonalOverlayHost(
      child: pageBuilder(ctx, animation, secondaryAnimation),
    ),
    barrierDismissible: barrierDismissible,
    barrierLabel: barrierLabel,
    barrierColor: barrierColor,
    transitionDuration: transitionDuration,
    transitionBuilder: transitionBuilder,
    useRootNavigator: useRootNavigator,
    routeSettings: routeSettings,
    anchorPoint: anchorPoint,
  );
}
