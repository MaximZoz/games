import 'package:flutter/material.dart';
import 'package:multigames_client/core/ui_feedback.dart';
import 'package:multigames_client/ui/app_theme.dart';
import 'package:multigames_ui/motion/app_motion.dart';
import 'package:rive/rive.dart';

/// Облик питомца: Rive по классу, запасная фигурка если ассет ещё без стейт-машины.
class PetScene extends StatefulWidget {
  const PetScene({
    super.key,
    required this.appearance,
    required this.stage,
    required this.health,
    this.size = 168,
    this.interactive = true,
  });

  final String appearance;
  final String stage;
  final int health;
  final double size;

  /// На экране питомца фигурка отвечает на нажатие. В блоке профиля
  /// нажатие должно дойти до карточки и открыть экран.
  final bool interactive;

  @override
  State<PetScene> createState() => _PetSceneState();
}

class _PetSceneState extends State<PetScene> {
  Artboard? _artboard;
  StateMachineController? _machine;
  SimpleAnimation? _idle;
  bool _failed = false;

  String get _asset {
    switch (widget.appearance) {
      case 'smart':
        return 'assets/rive/pet_smart.riv';
      case 'cheerful':
        return 'assets/rive/pet_cheerful.riv';
      case 'cunning':
        return 'assets/rive/pet_cunning.riv';
      case 'bold':
        return 'assets/rive/pet_bold.riv';
      default:
        return 'assets/rive/pet_base.riv';
    }
  }

  bool get _inTest {
    try {
      return WidgetsBinding.instance.runtimeType
          .toString()
          .contains('TestWidgetsFlutterBinding');
    } catch (_) {
      return true;
    }
  }

  @override
  void initState() {
    super.initState();
    if (_inTest) {
      _failed = true;
      return;
    }
    _load();
  }

  @override
  void didUpdateWidget(covariant PetScene oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.appearance != widget.appearance && !_inTest) {
      _disposeArtboard();
      _failed = false;
      _load();
      return;
    }
    _applyInputs();
  }

  Future<void> _load() async {
    try {
      final file = await RiveFile.asset(_asset);
      final artboard = file.mainArtboard.instance();
      StateMachineController? machine;
      if (artboard.stateMachines.isNotEmpty) {
        machine = StateMachineController.fromArtboard(
          artboard,
          artboard.stateMachines.first.name,
        );
        if (machine != null) {
          artboard.addController(machine);
        }
      }
      SimpleAnimation? idle;
      if (machine == null) {
        idle = SimpleAnimation('idle');
        artboard.addController(idle);
      }
      if (!mounted) return;
      setState(() {
        _artboard = artboard;
        _machine = machine;
        _idle = idle;
      });
      _applyInputs();
    } catch (_) {
      if (mounted) setState(() => _failed = true);
    }
  }

  void _applyInputs() {
    final machine = _machine;
    if (machine == null) return;
    void setNum(String name, double value) {
      final input = machine.findInput<double>(name);
      if (input is SMINumber) input.value = value;
    }
    setNum('class', _classIndex(widget.appearance).toDouble());
    setNum('stage', _stageIndex(widget.stage).toDouble());
    setNum('health', widget.health.toDouble());
  }

  int _classIndex(String appearance) {
    switch (appearance) {
      case 'smart':
        return 1;
      case 'cheerful':
        return 2;
      case 'cunning':
        return 3;
      case 'bold':
        return 4;
      default:
        return 0;
    }
  }

  int _stageIndex(String stage) {
    switch (stage) {
      case 'adult':
        return 1;
      case 'wise':
        return 2;
      default:
        return 0;
    }
  }

  void _onTap() {
    UiFeedback.tap();
    final artboard = _artboard;
    if (artboard == null) return;
    final machine = _machine;
    if (machine != null) {
      final trigger = machine.findInput<bool>('react');
      if (trigger is SMITrigger) trigger.fire();
      return;
    }
    final previous = _idle;
    if (previous != null) {
      artboard.removeController(previous);
    }
    final react = SimpleAnimation('react');
    artboard.addController(react);
    Future<void>.delayed(const Duration(milliseconds: 420), () {
      if (!mounted || _artboard == null) return;
      _artboard!.removeController(react);
      final idle = SimpleAnimation('idle');
      _artboard!.addController(idle);
      _idle = idle;
    });
  }

  void _disposeArtboard() {
    _machine = null;
    _idle = null;
    _artboard = null;
  }

  @override
  void dispose() {
    _disposeArtboard();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    dependOnAppTheme(context);
    final reduce = AppMotion.reduce(context);
    final healthScale = 0.72 + (widget.health.clamp(0, 100) / 100) * 0.28;
    final stageScale = switch (widget.stage) {
      'wise' => 1.12,
      'adult' => 1.0,
      _ => 0.86,
    };
    final child = _failed || _artboard == null
        ? _PetFallback(
            appearance: widget.appearance,
            stage: widget.stage,
            health: widget.health,
            size: widget.size,
          )
        : SizedBox(
            width: widget.size,
            height: widget.size,
            child: Rive(
              artboard: _artboard!,
              fit: BoxFit.contain,
            ),
          );
    final scaled = Transform.scale(
      scale: healthScale * stageScale,
      child: child,
    );
    if (!widget.interactive) return scaled;
    return GestureDetector(
      onTap: reduce ? null : _onTap,
      behavior: HitTestBehavior.opaque,
      child: scaled,
    );
  }
}

