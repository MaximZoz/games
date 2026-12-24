import 'package:multigames_client/bluetooth/bt_ids.dart';
import 'dart:async';
import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:multigames_client/bluetooth/bt_mesh.dart';

export 'package:multigames_client/bluetooth/bt_ids.dart';
import 'package:multigames_client/games/games_repository.dart'
    show GamesException;

const String btGameTopic = 'game';


/// Игрок за столом по Bluetooth.
@immutable
class BtSeat {
  const BtSeat({
    required this.deviceId,
    required this.authId,
    required this.name,
    this.avatarKind = 'letter',
    this.avatarValue,
  });

  final String deviceId;

  /// Id аккаунта на телефоне самого игрока. Экран партии узнаёт по нему
  /// «это я», поэтому в своём виде игрок видит себя под этим id.
  final String authId;
  final String name;
  final String avatarKind;
  final String? avatarValue;

  /// Под этим id игрока видят остальные. Два телефона с одним аккаунтом
  /// получают разные id — иначе оба считали бы себя одним игроком.
  String get publicId => '$btPlayerIdPrefix$deviceId';

  Map<String, dynamic> toJson() => {
        'd': deviceId,
        'u': authId,
        'n': name,
        'ak': avatarKind,
        if (avatarValue != null) 'av': avatarValue,
      };

  static BtSeat? fromJson(Object? raw) {
    if (raw is! Map) return null;
    final deviceId = (raw['d'] ?? '').toString();
    if (deviceId.isEmpty) return null;
    return BtSeat(
      deviceId: deviceId,
      authId: (raw['u'] ?? '').toString(),
      name: (raw['n'] ?? '').toString(),
      avatarKind: (raw['ak'] ?? 'letter').toString(),
      avatarValue: raw['av']?.toString(),
    );
  }
}

/// Служебные действия гостя, одинаковые для всех игр.
const String btActForfeit = 'bt_forfeit';
const String btActRestart = 'bt_restart';
const String btActDrawOffer = 'bt_draw_offer';
const String btActDrawAccept = 'bt_draw_accept';
const String btActRematchOffer = 'bt_rematch_offer';
const String btActRematchAccept = 'bt_rematch_accept';
const String btActRematchDecline = 'bt_rematch_decline';
const String btActRematchCancel = 'bt_rematch_cancel';

enum BtRematchActResult { ignored, handled, restart }

/// С чем создаётся стол: кто играет и на каком месте сидим мы.
@immutable
class BtTableSetup {
  const BtTableSetup({
    required this.gameId,
    required this.seats,
    required this.mySeat,
    required this.settings,
    this.guest,
    this.firstView,
  });

  final String gameId;
  final List<BtSeat> seats;
  final int mySeat;

  /// Настройки партии — те же параметры, что у адреса офлайн-экрана.
  final Map<String, String> settings;

  /// Канал к хосту; null — стол ведём мы.
  final BtGuestPort? guest;

  /// Первый вид стола от хоста (только у гостя).
  final Map<String, dynamic>? firstView;

  bool get isHost => guest == null;

  BtSeat get me => seats[mySeat];
}

/// Канал гостя к столу хоста.
abstract class BtGuestPort {
  /// Отправляет действие хосту и ждёт его ответа. Бросает
  /// [GamesException], если хост отклонил ход или связь пропала.
  Future<void> act(Map<String, dynamic> action);
}

/// Стол, за который можно сесть по Bluetooth. Движок живёт на телефоне
/// хоста; гость получает готовый вид стола и шлёт действия.
abstract class BtTable implements Listenable {
  String get gameId;

  /// Хост: вид стола глазами места [seat] — в том же JSON, что отдаёт сервер.
  Map<String, dynamic> btView(int seat);

  /// Хост: действие игрока с места [seat]. Бросает [GamesException].
  Future<void> btAct(int seat, Map<String, dynamic> action);

  /// Хост: игрок с места [seat] ушёл и не вернётся.
  void btSeatLeft(int seat);

  /// Гость: пришёл новый вид от хоста.
  void btShow(Map<String, dynamic> view);

  /// Партия доиграна: уход соперника уже ничего не меняет.
  bool get btOver;

