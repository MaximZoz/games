import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:multigames_client/bluetooth/bt_games.dart';
import 'package:multigames_client/bluetooth/bt_group_chat.dart';
import 'package:multigames_client/bluetooth/bt_table.dart';
import 'package:multigames_client/games/domino/domino_bot.dart';
import 'package:multigames_client/games/domino/domino_engine.dart';
import 'package:multigames_client/games/domino/domino_mode.dart';
import 'package:multigames_client/games/domino/domino_repository.dart';
import 'package:multigames_client/games/domino/domino_view_json.dart';
import 'package:multigames_client/games/games_repository.dart'
    show GamesException;

/// Домино по Bluetooth: за столом те, кто собрался в лобби (2–4), без ботов.
final BtGameAdapter dominoBtAdapter = BtGameAdapter(
  game: 'domino',
  create: OfflineDominoSession.bluetooth,
  maxPlayers: (settings) =>
      (int.tryParse(settings['players'] ?? '') ?? 2).clamp(2, 4),
  playersKey: 'players',
);

class OfflineDominoSession extends ChangeNotifier with BtTableMixin {
  OfflineDominoSession._({
    required this.gameId,
    required this.humanUserId,
    required this.playerCount,
    required this.gameMode,
    this.humanDisplayName,
    this.humanAvatarKind = 'letter',
    this.humanAvatarValue,
    BtTableSetup? bluetooth,
  }) {
    if (bluetooth != null) {
      btSeats = bluetooth.seats;
      btGuest = bluetooth.guest;
      btLocalSeat = bluetooth.mySeat;
    }
    _startFresh();
  }

  /// Пауза перед ходом бота: предыдущая кость успевает долететь до места.
  static const Duration botDelay = Duration(milliseconds: 750);
  static const Duration roundPause = Duration(milliseconds: 2200);

  @override
  final String gameId;
  final String humanUserId;
  final int playerCount;
  final String gameMode;
  final String? humanDisplayName;
  final String humanAvatarKind;
  final String? humanAvatarValue;

  late DominoGame _engine;
  Timer? _timer;
  bool _disposed = false;
  bool _started = false;

  DominoGameView? _guestView;

  DominoGame get engine => _engine;
  DominoGameView get view => _guestView ?? toView();

  static String newGameId() =>
      'offline:domino:${DateTime.now().microsecondsSinceEpoch}';

  factory OfflineDominoSession.create({
    required String humanUserId,
    int playerCount = 2,
    String gameMode = 'kozel',
    String? gameId,
    String? humanDisplayName,
    String? humanAvatarKind,
    String? humanAvatarValue,
  }) {
    final session = OfflineDominoSession._(
      gameId: gameId ?? newGameId(),
      humanUserId:
          humanUserId.trim().isEmpty ? 'local:player' : humanUserId.trim(),
      playerCount: playerCount.clamp(2, 4),
      gameMode: gameMode,
      humanDisplayName: humanDisplayName,
      humanAvatarKind: (humanAvatarKind ?? '').trim().isEmpty
          ? 'letter'
          : humanAvatarKind!.trim(),
      humanAvatarValue: humanAvatarValue,
    );
    OfflineDominoRegistry.instance.put(session);
    return session;
  }

  /// Партия по Bluetooth. Хост ведёт игру, гость получает первый вид стола.
  factory OfflineDominoSession.bluetooth(BtTableSetup setup) {
    final session = OfflineDominoSession._(
      gameId: setup.gameId,
      humanUserId: setup.me.authId,
      playerCount: setup.seats.length,
      gameMode: dominoNormalizeMode(setup.settings['mode']),
      bluetooth: setup,
    );
    final first = setup.firstView;
    if (first != null) {
      session.btShow(first);
    } else {
      // Ботов за столом нет, но раунды сменяет таймер хоста.
      session.ensureStarted();
    }
    OfflineDominoRegistry.instance.put(session);
    return session;
  }

