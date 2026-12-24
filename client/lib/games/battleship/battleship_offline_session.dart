import 'dart:async';
import 'dart:math';

import 'package:flutter/foundation.dart';
import 'package:multigames_client/bluetooth/bt_games.dart';
import 'package:multigames_client/bluetooth/bt_table.dart';
import 'package:multigames_client/games/battleship/battleship_repository.dart';
import 'package:multigames_client/games/battleship/battleship_utils.dart';
import 'package:multigames_client/games/battleship/battleship_view_json.dart';
import 'package:multigames_client/games/games_repository.dart'
    show GamesException;

const String kBattleshipOfflineBotId = 'bot:battleship';

/// Попадание в клетку среди кораблей.
bool battleshipIsHit(List<List<int>> ships, int cell) {
  for (final ship in ships) {
    if (ship.contains(cell)) return true;
  }
  return false;
}

/// Все корабли потоплены данными выстрелами.
bool battleshipAllSunk(List<List<int>> ships, List<int> shots) {
  if (ships.isEmpty) return false;
  final hit = shots.toSet();
  for (final ship in ships) {
    for (final c in ship) {
      if (!hit.contains(c)) return false;
    }
  }
  return true;
}

/// Полностью потопленные корабли.
List<List<int>> battleshipCollectSunkShips(
  List<List<int>> ships,
  List<int> shots,
) {
  final hit = shots.toSet();
  return [
    for (final ship in ships)
      if (ship.every(hit.contains)) List<int>.from(ship),
  ];
}

/// Клетки выстрелов, попавшие в корабли.
List<int> battleshipCollectHitCells(
  List<List<int>> ships,
  List<int> shots,
) {
  final out = <int>[
    for (final c in shots)
      if (battleshipIsHit(ships, c)) c,
  ]..sort();
  return out;
}

/// Соседи попаданий (ортогонально), ещё не обстрелянные — как на сервере.
List<int> battleshipBotNeighborCandidates(
  List<List<int>> ships,
  List<int> shots,
) {
  final hitSet = shots.toSet();
  final seen = <int>{};
  final out = <int>[];
  for (final cell in shots) {
    if (!battleshipIsHit(ships, cell)) continue;
    final r = cell ~/ kBattleshipBoardSize;
    final c = cell % kBattleshipBoardSize;
    for (final d in const [
      [-1, 0],
      [1, 0],
      [0, -1],
      [0, 1],
    ]) {
      final rr = r + d[0];
      final cc = c + d[1];
      if (rr < 0 ||
          rr >= kBattleshipBoardSize ||
          cc < 0 ||
          cc >= kBattleshipBoardSize) {
        continue;
      }
      final n = rr * kBattleshipBoardSize + cc;
      if (hitSet.contains(n) || !seen.add(n)) continue;
      out.add(n);
    }
  }
  out.sort();
  return out;
}

/// Выбор выстрела бота: линия попаданий, соседи, шахматный поиск.
int battleshipBotPickShot(
  List<List<int>> ships,
  List<int> shots,
  Random rng,
) {
  final line = _battleshipLineCandidates(ships, shots);
  if (line.isNotEmpty) {
    return line[rng.nextInt(line.length)];
  }
  final cands = battleshipBotNeighborCandidates(ships, shots);
  if (cands.isNotEmpty) {
    return cands[rng.nextInt(cands.length)];
  }
  final hitSet = shots.toSet();
  return _battleshipHuntCell(ships, shots, hitSet, rng);
}

int _battleshipHuntCell(
  List<List<int>> ships,
  List<int> shots,
  Set<int> hitSet,
  Random rng,
) {
  final remaining = _battleshipRemainingLens(ships, shots);
  final scores = List<int>.filled(kBattleshipCellCount, 0);
  for (final length in remaining) {
    _addBattleshipPlacements(scores, hitSet, length);
  }
  var bestScore = 0;
  final best = <int>[];
  final free = <int>[];
  for (var i = 0; i < kBattleshipCellCount; i++) {
    if (hitSet.contains(i)) continue;
    free.add(i);
    if (scores[i] > bestScore) {
      bestScore = scores[i];
      best
        ..clear()
        ..add(i);
    } else if (scores[i] == bestScore && bestScore > 0) {
      best.add(i);
    }
  }
  if (best.isNotEmpty) {
    final picked = _battleshipMinLen(remaining) >= 2
        ? _battleshipPreferEvenParity(best)
        : best;
    return picked[rng.nextInt(picked.length)];
  }
  if (free.isEmpty) {
    throw GamesException(400, 'no cells left');
  }
  return free[rng.nextInt(free.length)];
}