  VoidCallback? btOnDispose;
}

/// Общая часть столов: кто за столом и как уйти.
mixin BtTableMixin on ChangeNotifier implements BtTable {
  /// Игроки по местам. Пусто — обычная партия с ботом.
  List<BtSeat> btSeats = const [];

  /// Не null — мы гость: движка у нас нет, стол ведёт хост.
  BtGuestPort? btGuest;

  @override
  VoidCallback? btOnDispose;

  bool get isBtTable => btSeats.isNotEmpty;

  bool get isBtGuest => btGuest != null;

  /// На месте [seat] человек по Bluetooth, а не бот.
  bool btIsHuman(int seat) => seat >= 0 && seat < btSeats.length;

  /// Имя игрока на месте [seat] для зрителя [viewer]; своё имя экран
  /// подставляет сам.
  String? btName(int seat, int viewer) =>
      btIsHuman(seat) && seat != viewer ? btSeats[seat].name : null;

  /// Место, предложившее ничью; -1 — предложения нет. Как на сервере,
  /// любой ход снимает предложение — это делает сама партия.
  int btDrawOffer = -1;

  /// Место, предложившее реванш; -1 — предложения нет.
  int btRematchOfferSeat = -1;

  /// Соперник отклонил реванш.
  bool btRematchDeclined = false;

  /// Мы сами отклонили входящий реванш.
  bool btRematchDeclinedByMe = false;

  bool get btRematchWaiting =>
      btRematchOfferSeat >= 0 && btRematchOfferSeat == btMySeat;

  bool get btRematchIncoming =>
      btRematchOfferSeat >= 0 && btRematchOfferSeat != btMySeat;

  /// Наше место за Bluetooth-столом.
  int btLocalSeat = 0;

  int get btMySeat => btLocalSeat;

  Map<String, dynamic> btAttachRematch(Map<String, dynamic> view) {
    view['bt_rematch_offer'] = btRematchOfferSeat;
    view['bt_rematch_declined'] = btRematchDeclined;
    return view;
  }

  void btReadRematch(Map<String, dynamic> view) {
    final offer = view['bt_rematch_offer'];
    btRematchOfferSeat = offer is int ? offer : -1;
    btRematchDeclined = view['bt_rematch_declined'] == true;
  }

  void btClearRematch() {
    btRematchOfferSeat = -1;
    btRematchDeclined = false;
    btRematchDeclinedByMe = false;
  }

  /// Хост: разобрать служебное действие реванша.
  BtRematchActResult btHandleRematchAct(int seat, String type) {
    switch (type) {
      case btActRematchOffer:
        btRematchDeclined = false;
        btRematchDeclinedByMe = false;
        btRematchOfferSeat = seat;
        notifyListeners();
        return BtRematchActResult.handled;
      case btActRematchAccept:
        if (btRematchOfferSeat < 0 || btRematchOfferSeat == seat) {
          throw GamesException(400, 'no rematch offer');
        }
        btClearRematch();
        return BtRematchActResult.restart;
      case btActRematchDecline:
        btRematchOfferSeat = -1;
        btRematchDeclined = true;
        notifyListeners();
        return BtRematchActResult.handled;
      case btActRematchCancel:
        if (btRematchOfferSeat == seat) {
          btRematchOfferSeat = -1;
          notifyListeners();
        }
        return BtRematchActResult.handled;
      default:
        return BtRematchActResult.ignored;
    }
  }

  Future<void> btOfferRematch() async {
    btRematchDeclined = false;
    btRematchDeclinedByMe = false;
    if (isBtGuest) {
      btRematchOfferSeat = btMySeat;
      notifyListeners();
      await btSend({'type': btActRematchOffer});
      return;
    }
    btRematchOfferSeat = btMySeat;
    notifyListeners();
  }

  Future<void> btAcceptRematch({required Future<void> Function() restartNow}) async {
    if (isBtGuest) {
      await btSend({'type': btActRematchAccept});
      return;
    }
    if (btRematchOfferSeat < 0 || btRematchOfferSeat == btMySeat) {
      throw GamesException(400, 'no rematch offer');
    }
    btClearRematch();
    await restartNow();
  }

  Future<void> btDeclineRematch() async {
    if (isBtGuest) {
      btRematchDeclinedByMe = true;
      btRematchOfferSeat = -1;
      notifyListeners();
      await btSend({'type': btActRematchDecline});
      return;
    }
    btRematchOfferSeat = -1;
    btRematchDeclined = true;
    notifyListeners();
  }

  Future<void> btCancelRematch() async {
    if (isBtGuest) {
      btRematchOfferSeat = -1;
      notifyListeners();
      await btSend({'type': btActRematchCancel});
      return;
    }
    btRematchOfferSeat = -1;
    notifyListeners();
  }

  /// Место [seat] предлагает ничью. true — соперник уже предложил её сам,
  /// и партию пора закончить ничьей.
  bool btDrawOffered(int seat) {
    if (btDrawOffer >= 0 && btDrawOffer != seat) {
      btDrawOffer = -1;
      return true;
    }
    btDrawOffer = seat;
    return false;
  }

  /// Место [seat] принимает ничью. Бросает [GamesException], если соперник
  /// её не предлагал.
  void btDrawAccepted(int seat) {
    if (btDrawOffer < 0 || btDrawOffer == seat) {
      throw GamesException(400, 'no draw offer');
    }
    btDrawOffer = -1;
  }

  /// Вызвать из dispose(): хост прощается с гостями, гость — с хостом.
  void btDisposed() {
    final callback = btOnDispose;
    btOnDispose = null;
    callback?.call();
  }

  /// Гость: отдать действие хосту.
  Future<void> btSend(Map<String, dynamic> action) {
    final guest = btGuest;
    if (guest == null) {
      throw GamesException(500, 'not a bluetooth guest');
    }
    return guest.act(action);
  }

  /// Гость сдаётся или уходит: хоста ждём недолго и ошибку не поднимаем —
  /// сдавшийся обычно тут же закрывает стол.
  Future<void> btSendLeaving(Map<String, dynamic> action) async {
    try {
      await btSend(action).timeout(const Duration(seconds: 2));
    } catch (_) {}
  }
}