class _PetFallback extends StatelessWidget {
  const _PetFallback({
    required this.appearance,
    required this.stage,
    required this.health,
    required this.size,
  });

  final String appearance;
  final String stage;
  final int health;
  final double size;

  @override
  Widget build(BuildContext context) {
    dependOnAppTheme(context);
    final weak = health < 40;
    return CustomPaint(
      size: Size.square(size),
      painter: _PetPainter(
        appearance: appearance,
        stage: stage,
        weak: weak,
        body: AppColors.accentStart,
        belly: AppColors.accentSoft,
        ink: AppColors.textPrimary,
        cheek: AppColors.danger,
      ),
    );
  }
}

class _PetPainter extends CustomPainter {
  _PetPainter({
    required this.appearance,
    required this.stage,
    required this.weak,
    required this.body,
    required this.belly,
    required this.ink,
    required this.cheek,
  });

  final String appearance;
  final String stage;
  final bool weak;
  final Color body;
  final Color belly;
  final Color ink;
  final Color cheek;

  @override
  void paint(Canvas canvas, Size size) {
    final cx = size.width / 2;
    final cy = size.height / 2 + (weak ? 8 : 0);
    final r = size.width * (stage == 'chick' ? 0.28 : 0.34);
    final bodyPaint = Paint()..color = body.withValues(alpha: weak ? 0.55 : 0.95);
    canvas.drawOval(
      Rect.fromCenter(center: Offset(cx, cy + 6), width: r * 2.1, height: r * 2),
      bodyPaint,
    );
    canvas.drawCircle(Offset(cx, cy - r * 0.55), r * 0.78, bodyPaint);
    canvas.drawOval(
      Rect.fromCenter(
        center: Offset(cx, cy + r * 0.25),
        width: r * 1.1,
        height: r * 0.9,
      ),
      Paint()..color = belly,
    );
    final eyeY = cy - r * 0.62;
    final eyePaint = Paint()..color = ink;
    canvas.drawCircle(Offset(cx - r * 0.28, eyeY), weak ? 2.2 : 3.4, eyePaint);
    canvas.drawCircle(Offset(cx + r * 0.28, eyeY), weak ? 2.2 : 3.4, eyePaint);
    canvas.drawCircle(
      Offset(cx - r * 0.42, cy - r * 0.38),
      3,
      Paint()..color = cheek.withValues(alpha: 0.45),
    );
    canvas.drawCircle(
      Offset(cx + r * 0.42, cy - r * 0.38),
      3,
      Paint()..color = cheek.withValues(alpha: 0.45),
    );
    _drawClassMark(canvas, Offset(cx, cy - r * 1.25), r);
  }

  void _drawClassMark(Canvas canvas, Offset c, double r) {
    final paint = Paint()
      ..color = ink
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.4;
    switch (appearance) {
      case 'smart':
        canvas.drawCircle(c, r * 0.22, paint);
        canvas.drawLine(c + Offset(r * 0.16, r * 0.16), c + Offset(r * 0.32, r * 0.34), paint);
      case 'cheerful':
        canvas.drawArc(
          Rect.fromCircle(center: c, radius: r * 0.22),
          0.2,
          2.6,
          false,
          paint,
        );
      case 'cunning':
        final path = Path()
          ..moveTo(c.dx - r * 0.22, c.dy)
          ..lineTo(c.dx, c.dy - r * 0.22)
          ..lineTo(c.dx + r * 0.22, c.dy)
          ..close();
        canvas.drawPath(path, paint);
      case 'bold':
        canvas.drawLine(c + Offset(0, r * 0.22), c + Offset(0, -r * 0.22), paint);
        canvas.drawLine(c + Offset(-r * 0.18, 0), c + Offset(r * 0.18, 0), paint);
      default:
        canvas.drawCircle(c, r * 0.12, Paint()..color = body);
    }
  }

  @override
  bool shouldRepaint(covariant _PetPainter oldDelegate) {
    return oldDelegate.appearance != appearance ||
        oldDelegate.stage != stage ||
        oldDelegate.weak != weak;
  }
}
