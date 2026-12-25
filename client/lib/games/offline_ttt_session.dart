import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:multigames_client/bluetooth/bt_games.dart';
import 'package:multigames_client/bluetooth/bt_group_chat.dart';
import 'package:multigames_client/bluetooth/bt_table.dart';
import 'package:multigames_client/game_engine/game_engine.dart';
import 'package:multigames_client/games/games_repository.dart';
import 'package:multigames_client/games/offline_tictactoe.dart';
import 'package:multigames_client/games/ttt_view_json.dart';
import 'package:shared_preferences/shared_preferences.dart';

const _keyLastHumanStarted = 'offline_ttt_last_human_started';

/// Префиксы id локальных партий: с ботами и по Bluetooth (по id игры).
const String kTttOfflinePrefix = 'offline:ttt:';
const String kTttBluetoothPrefix = 'offline:tictactoe:';

/// Крестики по Bluetooth. Вариант задаёт число меток: кому не хватило
/// соседа, за того ходит бот.
final BtGameAdapter tictactoeBtAdapter = BtGameAdapter(
  game: 'tictactoe',
  create: OfflineTttSession.bluetooth,
  maxPlayers: (settings) =>
      configForVariant(parseVariant(settings['variant'])).maxPlayers,
);

/// Локальная партия крестиков с ботами или с соседями по Bluetooth — тот же
/// [GameStateItem], что и онлайн.
class OfflineTttSession extends ChangeNotifier with BtTableMixin {
  OfflineTttSession._({
    required this.gameId,
    required this.humanUserId,
    required this.variant,
    required this.gridSize,
    required this.swapRule,
    required this.firstMoveRestriction,
    required OfflineTicTacToeGame game,
  }) : _game = game;

  @override
  final String gameId;
  final String humanUserId;
  final String variant;
  final int gridSize;
  final bool swapRule;
  final bool firstMoveRestriction;

  OfflineTicTacToeGame _game;
  Timer? _botTimer;
  bool _disposed = false;

  GameStateItem? _guestView;

  /// Стол по Bluetooth: с какой метки начинается рассадка. Сдвигается
  /// с каждой новой партией, чтобы первым ходили по очереди.
  int _btShift = 0;

  /// Места, чьи игроки ушли: за них доигрывает бот.
  final Set<int> _btGone = {};
  bool _forfeited = false;

  static const Duration botDelay = Duration(milliseconds: 400);

  OfflineTicTacToeGame get engine => _game;

  static String newGameId() =>
      '$kTttOfflinePrefix${DateTime.now().microsecondsSinceEpoch}';

  static Future<OfflineTttSession> create({
    required String humanUserId,
    String variant = variantClassic,
    int? gridSize,
    bool swapRule = true,
    bool firstMoveRestriction = false,
    String? gameId,
  }) async {
    final resolved = parseVariant(variant);
    final cfg = configForVariant(resolved);
    var humanStarts = true;
    final alternate = swapRule && cfg.maxPlayers <= 2;
    if (alternate) {
      final prefs = await SharedPreferences.getInstance();
      final last = prefs.getBool(_keyLastHumanStarted) ?? false;
      humanStarts = !last;
      await prefs.setBool(_keyLastHumanStarted, humanStarts);
    }
    final me = humanUserId.trim().isEmpty ? 'local:player' : humanUserId;
    final id = gameId ?? newGameId();
    final game = OfflineTicTacToeGame(
      variant: resolved,
      gridSize: gridSize,
      firstMoveRestriction: firstMoveRestriction,
      humanStarts: humanStarts,
    );
    final session = OfflineTttSession._(
      gameId: id,
      humanUserId: me,
      variant: resolved,
      gridSize: game.gridSize,
      swapRule: swapRule,
      firstMoveRestriction: firstMoveRestriction,
      game: game,
    );
    OfflineTttRegistry.instance.put(session);
    session._scheduleBot();
    return session;
  }