enum BtTableNoticeKind {
  /// Связь с игроком пропала, ждём его возвращения.
  playerWaiting,

  /// Игрок вернулся.
  playerBack,

  /// Игрок ушёл совсем.
  playerLeft,

  /// Гость: хост закончил партию или не вернулся.
  hostLeft,
}

@immutable
class BtTableNotice {
  const BtTableNotice(
    this.kind, {
    this.name = '',
    this.gameId = '',
    this.gameOver = false,
  });
  final BtTableNoticeKind kind;
  final String name;
  final String gameId;

  /// Партия к этому моменту уже доиграна — на экране остаётся её итог.
  final bool gameOver;
}

/// Заменяет строки-идентификаторы во всём JSON за один проход.
Object? btMapIds(Object? value, Map<String, String> ids) {
  if (ids.isEmpty) return value;
  if (value is String) return ids[value] ?? value;
  if (value is List) return [for (final item in value) btMapIds(item, ids)];
  if (value is Map) {
    return <String, dynamic>{
      for (final entry in value.entries)
        entry.key.toString(): btMapIds(entry.value, ids),
    };
  }
  return value;
}

/// Хост: раздаёт виды стола гостям и принимает их действия.
class BtTableHost {
  BtTableHost({
    required BtMesh mesh,
    required BtTable table,
    required List<BtSeat> seats,
    this.grace = const Duration(seconds: 25),
    this.onNotice,
  })  : _mesh = mesh,
        _table = table,
        _seats = seats {
    for (var seat = 1; seat < seats.length; seat++) {
      _seatOf[seats[seat].deviceId] = seat;
    }
  }

  final BtMesh _mesh;
  final BtTable _table;
  final List<BtSeat> _seats;
  final Duration grace;
  final void Function(BtTableNotice notice)? onNotice;

  final Map<String, int> _seatOf = {};
  final Map<int, String> _lastSent = {};
  final Set<int> _dirty = {};
  final Set<int> _sending = {};
  final Map<int, Future<void>> _pumps = {};
  final Map<int, Timer> _graceTimers = {};
  final List<StreamSubscription<dynamic>> _subs = [];
  bool _closed = false;

