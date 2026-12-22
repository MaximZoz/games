import 'package:flutter/material.dart';
import 'package:multigames_client/core/ui_feedback.dart';
import 'package:multigames_client/ui/app_theme.dart';
import 'package:rive/rive.dart';

/// Ключевые сцены: награда, победа, пустое состояние.
enum RiveSceneKind { reward, victory, empty }

/// Rive-сцена, которая отвечает на нажатие, а не только крутит idle.
class RiveScene extends StatefulWidget {
  const RiveScene({
    super.key,
    required this.kind,
    this.size = 96,
  });

  final RiveSceneKind kind;
  final double size;

  @override
  State<RiveScene> createState() => _RiveSceneState();
}

class _RiveSceneState extends State<RiveScene> {
  Artboard? _artboard;
  SimpleAnimation? _idle;
  SimpleAnimation? _react;
  bool _failed = false;

  String get _asset {
    switch (widget.kind) {
      case RiveSceneKind.reward:
        return 'assets/rive/reward.riv';
      case RiveSceneKind.victory:
        return 'assets/rive/victory.riv';
      case RiveSceneKind.empty:
        return 'assets/rive/empty.riv';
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

  Future<void> _load() async {
    try {
      final file = await RiveFile.asset(_asset);
      final artboard = file.mainArtboard.instance();
      final idle = SimpleAnimation('idle');
      artboard.addController(idle);
      if (!mounted) return;
      setState(() {
        _artboard = artboard;
        _idle = idle;
      });
    } catch (_) {
      if (mounted) setState(() => _failed = true);
    }
  }

  void _onTap() {
    UiFeedback.tap();
    final artboard = _artboard;
    if (artboard == null) return;
    final previous = _react;
    if (previous != null) {
      artboard.removeController(previous);
    }
    final react = SimpleAnimation('react');
    artboard.addController(react);
    _react = react;
    Future<void>.delayed(const Duration(milliseconds: 420), () {
      if (!mounted || _artboard == null) return;
      _artboard!.removeController(react);
      final idle = _idle;
      if (idle != null) {
        _artboard!.addController(idle);
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    dependOnAppTheme(context);
    final child = _failed || _artboard == null
        ? _FallbackScene(kind: widget.kind, size: widget.size)
        : SizedBox(
            width: widget.size,
            height: widget.size,
            child: Rive(artboard: _artboard!, fit: BoxFit.contain),
          );
    return GestureDetector(
      onTap: _onTap,
      behavior: HitTestBehavior.opaque,
      child: child,
    );
  }
}

class _FallbackScene extends StatelessWidget {
  const _FallbackScene({required this.kind, required this.size});

  final RiveSceneKind kind;
  final double size;

  @override
  Widget build(BuildContext context) {
    final icon = switch (kind) {
      RiveSceneKind.reward => Icons.monetization_on_rounded,
      RiveSceneKind.victory => Icons.emoji_events_rounded,
      RiveSceneKind.empty => Icons.inbox_outlined,
    };
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: AppColors.accentSoft,
        borderRadius: BorderRadius.circular(AppRadius.card),
      ),
      alignment: Alignment.center,
      child: Icon(icon, size: size * 0.42, color: AppColors.accentStart),
    );
  }
}
