import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:multigames_client/games/checkers/checkers_board_layout.dart';
import 'package:multigames_client/games/checkers/checkers_engine.dart';
import 'package:multigames_client/games/checkers/checkers_piece_tracker.dart';
import 'package:multigames_client/games/checkers/checkers_repository.dart';
import 'package:multigames_client/ui/app_theme.dart';
import 'package:multigames_game_kit/multigames_game_kit.dart';

Color get _kLightSquare => GamePalette.boardLight;
Color get _kDarkSquare => GamePalette.boardDark;
const Color _kSelectTint = GamePalette.amber;

/// Шашки, которыми можно пойти: клетка чуть светлее соседних.
Color get _kOriginTint => GamePalette.highlightSoft;
Color get _kTargetDot => GamePalette.boardCursor;
const Color _kCaptureDot = GamePalette.danger;

/// Доска 8×8: клетки одной сеткой, шашки едут плавно.
class CheckersBoard extends StatefulWidget {
  const CheckersBoard({
    super.key,
    required this.game,
    required this.selected,
    required this.flip,
    required this.onSquareTap,
    this.cursor,
  });

  final CheckersGameView game;
  final CheckersSquare? selected;
  final bool flip;
  final void Function(int r, int c) onSquareTap;
  final CheckersSquare? cursor;

  static const Curve moveCurve = Curves.easeInOutCubic;

  @override
  State<CheckersBoard> createState() => _CheckersBoardState();
}

class _CheckersBoardState extends State<CheckersBoard> {
  final CheckersPieceTracker _tracker = CheckersPieceTracker();

  @override
  Widget build(BuildContext context) {
    final game = widget.game;
    final flip = widget.flip;
    final selected = widget.selected;
    final targets = <CheckersSquare>{
      if (selected != null)
        for (final m in game.legalMoves)
          if (m.from == selected) m.to,
    };
    final captureTargets = <CheckersSquare>{
      if (selected != null)
        for (final m in game.legalMoves)
          if (m.from == selected && m.jumped.isNotEmpty) m.to,
    };
    final origins = <CheckersSquare>{
      for (final m in game.legalMoves) m.from,
    };
    final spots = _tracker.spotsFor(
      game.board,
      lastFromR: game.lastFromR,
      lastFromC: game.lastFromC,
      lastToR: game.lastToR,
      lastToC: game.lastToC,
    );
    final duration = checkersMoveDuration(
      fromR: game.lastFromR,
      fromC: game.lastFromC,
      toR: game.lastToR,
      toC: game.lastToC,
    );
    return LayoutBuilder(
      builder: (context, constraints) {
        final side = constraints.biggest.shortestSide;
        return Center(
          child: SizedBox(
            width: side,
            height: side,
            child: GameTableSurface(
              radius: AppRadius.card,
              child: ClipRRect(
              borderRadius: BorderRadius.circular(AppRadius.card),
              child: Stack(
                fit: StackFit.expand,
                children: [
                  Positioned.fill(
                    child: CustomPaint(
                      painter: _CheckersBoardPainter(
                        flip: flip,
                        selected: selected,
                        cursor: widget.cursor,
                        targets: targets,
                        captureTargets: captureTargets,
                        origins: origins,
                        lastFromR: game.lastFromR,
                        lastFromC: game.lastFromC,
                        lastToR: game.lastToR,
                        lastToC: game.lastToC,
                      ),
                    ),
                  ),
                  for (final spot in spots)
                    _animatedPiece(
                      side: side,
                      spot: spot,
                      flip: flip,
                      duration: duration,
                    ),
                  Positioned.fill(
                    child: GestureDetector(
                      behavior: HitTestBehavior.opaque,
                      onTapDown: (details) {
                        final sq = checkersSquareAtLocal(
                          side: side,
                          dx: details.localPosition.dx,
                          dy: details.localPosition.dy,
                          flip: flip,
                        );
                        if (sq != null) widget.onSquareTap(sq.r, sq.c);
                      },
                    ),
                  ),
                ],
              ),
            ),
            ),
          ),
        );
      },
    );
  }

