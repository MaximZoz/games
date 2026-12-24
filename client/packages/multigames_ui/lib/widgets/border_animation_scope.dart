import 'package:flutter/material.dart';

/// Общий ход градиентных рамок: один тикер на всё приложение.
class BorderAnimationScope extends StatefulWidget {
  const BorderAnimationScope({
    super.key,
    required this.child,
    this.duration = const Duration(seconds: 8),
  });

  final Widget child;
  final Duration duration;

  /// Текущее значение 0..1. Нет предка — рамка стоит на месте.
  static Animation<double>? of(BuildContext context) {
    return _InheritedBorderAnimation.maybeOf(context)?.animation;
  }

  @override
  State<BorderAnimationScope> createState() => _BorderAnimationScopeState();
}

/// В widget-тестах рамки стоят, иначе [WidgetTester.pumpAndSettle] не остановится.
@visibleForTesting
bool debugForceBorderAnimation = false;

bool borderAnimationInWidgetTest() {
  try {
    return WidgetsBinding.instance.runtimeType
        .toString()
        .contains('TestWidgetsFlutterBinding');
  } catch (_) {
    return true;
  }
}

bool borderAnimationEnabled() {
  if (debugForceBorderAnimation) return true;
  return !borderAnimationInWidgetTest();
}

class _BorderAnimationScopeState extends State<BorderAnimationScope>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _animation;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: widget.duration,
    );
    _animation = CurvedAnimation(parent: _controller, curve: Curves.linear);
    if (borderAnimationEnabled()) {
      _controller.repeat();
    }
  }

  @override
  void didUpdateWidget(covariant BorderAnimationScope oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.duration != widget.duration) {
      _controller.duration = widget.duration;
    }
    if (borderAnimationEnabled()) {
      if (!_controller.isAnimating) _controller.repeat();
    } else if (_controller.isAnimating) {
      _controller.stop();
      _controller.value = 0;
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return _InheritedBorderAnimation(
      animation: _animation,
      child: widget.child,
    );
  }
}

class _InheritedBorderAnimation extends InheritedWidget {
  const _InheritedBorderAnimation({
    required this.animation,
    required super.child,
  });

  final Animation<double> animation;

  static _InheritedBorderAnimation? maybeOf(BuildContext context) {
    return context
        .dependOnInheritedWidgetOfExactType<_InheritedBorderAnimation>();
  }

  @override
  bool updateShouldNotify(_InheritedBorderAnimation oldWidget) {
    return animation != oldWidget.animation;
  }
}
