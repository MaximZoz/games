import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:multigames_client/bluetooth/bt_games.dart';
import 'package:multigames_client/bluetooth/bt_table.dart';
import 'package:multigames_client/games/chess/chess_bot.dart';
import 'package:multigames_client/games/chess/chess_engine.dart';
import 'package:multigames_client/games/chess/chess_repository.dart';
import 'package:multigames_client/games/chess/chess_rules.dart';
import 'package:multigames_client/games/chess/chess_view_json.dart';
import 'package:multigames_client/games/games_repository.dart'
    show GamesException;

/// Префикс идентификаторов локальных партий шахмат.
const String kChessOfflinePrefix = 'offline:chess:';

const String chessBotUserId = 'bot:chess';

/// Шахматы по Bluetooth: хост ведёт партию и часы, гость видит её вид.
final BtGameAdapter chessBtAdapter = BtGameAdapter(
  game: 'chess',
  create: OfflineChessSession.bluetooth,
);

/// Локальная партия с ботом или с соседом по Bluetooth — тот же
/// [ChessGameView], что и онлайн.
class OfflineChessSession extends ChangeNotifier with BtTableMixin {
  OfflineChessSession._({
    required this.gameId,
    required this.humanUserId,
    required this.gameMode,
    DateTime Function()? now,
    BtTableSetup? bluetooth,
  }) : _now = now ?? DateTime.now {
    if (bluetooth != null) {
      btSeats = bluetooth.seats;
      btGuest = bluetooth.guest;
      btLocalSeat = bluetooth.mySeat;
    }
    _startFresh();
  }

  @override
  final String gameId;
  final String humanUserId;
  final String gameMode;
  final DateTime Function() _now;

  ChessGameView? _guestView;

  static const Duration botStepDelay = Duration(milliseconds: 450);

  Timer? _botTimer;
  Timer? _clockTimer;
  Timer? _clockUi;
  int _botGen = 0;
  bool _disposed = false;
  bool _forfeited = false;
  bool _timeout = false;
  int _clock0 = 0;
  int _clock1 = 0;
  int _inc = 0;
  int _running = -1;
  DateTime _anchor = DateTime.fromMillisecondsSinceEpoch(0);

  late ChessEngine _engine;

  static String newGameId() =>
      '$kChessOfflinePrefix${DateTime.now().microsecondsSinceEpoch}';

  factory OfflineChessSession.create({
    required String humanUserId,
    required String gameMode,
    String? gameId,
    DateTime Function()? now,
  }) {
    final session = OfflineChessSession._(
      gameId: gameId ?? newGameId(),
      humanUserId: humanUserId.trim().isEmpty ? 'local:player' : humanUserId,
      gameMode: ChessEngine.normalizeMode(gameMode),
      now: now,
    );
    OfflineChessRegistry.instance.put(session);
    return session;
  }

  /// Партия по Bluetooth. Хост получает движок и часы, гость — первый вид
  /// стола.
  factory OfflineChessSession.bluetooth(
    BtTableSetup setup, {
    DateTime Function()? now,
  }) {
    final session = OfflineChessSession._(
      gameId: setup.gameId,
      humanUserId: setup.me.authId,
      gameMode: ChessEngine.normalizeMode(setup.settings['mode']),
      now: now,
      bluetooth: setup,
    );
    final first = setup.firstView;
    if (first != null) session.btShow(first);
    OfflineChessRegistry.instance.put(session);
    return session;
  }

  void _startFresh() {
    _botTimer?.cancel();
    _clockTimer?.cancel();
    _stopClockPublish();
    _botGen++;
    _forfeited = false;
    _timeout = false;
    btDrawOffer = -1;
    _engine = ChessEngine.newGame(gameMode);
    if (isBtGuest) {
      // Часы и партию ведёт хост: своих таймеров у гостя нет.
      _running = -1;
      return;
    }
    final budget = chessClockBudgetMs(gameMode);
    _clock0 = budget.$1;
    _clock1 = budget.$1;
    _inc = budget.$2;
    _running = 0;
    _anchor = _now();
    _armTimeout();
  }

