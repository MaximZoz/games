import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';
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
          final fadedOut = IgnorePointer(
            child: Opacity(opacity: 1 - t, child: outgoing),
          );
          final fadedIn = Opacity(opacity: t, child: current);
          return LayoutBuilder(
            builder: (context, constraints) {
              // Монеты и шапка комнаты уже в Flexible/Expanded.
              // Чаты и друзья — прямые дети Row: max width бесконечная,
              // а предыдущая иконка (скролл баланса или Expanded в шапке)
              // без предела роняет вёрстку. Слот остаётся ширины новой
              // кнопки, уходящую иконку мерим конечной шириной экрана.
              if (constraints.maxWidth.isFinite) {
                return Stack(
                  alignment: Alignment.centerLeft,
                  clipBehavior: Clip.hardEdge,
                  children: [fadedOut, fadedIn],
                );
              }
              final cap = MediaQuery.maybeOf(context)?.size.width ?? 800;
              return _OutgoingBoundedFade(
                outgoingMaxWidth: cap,
                children: [fadedIn, fadedOut],
              );
            },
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

/// Кроссфейд, когда родитель (`Row`) не даёт max width.
/// Ширина слота — у новой иконки. Предыдущая мерится в [outgoingMaxWidth].
class _OutgoingBoundedFade extends MultiChildRenderObjectWidget {
  const _OutgoingBoundedFade({
    required this.outgoingMaxWidth,
    required super.children,
  });

  final double outgoingMaxWidth;

  @override
  RenderObject createRenderObject(BuildContext context) {
    return _RenderOutgoingBoundedFade(outgoingMaxWidth: outgoingMaxWidth);
  }

  @override
  void updateRenderObject(
    BuildContext context,
    _RenderOutgoingBoundedFade renderObject,
  ) {
    renderObject.outgoingMaxWidth = outgoingMaxWidth;
  }
}

class _ToolbarFadeParentData extends ContainerBoxParentData<RenderBox> {}

class _RenderOutgoingBoundedFade extends RenderBox
    with
        ContainerRenderObjectMixin<RenderBox,
            ContainerBoxParentData<RenderBox>>,
        RenderBoxContainerDefaultsMixin<RenderBox,
            ContainerBoxParentData<RenderBox>> {
  _RenderOutgoingBoundedFade({required double outgoingMaxWidth})
      : _outgoingMaxWidth = outgoingMaxWidth;

  double _outgoingMaxWidth;

  double get outgoingMaxWidth => _outgoingMaxWidth;

  set outgoingMaxWidth(double value) {
    if (_outgoingMaxWidth == value) return;
    _outgoingMaxWidth = value;
    markNeedsLayout();
  }

  @override
  void setupParentData(RenderBox child) {
    if (child.parentData is! _ToolbarFadeParentData) {
      child.parentData = _ToolbarFadeParentData();
    }
  }

  RenderBox get _current => firstChild!;

  RenderBox get _outgoing => childAfter(firstChild!)!;

  static double _atLeast(double a, double b) => a >= b ? a : b;

  @override
  void performLayout() {
    final current = _current;
    current.layout(constraints, parentUsesSize: true);
    final double cap = _atLeast(
      constraints.maxWidth.isFinite ? constraints.maxWidth : _outgoingMaxWidth,
      current.size.width,
    );
    final double maxHeight = constraints.maxHeight.isFinite
        ? constraints.maxHeight
        : _atLeast(current.size.height, 1);
    _outgoing.layout(
      BoxConstraints(
        minWidth: 0,
        maxWidth: _atLeast(cap, 1),
        minHeight: 0,
        maxHeight: _atLeast(maxHeight, 1),
      ),
      parentUsesSize: true,
    );
    size = constraints.constrain(current.size);
  }

  @override
  void paint(PaintingContext context, Offset offset) {
    context.pushClipRect(needsCompositing, offset, Offset.zero & size,
        (canvas, offset) {
      canvas.paintChild(_outgoing, offset);
      canvas.paintChild(_current, offset);
    });
  }

  @override
  bool hitTestChildren(BoxHitTestResult result, {required Offset position}) {
    return _current.hitTest(result, position: position);
  }
}
