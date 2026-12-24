import 'dart:async';
import 'dart:math';

import 'package:flutter/foundation.dart';
import 'package:multigames_client/bluetooth/bt_games.dart';
import 'package:multigames_client/bluetooth/bt_table.dart';
import 'package:multigames_client/games/games_repository.dart'
    show GamesException;
import 'package:multigames_client/games/nardy/nardy_bot.dart';
import 'package:multigames_client/games/nardy/nardy_engine.dart';
import 'package:multigames_client/games/nardy/nardy_repository.dart';
import 'package:multigames_client/games/nardy/nardy_rules.dart';
import 'package:multigames_client/games/nardy/nardy_view_json.dart';

/// Префикс идентификаторов локальных партий нард.
const String kNardyOfflinePrefix = 'offline:nardy:';

/// Нарды по Bluetooth: кости бросает телефон хоста, гость видит вид стола.
final BtGameAdapter nardyBtAdapter = BtGameAdapter(
  game: 'nardy',
  create: OfflineNardySession.bluetooth,
);

/// Локальная партия нард с ботом или с соседом по Bluetooth — тот же
/// [NardyGameView], что онлайн.
class OfflineNardySession extends ChangeNotifier with BtTableMixin {
  OfflineNardySession._({
    required this.gameId,
    required this.humanUserId,
    required this.gameMode,
    BtTableSetup? bluetooth,
  }) {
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

  NardyGameView? _guestView;

  /// Пауза между шагами бота: бросок и каждая шашка видны отдельно.
  static const Duration botStepDelay = Duration(milliseconds: 750);

  final Random _rng = Random();
  Timer? _botTimer;
  bool _disposed = false;
  bool _forfeited = false;

  late NardyEngine _engine;

  static String newGameId() =>
      '$kNardyOfflinePrefix${DateTime.now().microsecondsSinceEpoch}';

  factory OfflineNardySession.create({
    required String humanUserId,
    required String gameMode,
    String? gameId,
  }) {
    final session = OfflineNardySession._(
      gameId: gameId ?? newGameId(),
      humanUserId: humanUserId.trim().isEmpty ? 'local:player' : humanUserId,
      gameMode: nardyNormalizeMode(gameMode),
    );
    OfflineNardyRegistry.instance.put(session);
    return session;
  }

  /// Партия по Bluetooth. Хост получает движок и кости, гость — первый вид
  /// стола.
  factory OfflineNardySession.bluetooth(BtTableSetup setup) {
    final session = OfflineNardySession._(
      gameId: setup.gameId,
      humanUserId: setup.me.authId,
      gameMode: nardyNormalizeMode(setup.settings['mode']),
      bluetooth: setup,
    );
    final first = setup.firstView;
    if (first != null) session.btShow(first);
    OfflineNardyRegistry.instance.put(session);
    return session;
  }

  void _startFresh() {
    _botTimer?.cancel();
    _forfeited = false;
    _engine = NardyEngine.newGame(gameMode);
    // У гостя движок пустой: кости и ходы живут на телефоне хоста.
    if (isBtGuest) return;
    _engine.roll(_rng);
    _maybeScheduleBot();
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
  NardyEngine get engine => _engine;

  NardyGameView get view => _guestView ?? toView();

  String get _opponentId => isBtTable ? btSeats[1].publicId : nardyBotUserId;

  /// Вид стола глазами места [seat]: хост сидит на 0, гость — на 1.
  NardyGameView toView([int seat = 0]) {
    final players = [
      NardyPlayerView(
        userId: humanUserId,
        seat: 0,
        displayName: btName(0, seat) ?? '',
        off: _engine.off[0],
        bar: _engine.bar[0],
        pips: _engine.pips(0),
        avatarKind: isBtTable ? btSeats[0].avatarKind : 'letter',
        avatarValue: isBtTable ? btSeats[0].avatarValue : null,
      ),
      if (isBtTable)
        NardyPlayerView(
          userId: _opponentId,
          seat: 1,
          displayName: btName(1, seat) ?? '',
          off: _engine.off[1],
          bar: _engine.bar[1],
          pips: _engine.pips(1),
          avatarKind: btSeats[1].avatarKind,
          avatarValue: btSeats[1].avatarValue,
        )
      else
        NardyPlayerView(
          userId: nardyBotUserId,
          seat: 1,
          displayName: 'Bot',
          off: _engine.off[1],
          bar: _engine.bar[1],
          pips: _engine.pips(1),
          isBot: true,
          avatarValue: 'B',
        ),
    ];
    final myTurn = !_engine.isOver && _engine.turn == seat;
    return NardyGameView(
      id: gameId,
      lobbyId: '',
      gameMode: gameMode,
      board: _engine.board,
      bar: _engine.bar,
      off: _engine.off,
      dice: _engine.dice,
      rolled: _engine.rolled,
      turn: _engine.turn,
      turnNo: _engine.turnNo,
      seq: _engine.seq,
      headMoved: _engine.headMoved,
      players: players,
      playerIds: [humanUserId, _opponentId],
      legalMoves: myTurn ? _engine.legalMoves() : const [],
      myIndex: seat,
      isMyTurn: myTurn,
      needsRoll: myTurn && _engine.dice.isEmpty && !_engine.canUndo,
      canUndo: myTurn && _engine.canUndo,
      turnComplete: myTurn && _engine.turnComplete,
      currentTurn: myTurn ? _engine.currentTurn : const [],
      lastTurn: _engine.lastTurn,
      lastTurnSeat: _engine.lastTurnSeat,
      turnTimeSec: 0,
      turnDeadline: 0,
      stakeBronze: 0,
      isOver: _engine.isOver,
      winnerIndex: _engine.winner,
      winnerUserId: _engine.winner == 0
          ? humanUserId
          : (_engine.winner == 1 ? _opponentId : ''),
      winKind: _engine.winKind,
      isForfeit: _forfeited,
    );
  }

  /// Действие игрока в том же формате, что уходит на сервер. У гостя по
  /// Bluetooth оно уезжает хосту, локальная партия применяет его сразу.
  Future<void> applyLocalAction(Map<String, dynamic> body) async {
    if (_disposed) throw GamesException(404, 'offline game not found');
    if (isBtGuest) return btSend({'type': 'act', 'body': body});
    _applyAction(0, body);
  }

  void _applyAction(int seat, Map<String, dynamic> body) {
    if (_engine.isOver) throw GamesException(400, 'game is over');
    final action = (body['action'] ?? 'move').toString();
    switch (action) {
      case 'roll':
        if (_engine.turn != seat) throw GamesException(400, 'not your turn');
        if (!_engine.roll(_rng)) throw GamesException(400, 'dice already rolled');
      case 'move':
        final mv = NardyMove(
          (body['from'] as num?)?.toInt() ?? 0,
          (body['die'] as num?)?.toInt() ?? 0,
        );
        if (!_engine.applyMove(seat, mv)) {
          throw GamesException(400, 'illegal move');
        }
      case 'undo':
        if (!_engine.undo(seat)) throw GamesException(400, 'nothing to undo');
      case 'end_turn':
        if (_engine.turn != seat) throw GamesException(400, 'not your turn');
        if (_engine.hasLegalMove) {
          throw GamesException(400, 'moves are still available');
        }
        _engine.endTurn();
      default:
        throw GamesException(400, 'unknown action');
    }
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
    _forfeited = true;
    _engine.forfeit(seat);
    notifyListeners();
  }

  @override
  bool get btOver => _guestView?.isOver ?? _engine.isOver;

  @override
  Map<String, dynamic> btView(int seat) => toView(seat).toJson();

  @override
  Future<void> btAct(int seat, Map<String, dynamic> action) async {
    if (_disposed) throw GamesException(404, 'offline game not found');
    switch (action['type']) {
      case 'act':
        final body = action['body'];
        if (body is! Map) throw GamesException(400, 'bad action');
        _applyAction(seat, body.cast<String, dynamic>());
      case btActForfeit:
        _forfeitSeat(seat);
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
    _guestView = NardyGameView.fromJson(view);
    notifyListeners();
  }

  void _maybeScheduleBot() {
    _botTimer?.cancel();
    if (isBtTable) return;
    if (_disposed || _engine.isOver || _engine.turn != 1) return;
    _botTimer = Timer(botStepDelay, _runBotStep);
  }

  void _runBotStep() {
    if (_disposed || _engine.isOver || _engine.turn != 1) return;
    nardyPlayBotStep(_engine, _rng);
    notifyListeners();
    _maybeScheduleBot();
  }

  /// Доиграть ход бота немедленно (тесты — без ожидания таймеров).
  @visibleForTesting
  void debugRunBotTurn() {
    _botTimer?.cancel();
    if (_engine.isOver || _engine.turn != 1) return;
    nardyPlayBotTurn(_engine, _rng);
    notifyListeners();
  }

  /// Один шаг бота без таймера (тесты).
  @visibleForTesting
  bool debugRunBotStep() {
    _botTimer?.cancel();
    if (_engine.isOver || _engine.turn != 1) return true;
    final done = nardyPlayBotStep(_engine, _rng);
    notifyListeners();
    return done;
  }

  @override
  void dispose() {
    if (_disposed) return;
    _disposed = true;
    _botTimer?.cancel();
    OfflineNardyRegistry.instance.remove(gameId);
    btDisposed();
    super.dispose();
  }
}

/// Глобальный реестр офлайн-партий нард.
class OfflineNardyRegistry {
  OfflineNardyRegistry._();

  static final OfflineNardyRegistry instance = OfflineNardyRegistry._();

  final Map<String, OfflineNardySession> _sessions = {};

  void put(OfflineNardySession session) => _sessions[session.gameId] = session;

  OfflineNardySession? get(String gameId) => _sessions[gameId];

  OfflineNardySession? get current =>
      _sessions.isEmpty ? null : _sessions.values.last;

  void remove(String gameId) => _sessions.remove(gameId);

  void disposeAll() {
    final list = List<OfflineNardySession>.of(_sessions.values);
    _sessions.clear();
    for (final session in list) {
      session.dispose();
    }
  }

  bool isOffline(String gameId) => gameId.startsWith(kNardyOfflinePrefix);
}