  void restart() {
    if (isBtGuest) {
      unawaited(btSend({'type': btActRestart}).catchError((_) {}));
      return;
    }
    btClearRematch();
    _startFresh();
    notifyListeners();
  }

  @visibleForTesting
  ChessEngine get engine => _engine;

  ChessGameView get view => _guestView ?? toView();

  String get _opponentId => isBtTable ? btSeats[1].publicId : chessBotUserId;

  /// Вид стола глазами места [seat]: хост сидит на 0, гость — на 1.
  ChessGameView toView([int seat = 0]) {
    final players = [
      ChessPlayerView(
        userId: humanUserId,
        seat: 0,
        displayName: btName(0, seat) ?? '',
        avatarKind: isBtTable ? btSeats[0].avatarKind : 'letter',
        avatarValue: isBtTable ? btSeats[0].avatarValue : null,
      ),
      if (isBtTable)
        ChessPlayerView(
          userId: _opponentId,
          seat: 1,
          displayName: btName(1, seat) ?? '',
          avatarKind: btSeats[1].avatarKind,
          avatarValue: btSeats[1].avatarValue,
        )
      else
        const ChessPlayerView(
          userId: chessBotUserId,
          seat: 1,
          displayName: 'Bot',
          isBot: true,
          avatarValue: 'B',
        ),
    ];
    final myTurn = !_engine.isOver && _engine.turn == seat;
    return ChessGameView(
      id: gameId,
      lobbyId: '',
      gameMode: gameMode,
      board: List<int>.from(_engine.board),
      turn: _engine.turn,
      seq: _engine.seq,
      inCheck: _engine.inCheck,
      lastFromR: _engine.lastFromR,
      lastFromC: _engine.lastFromC,
      lastToR: _engine.lastToR,
      lastToC: _engine.lastToC,
      players: players,
      playerIds: [humanUserId, _opponentId],
      legalMoves: myTurn ? _engine.legalMoves() : const [],
      myIndex: seat,
      isMyTurn: myTurn,
      turnTimeSec: 0,
      turnDeadline: 0,
      stakeBronze: 0,
      isOver: _engine.isOver,
      winnerIndex: _engine.winner,
      winnerUserId: _engine.winner == 0
          ? humanUserId
          : (_engine.winner == 1 ? _opponentId : ''),
      isDraw: _engine.winner == ChessEngine.winnerDraw,
      drawReason: _engine.drawReason,
      isForfeit: _forfeited,
      isTimeout: _timeout,
      drawOfferBy: btDrawOffer < 0
          ? null
          : (btDrawOffer == 0 ? humanUserId : _opponentId),
      hasClock: true,
      clockMs0: _shown(0),
      clockMs1: _shown(1),
      clockIncMs: _inc,
      clockRunning: _engine.isOver ? -1 : _running,
    );
  }

  int _bank(int seat) => seat == 0 ? _clock0 : _clock1;

  int _shown(int seat) {
    var ms = _bank(seat);
    if (_running == seat) {
      ms -= _now().difference(_anchor).inMilliseconds;
    }
    return math.max(0, ms);
  }

  bool _flagged(int seat) => _running == seat && _shown(seat) <= 0;

  void _commitMoveClock(int mover) {
    final elapsed = _now().difference(_anchor).inMilliseconds;
    final next = math.max(0, _bank(mover) - elapsed) + _inc;
    if (mover == 0) {
      _clock0 = next;
    } else {
      _clock1 = next;
    }
    if (_engine.isOver) {
      _running = -1;
      _clockTimer?.cancel();
      _stopClockPublish();
      return;
    }
    _running = 1 - mover;
    _anchor = _now();
    _armTimeout();
    // Сосед по Bluetooth ведёт отсчёт сам от присланного остатка: слать ему
    // вид стола пять раз в секунду незачем.
    if (_running == 1 && !isBtTable) {
      _armClockPublish();
    } else {
      _stopClockPublish();
    }
  }

  void _loseOnTime(int seat) {
    if (_engine.isOver) return;
    _clockTimer?.cancel();
    _botTimer?.cancel();
    _stopClockPublish();
    _botGen++;
    if (seat == 0) {
      _clock0 = 0;
    } else {
      _clock1 = 0;
    }
    _running = -1;
    _timeout = true;
    btDrawOffer = -1;
    _engine.forfeit(seat);
  }

