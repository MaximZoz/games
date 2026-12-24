import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:multigames_client/bluetooth/bt_games.dart';
import 'package:multigames_client/bluetooth/bt_table.dart';
import 'package:multigames_client/games/checkers/checkers_bot.dart';
import 'package:multigames_client/games/checkers/checkers_engine.dart';
import 'package:multigames_client/games/checkers/checkers_repository.dart';
import 'package:multigames_client/games/checkers/checkers_view_json.dart';
import 'package:multigames_client/games/games_repository.dart'
    show GamesException;

/// Префикс идентификаторов локальных партий шашек.
const String kCheckersOfflinePrefix = 'offline:checkers:';

const String checkersBotUserId = 'bot:checkers';

/// Шашки по Bluetooth: хост ведёт партию, гость видит её вид.
final BtGameAdapter checkersBtAdapter = BtGameAdapter(
  game: 'checkers',
  create: OfflineCheckersSession.bluetooth,
);

/// Локальная партия с ботом или с соседом по Bluetooth — тот же
/// [CheckersGameView], что онлайн.
class OfflineCheckersSession extends ChangeNotifier with BtTableMixin {
  OfflineCheckersSession._({
    required this.gameId,
    required this.humanUserId,
    required this.gameMode,
  }) {
    _startFresh();
  }

  @override
  final String gameId;
  final String humanUserId;
  final String gameMode;

  CheckersGameView? _guestView;

  static const Duration botStepDelay = Duration(milliseconds: 500);

  Timer? _botTimer;
  bool _disposed = false;
  bool _forfeited = false;

  late CheckersEngine _engine;

  static String newGameId() =>
      '$kCheckersOfflinePrefix${DateTime.now().microsecondsSinceEpoch}';

  factory OfflineCheckersSession.create({
    required String humanUserId,
    required String gameMode,
    String? gameId,
  }) {
    final session = OfflineCheckersSession._(
      gameId: gameId ?? newGameId(),
      humanUserId: humanUserId.trim().isEmpty ? 'local:player' : humanUserId,
      gameMode: CheckersEngine.normalizeMode(gameMode),
    );
    OfflineCheckersRegistry.instance.put(session);
    return session;
  }

  /// Партия по Bluetooth. Хост получает движок, гость — первый вид стола.
  factory OfflineCheckersSession.bluetooth(BtTableSetup setup) {
    final session = OfflineCheckersSession._(
      gameId: setup.gameId,
      humanUserId: setup.me.authId,
      gameMode: CheckersEngine.normalizeMode(setup.settings['mode']),
    )
      ..btSeats = setup.seats
      ..btGuest = setup.guest
      ..btLocalSeat = setup.mySeat;
    final first = setup.firstView;
    if (first != null) session.btShow(first);
    OfflineCheckersRegistry.instance.put(session);
    return session;
  }

