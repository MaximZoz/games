import 'package:flutter/material.dart';
import 'package:multigames_client/games/nardy/nardy_board_layout.dart';
import 'package:multigames_client/games/nardy/nardy_checker_tracker.dart';
import 'package:multigames_client/games/nardy/nardy_engine.dart';
import 'package:multigames_client/games/nardy/nardy_repository.dart';
import 'package:multigames_client/ui/app_theme.dart';
import 'package:multigames_game_kit/multigames_game_kit.dart';

const Color _kBoardBg = GamePalette.feltDeep;
const Color _kBoardFrame = GamePalette.feltFrame;
const Color _kPointLight = GamePalette.feltStripeLight;
const Color _kPointDark = GamePalette.feltStripeDark;
const Color _kHomeTint = GamePalette.pieceBackEnd;

/// Свои шашки — светлые, чужие — тёплые янтарные: на тёмной доске
/// прежний почти чёрный цвет соперника сливался с пунктами.
const Color _kMyChecker = GamePalette.sideLight;
const Color _kMyCheckerEdge = GamePalette.sideLightEdge;
const Color _kOppChecker = GamePalette.amber;
const Color _kOppCheckerEdge = GamePalette.amberDeep;

const Color _kSelected = GamePalette.go;
const Color _kTarget = GamePalette.go;
const Color _kCursor = GamePalette.focus;

/// Куда вернётся шашка при отмене хода.
const Color _kUndoTarget = GamePalette.amberSoft;

/// Доска нард глазами игрока с плавным переездом шашек.
class NardyBoard extends StatefulWidget {
  const NardyBoard({
    super.key,
    required this.game,
    required this.tracker,
    required this.selectedTrack,
    required this.targetTracks,
    required this.canBearOff,
    required this.undoTracks,
    required this.onTrackTap,
    required this.onBarTap,
    required this.onBearOffTap,
    required this.canDragFrom,
    required this.onDragStart,
    required this.onDragEnd,
    this.dragCancel,
    this.cursorTrack,
    this.homeOnRight = false,
    this.highlightBar = false,
  });

  final NardyGameView game;
  final NardyCheckerTracker tracker;

  /// Моя шашка сбита и стоит на баре в мой ход — подсветить бар, чтобы было
  /// понятно, что сначала надо ввести её в игру.
  final bool highlightBar;

  /// Выбранный пункт дорожки или [nardyBarTrack]; `null` — ничего не выбрано.
  final int? selectedTrack;

  /// Пункты, куда можно пойти выбранной шашкой.
  final Set<int> targetTracks;

  /// Выбранной шашкой можно выброситься с доски.
  final bool canBearOff;

  /// Пункты, откуда шашку можно вернуть отменой хода.
  final Set<int> undoTracks;

  final void Function(int track) onTrackTap;
  final VoidCallback onBarTap;
  final VoidCallback onBearOffTap;

  /// С этого пункта шашку можно потащить.
  final bool Function(int track) canDragFrom;

  /// Начался перенос шашки с пункта [track] — показать подсветку целей.
  final void Function(int track) onDragStart;

  /// Шашку отпустили: [track] — пункт под пальцем, [nardyPoints] — зона снятия,
  /// `null` — мимо доски.
  final void Function(int? track) onDragEnd;

  /// Перенос отменён (жест прерван).
  final VoidCallback? dragCancel;

  /// Пункт под курсором геймпада: дорожка, [nardyBarTrack] или [nardyPoints].
  final int? cursorTrack;

  /// Дом справа внизу — зеркальная раскладка в коротких и длинных.
  final bool homeOnRight;

  static const Duration moveDuration = Duration(milliseconds: 420);

  @override
  State<NardyBoard> createState() => _NardyBoardState();
}