  void _armTimeout() {
    _clockTimer?.cancel();
    if (_disposed || _engine.isOver || _running < 0) return;
    final remain = _shown(_running);
    if (remain <= 0) {
      _loseOnTime(_running);
      return;
    }
    _clockTimer = Timer(Duration(milliseconds: remain), () {
      if (_disposed || _engine.isOver) return;
      _loseOnTime(_running);
      notifyListeners();
    });
  }

  /// Пока думает бот, публикуем остаток часов. Иначе снимок замирает
  /// на момент прошлого хода, и цифра на экране не уменьшается.
  void _armClockPublish() {
    _clockUi?.cancel();
    if (_disposed || _engine.isOver || _running != 1) return;
    _clockUi = Timer.periodic(const Duration(milliseconds: 200), (_) {
      if (_disposed || _engine.isOver || _running != 1) {
        _stopClockPublish();
        return;
      }
      notifyListeners();
    });
  }

  void _stopClockPublish() {
    _clockUi?.cancel();
    _clockUi = null;
  }

  @visibleForTesting
  void debugPublishRunningClock() {
    if (_disposed || _engine.isOver || _running != 1) return;
    notifyListeners();
  }

  /// Ход игрока. У гостя по Bluetooth ход уезжает хосту, поэтому ответ
  /// приходит позже; локальная партия применяет ход сразу.
  Future<void> move(ChessMove mv) async {
    if (_disposed) throw GamesException(404, 'offline game not found');
    if (isBtGuest) return btSend({'type': 'move', 'mv': mv.toJson()});
    _applyMove(0, mv);
  }

  void _applyMove(int seat, ChessMove mv) {
    if (_engine.isOver) throw GamesException(400, 'game is over');
    if (_flagged(seat)) {
      _loseOnTime(seat);
      notifyListeners();
      return;
    }
    try {
      _engine.apply(seat, mv);
    } on StateError catch (e) {
      throw GamesException(400, e.message);
    }
    btDrawOffer = -1;
    _commitMoveClock(seat);
    notifyListeners();
    _maybeScheduleBot();
  }

  void forfeit() {
    if (_disposed) return;
    if (isBtGuest) {
      unawaited(btSend({'type': btActForfeit}).catchError((_) {}));
      return;
    }
    _forfeitSeat(0);
  }

  void _forfeitSeat(int seat) {
    if (_engine.isOver) return;
    _botTimer?.cancel();
    _clockTimer?.cancel();
    _stopClockPublish();
    _botGen++;
    _running = -1;
    _forfeited = true;
    btDrawOffer = -1;
    _engine.forfeit(seat);
    notifyListeners();
  }

  /// Предложить ничью сопернику по Bluetooth; бот ничьих не обсуждает.
  Future<void> offerDraw() async {
    if (_disposed) throw GamesException(404, 'offline game not found');
    if (isBtGuest) return btSend({'type': btActDrawOffer});
    _offerDraw(0);
  }

  Future<void> acceptDraw() async {
    if (_disposed) throw GamesException(404, 'offline game not found');
    if (isBtGuest) return btSend({'type': btActDrawAccept});
    _acceptDraw(0);
  }

  void _offerDraw(int seat) {
    if (!isBtTable) throw GamesException(400, 'no opponent to offer a draw');
    if (_engine.isOver) throw GamesException(400, 'game is over');
    if (btDrawOffered(seat)) _agreeDraw();
    notifyListeners();
  }

  void _acceptDraw(int seat) {
    if (_engine.isOver) throw GamesException(400, 'game is over');
    btDrawAccepted(seat);
    _agreeDraw();
    notifyListeners();
  }

  void _agreeDraw() {
    _clockTimer?.cancel();
    _stopClockPublish();
    // Часы останавливаются на том, что осталось у игроков.
    if (_running >= 0) {
      final left = _shown(_running);
      if (_running == 0) {
        _clock0 = left;
      } else {
        _clock1 = left;
      }
    }
    _running = -1;
    _engine.agreeDraw();
  }