  /// Партия по Bluetooth. Хост получает движок, гость — первый вид стола.
  factory OfflineTttSession.bluetooth(BtTableSetup setup) {
    final variant = parseVariant(setup.settings['variant']);
    final restriction = setup.settings['nocenter'] == '1';
    final session = OfflineTttSession._(
      gameId: setup.gameId,
      humanUserId: setup.me.authId,
      variant: variant,
      gridSize: configForVariant(variant).gridSize,
      swapRule: setup.settings['swap'] == '1',
      firstMoveRestriction: restriction,
      // У гостя движок пустой: партию ведёт телефон хоста.
      game: OfflineTicTacToeGame(
        variant: variant,
        firstMoveRestriction: restriction,
        humanMarks: const {},
      ),
    )
      ..btSeats = setup.seats
      ..btGuest = setup.guest
      ..btLocalSeat = setup.mySeat;
    final first = setup.firstView;
    if (first != null) {
      session.btShow(first);
    } else {
      session._startBtGame();
    }
    OfflineTttRegistry.instance.put(session);
    return session;
  }

  List<String> get _marks => configForVariant(variant).marks;

  /// Метка места [seat] за столом по Bluetooth.
  String _markOfSeat(int seat) {
    final marks = _marks;
    return marks[(seat + _btShift) % marks.length];
  }

  /// Место, которое играет меткой [mark]; -1 — за неё ходит бот.
  int _seatOfMark(String mark) {
    for (var seat = 0; seat < btSeats.length; seat++) {
      if (!_btGone.contains(seat) && _markOfSeat(seat) == mark) return seat;
    }
    return -1;
  }

  void _startBtGame() {
    _botTimer?.cancel();
    _forfeited = false;
    btDrawOffer = -1;
    _btGone.clear();
    _game = OfflineTicTacToeGame(
      variant: variant,
      gridSize: gridSize,
      firstMoveRestriction: firstMoveRestriction,
      humanMarks: {
        for (var seat = 0; seat < btSeats.length; seat++) _markOfSeat(seat),
      },
    );
    _scheduleBot();
  }

  Future<void> restart() async {
    if (isBtGuest) {
      unawaited(btSend({'type': btActRestart}).catchError((_) {}));
      return;
    }
    btClearRematch();
    if (isBtTable) {
      // Первый ход переходит к следующему игроку.
      if (swapRule) _btShift = (_btShift + 1) % _marks.length;
      _startBtGame();
      notifyListeners();
      return;
    }
    _botTimer?.cancel();
    final cfg = configForVariant(variant);
    var humanStarts = true;
    final alternate = swapRule && cfg.maxPlayers <= 2;
    if (alternate) {
      final prefs = await SharedPreferences.getInstance();
      final last = prefs.getBool(_keyLastHumanStarted) ?? false;
      humanStarts = !last;
      await prefs.setBool(_keyLastHumanStarted, humanStarts);
    }
    _game = OfflineTicTacToeGame(
      variant: variant,
      gridSize: gridSize,
      firstMoveRestriction: firstMoveRestriction,
      humanStarts: humanStarts,
    );
    notifyListeners();
    _scheduleBot();
  }

  GameStateItem get view => _guestView ?? toGameStateItem();