class _NardyBoardState extends State<NardyBoard>
    with SingleTickerProviderStateMixin {
  /// Пункт, с которого сейчас тащат шашку.
  int? _dragTrack;
  Offset? _dragPosition;

  late final AnimationController _barPulse;

  NardyGameView get game => widget.game;

  bool get _showBar => !game.isLong;

  @override
  void initState() {
    super.initState();
    _barPulse = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 820),
    );
    _syncBarPulse();
  }

  @override
  void didUpdateWidget(covariant NardyBoard oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.highlightBar != widget.highlightBar) _syncBarPulse();
  }

  void _syncBarPulse() {
    if (widget.highlightBar) {
      if (!_barPulse.isAnimating) _barPulse.repeat(reverse: true);
    } else {
      _barPulse
        ..stop()
        ..value = 0;
    }
  }

  @override
  void dispose() {
    _barPulse.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final size = Size(constraints.maxWidth, constraints.maxHeight);
        final geometry = NardyBoardGeometry(
          size: size,
          showBar: _showBar,
          homeOnRight: widget.homeOnRight,
        );
        final mySeat = game.myIndex < 0 ? 0 : game.myIndex;
        final oppSeat = game.myIndex < 0 ? 1 : game.opponentIndex;
        final diameter = geometry.checkerSize;

        // Работаем с сырыми событиями указателя, а не с GestureDetector:
        // пара «тап + пан» на одном детекторе на вебе отдавала мышь тапу,
        // и перетаскивание не начиналось.
        return Listener(
          behavior: HitTestBehavior.opaque,
          onPointerDown: (event) => _onPointerDown(geometry, event),
          onPointerMove: (event) => _onPointerMove(geometry, event),
          onPointerUp: (event) => _onPointerUp(geometry, event),
          onPointerCancel: (_) => _cancelDrag(),
          child: TableGrain(
            borderRadius: BorderRadius.circular(AppRadius.card),
            child: DecoratedBox(
            decoration: BoxDecoration(
              color: _kBoardBg,
              borderRadius: BorderRadius.circular(AppRadius.card),
              border: Border.all(color: _kBoardFrame, width: 2),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.35),
                  blurRadius: 12,
                  offset: const Offset(0, 4),
                ),
              ],
            ),
            child: Stack(
              children: [
                Positioned.fill(
                  child: AnimatedBuilder(
                    animation: _barPulse,
                    builder: (context, _) => CustomPaint(
                      painter: _BoardPainter(
                        geometry: geometry,
                        selectedTrack: widget.selectedTrack,
                        cursorTrack: widget.cursorTrack,
                        targetTracks: widget.targetTracks,
                        undoTracks: widget.undoTracks,
                        canBearOff: widget.canBearOff,
                        showBar: _showBar,
                        barHighlight: widget.highlightBar
                            ? 0.35 + 0.45 * _barPulse.value
                            : 0.0,
                      ),
                    ),
                  ),
                ),
                ..._buildCheckers(geometry, oppSeat, mine: false),
                ..._buildCheckers(geometry, mySeat, mine: true),
                ..._buildTrayLabels(geometry, mySeat, oppSeat),
                if (_dragPosition != null)
                  Positioned(
                    left: _dragPosition!.dx - diameter / 2,
                    top: _dragPosition!.dy - diameter / 2,
                    width: diameter,
                    height: diameter,
                    child: IgnorePointer(
                      child: Transform.scale(
                        scale: 1.15,
                        child: _Checker(mine: true, diameter: diameter),
                      ),
                    ),
                  ),
              ],
            ),
          ),
          ),
        );
      },
    );
  }

  /// Сдвиг, после которого касание считается перетаскиванием, а не тапом.
  static const double _dragSlop = 8;

  Offset? _pointerDownAt;
  int? _pointerDownTrack;

  void _onPointerDown(NardyBoardGeometry geometry, PointerDownEvent event) {
    _pointerDownAt = event.localPosition;
    _pointerDownTrack = _trackUnder(geometry, event.localPosition);
  }

  void _onPointerMove(NardyBoardGeometry geometry, PointerMoveEvent event) {
    if (_dragTrack != null) {
      setState(() => _dragPosition = event.localPosition);
      return;
    }
    final start = _pointerDownAt;
    final track = _pointerDownTrack;
    if (start == null || track == null) return;
    if ((event.localPosition - start).distance < _dragSlop) return;
    if (!widget.canDragFrom(track)) {
      _pointerDownTrack = null;
      return;
    }
    setState(() {
      _dragTrack = track;
      _dragPosition = event.localPosition;
    });
    widget.onDragStart(track);
  }

  void _onPointerUp(NardyBoardGeometry geometry, PointerUpEvent event) {
    final dragging = _dragTrack != null;
    final position = _dragPosition ?? event.localPosition;
    _pointerDownAt = null;
    _pointerDownTrack = null;
    if (!dragging) {
      _handleTap(geometry, event.localPosition);
      return;
    }
    setState(() {
      _dragTrack = null;
      _dragPosition = null;
    });
    if (geometry.trayRect.contains(position)) {
      widget.onDragEnd(nardyPoints);
      return;
    }
    widget.onDragEnd(_trackUnder(geometry, position));
  }

  /// Пункт под точкой, включая бар в коротких нардах.
  int? _trackUnder(NardyBoardGeometry geometry, Offset position) {
    if (_showBar && geometry.barRect.contains(position)) return nardyBarTrack;
    return geometry.trackAt(position);
  }

  void _cancelDrag() {
    _pointerDownAt = null;
    _pointerDownTrack = null;
    if (_dragTrack == null && _dragPosition == null) return;
    setState(() {
      _dragTrack = null;
      _dragPosition = null;
    });
    widget.dragCancel?.call();
  }

  List<Widget> _buildCheckers(
    NardyBoardGeometry geometry,
    int seat, {
    required bool mine,
  }) {
    final spots = widget.tracker.spotsFor(game, seat);
    return [
      for (final spot in spots)
        if (!_hiddenWhileDragging(spot, mine: mine))
          () {
            final diameter = _diameterOf(geometry, spot);
            final center = _centerOf(geometry, spot, mine: mine);
            return AnimatedPositioned(
              key: ValueKey('nardy-checker-$seat-${spot.id}'),
              duration: NardyBoard.moveDuration,
              curve: Curves.easeOutCubic,
              left: center.dx - diameter / 2,
              top: center.dy - diameter / 2,
              width: diameter,
              height: diameter,
              child: IgnorePointer(
                child: _Checker(
                  mine: mine,
                  diameter: diameter,
                  dimmed: spot.isOff,
                ),
              ),
            );
          }(),
    ];
  }

  /// Шашки в высокой стопке мельче: так в пункт влезают все, без числа сверху.
  double _diameterOf(NardyBoardGeometry geometry, NardyCheckerSpot spot) {
    if (spot.onBar || spot.isOff) return geometry.checkerSize;
    return geometry.stackCheckerSize(spot.stackSize);
  }

  /// Верхняя шашка стопки едет за пальцем — из стопки её убираем.
  bool _hiddenWhileDragging(NardyCheckerSpot spot, {required bool mine}) {
    if (!mine || _dragTrack == null) return false;
    if (spot.track != _dragTrack) return false;
    return spot.index == spot.stackSize - 1;
  }

  Offset _centerOf(
    NardyBoardGeometry geometry,
    NardyCheckerSpot spot, {
    required bool mine,
  }) {
    if (spot.onBar) {
      return geometry.barCheckerCenter(mine: mine, index: spot.index);
    }
    if (spot.isOff) {
      return geometry.offCenter(mine: mine, index: spot.index);
    }
    // Дорожка соперника считается в его координатах — переводим в свои,
    // иначе чужие шашки встанут зеркально не на те пункты.
    final track = mine ? spot.track : _toMyTrack(spot.track, mine: mine);
    return geometry.checkerCenter(track, spot.index, spot.stackSize);
  }

  int _toMyTrack(int oppTrack, {required bool mine}) {
    if (mine || game.myIndex < 0) return oppTrack;
    final point =
        nardyTrackToBoard(game.gameMode, game.opponentIndex, oppTrack);
    final track = nardyBoardToTrack(game.gameMode, game.myIndex, point);
    return track < 0 ? oppTrack : track;
  }

  List<Widget> _buildTrayLabels(
    NardyBoardGeometry geometry,
    int mySeat,
    int oppSeat,
  ) {
    Widget label(Rect rect, int count, bool mine) {
      return Positioned(
        left: rect.left,
        top: mine ? rect.top : rect.bottom - 18,
        width: rect.width,
        height: 18,
        child: Center(
          child: Text(
            '$count',
            style: TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.w900,
              color: mine ? _kMyChecker : _kOppChecker,
            ),
          ),
        ),
      );
    }

    final myOff = mySeat < game.off.length ? game.off[mySeat] : 0;
    final oppOff = oppSeat < game.off.length ? game.off[oppSeat] : 0;
    return [
      label(geometry.trayHalf(mine: true), myOff, true),
      label(geometry.trayHalf(mine: false), oppOff, false),
    ];
  }

  void _handleTap(NardyBoardGeometry geometry, Offset position) {
    if (geometry.trayRect.contains(position)) {
      widget.onBearOffTap();
      return;
    }
    if (_showBar && geometry.barRect.contains(position)) {
      widget.onBarTap();
      return;
    }
    final track = geometry.trackAt(position);
    if (track != null) widget.onTrackTap(track);
  }
}

