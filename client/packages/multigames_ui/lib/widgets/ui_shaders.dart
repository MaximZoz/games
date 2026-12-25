import 'dart:ui' as ui;

import 'package:flutter/material.dart';

import '../motion/app_motion.dart';
import '../theme/app_theme.dart';

/// Загруженные фрагментные шейдеры интерфейса.
///
/// Пока программа не пришла, виджет рисует запасной градиент без GPU-эффекта.
class UiShaders {
  UiShaders._();

  static ui.FragmentProgram? sheen;
  static ui.FragmentProgram? glow;
  static ui.FragmentProgram? grain;

  static bool get ready => sheen != null && glow != null && grain != null;

  static Future<void> load() async {
    sheen ??= await _load('packages/multigames_ui/shaders/button_sheen.frag');
    glow ??= await _load('packages/multigames_ui/shaders/accent_glow.frag');
    grain ??= await _load('packages/multigames_ui/shaders/table_grain.frag');
  }

  static Future<ui.FragmentProgram?> _load(String asset) async {
    try {
      return await ui.FragmentProgram.fromAsset(asset);
    } catch (_) {
      return null;
    }
  }

  @visibleForTesting
  static void debugReset() {
    sheen = null;
    glow = null;
    grain = null;
  }
}

bool uiShadersInWidgetTest() {
  try {
    return WidgetsBinding.instance.runtimeType
        .toString()
        .contains('TestWidgetsFlutterBinding');
  } catch (_) {
    return true;
  }
}

/// Блик по кнопке. В тёмной теме свет не белый, а цвет акцента.
class ButtonSheen extends StatefulWidget {
  const ButtonSheen({
    super.key,
    required this.child,
    this.borderRadius,
    this.enabled = true,
  });

  final Widget child;
  final BorderRadius? borderRadius;
  final bool enabled;

  @override
  State<ButtonSheen> createState() => _ButtonSheenState();
}

class _ButtonSheenState extends State<ButtonSheen>
    with SingleTickerProviderStateMixin {
  AnimationController? _controller;

  @override
  void initState() {
    super.initState();
    if (!uiShadersInWidgetTest()) {
      _controller = AnimationController(
        vsync: this,
        duration: const Duration(milliseconds: 2400),
      )..repeat();
    }
  }

  @override
  void dispose() {
    _controller?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    dependOnAppTheme(context);
    if (!widget.enabled ||
        AppMotion.reduce(context) ||
        AppGraphicsBinding.simplified) {
      return widget.child;
    }
    final radius =
        widget.borderRadius ?? BorderRadius.circular(AppRadius.button);
    final dark = AppThemeBinding.current.brightness == Brightness.dark;
    final controller = _controller;
    final overlay = controller == null || UiShaders.sheen == null
        ? _FallbackSheen(dark: dark)
        : AnimatedBuilder(
            animation: controller,
            builder: (context, _) => CustomPaint(
              painter: _ShaderFillPainter(
                kind: _ShaderKind.sheen,
                program: UiShaders.sheen!,
                time: controller.value,
                dark: dark,
                tint: AppColors.accentStart,
              ),
            ),
          );
    return ClipRRect(
      borderRadius: radius,
      child: Stack(
        fit: StackFit.passthrough,
        children: [
          widget.child,
          Positioned.fill(child: IgnorePointer(child: overlay)),
        ],
      ),
    );
  }
}

class _FallbackSheen extends StatelessWidget {
  const _FallbackSheen({required this.dark});

  final bool dark;

  @override
  Widget build(BuildContext context) {
    final tint = (dark ? AppColors.accentEnd : AppColors.accentStart)
        .withValues(alpha: dark ? 0.12 : 0.10);
    return DecoratedBox(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            tint.withValues(alpha: 0),
            tint,
            tint.withValues(alpha: 0),
          ],
          stops: const [0.28, 0.5, 0.72],
        ),
      ),
    );
  }
}

/// Мягкое свечение акцента вокруг выбранного элемента.
class AccentGlow extends StatefulWidget {
  const AccentGlow({
    super.key,
    required this.child,
    this.enabled = true,
  });

  final Widget child;
  final bool enabled;

  @override
  State<AccentGlow> createState() => _AccentGlowState();
}