  void _startFresh() {
    _botTimer?.cancel();
    _forfeited = false;
    btDrawOffer = -1;
    _engine = CheckersEngine.newGame(gameMode);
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
  CheckersEngine get engine => _engine;

  CheckersGameView get view => _guestView ?? toView();

  String get _opponentId =>
      isBtTable ? btSeats[1].publicId : checkersBotUserId;

  /// Вид стола глазами места [seat]: хост сидит на 0, гость — на 1.
  CheckersGameView toView([int seat = 0]) {
    final players = [
      CheckersPlayerView(
        userId: humanUserId,
        seat: 0,
        displayName: btName(0, seat) ?? '',
        avatarKind: isBtTable ? btSeats[0].avatarKind : 'letter',
        avatarValue: isBtTable ? btSeats[0].avatarValue : null,
      ),
      if (isBtTable)
        CheckersPlayerView(
          userId: _opponentId,
          seat: 1,
          displayName: btName(1, seat) ?? '',
          avatarKind: btSeats[1].avatarKind,
          avatarValue: btSeats[1].avatarValue,
        )
      else
        const CheckersPlayerView(
          userId: checkersBotUserId,
          seat: 1,
          displayName: 'Bot',
          isBot: true,
          avatarValue: 'B',
        ),
    ];
    final myTurn = !_engine.isOver && _engine.turn == seat;
    return CheckersGameView(
      id: gameId,
      lobbyId: '',
      gameMode: gameMode,
      board: List<int>.from(_engine.board),
      turn: _engine.turn,
      seq: _engine.seq,
      mustContinue: _engine.mustContinue,
      contR: _engine.contR,
      contC: _engine.contC,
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
      isDraw: _engine.winner == CheckersEngine.winnerDraw,
      drawReason: _engine.drawReason,
      isForfeit: _forfeited,
      drawOfferBy: btDrawOffer < 0
          ? null
          : (btDrawOffer == 0 ? humanUserId : _opponentId),
    );
  }

  /// Ход игрока. У гостя по Bluetooth ход уезжает хосту, поэтому ответ
  /// приходит позже; локальная партия применяет ход сразу.
  Future<void> move(CheckersMove mv) async {
    if (_disposed) throw GamesException(404, 'offline game not found');
    if (isBtGuest) return btSend({'type': 'move', 'mv': mv.toJson()});
    _applyMove(0, mv);
  }

  void _applyMove(int seat, CheckersMove mv) {
    if (_engine.isOver) throw GamesException(400, 'game is over');
    try {
      _engine.apply(seat, mv);
    } on StateError catch (e) {
      throw GamesException(400, e.message);
    }
    btDrawOffer = -1;
    notifyListeners();
    _maybeScheduleBot();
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
    if (btDrawOffered(seat)) _engine.agreeDraw();
    notifyListeners();
  }

  void _acceptDraw(int seat) {
    if (_engine.isOver) throw GamesException(400, 'game is over');
    btDrawAccepted(seat);
    _engine.agreeDraw();
    notifyListeners();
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
    btDrawOffer = -1;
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
      case 'move':
        final raw = action['mv'];
        if (raw is! Map) throw GamesException(400, 'bad move');
        _applyMove(seat, CheckersMove.fromJson(raw.cast<String, dynamic>()));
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
    _guestView = CheckersGameView.fromJson(view);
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
    final mv = checkersPickMove(_engine);
    if (mv == null) return;
    try {
      _engine.apply(1, mv);
    } catch (_) {
      return;
    }
    notifyListeners();
    _maybeScheduleBot();
  }

  @visibleForTesting
  void debugRunBotTurn() {
    _botTimer?.cancel();
    while (!_engine.isOver && _engine.turn == 1) {
      final mv = checkersPickMove(_engine);
      if (mv == null) break;
      _engine.apply(1, mv);
    }
    notifyListeners();
  }

  @override
  void dispose() {
    if (_disposed) return;
    _disposed = true;
    _botTimer?.cancel();
    OfflineCheckersRegistry.instance.remove(gameId);
    btDisposed();
    super.dispose();
  }
}

/// Глобальный реестр офлайн-партий шашек.
class OfflineCheckersRegistry {
  OfflineCheckersRegistry._();

  static final OfflineCheckersRegistry instance = OfflineCheckersRegistry._();

  final Map<String, OfflineCheckersSession> _sessions = {};

  void put(OfflineCheckersSession session) =>
      _sessions[session.gameId] = session;

  OfflineCheckersSession? get(String gameId) => _sessions[gameId];

  OfflineCheckersSession? get current =>
      _sessions.isEmpty ? null : _sessions.values.last;

  void remove(String gameId) => _sessions.remove(gameId);

  void disposeAll() {
    final list = List<OfflineCheckersSession>.of(_sessions.values);
    _sessions.clear();
    for (final session in list) {
      session.dispose();
    }
  }

  bool isOffline(String gameId) => gameId.startsWith(kCheckersOfflinePrefix);
}
