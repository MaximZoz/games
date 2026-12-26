import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';
import 'package:multigames_client/ui/app_theme.dart';

/// Полупрозрачная зона UI: передний сезонный слой рисует снежинки с контрастом
/// и увеличением на кнопках.
@immutable
class SeasonalGlassRegion {
  const SeasonalGlassRegion({
    required this.rect,
    required this.fillColor,
    this.magnify = false,
  });

  final Rect rect;
  final Color fillColor;
  final bool magnify;
}

class SeasonalGlassScope extends InheritedNotifier<SeasonalGlassScopeData> {
  const SeasonalGlassScope({
    super.key,
    required SeasonalGlassScopeData notifier,
    required super.child,
  }) : super(notifier: notifier);

  static SeasonalGlassScopeData of(BuildContext context) {
    return context
            .dependOnInheritedWidgetOfExactType<SeasonalGlassScope>()
            ?.notifier ??
        SeasonalGlassScopeData.shared;
  }
}

class SeasonalGlassScopeData extends ChangeNotifier {
  SeasonalGlassScopeData._();

  static final SeasonalGlassScopeData shared = SeasonalGlassScopeData._();

  factory SeasonalGlassScopeData() => SeasonalGlassScopeData._();

  final Map<int, SeasonalGlassRegion> _regions = {};
  int _nextId = 0;
  int _generation = 0;
  bool _disposed = false;

  int get generation => _generation;

  @override
  void dispose() {
    _disposed = true;
    super.dispose();
  }

  List<SeasonalGlassRegion> get regions => List.unmodifiable(_regions.values);

  int registerReporter() => _nextId++;

  void updateRegion(int id, SeasonalGlassRegion? region) {
    if (region == null) {
      if (_regions.remove(id) != null) {
        _generation++;
        _notify();
      }
      return;
    }
    final prev = _regions[id];
    if (prev != null &&
        prev.rect == region.rect &&
        prev.magnify == region.magnify &&
        prev.fillColor == region.fillColor) {
      return;
    }
    _regions[id] = region;
    _generation++;
    _notify();
  }

  void removeReporter(int id) {
    if (_regions.remove(id) != null) {
      _generation++;
      _notify();
    }
  }

  /// Во время unmount дерево locked — уведомление только после кадра.
  void _notify() {
    if (_disposed) return;
    final phase = SchedulerBinding.instance.schedulerPhase;
    if (phase == SchedulerPhase.idle ||
        phase == SchedulerPhase.postFrameCallbacks) {
      notifyListeners();
      return;
    }
    SchedulerBinding.instance.addPostFrameCallback((_) {
      if (!_disposed) notifyListeners();
    });
  }
}

/// Регистрирует прямоугольник виджета в [SeasonalGlassScope].
class SeasonalGlassReporter extends StatefulWidget {
  const SeasonalGlassReporter({
    super.key,
    required this.child,
    this.magnify = false,
    this.fillColor,
  });

  final Widget child;
  final bool magnify;
  final Color? fillColor;

  @override
  State<SeasonalGlassReporter> createState() => _SeasonalGlassReporterState();
}

class _SeasonalGlassReporterState extends State<SeasonalGlassReporter> {
  final _key = GlobalKey();
  int? _reporterId;
  SeasonalGlassScopeData? _scope;

  @override
  void dispose() {
    final id = _reporterId;
    final scope = _scope;
    if (id != null && scope != null) {
      scope.removeReporter(id);
    }
    super.dispose();
  }

  void _scheduleReport() {
    SchedulerBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      _report();
    });
  }

  void _report() {
    final scope = SeasonalGlassScope.of(context);
    _scope ??= scope;
    _reporterId ??= scope.registerReporter();
    final id = _reporterId!;
    final box = _key.currentContext?.findRenderObject() as RenderBox?;
    if (box == null || !box.hasSize || !box.attached) {
      scope.updateRegion(id, null);
      return;
    }
    final offset = box.localToGlobal(Offset.zero);
    final rect = offset & box.size;
    final fill = widget.fillColor ??
        (widget.magnify
            ? AppColors.buttonFillTranslucent
            : AppColors.surfaceCardTranslucent);
    scope.updateRegion(
      id,
      SeasonalGlassRegion(
        rect: rect,
        fillColor: fill,
        magnify: widget.magnify,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    if (!AppGraphicsBinding.seasonalGlass) {
      final id = _reporterId;
      final scope = _scope;
      if (id != null && scope != null) {
        scope.removeReporter(id);
        _reporterId = null;
      }
      return widget.child;
    }
    _scheduleReport();
    return KeyedSubtree(key: _key, child: widget.child);
  }
}
