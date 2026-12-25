import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:multigames_client/season/season_calendar.dart';
import 'package:multigames_client/ui/app_theme.dart';
import 'package:multigames_client/ui/widgets/seasonal_glass_scope.dart';

/// Общая математика и отрисовка сезонных частиц (фон и передний слой).
class SeasonalParticles {
  SeasonalParticles._();

  static const int backgroundCount = 28;
  static const int foregroundExtra = 10;

  static String seasonForNow() =>
      SeasonCalendar.seasonIdForMonth(SeasonCalendar.utcNow().month);

  static Offset position({
    required int index,
    required double t,
    required Size size,
    required int total,
  }) {
    final seed = (index + 1) * 0.137;
    final drift = (t + seed) % 1.0;
    final x = ((index * 0.6180339887) % 1.0) * size.width +
        math.sin((t + seed) * math.pi * 2) * 22;
    final y = drift * (size.height + 48) - 24;
    return Offset(x, y);
  }

  static void paintSeason({
    required Canvas canvas,
    required Size size,
    required double t,
    required String season,
    required AppPalette palette,
    required double baseAlpha,
    List<SeasonalGlassRegion> glassRegions = const [],
    bool foreground = false,
  }) {
    if (size.isEmpty) return;
    final neon = palette.id == AppThemeId.neon;
    final alpha =
        neon ? baseAlpha * 0.92 : (palette.brightness == Brightness.dark ? baseAlpha : baseAlpha * 1.08);
    final count = foreground ? foregroundExtra : backgroundCount;
    final offset = foreground ? backgroundCount : 0;
    for (var i = 0; i < count; i++) {
      final idx = offset + i;
      final center = position(index: idx, t: t, size: size, total: count + offset);
      final hit = _hitGlass(center, glassRegions);
      final onGlass = hit != null;
      final magnify = onGlass && hit.magnify;
      final tone = onGlass
          ? _contrastOn(hit.fillColor, palette)
          : _particleColor(season, idx, palette);
      final particleAlpha = alpha * (onGlass ? 1.22 : 1.0);
      final color = tone.withValues(alpha: particleAlpha.clamp(0.08, 0.55));
      final baseR = 3.6 + (idx % 4) * 0.55;
      final radius = magnify ? baseR * 1.85 : (onGlass ? baseR * 1.12 : baseR);
      switch (season) {
        case 'winter':
          drawSnowflake(canvas, center, radius, color, magnify: magnify);
          break;
        case 'spring':
          _drawPetal(canvas, center, 5 + (idx % 3), color, t + idx * 0.07);
          break;
        case 'summer':
          _drawGlow(
            canvas,
            Offset(center.dx, (0.12 + (idx % 7) * 0.12) * size.height),
            16 + idx.toDouble(),
            color,
          );
          break;
        default:
          _drawLeaf(canvas, center, 7 + (idx % 3), color, t + idx * 0.11);
      }
      if (foreground && onGlass) {
        drawSnowflake(
          canvas,
          center,
          radius * 0.92,
          color.withValues(alpha: (color.a * 1.15).clamp(0.0, 0.65)),
          magnify: magnify,
          strokeBoost: 1.1,
        );
      }
    }
  }

  static SeasonalGlassRegion? _hitGlass(
    Offset point,
    List<SeasonalGlassRegion> regions,
  ) {
    for (final r in regions) {
      if (r.rect.contains(point)) return r;
    }
    return null;
  }

  static Color _contrastOn(Color fill, AppPalette palette) {
    final lum = fill.computeLuminance();
    if (lum < 0.24) {
      return Color.lerp(palette.textPrimary, palette.accentEnd, 0.35)!;
    }
    if (lum > 0.72) {
      return Color.lerp(palette.textSecondary, palette.accentStart, 0.4)!;
    }
    return palette.brightness == Brightness.dark
        ? palette.accentEnd
        : palette.textPrimary;
  }

  static Color _particleColor(String season, int i, AppPalette palette) {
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

  static void drawSnowflake(
    Canvas canvas,
    Offset c,
    double r,
    Color color, {
    bool magnify = false,
    double strokeBoost = 1.0,
  }) {
    final stroke = Paint()
      ..color = color.withValues(alpha: (color.a * 1.25 * strokeBoost).clamp(0.0, 0.85))
      ..style = PaintingStyle.stroke
      ..strokeWidth = (r * 0.18 * strokeBoost).clamp(0.65, magnify ? 2.2 : 1.55)
      ..strokeCap = StrokeCap.round;
    final fill = Paint()..color = color.withValues(alpha: color.a * 0.92);
    canvas.drawCircle(c, r * 0.2, fill);
    final arm = r * 0.98;
    for (var i = 0; i < 6; i++) {
      final angle = i * math.pi / 3;
      final end = Offset(
        c.dx + math.cos(angle) * arm,
        c.dy + math.sin(angle) * arm,
      );
      canvas.drawLine(c, end, stroke);
      final fork = arm * 0.42;
      final base = Offset(
        c.dx + math.cos(angle) * arm * 0.52,
        c.dy + math.sin(angle) * arm * 0.52,
      );
      for (final sign in [-1.0, 1.0]) {
        canvas.drawLine(
          base,
          Offset(
            base.dx + math.cos(angle + sign * 0.62) * fork,
            base.dy + math.sin(angle + sign * 0.62) * fork,
          ),
          stroke,
        );
      }
      final tip = Offset(
        c.dx + math.cos(angle) * arm * 0.78,
        c.dy + math.sin(angle) * arm * 0.78,
      );
      canvas.drawLine(
        tip,
        Offset(
          tip.dx + math.cos(angle + math.pi / 2) * fork * 0.55,
          tip.dy + math.sin(angle + math.pi / 2) * fork * 0.55,
        ),
        stroke,
      );
    }
  }

  static void _drawPetal(Canvas canvas, Offset c, double r, Color color, double phase) {
    canvas.save();
    canvas.translate(c.dx, c.dy);
    canvas.rotate(phase * math.pi);
    final paint = Paint()..color = color;
    canvas.drawOval(
      Rect.fromCenter(center: Offset.zero, width: r, height: r * 1.6),
      paint,
    );
    canvas.restore();
  }

  static void _drawGlow(Canvas canvas, Offset c, double r, Color color) {
    final rect = Rect.fromCircle(center: c, radius: r);
    final paint = Paint()
      ..shader = RadialGradient(
        colors: [color, color.withValues(alpha: 0)],
      ).createShader(rect);
    canvas.drawCircle(c, r, paint);
  }

  static void _drawLeaf(Canvas canvas, Offset c, double r, Color color, double phase) {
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
}