class _BoardPainter extends CustomPainter {
  const _BoardPainter({
    required this.geometry,
    required this.selectedTrack,
    required this.cursorTrack,
    required this.targetTracks,
    required this.undoTracks,
    required this.canBearOff,
    required this.showBar,
    this.barHighlight = 0.0,
  });

  final NardyBoardGeometry geometry;
  final int? selectedTrack;
  final int? cursorTrack;
  final Set<int> targetTracks;
  final Set<int> undoTracks;
  final bool canBearOff;
  final bool showBar;

  /// Непрозрачность подсветки бара (0 — выкл), когда надо ввести сбитую шашку.
  final double barHighlight;

  @override
  void paint(Canvas canvas, Size size) {
    for (final track in NardyBoardLayout.allTracks) {
      _paintPoint(canvas, track);
    }
    _paintBar(canvas);
    _paintTray(canvas);
  }

  void _paintPoint(Canvas canvas, int track) {
    final rect = geometry.trackRect(track);
    if (rect.isEmpty) return;
    final top = NardyBoardLayout.isTopRow(track);
    final column = nardyVisualColumn(
      track,
      homeOnRight: geometry.homeOnRight,
    );
    final base = column.isEven ? _kPointLight : _kPointDark;
    var fill = NardyBoardLayout.isHome(track)
        ? Color.alphaBlend(_kHomeTint.withValues(alpha: 0.22), base)
        : base;
    if (targetTracks.contains(track)) {
      fill = Color.alphaBlend(_kTarget.withValues(alpha: 0.5), fill);
    } else if (undoTracks.contains(track)) {
      fill = Color.alphaBlend(_kUndoTarget.withValues(alpha: 0.34), fill);
    }

    final inset = rect.width * 0.06;
    final path = Path();
    if (top) {
      path
        ..moveTo(rect.left + inset, rect.top)
        ..lineTo(rect.right - inset, rect.top)
        ..lineTo(rect.center.dx, rect.bottom - rect.height * 0.06)
        ..close();
    } else {
      path
        ..moveTo(rect.left + inset, rect.bottom)
        ..lineTo(rect.right - inset, rect.bottom)
        ..lineTo(rect.center.dx, rect.top + rect.height * 0.06)
        ..close();
    }
    canvas.drawPath(path, Paint()..color = fill);

    if (undoTracks.contains(track)) {
      canvas.drawPath(
        path,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 2
          ..color = _kUndoTarget,
      );
    }
    if (selectedTrack == track) {
      canvas.drawPath(
        path,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 2.5
          ..color = _kSelected,
      );
    }
    if (cursorTrack == track) {
      canvas.drawPath(
        path,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 2.2
          ..color = _kCursor,
      );
    }
    if (targetTracks.contains(track)) {
      final marker = Offset(
        rect.center.dx,
        top ? rect.top + rect.height * 0.72 : rect.bottom - rect.height * 0.72,
      );
      canvas.drawCircle(marker, rect.width * 0.14, Paint()..color = _kTarget);
    }
  }