  Widget _animatedPiece({
    required double side,
    required CheckersPieceSpot spot,
    required bool flip,
    required Duration duration,
  }) {
    final visR = flip ? CheckersEngine.size - 1 - spot.r : spot.r;
    final visC = flip ? CheckersEngine.size - 1 - spot.c : spot.c;
    final rect = checkersCellRect(side, visR, visC);
    final pad = rect.shortestSide * 0.08;
    return AnimatedPositioned(
      key: ValueKey('checkers-piece-${spot.id}'),
      duration: duration,
      curve: CheckersBoard.moveCurve,
      left: rect.left + pad,
      top: rect.top + pad,
      width: rect.width - pad * 2,
      height: rect.height - pad * 2,
      child: IgnorePointer(
        child: CheckersPieceView(piece: spot.piece),
      ),
    );
  }
}

class _CheckersBoardPainter extends CustomPainter {
  _CheckersBoardPainter({
    required this.flip,
    required this.selected,
    required this.cursor,
    required this.targets,
    required this.captureTargets,
    required this.origins,
    required this.lastFromR,
    required this.lastFromC,
    required this.lastToR,
    required this.lastToC,
  }) : themeId = AppThemeBinding.current.id;

  final bool flip;
  final CheckersSquare? selected;
  final CheckersSquare? cursor;
  final Set<CheckersSquare> targets;
  final Set<CheckersSquare> captureTargets;
  final Set<CheckersSquare> origins;
  final int lastFromR;
  final int lastFromC;
  final int lastToR;
  final int lastToC;
  final AppThemeId themeId;

  @override
  void paint(Canvas canvas, Size size) {
    final side = size.shortestSide;
    final fill = Paint()..isAntiAlias = false;
    for (var visR = 0; visR < CheckersEngine.size; visR++) {
      for (var visC = 0; visC < CheckersEngine.size; visC++) {
        final sq = checkersBoardSquare(visR: visR, visC: visC, flip: flip);
        final dark = CheckersEngine.dark(sq.r, sq.c);
        final paintRect = checkersCellPaintRect(side, visR, visC);
        final cell = checkersCellRect(side, visR, visC);
        fill.color = dark ? _kDarkSquare : _kLightSquare;
        canvas.drawRect(paintRect, fill);
        final isSelected = selected == sq;
        final last = (lastFromR == sq.r && lastFromC == sq.c) ||
            (lastToR == sq.r && lastToC == sq.c);
        if (isSelected || last) {
          fill.color = isSelected ? _kSelectTint : GamePalette.boardMarkDark;
          canvas.drawRect(paintRect, fill);
        } else if (origins.contains(sq)) {
          fill.color = _kOriginTint.withValues(alpha: 0.78);
          canvas.drawRect(paintRect, fill);
        }
        if (cursor == sq) {
          canvas.drawRect(
            paintRect.deflate(1.5),
            Paint()
              ..style = PaintingStyle.stroke
              ..strokeWidth = 3
              ..color = GamePalette.boardCursor,
          );
        }
        if (targets.contains(sq)) {
          final dot = checkersTargetDotSize(cell.shortestSide);
          canvas.drawCircle(
            cell.center,
            dot / 2,
            Paint()
              ..isAntiAlias = true
              ..color =
                  (captureTargets.contains(sq) ? _kCaptureDot : _kTargetDot)
                      .withValues(alpha: 0.78),
          );
        }
      }
    }
  }

  @override
  bool shouldRepaint(covariant _CheckersBoardPainter oldDelegate) =>
      oldDelegate.flip != flip ||
      oldDelegate.selected != selected ||
      oldDelegate.cursor != cursor ||
      oldDelegate.lastFromR != lastFromR ||
      oldDelegate.lastFromC != lastFromC ||
      oldDelegate.lastToR != lastToR ||
      oldDelegate.lastToC != lastToC ||
      !setEquals(oldDelegate.targets, targets) ||
      !setEquals(oldDelegate.captureTargets, captureTargets) ||
      !setEquals(oldDelegate.origins, origins) ||
      oldDelegate.themeId != themeId;
}

/// Точёная шашка: обод, канавка, блик; у дамки — корона.
class CheckersPieceView extends StatelessWidget {
  const CheckersPieceView({super.key, required this.piece});