  String get gameId => _table.gameId;

  bool get closed => _closed;

  /// Соперники за этим столом: их канал во время партии не снимаем.
  List<String> get remoteDeviceIds =>
      [for (final seat in _seats.skip(1)) seat.deviceId];

  /// Вид места [seat] в том виде, в каком он уйдёт гостю: гость видит
  /// себя под id своего аккаунта, остальных — под Bluetooth-id.
  Map<String, dynamic> viewFor(int seat) {
    final host = _seats.first;
    final guest = _seats[seat];
    final view = btMapIds(_table.btView(seat), {
      if (host.authId.isNotEmpty) host.authId: host.publicId,
      if (guest.authId.isNotEmpty) guest.publicId: guest.authId,
    });
    final mapped = view as Map<String, dynamic>;
    final table = _table;
    if (table is BtTableMixin) {
      table.btAttachRematch(mapped);
    }
    return mapped;
  }

  void start() {
    _table.addListener(_onTableChanged);
    _table.btOnDispose = close;
    _subs
      ..add(_mesh.on(btGameTopic).listen(_onMessage))
      ..add(_mesh.peerLost.listen(_onPeerLost))
      ..add(_mesh.peerFound.listen(_onPeerFound));
    unawaited(_mesh.setDiscovery(false));
    _onTableChanged();
  }

  void _onTableChanged() {
    if (_closed) return;
    for (final seat in _seatOf.values) {
      _dirty.add(seat);
      _kick(seat);
    }
  }

  /// Запускает отправку вида месту [seat], если она ещё не идёт.
  void _kick(int seat) {
    if (_sending.contains(seat)) return;
    _pumps[seat] = _pump(seat);
  }

  /// Шлём только последний вид: пока уходит один, новые не копятся в очередь.
  Future<void> _pump(int seat) async {
    if (_closed || !_sending.add(seat)) return;
    try {
      while (!_closed && _dirty.remove(seat)) {
        final device = _seats[seat].deviceId;
        if (_seatOf[device] != seat || !_mesh.isConnected(device)) return;
        final Map<String, dynamic> view;
        try {
          view = viewFor(seat);
        } catch (error) {
          debugPrint('bt table: view failed: $error');
          return;
        }
        final encoded = jsonEncode(view);
        if (_lastSent[seat] == encoded) continue;
        try {
          await _mesh.send(device, btGameTopic, {
            'k': 'view',
            'gid': gameId,
            'v': view,
          });
          _lastSent[seat] = encoded;
        } on BtPeerUnreachable {
          return;
        }
      }
    } finally {
      _sending.remove(seat);
    }
  }

  Future<void> _onMessage(BtMessage message) async {
    if (_closed || message.body['gid'] != gameId) return;
    final seat = _seatOf[message.from];
    if (seat == null) return;
    switch (message.body['k']) {
      case 'act':
        final rid = message.body['rid'];
        final action = message.body['a'];
        String? error;
        var code = 0;
        try {
          if (action is! Map) throw GamesException(400, 'bad action');
          await _table.btAct(seat, Map<String, dynamic>.from(action));
        } on GamesException catch (e) {
          error = e.message;
          code = e.statusCode;
        } catch (e) {
          error = '$e';
          code = 500;
        }
        // Сначала вид с результатом хода, потом ответ: дождавшись его,
        // гость уже видит свой ход на столе.
        await _pumps[seat];
        if (_closed) return;
        unawaited(_mesh.send(message.from, btGameTopic, {
          'k': 'ack',
          'gid': gameId,
          'rid': rid,
          if (error != null) 'e': error,
          if (error != null) 'c': code,
        }).catchError((_) {}));
      case 'sync':
        _lastSent.remove(seat);
        _dirty.add(seat);
        _kick(seat);
      case 'bye':
        _dropSeat(seat);
    }
  }

