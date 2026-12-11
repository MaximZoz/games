import 'package:flutter/material.dart';
import 'package:multigames_client/ui/mobile_toolbar_provider.dart';

/// Левый слот тулбара: иконка маршрута и монеты сменяют друг друга
/// кроссфейдом в одной точке, без вспышки чужой иконки.
class ShellToolbarSlot extends StatefulWidget {
  const ShellToolbarSlot({
    super.key,
    required this.token,
    required this.fallback,
    this.published,
  });

  /// [toolbarTokenCoins], [toolbarTokenEmpty] или ключ маршрута.
  final String token;

  /// То, что экран положил в [mobileToolbarLeadingProvider].
  final Widget? published;

  /// Монеты или пусто, когда маршрут не рисует свою кнопку.
  final Widget fallback;

  @override
  State<ShellToolbarSlot> createState() => ShellToolbarSlotState();
}

class ShellToolbarSlotState extends State<ShellToolbarSlot>
    with SingleTickerProviderStateMixin {
  final Map<String, Widget> _cache = {};
  late final AnimationController _controller;
  late String _token;
  late Widget _shown;
  Widget? _outgoing;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 220),
    )..addStatusListener((status) {
        if (status != AnimationStatus.completed || _outgoing == null) return;
        if (!mounted) return;
        setState(() => _outgoing = null);
      });
    _controller.value = 1;
    _token = widget.token;
    _shown = _resolve();
  }

  @override
  void didUpdateWidget(covariant ShellToolbarSlot oldWidget) {
    super.didUpdateWidget(oldWidget);
    final next = _resolve();
    if (widget.token != _token) {
      _outgoing = _shown;
      _token = widget.token;
      _shown = next;
      _controller.forward(from: 0);
      return;
    }
    _shown = next;
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Widget _resolve() {
    if (widget.token == toolbarTokenCoins ||
        widget.token == toolbarTokenEmpty) {
      return widget.fallback;
    }
    final published = widget.published;
    if (published is ToolbarChrome && published.routeKey == widget.token) {
      _cache[widget.token] = published;
      return published;
    }
    return _cache[widget.token] ?? const _ToolbarHold();
  }

  @override
  Widget build(BuildContext context) {
    final current = _shown;
    return AnimatedSize(
      duration: const Duration(milliseconds: 220),
      curve: Curves.easeOutCubic,
      alignment: Alignment.centerLeft,
      child: AnimatedBuilder(
        animation: _controller,
        builder: (context, _) {
          final outgoing = _outgoing;
          if (outgoing == null || _controller.value >= 1) {
            return current;
          }
          final t = _controller.value;
          return Stack(
            alignment: Alignment.centerLeft,
            clipBehavior: Clip.none,
            children: [
              IgnorePointer(
                child: Opacity(opacity: 1 - t, child: outgoing),
              ),
              Opacity(opacity: t, child: current),
            ],
          );
        },
      ),
    );
  }
}

class _ToolbarHold extends StatelessWidget {
  const _ToolbarHold();

  @override
  Widget build(BuildContext context) {
    return const SizedBox(width: 40, height: 40);
  }
}
