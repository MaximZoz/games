import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:multigames_client/core/settings_provider.dart';
import 'package:multigames_client/season/season_calendar.dart';
import 'package:multigames_client/ui/app_theme.dart';
import 'package:multigames_ui/motion/app_motion.dart';

/// Спокойный сезонный слой поверх градиента: снег, лепестки, блики, листья.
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
    final season = SeasonCalendar.seasonIdForMonth(
      SeasonCalendar.utcNow().month,
    );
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
    if (size.isEmpty) return;
    const count = 12;
    final neon = palette.id == AppThemeId.neon;
    final baseAlpha =
        neon ? 0.14 : (palette.brightness == Brightness.dark ? 0.22 : 0.34);
    for (var i = 0; i < count; i++) {
      final seed = (i + 1) * 0.137;
      final drift = (t + seed) % 1.0;
      // Золотое сечение равномерно разносит частицы по ширине.
      final x = ((i * 0.6180339887) % 1.0) * size.width +
          math.sin((t + seed) * math.pi * 2) * 18;
      final y = drift * (size.height + 40) - 20;
      final onCard = (y / size.height) > 0.22 && (y / size.height) < 0.92;
      final tone = onCard
          ? (palette.brightness == Brightness.dark
              ? palette.accentEnd
              : palette.textPrimary)
          : _particleColor(i);
      final color = tone.withValues(alpha: baseAlpha * (onCard ? 1.15 : 1.0));
      switch (season) {
        case 'winter':
          _drawSnow(canvas, Offset(x, y), 3.4 + (i % 3), color);
          break;
        case 'spring':
          _drawPetal(
              canvas, Offset(x, y), 5 + (i % 3).toDouble(), color, t + seed);
          break;
        case 'summer':
          _drawGlow(canvas, Offset(x, (0.15 + (i % 5) * 0.16) * size.height),
              18 + i.toDouble(), color);
          break;
        default:
          _drawLeaf(
              canvas, Offset(x, y), 7 + (i % 3).toDouble(), color, t + seed);
      }
    }
  }

  Color _particleColor(int i) {
    switch (season) {
      case 'winter':
        return palette.brightness == Brightness.light
            ? palette.textSecondary
            : palette.textPrimary;
      case 'spring':
        return i.isEven ? palette.accentEnd : palette.success;
      case 'summer':
        return palette.accentStart;
      default:
        return i.isEven ? palette.danger : palette.accentEnd;
    }
  }

  void _drawSnow(Canvas canvas, Offset c, double r, Color color) {
    final stroke = Paint()
      ..color = color.withValues(alpha: (color.a * 1.35).clamp(0.0, 1.0))
      ..style = PaintingStyle.stroke
      ..strokeWidth = (r * 0.22).clamp(0.6, 1.4)
      ..strokeCap = StrokeCap.round;
    final fill = Paint()..color = color.withValues(alpha: color.a * 0.88);
    canvas.drawCircle(c, r * 0.22, fill);
    final arm = r * 0.95;
    for (var i = 0; i < 6; i++) {
      final angle = i * math.pi / 3;
      final end = Offset(
        c.dx + math.cos(angle) * arm,
        c.dy + math.sin(angle) * arm,
      );
      canvas.drawLine(c, end, stroke);
      final fork = arm * 0.38;
      final base = Offset(
        c.dx + math.cos(angle) * arm * 0.55,
        c.dy + math.sin(angle) * arm * 0.55,
      );
      canvas.drawLine(
        base,
        Offset(
          base.dx + math.cos(angle + 0.55) * fork,
          base.dy + math.sin(angle + 0.55) * fork,
        ),
        stroke,
      );
      canvas.drawLine(
        base,
        Offset(
          base.dx + math.cos(angle - 0.55) * fork,
          base.dy + math.sin(angle - 0.55) * fork,
        ),
        stroke,
      );
    }
  }

  void _drawPetal(
      Canvas canvas, Offset c, double r, Color color, double phase) {
    canvas.save();
    canvas.translate(c.dx, c.dy);
    canvas.rotate(phase * math.pi);
    final paint = Paint()..color = color;
    canvas.drawOval(
        Rect.fromCenter(center: Offset.zero, width: r, height: r * 1.6), paint);
    canvas.restore();
  }

  void _drawGlow(Canvas canvas, Offset c, double r, Color color) {
    final rect = Rect.fromCircle(center: c, radius: r);
    final paint = Paint()
      ..shader = RadialGradient(
        colors: [color, color.withValues(alpha: 0)],
      ).createShader(rect);
    canvas.drawCircle(c, r, paint);
  }

  void _drawLeaf(Canvas canvas, Offset c, double r, Color color, double phase) {
    canvas.save();
    canvas.translate(c.dx, c.dy);
    canvas.rotate(phase * math.pi * 1.4);
    final path = Path()
      ..moveTo(0, -r)
      ..quadraticBezierTo(r, 0, 0, r)
      ..quadraticBezierTo(-r, 0, 0, -r);
    canvas.drawPath(path, Paint()..color = color);
    canvas.restore();
  }

  @override
  bool shouldRepaint(covariant _SeasonPainter oldDelegate) =>
      oldDelegate.t != t ||
      oldDelegate.season != season ||
      oldDelegate.palette.id != palette.id;
}