  void _onPeerLost(String deviceId) {
    final seat = _seatOf[deviceId];
    if (seat == null || _closed) return;
    // Связь могла моргнуть: держим место и снова ищем соседа.
    unawaited(_mesh.setDiscovery(true));
    _graceTimers[seat]?.cancel();
    _graceTimers[seat] = Timer(grace, () => _dropSeat(seat));
    onNotice?.call(BtTableNotice(
      BtTableNoticeKind.playerWaiting,
      name: _seats[seat].name,
      gameId: gameId,
    ));
  }

  void _onPeerFound(BtPeer peer) {
    final seat = _seatOf[peer.deviceId];
    if (seat == null || _closed) return;
    final waiting = _graceTimers.remove(seat);
    waiting?.cancel();
    if (_graceTimers.isEmpty) unawaited(_mesh.setDiscovery(false));
    _lastSent.remove(seat);
    _dirty.add(seat);
    _kick(seat);
    if (waiting != null) {
      onNotice?.call(BtTableNotice(
        BtTableNoticeKind.playerBack,
        name: _seats[seat].name,
        gameId: gameId,
      ));
    }
  }

  void _dropSeat(int seat) {
    final device = _seats[seat].deviceId;
    if (_closed || _seatOf.remove(device) == null) return;
    _graceTimers.remove(seat)?.cancel();
    if (_graceTimers.isEmpty && _seatOf.isNotEmpty) {
      unawaited(_mesh.setDiscovery(false));
    }
    onNotice?.call(BtTableNotice(
      BtTableNoticeKind.playerLeft,
      name: _seats[seat].name,
      gameId: gameId,
    ));
    try {
      _table.btSeatLeft(seat);
    } catch (error) {
      debugPrint('bt table: seat left failed: $error');
    }
  }

  /// Хост уходит: гости узнают, что партия закрыта.
  void close() {
    if (_closed) return;
    _closed = true;
    _table.removeListener(_onTableChanged);
    if (_table.btOnDispose == close) _table.btOnDispose = null;
    for (final sub in _subs) {
      unawaited(sub.cancel());
    }
    for (final timer in _graceTimers.values) {
      timer.cancel();
    }
    for (final device in _seatOf.keys) {
      unawaited(_mesh
          .send(device, btGameTopic, {'k': 'bye', 'gid': gameId})
          .catchError((_) {}));
    }
    unawaited(_mesh.setDiscovery(true));
  }
}

/// Гость: показывает виды хоста и отдаёт ему действия.
class BtTableGuest implements BtGuestPort {
  BtTableGuest({
    required BtMesh mesh,
    required this.hostDeviceId,
    required this.gameId,
    this.hostName = '',
    this.grace = const Duration(seconds: 25),
    this.ackTimeout = const Duration(seconds: 12),
    this.onNotice,
  }) : _mesh = mesh;

  final BtMesh _mesh;
  final String hostDeviceId;
  final String gameId;
  final String hostName;
  final Duration grace;
  final Duration ackTimeout;
  final void Function(BtTableNotice notice)? onNotice;

  BtTable? _table;
  int _nextRid = 1;
  final Map<int, Completer<void>> _pending = {};
  final List<StreamSubscription<dynamic>> _subs = [];
  Timer? _graceTimer;
  bool _closed = false;

  bool get closed => _closed;

  /// Партия у гостя уже доиграна (или стол ещё не создан).
  bool get over => _table?.btOver ?? false;

  final Completer<Map<String, dynamic>> _first = Completer();

  /// Начинает слушать хоста. Стол создаётся позже, когда придёт первый вид.
  void start() {
    _first.future.ignore();
    _subs
      ..add(_mesh.on(btGameTopic).listen(_onMessage))
      ..add(_mesh.peerLost.listen(_onPeerLost))
      ..add(_mesh.peerFound.listen(_onPeerFound));
    unawaited(_mesh.setDiscovery(false));
    unawaited(_mesh
        .send(hostDeviceId, btGameTopic, {'k': 'sync', 'gid': gameId})
        .catchError((_) {}));
  }

  /// Первый вид стола. Бросает [TimeoutException], если хост молчит.
  Future<Map<String, dynamic>> firstView({
    Duration timeout = const Duration(seconds: 12),
  }) =>
      _first.future.timeout(timeout);

