import 'dart:async';
import 'dart:math';

import 'package:flutter/foundation.dart';
import 'package:multigames_client/bluetooth/bt_mesh.dart';
import 'package:multigames_client/bluetooth/bt_table.dart';

const String btLobbyTopic = 'lobby';

/// Партия собрана: кто за столом и с какими настройками играть.
@immutable
class BtLobbyStart {
  const BtLobbyStart({
    required this.game,
    required this.gameId,
    required this.settings,
    required this.seats,
    required this.mySeat,
  });

  final String game;
  final String gameId;
  final Map<String, dynamic> settings;

  /// Игроки по местам; первый — хост.
  final List<BtSeat> seats;
  final int mySeat;

  bool get isHost => mySeat == 0;

  BtSeat get host => seats.first;
}

/// Лобби по Bluetooth. Каждый, кто нажал «По Bluetooth», открывает своё
/// лобби и объявляет о нём соседям. Лобби одной игры сливаются сами:
/// одиночка идёт туда, где людей больше, при равенстве — к тому, чей номер
/// меньше. Правило у всех одно, поэтому договариваться не нужно.
class BtLobby extends ChangeNotifier {
  BtLobby({
    required BtMesh mesh,
    required BtSeat Function() self,
    Random? random,
    this.retryDelay = const Duration(milliseconds: 1500),
    this.joinTimeout = const Duration(seconds: 6),
  })  : _mesh = mesh,
        _self = self,
        _random = random ?? Random() {
    _mesh.addListener(_evaluate);
    _subs
      ..add(_mesh.on(btLobbyTopic).listen(_onMessage))
      ..add(_mesh.peerLost.listen(_onPeerLost));
  }

  final BtMesh _mesh;
  final BtSeat Function() _self;
  final Random _random;
  final Duration retryDelay;
  final Duration joinTimeout;

  final List<StreamSubscription<dynamic>> _subs = [];
  final StreamController<BtLobbyStart> _starts = StreamController.broadcast();

  String? _game;
  Map<String, dynamic> _settings = const {};
  Map<String, dynamic> _ownSettings = const {};
  int _minPlayers = 2;
  int _maxPlayers = 2;
  int _ownMaxPlayers = 2;
  int _nonce = 0;
  List<BtSeat> _members = const [];
  String? _hostId;
  String? _joining;
  Timer? _joinTimer;
  Timer? _retryTimer;
  final Map<String, DateTime> _refusedUntil = {};
  bool _starting = false;
  bool _disposed = false;

  String? get game => _game;
  bool get active => _game != null;
  Map<String, dynamic> get settings => _settings;
  int get minPlayers => _minPlayers;
  int get maxPlayers => _maxPlayers;
  List<BtSeat> get members => _members;

  /// Мы ведём лобби (в том числе пока сидим в нём одни).
  bool get isHost => active && _hostId == null;
  bool get canStart =>
      isHost && !_starting && _members.length >= _minPlayers;

  /// Событие «партия собрана» — у хоста и у каждого гостя.
  Stream<BtLobbyStart> get starts => _starts.stream;

  String get _me => _mesh.identity.deviceId;

  /// Соседи, которые ищут игру, но другую: показываем, во что они хотят.
  Map<String, String> get otherGames {
    final result = <String, String>{};
    for (final peer in _mesh.peers) {
      final lobby = peer.status['lobby'];
      if (lobby is! Map) continue;
      final game = (lobby['g'] ?? '').toString();
      if (game.isNotEmpty && game != _game) result[peer.deviceId] = game;
    }
    return result;
  }

  void open({
    required String game,
    required Map<String, dynamic> settings,
    required int minPlayers,
    required int maxPlayers,
  }) {
    if (_game != null) leave();
    _game = game;
    _ownSettings = Map.unmodifiable(settings);
    _ownMaxPlayers = max(maxPlayers, minPlayers);
    _minPlayers = minPlayers;
    _refusedUntil.clear();
    _becomeSolo();
  }

  void _becomeSolo() {
    _hostId = null;
    _joining = null;
    _joinTimer?.cancel();
    _starting = false;
    _settings = _ownSettings;
    _maxPlayers = _ownMaxPlayers;
    _nonce = _random.nextInt(1 << 31);
    _members = [_self()];
    _publish();
    notifyListeners();
    _evaluate();
  }