  /// Вид стола. [seat] — чьими глазами смотрим (стол по Bluetooth): своё
  /// имя экран подставляет сам, поэтому зрителю оно не отдаётся.
  GameStateItem toGameStateItem([int seat = 0]) {
    final g = _game;
    final marks = g.marks;
    String botId(int i) => 'bot:ttt:$i';
    String userForMark(String mark) {
      if (isBtTable) {
        final owner = _seatOfMark(mark);
        if (owner == 0) return humanUserId;
        if (owner > 0) return btSeats[owner].publicId;
      } else if (mark == g.humanMark) {
        return humanUserId;
      }
      final idx = marks.indexOf(mark);
      return botId(idx < 0 ? 1 : idx);
    }

    String? nameFor(String mark) {
      if (isBtTable) {
        final owner = _seatOfMark(mark);
        if (owner >= 0) return btName(owner, seat);
      } else if (mark == g.humanMark) {
        return null;
      }
      final idx = marks.indexOf(mark);
      return 'Bot ${idx < 0 ? 1 : idx}';
    }

    String kindFor(String mark) {
      final owner = isBtTable ? _seatOfMark(mark) : -1;
      return owner >= 0 ? btSeats[owner].avatarKind : 'letter';
    }

    String? avatarFor(String mark) {
      if (!marks.contains(mark)) return null;
      if (isBtTable) {
        final owner = _seatOfMark(mark);
        return owner >= 0 ? btSeats[owner].avatarValue : 'B';
      }
      return g.humanMark == mark ? null : 'B';
    }

    // Как online: status = active | draw | x_won | o_won | …
    final status = g.isFinished ? g.status : 'active';
    String? winner;
    if (g.status.endsWith('_won')) {
      winner = g.status.replaceAll('_won', '');
    }

    return GameStateItem(
      id: gameId,
      board: List<String>.from(g.board),
      variant: g.variant,
      turn: g.turn,
      winner: winner,
      status: status,
      forfeit: _forfeited,
      timeout: false,
      turnTimeSec: 0,
      turnDeadline: null,
      gridSize: g.gridSize,
      maxPlayers: marks.length,
      xUserId: userForMark('x'),
      oUserId: marks.contains('o') ? userForMark('o') : '',
      tUserId: marks.contains('t') ? userForMark('t') : '',
      sUserId: marks.contains('s') ? userForMark('s') : '',
      swapRule: swapRule,
      firstMoveRestriction: firstMoveRestriction,
      canSwap: false,
      stakeBronze: 0,
      xDisplayName: nameFor('x'),
      oDisplayName: marks.contains('o') ? nameFor('o') : null,
      tDisplayName: marks.contains('t') ? nameFor('t') : null,
      sDisplayName: marks.contains('s') ? nameFor('s') : null,
      xAvatarKind: kindFor('x'),
      oAvatarKind: kindFor('o'),
      tAvatarKind: kindFor('t'),
      sAvatarKind: kindFor('s'),
      xAvatarValue: avatarFor('x'),
      oAvatarValue: avatarFor('o'),
      tAvatarValue: avatarFor('t'),
      sAvatarValue: avatarFor('s'),
      chatId: isBtTable && btSeats.length > 2 ? btLiveGroupChatId : null,
      eliminatedMarks: const [],
      winningCells: g.winningCells,
      nextBoard: g.nextBoard,
      metaBoard: List<String>.from(g.metaBoard),
      drawOfferBy: btDrawOffer < 0
          ? null
          : (btDrawOffer == 0 ? humanUserId : btSeats[btDrawOffer].publicId),
    );
  }

  /// Ход игрока. У гостя по Bluetooth ход уезжает хосту; вид стола с этим
  /// ходом приходит от него же.
  Future<GameStateItem> makeMove(int cell) async {
    if (_disposed) throw GamesException(400, 'game over');
    if (isBtGuest) {
      await btSend({'type': 'move', 'cell': cell});
      return view;
    }
    _playSeat(0, cell);
    return toGameStateItem();
  }

  void _playSeat(int seat, int cell) {
    if (_game.isFinished) throw GamesException(400, 'game over');
    final played = isBtTable
        ? !_btGone.contains(seat) && _game.playAs(_markOfSeat(seat), cell)
        : _game.playHuman(cell);
    if (!played) throw GamesException(400, 'illegal move');
    btDrawOffer = -1;
    notifyListeners();
    _scheduleBot();
  }

  /// Ничья по согласию — только за столом на двоих по Bluetooth.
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

  bool get _canDraw => btSeats.length == 2 && _marks.length == 2;

  void _offerDraw(int seat) {
    if (!_canDraw) throw GamesException(400, 'no opponent to offer a draw');
    if (_game.isFinished) throw GamesException(400, 'game over');
    if (btDrawOffered(seat)) _agreeDraw();
    notifyListeners();
  }