  void attach(BtTable table) {
    _table = table;
    table.btOnDispose = leave;
  }

  @override
  Future<void> act(Map<String, dynamic> action) async {
    if (_closed) throw GamesException(410, 'bluetooth game is closed');
    final rid = _nextRid++;
    final completer = Completer<void>();
    completer.future.ignore();
    _pending[rid] = completer;
    try {
      await _mesh.send(hostDeviceId, btGameTopic, {
        'k': 'act',
        'gid': gameId,
        'rid': rid,
        'a': action,
      });
    } on BtPeerUnreachable {
      _pending.remove(rid);
      throw GamesException(503, 'bluetooth connection lost');
    }
    try {
      await completer.future.timeout(ackTimeout);
    } on TimeoutException {
      throw GamesException(503, 'bluetooth connection lost');
    } finally {
      _pending.remove(rid);
    }
  }

  void _onMessage(BtMessage message) {
    if (_closed ||
        message.from != hostDeviceId ||
        message.body['gid'] != gameId) {
      return;
    }
    switch (message.body['k']) {
      case 'view':
        final raw = message.body['v'];
        if (raw is! Map) return;
        final view = Map<String, dynamic>.from(raw);
        if (!_first.isCompleted) _first.complete(view);
        try {
          final table = _table;
          if (table is BtTableMixin) {
            table.btReadRematch(view);
          }
          table?.btShow(view);
        } catch (error) {
          debugPrint('bt table: bad view: $error');
        }
      case 'ack':
        final rid = message.body['rid'];
        final completer = rid is int ? _pending[rid] : null;
        if (completer == null || completer.isCompleted) return;
        final error = message.body['e'];
        if (error == null) {
          completer.complete();
        } else {
          final code = message.body['c'];
          completer.completeError(
            GamesException(code is int && code > 0 ? code : 400, '$error'),
          );
        }
      case 'bye':
        _hostGone();
    }
  }

  void _onPeerLost(String deviceId) {
    if (_closed || deviceId != hostDeviceId) return;
    unawaited(_mesh.setDiscovery(true));
    _graceTimer?.cancel();
    _graceTimer = Timer(grace, _hostGone);
    onNotice?.call(BtTableNotice(
      BtTableNoticeKind.playerWaiting,
      name: hostName,
      gameId: gameId,
    ));
  }

  void _onPeerFound(BtPeer peer) {
    if (_closed || peer.deviceId != hostDeviceId) return;
    final waiting = _graceTimer;
    _graceTimer = null;
    waiting?.cancel();
    unawaited(_mesh.setDiscovery(false));
    // Пока связи не было, ходы могли пройти мимо: просим свежий вид.
    unawaited(_mesh
        .send(hostDeviceId, btGameTopic, {'k': 'sync', 'gid': gameId})
        .catchError((_) {}));
    if (waiting != null) {
      onNotice?.call(BtTableNotice(
        BtTableNoticeKind.playerBack,
        name: hostName,
        gameId: gameId,
      ));
    }
  }

  void _hostGone() {
    if (_closed) return;
    final wasOver = over;
    _shutdown();
    onNotice?.call(BtTableNotice(
      BtTableNoticeKind.hostLeft,
      name: hostName,
      gameId: gameId,
      gameOver: wasOver,
    ));
  }

  /// Гость уходит сам: хост освобождает место.
  void leave() {
    if (_closed) return;
    unawaited(_mesh
        .send(hostDeviceId, btGameTopic, {'k': 'bye', 'gid': gameId})
        .catchError((_) {}));
    _shutdown();
  }

  void _shutdown() {
    _closed = true;
    _graceTimer?.cancel();
    final table = _table;
    if (table != null && table.btOnDispose == leave) table.btOnDispose = null;
    for (final sub in _subs) {
      unawaited(sub.cancel());
    }
    for (final completer in _pending.values) {
      if (!completer.isCompleted) {
        completer.completeError(
          GamesException(503, 'bluetooth connection lost'),
        );
      }
    }
    _pending.clear();
    if (!_first.isCompleted) {
      _first.completeError(TimeoutException('bluetooth host is gone'));
    }
    unawaited(_mesh.setDiscovery(true));
  }
}