  void _paintBar(Canvas canvas) {
    final rect = geometry.barRect;
    final paint = Paint()..color = _kBoardFrame;
    canvas.drawRRect(
      RRect.fromRectAndRadius(rect, const Radius.circular(4)),
      paint,
    );
    if (!showBar) return;
    if (barHighlight > 0) {
      final rr = RRect.fromRectAndRadius(rect, const Radius.circular(4));
      canvas.drawRRect(
        rr,
        Paint()..color = _kSelected.withValues(alpha: 0.28 * barHighlight),
      );
      canvas.drawRRect(
        rr,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 3
          ..color = _kSelected.withValues(alpha: barHighlight.clamp(0.0, 1.0)),
      );
    }
    final selected = selectedTrack == nardyBarTrack;
    if (selected) {
      canvas.drawRRect(
        RRect.fromRectAndRadius(rect, const Radius.circular(4)),
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 2
          ..color = _kSelected,
      );
    }
    if (cursorTrack == nardyBarTrack) {
      canvas.drawRRect(
        RRect.fromRectAndRadius(rect, const Radius.circular(4)),
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 2.2
          ..color = _kCursor,
      );
    }
  }

  void _paintTray(Canvas canvas) {
    for (final mine in [true, false]) {
      final rect = geometry.trayHalf(mine: mine).deflate(2);
      final highlight = mine && canBearOff;
      final cursor = mine && cursorTrack == nardyPoints;
      canvas.drawRRect(
        RRect.fromRectAndRadius(rect, const Radius.circular(8)),
        Paint()
          ..color = highlight
              ? _kTarget.withValues(alpha: 0.28)
              : Colors.black.withValues(alpha: 0.25),
      );
      canvas.drawRRect(
        RRect.fromRectAndRadius(rect, const Radius.circular(8)),
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = (highlight || cursor) ? 2 : 1
          ..color = cursor
              ? _kCursor
              : highlight
                  ? _kTarget
                  : _kBoardFrame,
      );
    }
  }