  void leave() {
    if (_game == null) return;
    final host = _hostId;
    if (host != null) {
      _sendQuietly(host, {'k': 'leave', 'g': _game});
    } else {
      for (final member in _members.skip(1)) {
        _sendQuietly(member.deviceId, {'k': 'closed', 'g': _game});
      }
    }
    _reset();
    if (!_disposed) notifyListeners();
  }

  void _reset() {
    _game = null;
    _hostId = null;
    _joining = null;
    _joinTimer?.cancel();
    _retryTimer?.cancel();
    _starting = false;
    _members = const [];
    _settings = const {};
    if (!_disposed) _mesh.setStatus(const {});
  }

  /// Хост начинает партию. false — не хватает игроков или гость пропал.
  Future<bool> start() async {
    if (!canStart) return false;
    _starting = true;
    notifyListeners();
    final game = _game!;
    final seats = List<BtSeat>.of(_members);
    final settings = _settings;
    final gameId = 'offline:$game:bt${DateTime.now().microsecondsSinceEpoch}';
    final body = {
      'k': 'start',
      'g': game,
      'gid': gameId,
      's': settings,
      'p': [for (final seat in seats) seat.toJson()],
    };
    try {
      await Future.wait([
        for (final seat in seats.skip(1))
          _mesh.send(seat.deviceId, btLobbyTopic, body),
      ]);
    } on BtPeerUnreachable {
      // Сосед пропал в последний момент: _onPeerLost уберёт его из списка.
      _starting = false;
      if (!_disposed && _game == game) notifyListeners();
      return false;
    }
    if (_disposed || _game != game) return false;
    _reset();
    notifyListeners();
    _starts.add(BtLobbyStart(
      game: game,
      gameId: gameId,
      settings: settings,
      seats: seats,
      mySeat: 0,
    ));
    return true;
  }

  void _publish() {
    if (_game == null || _hostId != null || _joining != null) {
      _mesh.setStatus(const {});
      return;
    }
    _mesh.setStatus({
      'lobby': {
        'g': _game,
        'n': _nonce,
        'c': _members.length,
        'm': _maxPlayers,
      },
    });
  }

  /// Ищем лобби, в которое нам стоит перейти.
  void _evaluate() {
    if (_disposed || !isHost || _joining != null || _starting) return;
    // Собрав гостей, уже никуда не идём: к нам придут одиночки.
    if (_members.length > 1) return;
    final now = DateTime.now();
    String? best;
    var bestCount = 0;
    var bestNonce = 0;
    for (final peer in _mesh.peers) {
      final lobby = peer.status['lobby'];
      if (lobby is! Map || lobby['g'] != _game) continue;
      final count = lobby['c'];
      final limit = lobby['m'];
      final nonce = lobby['n'];
      if (count is! int || limit is! int || nonce is! int) continue;
      if (count >= limit) continue;
      final refused = _refusedUntil[peer.deviceId];
      if (refused != null && refused.isAfter(now)) continue;
      if (!_outranks(count, nonce, peer.deviceId, 1, _nonce, _me)) continue;
      if (best == null ||
          _outranks(count, nonce, peer.deviceId, bestCount, bestNonce, best)) {
        best = peer.deviceId;
        bestCount = count;
        bestNonce = nonce;
      }
    }
    if (best == null) return;
    _join(best, bestNonce);
  }

  static bool _outranks(
    int count,
    int nonce,
    String id,
    int otherCount,
    int otherNonce,
    String otherId,
  ) {
    if (count != otherCount) return count > otherCount;
    if (nonce != otherNonce) return nonce < otherNonce;
    return id.compareTo(otherId) < 0;
  }

  void _join(String hostId, int nonce) {
    _joining = hostId;
    _publish();
    _joinTimer?.cancel();
    _joinTimer = Timer(joinTimeout, () => _joinFailed(hostId));
    _mesh.send(hostId, btLobbyTopic, {
      'k': 'join',
      'g': _game,
      'n': nonce,
      'p': _self().toJson(),
    }).catchError((_) => _joinFailed(hostId));
  }

  void _joinFailed(String hostId) {
    if (_disposed || _joining != hostId) return;
    _joinTimer?.cancel();
    _joining = null;
    _refusedUntil[hostId] = DateTime.now().add(retryDelay);
    _publish();
    _retryTimer?.cancel();
    _retryTimer = Timer(retryDelay + const Duration(milliseconds: 20), () {
      _evaluate();
    });
  }