  @override
  bool get btOver => _guestView?.isOver ?? _engine.isOver;

  @override
  Map<String, dynamic> btView(int seat) => toView(seat).toJson();

  @override
  Future<void> btAct(int seat, Map<String, dynamic> action) async {
    if (_disposed) throw GamesException(404, 'offline game not found');
    switch (action['type']) {
      case 'move':
        final raw = action['mv'];
        if (raw is! Map) throw GamesException(400, 'bad move');
        final ChessMove mv;
        try {
          mv = ChessMove.fromJson(raw.cast<String, dynamic>());
        } catch (_) {
          throw GamesException(400, 'bad move');
        }
        _applyMove(seat, mv);
      case btActForfeit:
        _forfeitSeat(seat);
      case btActDrawOffer:
        _offerDraw(seat);
      case btActDrawAccept:
        _acceptDraw(seat);
      case btActRestart:
        restart();
      case btActRematchOffer:
      case btActRematchAccept:
      case btActRematchDecline:
      case btActRematchCancel:
        final rematch = btHandleRematchAct(seat, '${action['type']}');
        if (rematch == BtRematchActResult.restart) {
          restart();
        }
      default:
        throw GamesException(400, 'unknown action');
    }
  }

  @override
  void btSeatLeft(int seat) {
    if (!_disposed) _forfeitSeat(seat);
  }

  @override
  void btShow(Map<String, dynamic> view) {
    if (_disposed) return;
    _guestView = ChessGameView.fromJson(view);
    notifyListeners();
  }

  void _maybeScheduleBot() {
    _botTimer?.cancel();
    if (isBtTable) return;
    if (_disposed || _engine.isOver || _engine.turn != 1) return;
    _armClockPublish();
    _botTimer = Timer(botStepDelay, () {
      unawaited(_runBotStep());
    });
  }

  Future<void> _runBotStep() async {
    if (_disposed || _engine.isOver || _engine.turn != 1) return;
    if (_flagged(1)) {
      _loseOnTime(1);
      notifyListeners();
      return;
    }
    final gen = ++_botGen;
    final snapshot = _engine.clone();
    final mv = await chessPickMoveAsync(snapshot);
    if (_disposed || gen != _botGen || _engine.isOver || _engine.turn != 1) {
      return;
    }
    if (_flagged(1)) {
      _loseOnTime(1);
      notifyListeners();
      return;
    }
    if (mv == null) return;
    try {
      _engine.apply(1, mv);
    } catch (_) {
      return;
    }
    _commitMoveClock(1);
    notifyListeners();
    _maybeScheduleBot();
  }

  @visibleForTesting
  void debugRunBotTurn() {
    _botTimer?.cancel();
    _stopClockPublish();
    _botGen++;
    while (!_engine.isOver && _engine.turn == 1) {
      if (_flagged(1)) {
        _loseOnTime(1);
        break;
      }
      final mv = chessPickMove(_engine);
      if (mv == null) break;
      _engine.apply(1, mv);
      _commitMoveClock(1);
    }
    notifyListeners();
  }

  @override
  void dispose() {
    if (_disposed) return;
    _disposed = true;
    _botGen++;
    _botTimer?.cancel();
    _clockTimer?.cancel();
    _stopClockPublish();
    OfflineChessRegistry.instance.remove(gameId);
    btDisposed();
    super.dispose();
  }
}

/// Глобальный реестр офлайн-партий шахмат.
class OfflineChessRegistry {
  OfflineChessRegistry._();

  static final OfflineChessRegistry instance = OfflineChessRegistry._();

  final Map<String, OfflineChessSession> _sessions = {};

  void put(OfflineChessSession session) =>
      _sessions[session.gameId] = session;

  OfflineChessSession? get(String gameId) => _sessions[gameId];

  OfflineChessSession? get current =>
      _sessions.isEmpty ? null : _sessions.values.last;

  void remove(String gameId) => _sessions.remove(gameId);

  void disposeAll() {
    final list = List<OfflineChessSession>.of(_sessions.values);
    _sessions.clear();
    for (final session in list) {
      session.dispose();
    }
  }

  bool isOffline(String gameId) => gameId.startsWith(kChessOfflinePrefix);
}
