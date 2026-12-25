import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:multigames_client/bluetooth/bt_games.dart';
import 'package:multigames_client/bluetooth/bt_group_chat.dart';
import 'package:multigames_client/bluetooth/bt_table.dart';
import 'package:multigames_client/games/durak/card.dart';
import 'package:multigames_client/games/durak/durak_bot.dart';
import 'package:multigames_client/games/durak/durak_engine.dart';
import 'package:multigames_client/games/durak/durak_hand_sort.dart';
import 'package:multigames_client/games/durak/durak_repository.dart';
import 'package:multigames_client/games/durak/durak_rules.dart';
import 'package:multigames_client/games/durak/durak_view_json.dart';
import 'package:multigames_client/games/games_repository.dart'
    show GamesException;

/// Дурак по Bluetooth: за столом те, кто собрался в лобби (2–4), без ботов.
final BtGameAdapter durakBtAdapter = BtGameAdapter(
  game: 'durak',
  create: OfflineDurakSession.bluetooth,
  maxPlayers: (settings) =>
      (int.tryParse(settings['players'] ?? '') ?? 2).clamp(2, 4),
  playersKey: 'players',
);

/// Локальная партия Дурака — тот же [DurakGameView], что и онлайн.
/// С ботами либо, по Bluetooth, с людьми: тогда партию ведёт хост.
class OfflineDurakSession extends ChangeNotifier with BtTableMixin {
  OfflineDurakSession._({
    required this.gameId,
    required this.humanUserId,
    required this.deckSize,
    required this.playerCount,
    required this.mode,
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
  final int deckSize;
  final int playerCount;
  final String mode;

  static const int me = 0;
  static const Duration botDelay = Duration(milliseconds: 650);
  static const Duration botHoldRetry = Duration(milliseconds: 400);
  static const Duration bitoRevealDelay = Duration(milliseconds: 1400);
  static const Duration takeRevealDelay = Duration(milliseconds: 1000);
  static const Duration lastTrickRevealDelay = Duration(seconds: 2);

  /// Как [OpeningDealGrace] на сервере — боты не ходят во время стартовой раздачи.
  static Duration openingDealGrace(int players, {int extraCards = 0}) {
    final p = players.clamp(2, 4);
    final extra = extraCards.clamp(0, 24);
    return Duration(
      milliseconds: 1500 + 6 * p * 280 + 800 + 1600 + extra * 220,
    );
  }

  late DurakGame _game;
  late List<DurakBot> _bots;
  late List<String> _playerIds;
  late List<DurakPlayerMeta> _players;
  Timer? _botTimer;
  Timer? _revealTimer;
  bool _disposed = false;
  bool _lastWasTake = false;
  bool _dealGraceDone = false;
  bool _fxHold = false;
  String? _revealPhase; // bito_reveal | take_reveal

  /// По Bluetooth: место, которое сдалось или ушло, — оно и «дурак».
  int _forfeitedSeat = -1;
  bool _agreedDraw = false;

  DurakGameView? _guestView;

  DurakGame get engine => _game;

  static String newGameId() =>
      'offline:durak:${DateTime.now().microsecondsSinceEpoch}';

  factory OfflineDurakSession.create({
    required String humanUserId,
    int deckSize = 36,
    int playerCount = 2,
    String mode = durakModePodkidnoi,
    String? gameId,
  }) {
    final id = gameId ?? newGameId();
    final session = OfflineDurakSession._(
      gameId: id,
      humanUserId: humanUserId.trim().isEmpty ? 'local:player' : humanUserId,
      deckSize: deckSize,
      playerCount: playerCount.clamp(2, 4),
      mode: mode == durakModePerevodnoi
          ? durakModePerevodnoi
          : durakModePodkidnoi,
    );
    OfflineDurakRegistry.instance.put(session);
    return session;
  }

  /// Партия по Bluetooth. Хост ведёт игру, гость получает первый вид стола.
  factory OfflineDurakSession.bluetooth(BtTableSetup setup) {
    final players = setup.seats.length.clamp(2, 4);
    final session = OfflineDurakSession._(
      gameId: setup.gameId,
      humanUserId: setup.me.authId,
      deckSize: durakClampDeckForPlayers(
        players,
        int.tryParse(setup.settings['deck'] ?? '') ?? 36,
      ),
      playerCount: players,
      mode: setup.settings['mode'] == durakModePerevodnoi
          ? durakModePerevodnoi
          : durakModePodkidnoi,
      bluetooth: setup,
    );
    final first = setup.firstView;
    if (first != null) session.btShow(first);
    OfflineDurakRegistry.instance.put(session);
    return session;
  }

  void _startFresh() {
    _botTimer?.cancel();
    _revealTimer?.cancel();
    _revealPhase = null;
    _lastWasTake = false;
    _dealGraceDone = false;
    _fxHold = false;
    _forfeitedSeat = -1;
    _agreedDraw = false;
    btDrawOffer = -1;
    final n = playerCount.clamp(2, 4);
    _game = DurakGame.startNew(
      playerCount: n,
      deckSize: deckSize,
      mode: mode,
    );
    _bots = [
      if (!isBtTable)
        for (var i = 1; i < n; i++) DurakBot(index: i),
    ];
    _playerIds = [
      humanUserId,
      for (var i = 1; i < n; i++)
        isBtTable ? btSeats[i].publicId : 'bot:durak:$i',
    ];
    _players = [
      for (var i = 0; i < n; i++)
        if (isBtTable)
          DurakPlayerMeta(
            id: _playerIds[i],
            displayName: btSeats[i].name,
            avatarKind: btSeats[i].avatarKind,
            avatarValue: btSeats[i].avatarValue,
          )
        else
          DurakPlayerMeta(
            id: _playerIds[i],
            displayName: i == me ? null : 'Bot $i',
            avatarKind: 'letter',
            avatarValue: i == me ? null : 'B',
          ),
    ];
  }

  /// «Ещё раз». По Bluetooth новую партию начинает хост — сразу у всех.
  void restart() {
    if (isBtGuest) {
      unawaited(btSend({'type': btActRestart}).catchError((_) {}));
      return;
    }
    btClearRematch();
    _startFresh();
    notifyListeners();
    _scheduleBot();
  }

  DurakGameView get view => _guestView ?? toView();

  /// Вид стола глазами места [seat]: чужие руки закрыты.
  DurakGameView toView([int seat = me]) {
    final over = _game.isOver || _agreedDraw;
    final g = _game;
    // Козырь задан при раздаче. Когда последние карты уходят в руку,
    // колода пустеет — подставлять верх биты нельзя, иначе на столе
    // внезапно оказывается другая карта.
    final trumpCard = g.trumpCard;
    final phase = _revealPhase ?? _phaseOf(g.turn);
    final hands = <DurakHandView>[
      for (var i = 0; i < g.playerCount; i++)
        i == seat
            ? DurakHandView(
                count: g.hands[i].length,
                cards: g.hands[i].map(DurakApiCard.fromCard).toList(),
              )
            : DurakHandView(count: g.hands[i].length),
    ];
    final legalAttack = <DurakApiCard>[];
    final legalDefend = <DurakApiCard>[];
    final legalTransfer = <DurakApiCard>[];
    var canThrow = false;
    if (_revealPhase == null && !over && g.isAlive(seat)) {
      for (final c in g.hands[seat]) {
        if (g.canAttackWith(c, seat)) {
          legalAttack.add(DurakApiCard.fromCard(c));
        }
        if (g.canDefendWith(c, seat)) {
          legalDefend.add(DurakApiCard.fromCard(c));
        }
      }
      legalTransfer.addAll(
        g.legalTransferCards(seat).map(DurakApiCard.fromCard),
      );
      canThrow = g.canThrowIn(seat);
    }
    return DurakGameView(
      id: gameId,
      status: over ? 'finished' : 'active',
      lobbyId: '',
      chatId: isBtTable && _playerIds.length > 2 ? btLiveGroupChatId : null,
      mode: g.mode,
      deckSize: deckSize,
      playerIds: List.of(_playerIds),
      players: List.of(_players),
      hands: hands,
      deckCount: g.deck.length,
      trumpSuit: _suitLetter(g.trump),
      trumpCard: DurakApiCard.fromCard(trumpCard),
      table: [
        for (final p in g.table)
          DurakTablePairApi(
            attack: DurakApiCard.fromCard(p.attack),
            defense:
                p.defense == null ? null : DurakApiCard.fromCard(p.defense!),
          ),
      ],
      bitoCount: g.bito.length,
      attackerIndex: g.attackerIndex,
      defenderIndex: g.defenderIndex,
      phase: phase,
      myIndex: seat,
      legalAttack: legalAttack,
      legalDefend: legalDefend,
      legalTransfer: legalTransfer,
      canThrowIn: canThrow,
      throwerIndex: g.throwerIndex,
      turnActorIdx: over ? -1 : _turnActor(g, phase),
      loserIndex: g.loserIndex ?? -1,
      finished: List.of(g.finishedIndices),
      eliminated: [if (_forfeitedSeat >= 0) _forfeitedSeat],
      turnTimeSec: 0,
      turnDeadline: 0,
      stakeBronze: 0,
      isDraw: g.endedInDraw || _agreedDraw,
      isForfeit: _forfeitedSeat >= 0,
      isTimeout: false,
      drawOfferBy: btDrawOffer >= 0 ? _playerIds[btDrawOffer] : '',
      lastWasTake: _lastWasTake,
      firstRound: g.firstRound,
      tiedLeaders: 0,
      leadTrump: _leadTrumpCard(g),
    );
  }

  static DurakApiCard? _leadTrumpCard(DurakGame g) {
    if (!g.firstRound || g.table.isNotEmpty || g.isOver) return null;
    if (g.attackerIndex < 0 || g.attackerIndex >= g.hands.length) return null;
    final card = lowestTrumpInHand(g.hands[g.attackerIndex], g.trump);
    return card == null ? null : DurakApiCard.fromCard(card);
  }

  static String _suitLetter(Suit s) => switch (s) {
        Suit.hearts => 'H',
        Suit.diamonds => 'D',
        Suit.clubs => 'C',
        Suit.spades => 'S',
      };

  static String _phaseOf(DurakTurn t) => switch (t) {
        DurakTurn.attacker => 'attack',
        DurakTurn.defender => 'defend',
        DurakTurn.throwIn => 'throw_in',
        DurakTurn.attackerFollowUp => 'attack_follow',
        DurakTurn.takeFollowUp => 'take_follow',
        DurakTurn.bitoReveal => 'bito_reveal',
        DurakTurn.takeReveal => 'take_reveal',
      };

  static int _turnActor(DurakGame g, String phase) {
    if (phase == 'bito_reveal' || phase == 'take_reveal') return -1;
    if (g.isOver) return -1;
    switch (phase) {
      case 'defend':
        return g.defenderIndex;
      case 'throw_in':
      case 'attack_follow':
      case 'take_follow':
        return g.throwerIndex;
      default:
        return g.attackerIndex;
    }
  }

  Future<void> applyMove({
    required String type,
    PlayingCard? card,
    List<PlayingCard>? cards,
    int? pairIndex,
  }) async {
    if (_disposed) return;
    if (isBtGuest) {
      return btSend({
        'type': type,
        if (cards != null && cards.isNotEmpty)
          'cards': [for (final c in cards) DurakApiCard.fromCard(c).toJson()]
        else if (card != null)
          'card': DurakApiCard.fromCard(card).toJson(),
        if (pairIndex != null) 'pair_index': pairIndex,
      });
    }
    _applySeat(me, type: type, card: card, cards: cards, pairIndex: pairIndex);
  }

  /// Ход места [seat]. Движок сам проверяет, что ходит тот, чья очередь.
  void _applySeat(
    int seat, {
    required String type,
    PlayingCard? card,
    List<PlayingCard>? cards,
    int? pairIndex,
  }) {
    if (_revealPhase != null) {
      throw GamesException(400, 'wait');
    }
    if (_game.isOver || _agreedDraw) {
      throw GamesException(400, 'game is over');
    }
    _dealGraceDone = true;
    try {
      switch (type) {
        case 'attack':
          final batch = (cards != null && cards.isNotEmpty)
              ? cards
              : (card != null ? [card] : <PlayingCard>[]);
          _game.attackMany(batch, playerIndex: seat);
          _lastWasTake = false;
        case 'defend':
          if (card == null) {
            throw GamesException(400, 'card required');
          }
          _game.defend(card, playerIndex: seat, pairIndex: pairIndex);
          _lastWasTake = false;
        case 'transfer':
          if (card == null) {
            throw GamesException(400, 'card required');
          }
          _game.transfer(card, playerIndex: seat);
          _lastWasTake = false;
        case 'take':
          // Движок не спрашивает, кто берёт: это решает только защитник.
          if (seat != _game.defenderIndex) {
            throw GamesException(400, 'not your turn');
          }
          _game.take();
          // Как на сервере: «Беру» ещё не забирает стол. Флаг включится,
          // когда пауза показа закончится и стол опустеет.
          _lastWasTake = false;
        case 'bito':
          _applyBito(seat);
        case 'done':
          if (_game.turn == DurakTurn.throwIn) {
            _game.confirmThrowAll(playerIndex: seat);
            _lastWasTake = false;
          } else {
            _applyConfirmTake(seat);
          }
        case 'pass':
          throw GamesException(400, 'pass disabled');
        default:
          throw GamesException(400, 'unknown move $type');
      }
    } on DurakRuleError catch (e) {
      throw GamesException(400, e.message);
    }
    // Как на сервере: любой ход снимает предложение ничьей.
    btDrawOffer = -1;
    _handleEngineReveal();
    notifyListeners();
    if (_revealPhase == null) {
      _scheduleBot();
    }
  }

  void _applyBito(int player) {
    _game.sayBito(playerIndex: player);
    if (_game.turn == DurakTurn.bitoReveal) {
      _beginReveal('bito_reveal', wasTake: false);
    } else {
      _lastWasTake = false;
    }
  }

  void _applyConfirmTake(int player) {
    _game.confirmTake(playerIndex: player);
    if (_game.turn == DurakTurn.takeReveal) {
      _beginReveal('take_reveal', wasTake: true);
    }
  }

  void _handleEngineReveal() {
    if (_game.turn == DurakTurn.bitoReveal) {
      _beginReveal('bito_reveal', wasTake: false);
    } else if (_game.turn == DurakTurn.takeReveal) {
      _beginReveal('take_reveal', wasTake: true);
    }
  }

  void _beginReveal(String phase, {required bool wasTake}) {
    if (_revealPhase != null) return;
    _revealPhase = phase;
    // Онлайн ставит last_was_take вместе с пустым столом, после паузы.
    // Если включить флаг раньше, клиент не увидит переход и оставит
    // копию карт на столе, хотя они уже в руке.
    if (!wasTake) _lastWasTake = false;
    _revealTimer?.cancel();
    final delay = _game.completingRevealEndsMatch()
        ? lastTrickRevealDelay
        : (wasTake ? takeRevealDelay : bitoRevealDelay);
    _revealTimer = Timer(delay, () {
      if (_disposed) return;
      try {
        _game.completeReveal();
      } catch (_) {}
      _revealPhase = null;
      if (wasTake) _lastWasTake = true;
      notifyListeners();
      _scheduleBot();
    });
  }

  int? _actingBotIndex() {
    if (_game.isOver || _revealPhase != null) return null;
    if (_game.turn == DurakTurn.bitoReveal ||
        _game.turn == DurakTurn.takeReveal) {
      return null;
    }
    if (_game.turn == DurakTurn.defender) {
      if (_game.defenderIndex != me && _game.isAlive(_game.defenderIndex)) {
        return _game.defenderIndex;
      }
      if (_game.canThrowIn(_game.attackerIndex) && _game.attackerIndex != me) {
        return _game.attackerIndex;
      }
      return null;
    }
    if (_game.turn == DurakTurn.attacker) {
      return _game.attackerIndex == me ? null : _game.attackerIndex;
    }
    if (_game.turn == DurakTurn.throwIn ||
        _game.turn == DurakTurn.attackerFollowUp ||
        _game.turn == DurakTurn.takeFollowUp) {
      return _game.throwerIndex == me ? null : _game.throwerIndex;
    }
    return null;
  }

  /// Экран крутит раздачу/биту/веер — боты ждут, как онлайн ждёт OpeningDealGrace.
  void setFxHold(bool hold) {
    if (_disposed) return;
    if (_fxHold == hold) return;
    _fxHold = hold;
    if (!hold) _scheduleBot();
  }

  /// Дождаться конца паузы бито/взятия — стол уходит в отбой или в руку.
  ///
  /// По завершении [notifyListeners] уже с пустым столом. UI должен
  /// заранее поставить hold, иначе кадр без карт и полёт из старых froms.
  Future<DurakGameView> waitUntilRevealDone({
    Duration timeout = const Duration(seconds: 3),
  }) async {
    // У гостя паузу ведёт хост: ждём вид, где стол уже разобран.
    bool revealing() =>
        isBtGuest ? view.isTableReveal && !view.isOver : _revealPhase != null;
    if (_disposed || !revealing()) return view;
    final done = Completer<DurakGameView>();
    void onChanged() {
      if (!revealing() && !done.isCompleted) {
        done.complete(view);
      }
    }

    addListener(onChanged);
    try {
      return await done.future.timeout(timeout, onTimeout: () => view);
    } finally {
      removeListener(onChanged);
    }
  }

  /// Стартовая раздача на клиенте закончилась — можно пускать ботов.
  void markDealReady() {
    if (_disposed) return;
    _dealGraceDone = true;
    _scheduleBot();
  }

  @visibleForTesting
  bool get debugFxHold => _fxHold;

  @visibleForTesting
  bool get debugDealGraceDone => _dealGraceDone;

  @visibleForTesting
  bool get debugBotTimerActive => _botTimer?.isActive == true;

  /// «Бито»/«Готово» не двигают карту — их нельзя глушить застрявшим FX-hold.
  bool _botMayActDespiteHold(int botIdx) {
    if (_game.throwerIndex != botIdx) return false;
    return _game.canAttackerSayBito || _game.canAttackerConfirmTake;
  }

  void _scheduleBot() {
    _botTimer?.cancel();
    // По Bluetooth за столом только люди — ходить за них некому.
    if (isBtTable) return;
    if (_disposed || _game.isOver || _revealPhase != null) return;
    if (!_dealGraceDone) return;
    final botIdx = _actingBotIndex();
    if (botIdx == null) return;
    final held = _fxHold && !_botMayActDespiteHold(botIdx);
    _botTimer = Timer(held ? botHoldRetry : botDelay, () {
      if (_disposed || _revealPhase != null) return;
      final liveIdx = _actingBotIndex();
      if (liveIdx == null) return;
      if (_fxHold && !_botMayActDespiteHold(liveIdx)) {
        _scheduleBot();
        return;
      }
      DurakBot? bot;
      for (final b in _bots) {
        if (b.index == liveIdx) {
          bot = b;
          break;
        }
      }
      final acted = bot?.step(_game) ?? false;
      if (!acted) {
        if (_game.canConfirmThrowAll && _game.throwerIndex == liveIdx) {
          _game.confirmThrowAll(playerIndex: liveIdx);
        } else if (_game.canAttackerSayBito && _game.throwerIndex == liveIdx) {
          _applyBito(liveIdx);
        } else if (_game.canAttackerConfirmTake &&
            _game.throwerIndex == liveIdx) {
          _applyConfirmTake(liveIdx);
        }
      } else {
        // Bot may have called take/bito/confirm via engine — sync reveal.
        if (_game.turn == DurakTurn.bitoReveal) {
          _beginReveal('bito_reveal', wasTake: false);
        } else if (_game.turn == DurakTurn.takeReveal) {
          _beginReveal('take_reveal', wasTake: true);
        }
      }
      _handleEngineReveal();
      notifyListeners();
      if (_revealPhase == null) {
        _scheduleBot();
      }
    });
  }

  Future<void> forfeit() async {
    if (_disposed) return;
    if (isBtGuest) return btSendLeaving({'type': btActForfeit});
    _forfeitSeat(me);
  }

  /// Сдавшийся — «дурак». По Bluetooth партия на этом кончается для всех:
  /// доигрывать без него движок не умеет.
  void _forfeitSeat(int seat) {
    if (_game.isOver || _agreedDraw) return;
    _botTimer?.cancel();
    _revealTimer?.cancel();
    _revealPhase = null;
    _game.loserIndex = seat;
    _game.endedInDraw = false;
    if (isBtTable) _forfeitedSeat = seat;
    btDrawOffer = -1;
    notifyListeners();
  }

  /// Ничья по согласию — только вдвоём и только с человеком.
  Future<void> offerDraw() async {
    if (_disposed) throw GamesException(404, 'offline game not found');
    if (isBtGuest) return btSend({'type': btActDrawOffer});
    _offerDraw(me);
  }

  Future<void> acceptDraw() async {
    if (_disposed) throw GamesException(404, 'offline game not found');
    if (isBtGuest) return btSend({'type': btActDrawAccept});
    _acceptDraw(me);
  }

  void _requireDrawable() {
    if (!isBtTable || playerCount != 2) {
      throw GamesException(400, 'no opponent to offer a draw');
    }
    if (_game.isOver || _agreedDraw) {
      throw GamesException(400, 'game is over');
    }
  }

  void _offerDraw(int seat) {
    _requireDrawable();
    if (btDrawOffered(seat)) _agreeDraw();
    notifyListeners();
  }

  void _acceptDraw(int seat) {
    _requireDrawable();
    btDrawAccepted(seat);
    _agreeDraw();
    notifyListeners();
  }

  void _agreeDraw() {
    _revealTimer?.cancel();
    _revealPhase = null;
    _agreedDraw = true;
  }

  @override
  bool get btOver =>
      _guestView != null ? _guestView!.isOver : _game.isOver || _agreedDraw;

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
      case btActDrawOffer:
        return _offerDraw(seat);
      case btActDrawAccept:
        return _acceptDraw(seat);
    }
    final pair = action['pair_index'];
    if (type is! String || (pair != null && pair is! int)) {
      throw GamesException(400, 'bad action');
    }
    final many = action['cards'];
    _applySeat(
      seat,
      type: type,
      card: _parseCard(action['card']),
      cards: many is List ? [for (final c in many) _parseCard(c)!] : null,
      pairIndex: pair as int?,
    );
  }

