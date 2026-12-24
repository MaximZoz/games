import 'dart:async';
import 'dart:math';

import 'package:flutter/foundation.dart';
import 'package:multigames_client/bluetooth/bt_games.dart';
import 'package:multigames_client/bluetooth/bt_group_chat.dart';
import 'package:multigames_client/bluetooth/bt_table.dart';
import 'package:multigames_client/games/games_repository.dart' show GamesException;
import 'package:multigames_client/games/poker/poker_offline_engine.dart';
import 'package:multigames_client/games/poker/poker_repository.dart';
import 'package:multigames_client/games/poker/poker_view_json.dart';

/// Покер по Bluetooth: за столом те, кто собрался в лобби (2–6), без ботов.
final BtGameAdapter pokerBtAdapter = BtGameAdapter(
  game: 'poker',
  create: OfflinePokerSession.bluetooth,
  maxPlayers: (settings) =>
      (int.tryParse(settings['players'] ?? '') ?? 2).clamp(2, 6),
  playersKey: 'players',
);

/// Локальная партия покера — тот же [PokerGameView], что и онлайн.
/// С ботами либо, по Bluetooth, с людьми: тогда стол ведёт хост.
class OfflinePokerSession extends ChangeNotifier with BtTableMixin {
  OfflinePokerSession._({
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

  @override
  final String gameId;
  final String humanUserId;
  final int playerCount;
  final String? humanDisplayName;
  final String humanAvatarKind;
  final String? humanAvatarValue;

  static const int me = 0;
  static const int startingChips = 1000;
  static const int smallBlind = 5;
  static const int bigBlind = 10;
  static const Duration botDelay = Duration(milliseconds: 700);
  static const Duration nextHandDelay = Duration(seconds: 4);

  late PokerEngine _engine;
  late List<String> _playerIds;
  late List<_PlayerMeta> _players;
  final Random _rng = Random();
  int _dealer = 0;
  Timer? _botTimer;
  Timer? _nextHandTimer;
  bool _disposed = false;
  bool _started = false;

  /// По Bluetooth: места, которые сдались или ушли из-за стола.
  final Set<int> _gone = {};

  /// По Bluetooth: места в порядке вылета — по нему считаем итоговые места.
  final List<int> _bustOrder = [];

  PokerGameView? _guestView;

  PokerEngine get engine => _engine;

  static String newGameId() =>
      'offline:poker:${DateTime.now().microsecondsSinceEpoch}';

  factory OfflinePokerSession.create({
    required String humanUserId,
    int playerCount = 2,
    String? gameId,
    String? humanDisplayName,
    String? humanAvatarKind,
    String? humanAvatarValue,
  }) {
    final id = gameId ?? newGameId();
    final session = OfflinePokerSession._(
      gameId: id,
      humanUserId: humanUserId.trim().isEmpty ? 'local:player' : humanUserId,
      playerCount: playerCount.clamp(2, 6),
      humanDisplayName: humanDisplayName,
      humanAvatarKind:
          (humanAvatarKind ?? '').trim().isEmpty ? 'letter' : humanAvatarKind!.trim(),
      humanAvatarValue: humanAvatarValue,
    );
    OfflinePokerRegistry.instance.put(session);
    return session;
  }

  /// Стол по Bluetooth. Хост ведёт игру, гость получает первый вид стола.
  factory OfflinePokerSession.bluetooth(BtTableSetup setup) {
    final session = OfflinePokerSession._(
      gameId: setup.gameId,
      humanUserId: setup.me.authId,
      playerCount: setup.seats.length.clamp(2, 6),
      bluetooth: setup,
    );
    final first = setup.firstView;
    if (first != null) session.btShow(first);
    OfflinePokerRegistry.instance.put(session);
    return session;
  }

  void _startFresh() {
    _botTimer?.cancel();
    _nextHandTimer?.cancel();
    _gone.clear();
    _bustOrder.clear();
    final n = playerCount.clamp(2, 6);
    _playerIds = [
      humanUserId,
      for (var i = 1; i < n; i++)
        isBtTable ? btSeats[i].publicId : 'bot:poker:$i',
    ];
    final heroName = (humanDisplayName ?? '').trim();
    _players = [
      for (var i = 0; i < n; i++)
        if (isBtTable)
          _PlayerMeta(
            id: _playerIds[i],
            displayName: btSeats[i].name,
            avatarKind: btSeats[i].avatarKind,
            avatarValue: btSeats[i].avatarValue,
          )
        else
          _PlayerMeta(
            id: _playerIds[i],
            displayName:
                i == me ? (heroName.isEmpty ? null : heroName) : 'Bot $i',
            avatarKind: i == me ? humanAvatarKind : 'letter',
            avatarValue: i == me ? humanAvatarValue : 'B',
          ),
    ];
    _engine = PokerEngine.newGame(
      playerIds: _playerIds,
      startingChips: startingChips,
      smallBlind: smallBlind,
      bigBlind: bigBlind,
      dealerIndex: _dealer,
      rng: _rng,
    );
  }

  /// «Ещё раз». По Bluetooth новый стол начинает хост — сразу у всех.
  void restart() {
    if (isBtGuest) {
      unawaited(btSend({'type': btActRestart}).catchError((_) {}));
      return;
    }
    btClearRematch();
    _dealer = (_dealer + 1) % playerCount.clamp(2, 6);
    _startFresh();
    _started = false;
    _changed();
    ensureStarted();
  }

  /// Запустить бота, если он ходит первым (UTG-бот на префлопе).
  void ensureStarted() {
    if (isBtGuest) return;
    if (_started) {
      _scheduleBot();
      return;
    }
    _started = true;
    _scheduleBot();
  }

  PokerGameView get view => _guestView ?? toView();

  /// Остался без фишек и в раздаче не участвует — смотрит со стороны.
  bool _busted(int seat) {
    final p = _engine.players[seat];
    if (p.chips > 0) return false;
    return _gone.contains(seat) || p.folded || _engine.handOver;
  }

  /// Стол изменился: запомнить, кто вылетел, и разослать новый вид.
  void _changed() {
    if (isBtTable) {
      for (var seat = 0; seat < _engine.players.length; seat++) {
        if (!_bustOrder.contains(seat) && _busted(seat)) _bustOrder.add(seat);
      }
    }
    notifyListeners();
  }

  /// Итоговое место: последний вылетевший — второй, победитель — первый.
  /// Вдвоём проигравшему место не называем: экран скажет, почему он
  /// проиграл.
  int _placeOf(int seat) {
    final out = _bustOrder.indexOf(seat);
    if (out >= 0) {
      final seats = _engine.players.length;
      return seats > 2 ? seats - out : 0;
    }
    return _engine.tableOver && _engine.players[seat].chips > 0 ? 1 : 0;
  }

  /// Вид стола глазами места [seat]: чужие карманные карты закрыты.
  PokerGameView toView([int seat = me]) {
    final g = _engine;
    final isHandOver = g.handOver || g.isOver;
    final isTableOver = g.tableOver;
    // is_over для UI = весь стол окончен (показываем rematch/итоги).
    final isOver = isTableOver;
    // Contested showdown — карты всем; фолд-вина — только после «Показать».
    final autoReveal = g.street == PokerStreet.showdown;

    final players = <PokerPlayerView>[];
    for (var i = 0; i < g.players.length; i++) {
      final p = g.players[i];
      final meta = _players[i];
      final showHole =
          i == seat || (!p.folded && (autoReveal || p.shown));
      players.add(PokerPlayerView(
        id: p.userId,
        displayName: meta.displayName,
        avatarKind: meta.avatarKind,
        avatarValue: meta.avatarValue,
        seat: p.seat,
        chips: p.chips,
        bet: p.bet,
        folded: p.folded,
        allIn: p.allIn,
        isActing: g.status == PokerStatus.active && i == g.actingIndex,
        shown: p.shown,
        holeCards: showHole
            ? p.hole.map(PokerApiCard.fromCard).toList()
            : null,
      ));
    }

    var legal = const <String>[];
    var callAmount = 0;
    var minRaiseTo = 0;
    var maxRaiseTo = 0;
    if (seat >= 0 && seat < g.players.length) {
      legal = g.legalActions(seat);
      final mp = g.players[seat];
      callAmount = g.currentBet - mp.bet;
      if (callAmount < 0) callAmount = 0;
      if (callAmount > mp.chips) callAmount = mp.chips;
      maxRaiseTo = mp.bet + mp.chips;
      minRaiseTo = g.currentBet + g.minRaise;
      if (minRaiseTo > maxRaiseTo) minRaiseTo = maxRaiseTo;
    }

    // Комбинация зрителя (для подсказки ранга и подсветки карт).
    String? myHandRank;
    List<PokerApiCard> myHandCards = const [];
    final myBest = g.bestHandFor(seat);
    if (myBest != null) {
      myHandRank = pokerHandRankName(myBest.rank);
      myHandCards = myBest.cards.map(PokerApiCard.fromCard).toList();
    }

    // На вскрытии — лучшие комбинации победителей (ранг + 5 карт) для UI.
    final winnerHands = <PokerWinnerHand>[];
    if (isHandOver) {
      for (final wseat in g.winners) {
        if (wseat < 0 || wseat >= g.players.length) continue;
        final hv = g.bestHandFor(wseat);
        winnerHands.add(PokerWinnerHand(
          seat: g.players[wseat].seat,
          rank: hv == null ? null : pokerHandRankName(hv.rank),
          cards: hv == null
              ? const []
              : hv.cards.map(PokerApiCard.fromCard).toList(),
        ));
      }
    }

    return PokerGameView(
      id: gameId,
      status: isOver ? PokerStatus.over : PokerStatus.active,
      street: g.street,
      lobbyId: '',
      chatId: isBtTable && _playerIds.length > 2 ? btLiveGroupChatId : null,
      playerIds: List.of(_playerIds),
      players: players,
      community: g.community.map(PokerApiCard.fromCard).toList(),
      pot: g.pot,
      currentBet: g.currentBet,
      minRaise: g.minRaise,
      smallBlind: g.smallBlind,
      bigBlind: g.bigBlind,
      dealerIndex: g.dealerIndex,
      actingIndex: g.actingIndex,
      myIndex: seat,
      legalActions: legal,
      callAmount: callAmount,
      minRaiseTo: minRaiseTo,
      maxRaiseTo: maxRaiseTo,
      turnTimeSec: 0,
      turnDeadline: 0,
      stakeBronze: 0,
      winners: List.of(g.winners),
      winnerIds: List.of(g.winnerUserIds),
      isOver: isOver,
      // Втроём и больше «сдался» видит только сам ушедший: остальные
      // доигрывали стол без него.
      isForfeit: isOver &&
          (_gone.contains(seat) || (g.players.length == 2 && _gone.isNotEmpty)),
      isTimeout: false,
      handNumber: g.handNumber,
      blindLevel: g.blindLevel,
      handsPerLevel: g.handsPerLevel,
      isHandOver: isHandOver,
      isTableOver: isTableOver,
      canShowCards: g.canShowCards(seat),
      iAmEliminated: isBtTable && !isTableOver && _busted(seat),
      myPlace: isBtTable ? _placeOf(seat) : 0,
      eliminatedOrder: [for (final out in _bustOrder) _playerIds[out]],
      myHandRank: myHandRank,
      myHandCards: myHandCards,
      highlightedCards: myHandCards,
      winnerHands: winnerHands,
    );
  }

  Future<void> showCards() async {
    if (_disposed) return;
    if (isBtGuest) return btSend({'type': _actShow});
    _showSeat(me);
  }

  void _showSeat(int seat) {
    try {
      _engine.showCards(seat);
    } on StateError catch (e) {
      throw GamesException(400, e.message);
    }
    _changed();
  }

  Future<void> applyMove({required String type, int? amount}) async {
    if (_disposed) return;
    if (isBtGuest) {
      return btSend({'type': type, if (amount != null) 'amount': amount});
    }
    _applySeat(me, type: type, amount: amount);
  }

  void _applySeat(int seat, {required String type, int? amount}) {
    if (_engine.isOver) throw GamesException(400, 'game is over');
    if (_engine.actingIndex != seat) {
      throw GamesException(400, 'not your turn');
    }
    try {
      _engine.apply(seat, PokerAction(type, amount: amount ?? 0));
    } on StateError catch (e) {
      throw GamesException(400, e.message);
    }
    _changed();
    _scheduleBot();
    _scheduleNextHandIfNeeded();
  }

  void _scheduleBot() {
    _botTimer?.cancel();
    if (_disposed || _engine.isOver) return;
    final idx = _engine.actingIndex;
    if (idx < 0 || idx >= _engine.players.length) return;
    if (!_engine.players[idx].userId.startsWith('bot:')) return;
    _botTimer = Timer(botDelay, () {
      if (_disposed || _engine.isOver) return;
      final acting = _engine.actingIndex;
      if (acting < 0 || acting >= _engine.players.length) return;
      if (!_engine.players[acting].userId.startsWith('bot:')) return;
      final action = pokerBotAction(_engine);
      try {
        _engine.apply(acting, action);
      } on StateError {
        try {
          _engine.apply(acting, const PokerAction(PokerActionType.fold));
        } catch (_) {}
      }
      _changed();
      _scheduleBot();
      _scheduleNextHandIfNeeded();
    });
  }

  /// После завершения раздачи (но не всего стола) — через паузу стартуем
  /// следующую раздачу тем же составом.
  void _scheduleNextHandIfNeeded() {
    if (_disposed) return;
    if (!_engine.handOver || _engine.tableOver) return;
    if (_nextHandTimer?.isActive ?? false) return;
    _nextHandTimer = Timer(nextHandDelay, () {
      if (_disposed) return;
      if (!_engine.handOver || _engine.tableOver) return;
      try {
        _engine.startNextHand(_rng);
      } on StateError {
        return;
      }
      _changed();
      _scheduleBot();
    });
  }

  Future<void> forfeit() async {
    if (_disposed) return;
    if (isBtGuest) return btSendLeaving({'type': btActForfeit});
    _forfeitSeat(me);
  }

  /// Игрок встаёт из-за стола: фишки сгорают, остальные играют дальше.
  void _forfeitSeat(int seat) {
    if (_engine.tableOver || _gone.contains(seat)) return;
    _botTimer?.cancel();
    _nextHandTimer?.cancel();
    if (isBtTable) _gone.add(seat);
    _engine.forfeitPlayer(seat);
    _changed();
    _scheduleBot();
    _scheduleNextHandIfNeeded();
  }

  static const String _actShow = 'show';

  @override
  bool get btOver =>
      _guestView != null ? _guestView!.isOver : _engine.tableOver;

  @override
  Map<String, dynamic> btView(int seat) => toView(seat).toJson();

  @override
  Future<void> btAct(int seat, Map<String, dynamic> action) async {
    if (_disposed) throw GamesException(404, 'offline game not found');
    final type = action['type'];
    switch (type) {
      case btActRestart:
        return restart();
      case btActRematchOffer:
      case btActRematchAccept:
      case btActRematchDecline:
      case btActRematchCancel:
        final rematch = btHandleRematchAct(seat, '${action['type']}');
        if (rematch == BtRematchActResult.restart) {
          return restart();
        }
        return;
      case btActForfeit:
        return _forfeitSeat(seat);
      case _actShow:
        return _showSeat(seat);
    }
    final amount = action['amount'];
    if (type is! String || (amount != null && amount is! int)) {
      throw GamesException(400, 'bad action');
    }
    _applySeat(seat, type: type, amount: amount as int?);
  }

  @override
  void btSeatLeft(int seat) {
    if (_disposed) return;
    _forfeitSeat(seat);
  }

  @override
  void btShow(Map<String, dynamic> view) {
    if (_disposed) return;
    _guestView = PokerGameView.fromJson(view);
    notifyListeners();
  }

  @override
  void dispose() {
    if (_disposed) return;
    _disposed = true;
    _botTimer?.cancel();
    _nextHandTimer?.cancel();
    OfflinePokerRegistry.instance.remove(gameId);
    btDisposed();
    super.dispose();
  }
}

class _PlayerMeta {
  const _PlayerMeta({
    required this.id,
    this.displayName,
    this.avatarKind = 'letter',
    this.avatarValue,
  });
  final String id;
  final String? displayName;
  final String avatarKind;
  final String? avatarValue;
}

/// Глобальный реестр офлайн-партий покера.
class OfflinePokerRegistry {
  OfflinePokerRegistry._();
  static final OfflinePokerRegistry instance = OfflinePokerRegistry._();

  final Map<String, OfflinePokerSession> _sessions = {};

  void put(OfflinePokerSession s) => _sessions[s.gameId] = s;

  OfflinePokerSession? get(String gameId) => _sessions[gameId];

  OfflinePokerSession? get current =>
      _sessions.isEmpty ? null : _sessions.values.last;

  void remove(String gameId) => _sessions.remove(gameId);

  void disposeAll() {
    final list = List<OfflinePokerSession>.of(_sessions.values);
    _sessions.clear();
    for (final s in list) {
      s.dispose();
    }
  }

  bool isOffline(String gameId) => gameId.startsWith('offline:poker:');
}