  void _onMessage(BtMessage message) {
    if (_disposed) return;
    final body = message.body;
    final from = message.from;
    switch (body['k']) {
      case 'join':
        _onJoin(from, body);
      case 'no':
        if (_joining == from) _joinFailed(from);
      case 'state':
        _onState(from, body);
      case 'leave':
        if (isHost && body['g'] == _game) _removeMember(from);
      case 'closed':
        if (_hostId == from && body['g'] == _game) _becomeSolo();
      case 'start':
        _onStart(from, body);
    }
  }

  void _onJoin(String from, Map<String, dynamic> body) {
    final seat = BtSeat.fromJson(body['p']);
    final accepted = seat != null &&
        seat.deviceId == from &&
        isHost &&
        !_starting &&
        _joining == null &&
        body['g'] == _game &&
        body['n'] == _nonce &&
        _members.length < _maxPlayers &&
        _members.every((m) => m.deviceId != from);
    if (!accepted) {
      // Повторная заявка от того, кто уже в лобби: просто напомним состав.
      if (isHost && _members.any((m) => m.deviceId == from)) {
        _broadcastState();
      } else {
        _sendQuietly(from, {'k': 'no', 'g': body['g']});
      }
      return;
    }
    _members = [..._members, seat];
    _publish();
    _broadcastState();
    notifyListeners();
    if (_members.length >= _maxPlayers) unawaited(start());
  }

  void _broadcastState() {
    final body = {
      'k': 'state',
      'g': _game,
      's': _settings,
      'm': _maxPlayers,
      'min': _minPlayers,
      'p': [for (final member in _members) member.toJson()],
    };
    for (final member in _members.skip(1)) {
      _sendQuietly(member.deviceId, body);
    }
  }

  void _onState(String from, Map<String, dynamic> body) {
    if (body['g'] != _game) return;
    final joined = _joining == from;
    if (!joined && _hostId != from) return;
    final members = _parseSeats(body['p']);
    if (members.isEmpty ||
        members.first.deviceId != from ||
        members.every((m) => m.deviceId != _me)) {
      // Нас в списке нет — хост нас не взял или убрал.
      if (joined) {
        _joinFailed(from);
      } else {
        _becomeSolo();
      }
      return;
    }
    _joinTimer?.cancel();
    _joining = null;
    _hostId = from;
    _members = members;
    final settings = body['s'];
    if (settings is Map) {
      _settings = Map.unmodifiable(Map<String, dynamic>.from(settings));
    }
    final limit = body['m'];
    if (limit is int) _maxPlayers = limit;
    _publish();
    notifyListeners();
  }

  void _onStart(String from, Map<String, dynamic> body) {
    if (_hostId != from || body['g'] != _game) return;
    final seats = _parseSeats(body['p']);
    final mySeat = seats.indexWhere((s) => s.deviceId == _me);
    final gameId = (body['gid'] ?? '').toString();
    final settings = body['s'];
    if (mySeat <= 0 || gameId.isEmpty) return;
    final game = _game!;
    _reset();
    notifyListeners();
    _starts.add(BtLobbyStart(
      game: game,
      gameId: gameId,
      settings: settings is Map
          ? Map<String, dynamic>.from(settings)
          : const <String, dynamic>{},
      seats: seats,
      mySeat: mySeat,
    ));
  }

  static List<BtSeat> _parseSeats(Object? raw) {
    if (raw is! List) return const [];
    final seats = <BtSeat>[];
    for (final item in raw) {
      final seat = BtSeat.fromJson(item);
      if (seat == null) return const [];
      seats.add(seat);
    }
    return seats;
  }

  void _removeMember(String deviceId) {
    final next = [
      for (final member in _members)
        if (member.deviceId != deviceId) member,
    ];
    if (next.length == _members.length) return;
    _members = next;
    _publish();
    _broadcastState();
    notifyListeners();
    _evaluate();
  }

  void _onPeerLost(String deviceId) {
    if (_disposed || !active) return;
    if (_hostId == deviceId) {
      _becomeSolo();
    } else if (_joining == deviceId) {
      _joinFailed(deviceId);
    } else if (isHost) {
      _removeMember(deviceId);
    }
  }

  void _sendQuietly(String deviceId, Map<String, dynamic> body) {
    unawaited(_mesh.send(deviceId, btLobbyTopic, body).catchError((_) {}));
  }

  @override
  void dispose() {
    if (_disposed) return;
    leave();
    _disposed = true;
    _mesh.removeListener(_evaluate);
    for (final sub in _subs) {
      unawaited(sub.cancel());
    }
    _joinTimer?.cancel();
    _retryTimer?.cancel();
    unawaited(_starts.close());
    super.dispose();
  }
}