  void _startFresh() {
    _timer?.cancel();
    final ids = <String>[
      humanUserId,
      for (var i = 1; i < playerCount; i++)
        if (isBtTable)
          btSeats[i].publicId
        else
          i == 1 ? 'bot:domino' : 'bot:domino:$i',
    ];
    _engine = DominoGame.newGame(
      ids,
      DateTime.now().microsecondsSinceEpoch,
      gameMode,
    );
  }

  void ensureStarted() {
    if (isBtGuest) return;
    _started = true;
    _schedule();
  }

  /// «Ещё раз». По Bluetooth новую партию начинает хост — сразу у всех.
  void restart() {
    if (isBtGuest) {
      unawaited(btSend({'type': btActRestart}).catchError((_) {}));
      return;
    }
    btClearRematch();
    _startFresh();
    _started = false;
    notifyListeners();
    ensureStarted();
  }

  /// Вид стола глазами места [seat]: чужие кости закрыты до конца раунда.
  DominoGameView toView([int seat = 0]) {
    final reveal = _engine.status == dominoStatusRoundEnd || _engine.isOver;
    final bt = isBtTable;
    return DominoGameView(
      id: gameId,
      lobbyId: '',
      chatId: bt && _engine.players.length > 2 ? btLiveGroupChatId : null,
      players: [
        for (var i = 0; i < _engine.players.length; i++)
          DominoPlayerView(
            id: _engine.players[i].userId,
            seat: i,
            hand: i == seat || reveal
                ? List<int>.of(_engine.players[i].hand)
                : const [],
            handCount: _engine.players[i].hand.length,
            score: _engine.players[i].score,
            forfeited: _engine.players[i].forfeited,
            roundPips: _engine.players[i].roundPips,
            roundDelta: _engine.players[i].roundDelta,
            displayName:
                bt ? btSeats[i].name : (i == 0 ? humanDisplayName : null),
            avatarKind: bt
                ? btSeats[i].avatarKind
                : (i == 0 ? humanAvatarKind : 'letter'),
            avatarValue:
                bt ? btSeats[i].avatarValue : (i == 0 ? humanAvatarValue : 'B'),
          ),
      ],
      chain: [for (final tile in _engine.chain) tile.copy()],
      leftEnd: _engine.leftEnd,
      rightEnd: _engine.rightEnd,
      boneyardCount: _engine.boneyard.length,
      turn: _engine.turn,
      forcedTile: _engine.forcedTile,
      round: _engine.round,
      status: _engine.status,
      starter: _engine.starter,
      roundKind: _engine.roundKind,
      outSeat: _engine.outSeat,
      goatSeat: _engine.goatSeat,
      winnerUserIds: List<String>.of(_engine.winnerUserIds),
      legal: _engine.turn == seat ? _engine.legal(seat) : const [],
      targetScore: _engine.target,
      mode: _engine.normalizedMode,
      lastAction: _engine.lastAction,
      lastTile: _engine.lastAction == dominoActionDraw &&
              _engine.lastActor != seat &&
              !reveal
          ? -1
          : _engine.lastTile,
      lastTile2: _engine.lastTile2,
      canPair: _engine.canPair(seat),
      lastEnd: _engine.lastEnd,
      lastActor: _engine.lastActor,
      eventSeq: _engine.eventSeq,
      myIndex: seat,
      isMyTurnFlag:
          _engine.turn == seat && _engine.status == dominoStatusPlaying,
    );
  }

  Future<void> applyMove({
    required String type,
    int? tile,
    String? end,
  }) async {
    if (_disposed) return;
    if (isBtGuest) {
      final action = {
        'type': type,
        if (tile != null) 'tile': tile,
        if (end != null) 'end': end,
      };
      return type == dominoActionForfeit
          ? btSendLeaving(action)
          : btSend(action);
    }
    _applySeat(0, type: type, tile: tile, end: end);
  }