  final int piece;

  @override
  Widget build(BuildContext context) {
    return CustomPaint(
      painter: CheckersPiecePainter(piece: piece),
      child: const SizedBox.expand(),
    );
  }
}

class CheckersPiecePainter extends CustomPainter {
  CheckersPiecePainter({required this.piece})
      : themeId = AppThemeBinding.current.id;

  final int piece;
  final AppThemeId themeId;

  @override
  void paint(Canvas canvas, Size size) {
    final white =
        piece == CheckersEngine.whiteMan || piece == CheckersEngine.whiteKing;
    final king = CheckersEngine.isKing(piece);
    final s = size.shortestSide;
    final c = Offset(size.width / 2, size.height / 2);
    final r = s * 0.46;

    canvas.drawOval(
      Rect.fromCenter(
        center: Offset(c.dx, c.dy + r * 0.18),
        width: r * 1.72,
        height: r * 0.42,
      ),
      Paint()
        ..color = GamePalette.boardDot
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 2.2),
    );

    final body = white
        ? const [
            GamePalette.pieceFace,
            GamePalette.sideLight,
            GamePalette.sideLightShade,
          ]
        : [
            GamePalette.sideDarkShine,
            GamePalette.sideDark,
            GamePalette.sideDarkEdge,
          ];
    final rim = white ? GamePalette.sideLightEdge : GamePalette.sideDarkEdge;
    final groove = white
        ? GamePalette.sideLightEdge.withValues(alpha: 0.4)
        : GamePalette.darkPieceGroove.withValues(alpha: 0.53);
    final shine = white
        ? GamePalette.pieceFace.withValues(alpha: 0.8)
        : GamePalette.pieceBackInk.withValues(alpha: 0.4);

    canvas.drawCircle(
      Offset(c.dx, c.dy + r * 0.06),
      r * 0.96,
      Paint()
        ..shader = RadialGradient(
          colors: [body[1], body[2]],
          radius: 0.85,
        ).createShader(Rect.fromCircle(center: c, radius: r)),
    );
    canvas.drawCircle(
      c,
      r,
      Paint()
        ..shader = RadialGradient(
          center: const Alignment(-0.35, -0.4),
          radius: 0.95,
          colors: [body[0], body[1], body[2]],
          stops: const [0.0, 0.55, 1.0],
        ).createShader(Rect.fromCircle(center: c, radius: r)),
    );
    canvas.drawCircle(
      c,
      r,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = s * 0.045
        ..color = rim,
    );
    canvas.drawCircle(
      c,
      r * 0.68,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = s * 0.035
        ..color = groove,
    );
    canvas.drawOval(
      Rect.fromCenter(
        center: Offset(c.dx - r * 0.22, c.dy - r * 0.28),
        width: r * 0.7,
        height: r * 0.32,
      ),
      Paint()..color = shine,
    );

    if (!king) return;
    final gold = white ? GamePalette.amberDeep : GamePalette.amber;
    final crownR = r * 0.42;
    final path = Path()
      ..moveTo(c.dx - crownR, c.dy + crownR * 0.15)
      ..lineTo(c.dx - crownR * 0.72, c.dy - crownR * 0.55)
      ..lineTo(c.dx - crownR * 0.28, c.dy - crownR * 0.08)
      ..lineTo(c.dx, c.dy - crownR * 0.72)
      ..lineTo(c.dx + crownR * 0.28, c.dy - crownR * 0.08)
      ..lineTo(c.dx + crownR * 0.72, c.dy - crownR * 0.55)
      ..lineTo(c.dx + crownR, c.dy + crownR * 0.15)
      ..close();
    canvas.drawPath(
      path,
      Paint()
        ..color = gold
        ..style = PaintingStyle.fill,
    );
    canvas.drawPath(
      path,
      Paint()
        ..color = white ? GamePalette.amberInk : GamePalette.amberSoft
        ..style = PaintingStyle.stroke
        ..strokeWidth = s * 0.025,
    );
  }

  @override
  bool shouldRepaint(covariant CheckersPiecePainter oldDelegate) =>
      oldDelegate.piece != piece || oldDelegate.themeId != themeId;
}