  void _acceptDraw(int seat) {
    if (_game.isFinished) throw GamesException(400, 'game over');
    btDrawAccepted(seat);
    _agreeDraw();
    notifyListeners();
  }

  void _agreeDraw() {
    _botTimer?.cancel();
    _game.status = 'draw';
  }

  void _scheduleBot() {
    _botTimer?.cancel();
    if (_disposed || _game.isFinished || _game.isHumanTurn) return;
    _botTimer = Timer(botDelay, () {
      if (_disposed || _game.isFinished || _game.isHumanTurn) return;
      _game.applyBotMove();
      notifyListeners();
      _scheduleBot();
    });
  }

  Future<void> forfeit() async {
    if (_disposed) return;
    if (isBtGuest) {
      unawaited(btSend({'type': btActForfeit}).catchError((_) {}));
      return;
    }
    if (isBtTable) {
      _forfeitSeat(0);
      return;
    }
    if (_game.isFinished) return;
    _botTimer?.cancel();
    // Помечаем победу бота (первый не-человеческий mark).
    final botMark = _game.marks.firstWhere(
      (m) => m != _game.humanMark,
      orElse: () => 'o',
    );
    _game.status = '${botMark}_won';
    notifyListeners();
  }

  /// Игрок сдался или ушёл. Вдвоём — победа соперника; за столом на
  /// троих-четверых партия продолжается, а за ушедшего доигрывает бот.
  void _forfeitSeat(int seat) {
    if (_game.isFinished || _btGone.contains(seat)) return;
    final mark = _markOfSeat(seat);
    btDrawOffer = -1;
    if (_marks.length == 2) {
      _botTimer?.cancel();
      _forfeited = true;
      _game.status = '${_marks.firstWhere((m) => m != mark)}_won';
    } else {
      _btGone.add(seat);
      _game.handOverToBot(mark);
      _scheduleBot();
    }
    notifyListeners();
  }

  @override
  bool get btOver =>
      _guestView != null ? _guestView!.status != 'active' : _game.isFinished;

  @override
  Map<String, dynamic> btView(int seat) => toGameStateItem(seat).toJson();

  @override
  Future<void> btAct(int seat, Map<String, dynamic> action) async {
    if (_disposed) throw GamesException(404, 'offline game not found');
    switch (action['type']) {
      case 'move':
        final cell = action['cell'];
        if (cell is! int) throw GamesException(400, 'bad move');
        _playSeat(seat, cell);
      case btActForfeit:
        _forfeitSeat(seat);
      case btActDrawOffer:
        _offerDraw(seat);
      case btActDrawAccept:
        _acceptDraw(seat);
      case btActRestart:
        await restart();
      case btActRematchOffer:
      case btActRematchAccept:
      case btActRematchDecline:
      case btActRematchCancel:
        final rematch = btHandleRematchAct(seat, '${action['type']}');
        if (rematch == BtRematchActResult.restart) {
          await restart();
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
    _guestView = GameStateItem.fromJson(view);
    notifyListeners();
  }

  @override
  void dispose() {
    if (_disposed) return;
    _disposed = true;
    _botTimer?.cancel();
    OfflineTttRegistry.instance.remove(gameId);
    btDisposed();
    super.dispose();
  }
}

class OfflineTttRegistry {
  OfflineTttRegistry._();
  static final OfflineTttRegistry instance = OfflineTttRegistry._();

  final Map<String, OfflineTttSession> _sessions = {};

  void put(OfflineTttSession s) => _sessions[s.gameId] = s;

  OfflineTttSession? get(String gameId) => _sessions[gameId];

  OfflineTttSession? get current =>
      _sessions.isEmpty ? null : _sessions.values.last;

  void remove(String gameId) => _sessions.remove(gameId);

  void disposeAll() {
    final list = List<OfflineTttSession>.of(_sessions.values);
    _sessions.clear();
    for (final s in list) {
      s.dispose();
    }
  }

  bool isOffline(String gameId) =>
      gameId.startsWith(kTttOfflinePrefix) ||
      gameId.startsWith(kTttBluetoothPrefix);
}