int _battleshipMinLen(List<int> lens) {
  var minLen = 0;
  for (final n in lens) {
    if (n <= 0) continue;
    if (minLen == 0 || n < minLen) minLen = n;
  }
  return minLen == 0 ? 1 : minLen;
}

List<int> _battleshipPreferEvenParity(List<int> cells) {
  final even = <int>[
    for (final cell in cells)
      if ((cell ~/ kBattleshipBoardSize + cell % kBattleshipBoardSize) % 2 == 0)
        cell,
  ];
  return even.isEmpty ? cells : even;
}

List<int> _battleshipRemainingLens(List<List<int>> ships, List<int> shots) {
  final hit = shots.toSet();
  final out = <int>[];
  for (final ship in ships) {
    if (!ship.every(hit.contains)) out.add(ship.length);
  }
  return out.isEmpty ? const [1] : out;
}

void _addBattleshipPlacements(List<int> scores, Set<int> blocked, int length) {
  if (length <= 0) return;
  void place(List<int> cells) {
    for (final cell in cells) {
      if (blocked.contains(cell)) return;
    }
    for (final cell in cells) {
      scores[cell]++;
    }
  }

  for (var r = 0; r < kBattleshipBoardSize; r++) {
    for (var c = 0; c <= kBattleshipBoardSize - length; c++) {
      place(
          [for (var k = 0; k < length; k++) r * kBattleshipBoardSize + c + k]);
    }
  }
  for (var c = 0; c < kBattleshipBoardSize; c++) {
    for (var r = 0; r <= kBattleshipBoardSize - length; r++) {
      place([
        for (var k = 0; k < length; k++) (r + k) * kBattleshipBoardSize + c
      ]);
    }
  }
}

List<int> _battleshipUnsunkHits(List<List<int>> ships, List<int> shots) {
  final hit = shots.toSet();
  final out = <int>[];
  for (final ship in ships) {
    if (ship.every(hit.contains)) continue;
    for (final c in ship) {
      if (hit.contains(c)) out.add(c);
    }
  }
  out.sort();
  return out;
}

List<int> _battleshipLineCandidates(List<List<int>> ships, List<int> shots) {
  final hits = _battleshipUnsunkHits(ships, shots);
  if (hits.length < 2) return const [];
  final hitSet = shots.toSet();
  final seen = <int>{};
  final out = <int>[];
  void add(int cell) {
    if (cell < 0 || cell >= kBattleshipCellCount) return;
    if (hitSet.contains(cell) || !seen.add(cell)) return;
    out.add(cell);
  }

  bool filled(int fixed, int lo, int hi, bool horizontal) {
    for (var x = lo + 1; x < hi; x++) {
      final cell = horizontal
          ? fixed * kBattleshipBoardSize + x
          : x * kBattleshipBoardSize + fixed;
      if (!hitSet.contains(cell)) return false;
    }
    return hi > lo;
  }

  for (var i = 0; i < hits.length; i++) {
    for (var j = i + 1; j < hits.length; j++) {
      final a = hits[i];
      final b = hits[j];
      final ar = a ~/ kBattleshipBoardSize;
      final ac = a % kBattleshipBoardSize;
      final br = b ~/ kBattleshipBoardSize;
      final bc = b % kBattleshipBoardSize;
      if (ar == br) {
        var lo = ac;
        var hi = bc;
        if (lo > hi) {
          final t = lo;
          lo = hi;
          hi = t;
        }
        if (hi - lo == 1 || filled(ar, lo, hi, true)) {
          add(ar * kBattleshipBoardSize + lo - 1);
          add(ar * kBattleshipBoardSize + hi + 1);
        }
      } else if (ac == bc) {
        var lo = ar;
        var hi = br;
        if (lo > hi) {
          final t = lo;
          lo = hi;
          hi = t;
        }
        if (hi - lo == 1 || filled(ac, lo, hi, false)) {
          add((lo - 1) * kBattleshipBoardSize + ac);
          add((hi + 1) * kBattleshipBoardSize + ac);
        }
      }
    }
  }
  out.sort();
  return out;
}