class _AccentGlowState extends State<AccentGlow>
    with SingleTickerProviderStateMixin {
  AnimationController? _controller;

  @override
  void initState() {
    super.initState();
    if (!uiShadersInWidgetTest()) {
      _controller = AnimationController(
        vsync: this,
        duration: const Duration(milliseconds: 1800),
      )..repeat();
    }
  }

  @override
  void dispose() {
    _controller?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    dependOnAppTheme(context);
    if (!widget.enabled ||
        AppMotion.reduce(context) ||
        AppGraphicsBinding.simplified) {
      return widget.child;
    }
    final dark = AppThemeBinding.current.brightness == Brightness.dark;
    final controller = _controller;
    final glow = controller == null || UiShaders.glow == null
        ? DecoratedBox(
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(AppRadius.card),
              color:
                  AppColors.accentStart.withValues(alpha: dark ? 0.16 : 0.22),
            ),
          )
        : AnimatedBuilder(
            animation: controller,
            builder: (context, _) => CustomPaint(
              painter: _ShaderFillPainter(
                kind: _ShaderKind.glow,
                program: UiShaders.glow!,
                time: controller.value,
                dark: dark,
                tint: AppColors.accentStart,
              ),
            ),
          );
    return Stack(
      alignment: Alignment.center,
      children: [
        Positioned.fill(child: IgnorePointer(child: glow)),
        widget.child,
      ],
    );
  }
}

/// Лёгкий шум и полосы на фоне игрового стола. Без размытия на весь экран.
class TableGrain extends StatelessWidget {
  const TableGrain({
    super.key,
    required this.child,
    this.borderRadius,
  });

  final Widget child;
  final BorderRadius? borderRadius;

  @override
  Widget build(BuildContext context) {
    dependOnAppTheme(context);
    final dark = AppThemeBinding.current.brightness == Brightness.dark;
    final radius = borderRadius ?? BorderRadius.zero;
    final overlay = UiShaders.grain == null
        ? CustomPaint(painter: _FallbackGrainPainter(dark: dark))
        : CustomPaint(
            painter: _ShaderFillPainter(
              kind: _ShaderKind.grain,
              program: UiShaders.grain!,
              time: 0,
              dark: dark,
              tint: AppColors.accentStart,
            ),
          );
    return ClipRRect(
      borderRadius: radius,
      child: Stack(
        fit: StackFit.passthrough,
        children: [
          child,
          Positioned.fill(child: IgnorePointer(child: overlay)),
        ],
      ),
    );
  }
}

enum _ShaderKind { sheen, glow, grain }

class _ShaderFillPainter extends CustomPainter {
  _ShaderFillPainter({
    required this.kind,
    required this.program,
    required this.time,
    required this.dark,
    required this.tint,
  });

  final _ShaderKind kind;
  final ui.FragmentProgram program;
  final double time;
  final bool dark;
  final Color tint;

  @override
  void paint(Canvas canvas, Size size) {
    final shader = program.fragmentShader();
    shader.setFloat(0, size.width);
    shader.setFloat(1, size.height);
    var i = 2;
    if (kind != _ShaderKind.grain) {
      shader.setFloat(i++, time);
    }
    shader.setFloat(i++, dark ? 1 : 0);
    shader.setFloat(i++, tint.r);
    shader.setFloat(i++, tint.g);
    shader.setFloat(i++, tint.b);
    shader.setFloat(i, tint.a);
    canvas.drawRect(Offset.zero & size, Paint()..shader = shader);
  }

  @override
  bool shouldRepaint(covariant _ShaderFillPainter old) =>
      old.time != time || old.dark != dark || old.tint != tint;
}

class _FallbackGrainPainter extends CustomPainter {
  _FallbackGrainPainter({required this.dark});

  final bool dark;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = (dark ? AppColors.accentEnd : AppColors.accentStart)
          .withValues(alpha: dark ? 0.05 : 0.04)
      ..strokeWidth = 1;
    const step = 7.0;
    for (var x = -size.height; x < size.width; x += step) {
      canvas.drawLine(
          Offset(x, 0), Offset(x + size.height, size.height), paint);
    }
  }

  @override
  bool shouldRepaint(covariant _FallbackGrainPainter old) => old.dark != dark;
}
