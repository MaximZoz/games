import 'dart:async';
import 'dart:math';

import 'package:flutter/foundation.dart';
import 'package:multigames_client/bluetooth/bt_games.dart';
import 'package:multigames_client/bluetooth/bt_group_chat.dart';
import 'package:multigames_client/bluetooth/bt_table.dart';
import 'package:multigames_client/games/games_repository.dart'
    show GamesException;
import 'package:multigames_client/games/uno/uno_bot.dart';
import 'package:multigames_client/games/uno/uno_card.dart';
import 'package:multigames_client/games/uno/uno_engine.dart';
import 'package:multigames_client/games/uno/uno_repository.dart';
import 'package:multigames_client/games/uno/uno_view_json.dart';

/// Уно по Bluetooth: за столом те, кто собрался в лобби (2–4), без ботов.
final BtGameAdapter unoBtAdapter = BtGameAdapter(
  game: 'uno',
  create: OfflineUnoSession.bluetooth,
  maxPlayers: (settings) =>
      (int.tryParse(settings['players'] ?? '') ?? 2).clamp(2, 4),
  playersKey: 'players',
);

class OfflineUnoSession extends ChangeNotifier with BtTableMixin {
  OfflineUnoSession._({
    required this.gameId,
    required this.humanUserId,
    required this.playerCount,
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

  static const int me = 0;
  static const Duration botDelay = Duration(milliseconds: 650);
  static const Duration roundPause = Duration(milliseconds: 2600);

  @override
  final String gameId;
  final String humanUserId;
  final int playerCount;
  final String? humanDisplayName;
  final String humanAvatarKind;
  final String? humanAvatarValue;

  late UnoEngine _engine;
  final Random _random = Random();
  Timer? _botTimer;
  Timer? _unoTimer;
  bool _disposed = false;
  bool _started = false;

  UnoGameView? _guestView;

  UnoEngine get engine => _engine;
  UnoGameView get view => _guestView ?? toView();

  static String newGameId() =>
      'offline:uno:${DateTime.now().microsecondsSinceEpoch}';

  factory OfflineUnoSession.create({
    required String humanUserId,
    int playerCount = 2,
    String? gameId,
    String? humanDisplayName,
    String? humanAvatarKind,
    String? humanAvatarValue,
  }) {
    final session = OfflineUnoSession._(
      gameId: gameId ?? newGameId(),
      humanUserId:
          humanUserId.trim().isEmpty ? 'local:player' : humanUserId.trim(),
      playerCount: playerCount.clamp(2, 4),
      humanDisplayName: humanDisplayName,
      humanAvatarKind: (humanAvatarKind ?? '').trim().isEmpty
          ? 'letter'
          : humanAvatarKind!.trim(),
      humanAvatarValue: humanAvatarValue,
    );
    OfflineUnoRegistry.instance.put(session);
    return session;
  }

  /// Партия по Bluetooth. Хост ведёт игру, гость получает первый вид стола.
  factory OfflineUnoSession.bluetooth(BtTableSetup setup) {
    final session = OfflineUnoSession._(
      gameId: setup.gameId,
      humanUserId: setup.me.authId,
      playerCount: setup.seats.length,
      bluetooth: setup,
    );
    final first = setup.firstView;
    if (first != null) {
      session.btShow(first);
    } else {
      // Ботов за столом нет, но раунды сменяет таймер хоста.
      session.ensureStarted();
    }
    OfflineUnoRegistry.instance.put(session);
    return session;
  }

  void _startFresh() {
    _botTimer?.cancel();
    _unoTimer?.cancel();
    final ids = <String>[
      humanUserId,
      for (var i = 1; i < playerCount; i++)
        isBtTable ? btSeats[i].publicId : 'bot:uno:$i',
    ];
    _engine = UnoEngine.newGame(
      playerIds: ids,
      seed: DateTime.now().microsecondsSinceEpoch,
    );
  }

  void ensureStarted() {
    if (isBtGuest) return;
    if (_started) {
      _scheduleBot();
      return;
    }
    _started = true;
    _scheduleBot();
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

  /// Вид стола глазами места [seat]: чужие руки и взятая карта закрыты.
  UnoGameView toView([int seat = me]) {
    final game = _engine;
    final bt = isBtTable;
    return UnoGameView(
      id: gameId,
      lobbyId: '',
      chatId: bt && game.players.length > 2 ? btLiveGroupChatId : null,
      players: [
        for (var i = 0; i < game.players.length; i++)
          UnoPlayerView(
            id: game.players[i].userId,
            seat: game.players[i].seat,
            hand: i == seat ? List.of(game.players[i].hand) : const [],
            handCount: game.players[i].hand.length,
            score: game.players[i].score,
            saidUno: game.players[i].saidUno,
            forfeited: game.players[i].forfeited,
            displayName:
                bt ? btSeats[i].name : (i == me ? humanDisplayName : null),
            avatarKind: bt
                ? btSeats[i].avatarKind
                : (i == me ? humanAvatarKind : 'letter'),
            avatarValue: bt
                ? btSeats[i].avatarValue
                : (i == me ? humanAvatarValue : 'B'),
          ),
      ],
      topDiscard: game.topDiscard,
      drawCount: game.drawPile.length,
      currentColor: game.currentColor,
      direction: game.direction,
      currentIndex: game.currentIndex,
      currentUserId:
          game.currentIndex >= 0 ? game.players[game.currentIndex].userId : '',
      myIndex: seat,
      status: game.status,
      pendingDraw: game.pendingDraw,
      // Какую карту взял сосед, остальным знать не положено.
      drawnCardId: !bt || game.currentIndex == seat ? game.drawnCardId : null,
      lastPlayedBy: game.lastPlayedBy,
      roundNumber: game.roundNumber,
      targetScore: game.targetScore,
      winnerUserIds: List.of(game.winnerUserIds),
      eliminatedOrder: List.of(game.eliminatedOrder),
      lastRoundWinnerUserId: game.lastRoundWinnerUserId,
      lastRoundPoints: game.lastRoundPoints,
      lastRoundNumber: game.lastRoundNumber,
      canChallengeUno: game.canChallengeUno(seat),
      canCallUno: game.canCallUno(seat),
      // Часы у телефонов разные: по Bluetooth фору на «Уно!» отсчитывает
      // хост и сам присылает вид, когда «Поймать» уже можно.
      unoVulnerableAtMs: bt ? 0 : game.unoVulnerableAtMs,
      canChallengeWd4: false,
      mustChooseColor: game.colorChooserIndex == seat &&
          game.status == UnoStatus.awaitingColor,
      canKeepOrPlayDrawn: game.currentIndex == seat &&
          game.status == UnoStatus.awaitingDrawnPlay,
      eventSeq: game.eventSeq,
      lastEventType: game.lastEventType,
      lastEventActor: game.lastEventActor,
      lastDrawUserId: game.lastDrawUserId,
      lastDrawCount: game.lastDrawCount,
      lastEventCard: game.lastEventCard,
      lastPlayedCards: List.of(game.lastPlayedCards),
    );
  }

  Future<void> applyMove({
    required String type,
    String? cardId,
    UnoColor? color,
    String? targetUserId,
  }) async {
    if (_disposed) return;
    if (isBtGuest) {
      final action = {
        'type': type,
        if (cardId != null) 'card': cardId,
        if (color != null) 'color': color.wireName,
        if (targetUserId != null) 'target': targetUserId,
      };
      return type == UnoActionType.forfeit
          ? btSendLeaving(action)
          : btSend(action);
    }
    _applySeat(
      me,
      type: type,
      cardId: cardId,
      color: color,
      targetUserId: targetUserId,
    );
  }

  void _applySeat(
    int seat, {
    required String type,
    String? cardId,
    UnoColor? color,
    String? targetUserId,
  }) {
    if (isBtTable) _checkSeat(seat, type);
    try {
      _engine.apply(UnoAction(
        type,
        cardId: cardId,
        color: color,
        targetUserId: targetUserId,
        actorUserId: _engine.players[seat].userId,
      ));
    } on StateError catch (error) {
      throw GamesException(400, error.message);
    }
    notifyListeners();
    _scheduleBot();
    _armUnoGrace();
  }

  /// Фора на «Уно!» кончилась — соседям пора показать «Поймать».
  void _armUnoGrace() {
    _unoTimer?.cancel();
    if (!isBtTable || _engine.unoVulnerableIndex < 0) return;
    final wait = _engine.unoVulnerableAtMs - _engine.clockMs;
    if (wait <= 0) return;
    _unoTimer = Timer(Duration(milliseconds: wait + 20), () {
      if (!_disposed) notifyListeners();
    });
  }

  /// Движок ходит за того, чья очередь, — чужой ход отсекаем здесь.
  /// «Уно!», «поймать» и сдачу игрок делает и не в свой ход.
  void _checkSeat(int seat, String type) {
    switch (type) {
      case UnoActionType.callUno:
      case UnoActionType.challengeUno:
      case UnoActionType.forfeit:
        return;
      case UnoActionType.nextRound:
        // «Продолжить» между раундами жмёт любой, кто ещё в игре.
        if (!_engine.players[seat].forfeited) return;
      case UnoActionType.chooseColor:
        if (_engine.colorChooserIndex == seat) return;
      case UnoActionType.play:
      case UnoActionType.draw:
      case UnoActionType.keep:
      case UnoActionType.challengeWd4:
        // Цвет выбирает тот, кто положил карту, — остальным ходить рано.
        if (_engine.status != UnoStatus.awaitingColor &&
            _engine.currentIndex == seat) {
          return;
        }
      default:
        throw GamesException(400, 'unknown action');
    }
    throw GamesException(400, 'not your turn');
  }

  Future<void> forfeit() => applyMove(type: UnoActionType.forfeit);

  bool _botShouldAct() {
    if (_disposed || _engine.isOver) return false;
    if (_engine.status == UnoStatus.betweenRounds) return false;
    if (_firstBotWhoCanCatch() != null) return true;
    if (_engine.status == UnoStatus.awaitingColor) {
      final chooser = _engine.colorChooserIndex;
      return chooser >= 0 &&
          chooser < _engine.players.length &&
          _engine.players[chooser].userId.startsWith('bot:');
    }
    final index = _engine.currentIndex;
    if (index < 0 || index >= _engine.players.length) return false;
    return _engine.players[index].userId.startsWith('bot:');
  }

  int? _firstBotWhoCanCatch() {
    for (var i = 0; i < _engine.players.length; i++) {
      if (!_engine.players[i].userId.startsWith('bot:')) continue;
      if (_engine.canChallengeUno(i)) return i;
    }
    return null;
  }

  void _scheduleBot() {
    _botTimer?.cancel();
    if (_disposed || _engine.isOver) return;
    if (_engine.status == UnoStatus.betweenRounds) {
      _botTimer = Timer(roundPause, _advanceRound);
      return;
    }
    if (!_botShouldAct()) return;
    _botTimer = Timer(botDelay, _runBotTurn);
  }

  void _advanceRound() {
    if (_disposed || _engine.status != UnoStatus.betweenRounds) return;
    try {
      _engine.apply(const UnoAction(UnoActionType.nextRound));
    } on StateError {
      return;
    }
    notifyListeners();
    _scheduleBot();
  }

  void _runBotTurn() {
    if (_disposed || _engine.isOver || !_botShouldAct()) return;
    try {
      _applyBotAction();
      final vulnerable = _engine.unoVulnerableIndex;
      if (vulnerable >= 0 &&
          vulnerable < _engine.players.length &&
          _engine.players[vulnerable].userId.startsWith('bot:')) {
        try {
          _engine.apply(UnoAction(
            UnoActionType.callUno,
            actorUserId: _engine.players[vulnerable].userId,
          ));
        } on StateError {
          // окно Уно уже закрыто
        }
      }
    } on StateError {
      _recoverBotTurn();
    }
    notifyListeners();
    _scheduleBot();
  }

  void _applyBotAction() {
    final catcher = _firstBotWhoCanCatch();
    if (catcher != null && _random.nextDouble() < 0.75) {
      try {
        _engine.apply(UnoAction(
          UnoActionType.challengeUno,
          actorUserId: _engine.players[catcher].userId,
          targetUserId: _engine.players[_engine.unoVulnerableIndex].userId,
        ));
        return;
      } on StateError {
        // дальше обычный ход, если это ход бота
      }
    }
    final index = _engine.currentIndex;
    if (index < 0 ||
        index >= _engine.players.length ||
        !_engine.players[index].userId.startsWith('bot:')) {
      return;
    }
    _engine.apply(pickUnoBotAction(_engine, random: _random));
  }

  void _recoverBotTurn() {
    final chooser = _engine.colorChooserIndex;
    final fallbacks = <UnoAction>[
      if (_engine.status == UnoStatus.awaitingColor &&
          chooser >= 0 &&
          chooser < _engine.players.length)
        UnoAction(
          UnoActionType.chooseColor,
          color: chooseUnoBotColor(_engine.players[chooser]),
        ),
      if (_engine.status == UnoStatus.awaitingDrawnPlay)
        const UnoAction(UnoActionType.keep),
      if (_engine.status == UnoStatus.awaitingWd4Challenge)
        const UnoAction(UnoActionType.draw),
      const UnoAction(UnoActionType.draw),
    ];
    for (final action in fallbacks) {
      try {
        _engine.apply(action);
        return;
      } on StateError {
        continue;
      }
    }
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
    final card = action['card'];
    final color = action['color'];
    final target = action['target'];
    if (type is! String ||
        (card != null && card is! String) ||
        (target != null && target is! String)) {
      throw GamesException(400, 'bad action');
    }
    _applySeat(
      seat,
      type: type == btActForfeit ? UnoActionType.forfeit : type,
      cardId: card as String?,
      color: color == null ? null : UnoColor.parse(color),
      // Гость видит хоста под Bluetooth-id, а себя — под своим.
      targetUserId: target == null ? null : _engineId(target as String, seat),
    );
  }

  /// Id игрока из вида места [viewer] — в id движка.
  String _engineId(String id, int viewer) {
    for (var i = 0; i < btSeats.length; i++) {
      final seat = btSeats[i];
      if (id == seat.publicId || (i == viewer && id == seat.authId)) {
        return _engine.players[i].userId;
      }
    }
    return id;
  }

  @override
  void btSeatLeft(int seat) {
    if (_disposed || _engine.isOver || _engine.players[seat].forfeited) return;
    try {
      _applySeat(seat, type: UnoActionType.forfeit);
    } on GamesException catch (_) {}
  }

  @override
  void btShow(Map<String, dynamic> view) {
    if (_disposed) return;
    _guestView = UnoGameView.fromJson(view);
    notifyListeners();
  }

  @override
  void dispose() {
    if (_disposed) return;
    _disposed = true;
    _botTimer?.cancel();
    _unoTimer?.cancel();
    OfflineUnoRegistry.instance.remove(gameId);
    btDisposed();
    super.dispose();
  }
}

class OfflineUnoRegistry {
  OfflineUnoRegistry._();
  static final instance = OfflineUnoRegistry._();

  final Map<String, OfflineUnoSession> _sessions = {};

  void put(OfflineUnoSession session) => _sessions[session.gameId] = session;
  OfflineUnoSession? get(String gameId) => _sessions[gameId];
  OfflineUnoSession? get current =>
      _sessions.isEmpty ? null : _sessions.values.last;
  void remove(String gameId) => _sessions.remove(gameId);

  void disposeAll() {
    final list = List<OfflineUnoSession>.of(_sessions.values);
    _sessions.clear();
    for (final s in list) {
      s.dispose();
    }
  }

  bool isOffline(String gameId) => gameId.startsWith('offline:uno:');
}