/// Морской бой по Bluetooth: двое, каждый расставляет флот у себя.
final BtGameAdapter battleshipBtAdapter = BtGameAdapter(
  game: 'battleship',
  create: OfflineBattleshipSession.bluetooth,
);

/// Локальная партия Морского боя с ботом или с соседом по Bluetooth — тот же
/// [BattleshipGameView], что онлайн. Место 0 — мы (хост), место 1 — соперник.
class OfflineBattleshipSession extends ChangeNotifier with BtTableMixin {
  OfflineBattleshipSession._({
    required this.gameId,
    required this.humanUserId,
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

  static const Duration botDelay = Duration(seconds: 1);
  static const Duration botHitContinueDelay = Duration(seconds: 1);

  static const int _bot = 1;

  final Random _rng = Random();
  Timer? _botTimer;
  bool _disposed = false;

  BattleshipGameView? _guestView;

  late String _status; // active | over
  late String _phase; // setup | battle
  /// Флоты и готовность по местам.
  late List<List<List<int>>> _ships;
  late List<bool> _ready;

  /// Выстрелы места по флоту соперника.
  late List<List<int>> _shots;

  /// Чей ход, победитель, автор последнего выстрела — места; -1 — никто.
  int _turn = -1;
  int _winner = -1;
  int _lastShotBy = -1;
  bool _forfeit = false;
  bool _draw = false;
  int _lastShot = -1;
  bool _lastShotHit = false;

  static String newGameId() =>
      'offline:battleship:${DateTime.now().microsecondsSinceEpoch}';

  factory OfflineBattleshipSession.create({
    required String humanUserId,
    String? gameId,
  }) {
    final id = gameId ?? newGameId();
    final session = OfflineBattleshipSession._(
      gameId: id,
      humanUserId: humanUserId.trim().isEmpty ? 'local:player' : humanUserId,
    );
    OfflineBattleshipRegistry.instance.put(session);
    return session;
  }

  /// Партия по Bluetooth. Хост ведёт бой, гость получает первый вид стола.
  factory OfflineBattleshipSession.bluetooth(BtTableSetup setup) {
    final session = OfflineBattleshipSession._(
      gameId: setup.gameId,
      humanUserId: setup.me.authId,
      bluetooth: setup,
    );
    final first = setup.firstView;
    if (first != null) session.btShow(first);
    OfflineBattleshipRegistry.instance.put(session);
    return session;
  }

  bool get _vsBot => !isBtTable;

  String _idOf(int seat) {
    if (seat == 0) return humanUserId;
    return _vsBot ? kBattleshipOfflineBotId : btSeats[seat].publicId;
  }

  void _startFresh() {
    _botTimer?.cancel();
    _status = 'active';
    _phase = 'setup';
    _ships = [
      const [],
      if (_vsBot) generateRandomBattleshipShips() else const [],
    ];
    _ready = [false, _vsBot];
    _shots = [[], []];
    _turn = -1;
    _winner = -1;
    _forfeit = false;
    _draw = false;
    btDrawOffer = -1;
    _lastShot = -1;
    _lastShotHit = false;
    _lastShotBy = -1;
  }

  /// «Ещё раз». По Bluetooth новую партию начинает хост — сразу у обоих.
  void restart() {
    if (isBtGuest) {
      unawaited(btSend({'type': btActRestart}).catchError((_) {}));
      return;
    }
    btClearRematch();
    _startFresh();
    notifyListeners();
  }

  BattleshipGameView get view => _guestView ?? toView();

  /// Вид стола глазами места [seat]: свой флот виден, чужой — только
  /// попадания и потопленные корабли (весь — после конца партии).
  BattleshipGameView toView([int seat = 0]) {
    final opp = 1 - seat;
    List<List<int>> copy(List<List<int>> ships) =>
        ships.map((s) => List<int>.from(s)).toList();
    final myShips = _ready[seat] || _phase != 'setup'
        ? copy(_ships[seat])
        : const <List<int>>[];
    final showOppFleet =
        _status == 'over' ? copy(_ships[opp]) : const <List<int>>[];
    String? idOrNull(int who) => who < 0 ? null : _idOf(who);

    return BattleshipGameView(
      id: gameId,
      status: _status,
      phase: _phase,
      lobbyId: '',
      p1UserId: _idOf(0),
      p2UserId: _idOf(1),
      p1Ready: _ready[0],
      p2Ready: _ready[1],
      myShips: myShips,
      myShots: List<int>.from(_shots[seat]),
      myHits: battleshipCollectHitCells(_ships[opp], _shots[seat]),
      opponentShots: List<int>.from(_shots[opp]),
      opponentShipsHit: battleshipCollectHitCells(_ships[seat], _shots[opp]),
      opponentSunkShips: battleshipCollectSunkShips(_ships[opp], _shots[seat]),
      opponentShips: showOppFleet,
      isMyTurn: _phase == 'battle' && _status == 'active' && _turn == seat,
      turn: idOrNull(_turn) ?? '',
      turnTimeSec: 0,
      turnDeadline: 0,
      setupDeadline: 0,
      setupSecondsLeft: 0,
      stakeBronze: 0,
      winner: idOrNull(_winner),
      forfeit: _forfeit,
      draw: _draw,
      drawOfferBy: idOrNull(btDrawOffer),
      lastShot: _lastShot,
      lastShotHit: _lastShotHit,
      lastShotBy: idOrNull(_lastShotBy),
      p1DisplayName: btName(0, seat),
      p2DisplayName: _vsBot ? 'Bot' : btName(1, seat),
      p1AvatarKind: _vsBot ? 'letter' : btSeats[0].avatarKind,
      p2AvatarKind: _vsBot ? 'letter' : btSeats[1].avatarKind,
      p1AvatarValue: _vsBot ? null : btSeats[0].avatarValue,
      p2AvatarValue: _vsBot ? 'B' : btSeats[1].avatarValue,
    );
  }

  void _beginBattle() {
    _phase = 'battle';
    // Как онлайн: случайный первый ход.
    _turn = _rng.nextInt(2);
    _scheduleBot();
  }

  /// Расстановка. У гостя по Bluetooth уходит хосту; ответ приходит уже
  /// после нового вида стола.
  Future<BattleshipGameView> placeShips(List<List<int>> ships) async {
    if (_disposed) throw GamesException(404, 'offline game not found');
    if (isBtGuest) {
      await btSend({'type': 'place', 'ships': ships});
      return view;
    }
    _place(0, ships);
    return view;
  }

  void _place(int seat, List<List<int>> ships) {
    if (_status != 'active' || _phase != 'setup') {
      throw GamesException(400, 'not in setup');
    }
    if (_ready[seat]) {
      throw GamesException(400, 'already ready');
    }
    if (!validateBattleshipShips(ships)) {
      throw GamesException(400, 'invalid ships');
    }
    _ships[seat] = ships.map((s) => List<int>.from(s)).toList();
    _ready[seat] = true;
    if (_ready[0] && _ready[1]) {
      _beginBattle();
    }
    notifyListeners();
  }

  Future<BattleshipGameView> shoot(int cell) async {
    if (_disposed) throw GamesException(404, 'offline game not found');
    if (isBtGuest) {
      await btSend({'type': 'shoot', 'cell': cell});
      return view;
    }
    _shoot(0, cell);
    return view;
  }

  void _shoot(int seat, int cell) {
    if (_status != 'active' || _phase != 'battle') {
      throw GamesException(400, 'not in battle');
    }
    if (_turn != seat) {
      throw GamesException(400, 'not your turn');
    }
    if (cell < 0 || cell >= kBattleshipCellCount) {
      throw GamesException(400, 'invalid cell');
    }
    if (_shots[seat].contains(cell)) {
      throw GamesException(400, 'already shot');
    }
    _applyShot(seat, cell);
    notifyListeners();
    _scheduleBot();
  }

  void _applyShot(int shooter, int cell) {
    final target = _ships[1 - shooter];
    final shots = _shots[shooter]..add(cell);
    final hit = battleshipIsHit(target, cell);
    _lastShot = cell;
    _lastShotHit = hit;
    _lastShotBy = shooter;
    // Как на сервере: любой выстрел снимает предложение ничьей.
    btDrawOffer = -1;
    if (battleshipAllSunk(target, shots)) {
      _status = 'over';
      _winner = shooter;
      _turn = -1;
      _botTimer?.cancel();
      return;
    }
    // Попадание — ещё один ход того же игрока.
    if (!hit) _turn = 1 - shooter;
  }

  void _scheduleBot() {
    _botTimer?.cancel();
    if (!_vsBot) return;
    if (_disposed || _status != 'active' || _phase != 'battle') return;
    if (_turn != _bot) return;
    final delay =
        _lastShotBy == _bot && _lastShotHit ? botHitContinueDelay : botDelay;
    _botTimer = Timer(delay, () {
      if (_disposed || _status != 'active') return;
      if (_turn != _bot) return;
      try {
        final cell = battleshipBotPickShot(_ships[0], _shots[_bot], _rng);
        _applyShot(_bot, cell);
      } catch (_) {
        return;
      }
      notifyListeners();
      _scheduleBot();
    });
  }

  Future<BattleshipGameView> forfeit() async {
    if (_disposed) throw GamesException(404, 'offline game not found');
    if (isBtGuest) {
      await btSendLeaving({'type': btActForfeit});
      return view;
    }
    _forfeitSeat(0);
    return view;
  }

  void _forfeitSeat(int seat) {
    if (_status == 'over') return;
    _botTimer?.cancel();
    _status = 'over';
    _forfeit = true;
    _winner = 1 - seat;
    _turn = -1;
    btDrawOffer = -1;
    notifyListeners();
  }

  /// Ничья по согласию — только с живым соперником и только в бою.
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

  void _requireDrawable() {
    if (_vsBot) throw GamesException(400, 'no opponent to offer a draw');
    if (_status != 'active' || _phase != 'battle') {
      throw GamesException(400, 'not in battle');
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
    _status = 'over';
    _draw = true;
    _winner = -1;
    _turn = -1;
  }

  @override
  bool get btOver =>
      _guestView != null ? _guestView!.isOver : _status == 'over';

  @override
  Map<String, dynamic> btView(int seat) => toView(seat).toJson();

  @override
  Future<void> btAct(int seat, Map<String, dynamic> action) async {
    if (_disposed) throw GamesException(404, 'offline game not found');
    switch (action['type']) {
      case 'place':
        _place(seat, _parseShips(action['ships']));
      case 'shoot':
        final cell = action['cell'];
        if (cell is! int) throw GamesException(400, 'invalid cell');
        _shoot(seat, cell);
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

  static List<List<int>> _parseShips(Object? raw) {
    if (raw is! List) throw GamesException(400, 'invalid ships');
    final ships = <List<int>>[];
    for (final ship in raw) {
      if (ship is! List || ship.any((cell) => cell is! int)) {
        throw GamesException(400, 'invalid ships');
      }
      ships.add(ship.cast<int>());
    }
    return ships;
  }

  @override
  void btSeatLeft(int seat) {
    if (!_disposed) _forfeitSeat(seat);
  }

  @override
  void btShow(Map<String, dynamic> view) {
    if (_disposed) return;
    _guestView = BattleshipGameView.fromJson(view);
    notifyListeners();
  }

  @override
  void dispose() {
    if (_disposed) return;
    _disposed = true;
    _botTimer?.cancel();
    OfflineBattleshipRegistry.instance.remove(gameId);
    btDisposed();
    super.dispose();
  }
}

/// Глобальный реестр офлайн-партий Морского боя.
class OfflineBattleshipRegistry {
  OfflineBattleshipRegistry._();
  static final OfflineBattleshipRegistry instance =
      OfflineBattleshipRegistry._();

  final Map<String, OfflineBattleshipSession> _sessions = {};

  void put(OfflineBattleshipSession s) => _sessions[s.gameId] = s;

  OfflineBattleshipSession? get(String gameId) => _sessions[gameId];

  OfflineBattleshipSession? get current =>
      _sessions.isEmpty ? null : _sessions.values.last;

  void remove(String gameId) => _sessions.remove(gameId);

  void disposeAll() {
    final list = List<OfflineBattleshipSession>.of(_sessions.values);
    _sessions.clear();
    for (final s in list) {
      s.dispose();
    }
  }

  bool isOffline(String gameId) => gameId.startsWith('offline:battleship:');
}