  void _applySeat(int seat, {required String type, int? tile, String? end}) {
    final forfeit = type == dominoActionForfeit;
    if (!forfeit) {
      // Движок ходит за того, чья очередь, — чужой ход отсекаем здесь.
      if (!_playerActions.contains(type)) {
        throw GamesException(400, 'unknown action');
      }
      if (_engine.turn != seat) throw GamesException(400, 'not your turn');
    }
    try {
      _engine.apply(DominoAction(
        type: type,
        tile: tile ?? 0,
        end: end ?? '',
        actor: forfeit ? _engine.players[seat].userId : '',
      ));
    } on StateError catch (error) {
      throw GamesException(400, error.message);
    }
    notifyListeners();
    _schedule();
  }

  static const Set<String> _playerActions = {
    dominoActionPlay,
    dominoActionPlayPair,
    dominoActionDraw,
    dominoActionPass,
  };

  Future<void> forfeit() => applyMove(type: dominoActionForfeit);

  bool _botShouldAct() {
    if (_disposed || _engine.isOver) return false;
    if (_engine.status == dominoStatusRoundEnd) return true;
    final index = _engine.turn;
    if (index < 0 || index >= _engine.players.length) return false;
    return _engine.players[index].userId.startsWith('bot:');
  }

  void _schedule() {
    _timer?.cancel();
    if (!_started || !_botShouldAct()) return;
    final pause = _engine.status == dominoStatusRoundEnd;
    _timer = Timer(pause ? roundPause : botDelay, () {
      if (_disposed || !_botShouldAct()) return;
      try {
        if (_engine.status == dominoStatusRoundEnd) {
          _engine.apply(const DominoAction(type: dominoActionNextRound));
        } else {
          _engine.apply(dominoBestAction(_engine, _engine.turn));
        }
      } catch (_) {
        return;
      }
      notifyListeners();
      _schedule();
    });
  }

  @override
  bool get btOver => _guestView != null ? _guestView!.isOver : _engine.isOver;

  @override
  Map<String, dynamic> btView(int seat) => toView(seat).toJson();

  @override
  Future<void> btAct(int seat, Map<String, dynamic> action) async {
    if (_disposed) throw GamesException(404, 'offline game not found');
    final type = action['type'];
    if (type == btActRestart) return restart();
    if (type == btActRematchOffer ||
        type == btActRematchAccept ||
        type == btActRematchDecline ||
        type == btActRematchCancel) {
      final rematch = btHandleRematchAct(seat, '${action['type']}');
      if (rematch == BtRematchActResult.restart) return restart();
      return;
    }
    final tile = action['tile'];
    final end = action['end'];
    if (type is! String || (tile != null && tile is! int)) {
      throw GamesException(400, 'bad action');
    }
    _applySeat(
      seat,
      type: type == btActForfeit ? dominoActionForfeit : type,
      tile: tile as int?,
      end: end is String ? end : null,
    );
  }

  @override
  void btSeatLeft(int seat) {
    if (_disposed || _engine.isOver || _engine.players[seat].forfeited) return;
    try {
      _applySeat(seat, type: dominoActionForfeit);
    } on GamesException catch (_) {}
  }

  @override
  void btShow(Map<String, dynamic> view) {
    if (_disposed) return;
    _guestView = DominoGameView.fromJson(view);
    notifyListeners();
  }

  @override
  void dispose() {
    if (_disposed) return;
    _disposed = true;
    _timer?.cancel();
    btDisposed();
    super.dispose();
  }
}

class OfflineDominoRegistry {
  OfflineDominoRegistry._();

  static final OfflineDominoRegistry instance = OfflineDominoRegistry._();

  final Map<String, OfflineDominoSession> _sessions = {};
  OfflineDominoSession? _current;

  OfflineDominoSession? get current => _current;

  bool isOffline(String gameId) => gameId.startsWith('offline:domino:');

  OfflineDominoSession? get(String gameId) => _sessions[gameId];

  void put(OfflineDominoSession session) {
    _sessions[session.gameId] = session;
    _current = session;
  }

  void disposeAll() {
    for (final session in _sessions.values) {
      session.dispose();
    }
    _sessions.clear();
    _current = null;
  }
}