  @override
  bool shouldRepaint(covariant _BoardPainter old) =>
      old.selectedTrack != selectedTrack ||
      old.cursorTrack != cursorTrack ||
      old.canBearOff != canBearOff ||
      old.showBar != showBar ||
      old.barHighlight != barHighlight ||
      !setEquals(old.targetTracks, targetTracks) ||
      !setEquals(old.undoTracks, undoTracks) ||
      old.geometry.size != geometry.size;

  static bool setEquals(Set<int> a, Set<int> b) =>
      a.length == b.length && a.containsAll(b);
}

class _Checker extends StatelessWidget {
  const _Checker({
    required this.mine,
    required this.diameter,
    this.dimmed = false,
  });

  final bool mine;
  final double diameter;
  final bool dimmed;

  @override
  Widget build(BuildContext context) {
    final face = mine ? _kMyChecker : _kOppChecker;
    final edge = mine ? _kMyCheckerEdge : _kOppCheckerEdge;
    return Opacity(
      opacity: dimmed ? 0.85 : 1,
      child: DecoratedBox(
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          gradient: RadialGradient(
            center: const Alignment(-0.3, -0.4),
            radius: 0.95,
            colors: [
              Color.alphaBlend(Colors.white.withValues(alpha: 0.35), face),
              face,
              edge,
            ],
            stops: const [0, 0.62, 1],
          ),
          border: Border.all(color: edge, width: diameter * 0.06),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.4),
              blurRadius: diameter * 0.14,
              offset: Offset(0, diameter * 0.06),
            ),
          ],
        ),
      ),
    );
  }
}

/// Доля полосы, которую занимает игрок с [myPips] очками до финиша.
///
/// Меньше очков — ближе к победе, поэтому и полоса длиннее.
double nardyPipsShare({required int myPips, required int oppPips}) {
  final total = myPips + oppPips;
  if (total <= 0) return 0.5;
  // Края всегда видны: иначе у почти проигравшего пропадает и цвет, и цифра.
  return (oppPips / total).clamp(0.12, 0.88);
}

/// Одна полоса «сколько осталось пройти» на двоих, во всю ширину доски.
class NardyPipsBar extends StatelessWidget {
  const NardyPipsBar({
    super.key,
    required this.myPips,
    required this.oppPips,
    required this.myTurn,
    required this.isOver,
    this.height = 26,
  });

  final int myPips;
  final int oppPips;
  final bool myTurn;
  final bool isOver;
  final double height;

  @override
  Widget build(BuildContext context) {
    final share = nardyPipsShare(myPips: myPips, oppPips: oppPips);
    final radius = BorderRadius.circular(height / 2);
    return SizedBox(
      height: height,
      child: DecoratedBox(
        decoration: BoxDecoration(
          borderRadius: radius,
          border: Border.all(color: Colors.white12),
        ),
        child: ClipRRect(
          borderRadius: radius,
          child: Row(
            children: [
              Expanded(
                flex: (share * 1000).round(),
                child: _Segment(
                  value: myPips,
                  color: _kMyChecker,
                  edge: _kMyCheckerEdge,
                  textColor: _kOppCheckerEdge,
                  alignment: Alignment.centerLeft,
                  active: myTurn && !isOver,
                ),
              ),
              Expanded(
                flex: ((1 - share) * 1000).round(),
                child: _Segment(
                  value: oppPips,
                  color: _kOppChecker,
                  edge: _kOppCheckerEdge,
                  textColor: Colors.white,
                  alignment: Alignment.centerRight,
                  active: !myTurn && !isOver,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _Segment extends StatelessWidget {
  const _Segment({
    required this.value,
    required this.color,
    required this.edge,
    required this.textColor,
    required this.alignment,
    required this.active,
  });

  final int value;
  final Color color;
  final Color edge;
  final Color textColor;
  final Alignment alignment;
  final bool active;

  @override
  Widget build(BuildContext context) {
    return AnimatedContainer(
      duration: const Duration(milliseconds: 350),
      curve: Curves.easeOut,
      alignment: alignment,
      padding: const EdgeInsets.symmetric(horizontal: 8),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [color, edge],
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
        ),
      ),
      child: Opacity(
        opacity: active ? 1 : 0.82,
        child: FittedBox(
          child: Text(
            '$value',
            style: TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w900,
              color: textColor,
            ),
          ),
        ),
      ),
    );
  }
}