  static PlayingCard? _parseCard(Object? raw) {
    if (raw == null) return null;
    if (raw is! Map || raw['rank'] is! int || raw['suit'] is! String) {
      throw GamesException(400, 'bad card');
    }
    final rank = raw['rank'] as int;
    if (rank < 2 || rank > 14 || !'HDCS'.contains(raw['suit'] as String)) {
      throw GamesException(400, 'bad card');
    }
    return DurakApiCard(rank, raw['suit'] as String).toPlayingCard();
  }

  @override
  void btSeatLeft(int seat) {
    if (_disposed) return;
    _forfeitSeat(seat);
  }

  @override
  void btShow(Map<String, dynamic> view) {
    if (_disposed) return;
    _guestView = DurakGameView.fromJson(view);
    notifyListeners();
  }

  @override
  void dispose() {
    if (_disposed) return;
    _disposed = true;
    _botTimer?.cancel();
    _revealTimer?.cancel();
    OfflineDurakRegistry.instance.remove(gameId);
    btDisposed();
    super.dispose();
  }

  /// Стартовать ботов после анимации раздачи (как OpeningDealGrace онлайн).
  void ensureStarted() {
    if (isBtTable) return;
    if (_dealGraceDone) {
      _scheduleBot();
      return;
    }
    if (_botTimer?.isActive == true) return;
    var extra = 0;
    for (final h in _game.hands) {
      if (h.length > 6) extra += h.length - 6;
    }
    _botTimer = Timer(openingDealGrace(playerCount, extraCards: extra), () {
      if (_disposed) return;
      _dealGraceDone = true;
      _scheduleBot();
    });
  }
}

/// Глобальный реестр офлайн-партий Дурака (без Riverpod в repository).
class OfflineDurakRegistry {
  OfflineDurakRegistry._();
  static final OfflineDurakRegistry instance = OfflineDurakRegistry._();

  final Map<String, OfflineDurakSession> _sessions = {};

  void put(OfflineDurakSession s) => _sessions[s.gameId] = s;

  OfflineDurakSession? get(String gameId) => _sessions[gameId];

  OfflineDurakSession? get current =>
      _sessions.isEmpty ? null : _sessions.values.last;

  void remove(String gameId) => _sessions.remove(gameId);

  void disposeAll() {
    final list = List<OfflineDurakSession>.of(_sessions.values);
    _sessions.clear();
    for (final s in list) {
      s.dispose();
    }
  }

  bool isOffline(String gameId) => gameId.startsWith('offline:durak:');
}
