import 'dart:async';
import 'dart:math';

import 'package:flutter/foundation.dart';
import 'package:multigames_client/bluetooth/bt_channels.dart';
import 'package:multigames_client/bluetooth/bt_codec.dart';
import 'package:multigames_client/bluetooth/bt_ids.dart';
import 'package:multigames_client/bluetooth/bt_radio.dart';

/// Версия протокола. Сосед с другой версией в список не попадает:
/// иначе старая сборка получала бы непонятные ей ходы.
const int btProtocolVersion = 1;

const String _helloTopic = '_hello';
const String _statusTopic = '_status';

/// Кто мы для соседей. [deviceId] — случайный идентификатор установки:
/// один и тот же аккаунт на двух телефонах — два разных соседа.
@immutable
class BtIdentity {
  const BtIdentity({
    required this.deviceId,
    required this.name,
    this.avatarKind = 'letter',
    this.avatarValue,
    this.frameCode,
    this.frameColor,
    this.accountId,
  });

  final String deviceId;
  final String name;
  final String avatarKind;
  final String? avatarValue;
  final String? frameCode;
  final String? frameColor;

  /// Id аккаунта, если телефон им вошёл. Без него «в друзья» некому слать.
  final String? accountId;

  Map<String, dynamic> toJson() => {
        'id': deviceId,
        'n': name,
        'ak': avatarKind,
        if (avatarValue != null) 'av': avatarValue,
        if (frameCode != null && frameCode!.isNotEmpty) 'fc': frameCode,
        if (frameColor != null && frameColor!.isNotEmpty) 'fl': frameColor,
        if (accountId != null && accountId!.isNotEmpty) 'uid': accountId,
      };
}

@immutable
class BtPeer {
  const BtPeer({
    required this.deviceId,
    required this.name,
    this.avatarKind = 'letter',
    this.avatarValue,
    this.frameCode,
    this.frameColor,
    this.accountId,
    this.status = const {},
  });

  final String deviceId;
  final String name;
  final String avatarKind;
  final String? avatarValue;
  final String? frameCode;
  final String? frameColor;

  /// Id аккаунта из рукопожатия. Пусто — человек без аккаунта.
  final String? accountId;

  /// Чем сосед занят: например, ждёт игроков в лобби.
  final Map<String, dynamic> status;

  BtPeer copyWith({Map<String, dynamic>? status}) => BtPeer(
        deviceId: deviceId,
        name: name,
        avatarKind: avatarKind,
        avatarValue: avatarValue,
        frameCode: frameCode,
        frameColor: frameColor,
        accountId: accountId,
        status: status ?? this.status,
      );
}

@immutable
class BtMessage {
  const BtMessage({
    required this.from,
    required this.topic,
    required this.body,
  });

  final String from;
  final String topic;
  final Map<String, dynamic> body;
}

class BtPeerUnreachable implements Exception {
  const BtPeerUnreachable(this.deviceId);
  final String deviceId;

  @override
  String toString() => 'BtPeerUnreachable($deviceId)';
}

class _Session {
  _Session(this.link);

  final BtLink link;
  String? peerId;
  StreamSubscription<Uint8List>? sub;
  Timer? helloTimer;
  Timer? retireTimer;
}

/// Соседи по Bluetooth: находит устройства с приложением, держит с каждым
/// один канал и раздаёт сообщения по темам. Чат и игры живут поверх.
class BtMesh extends ChangeNotifier {
  BtMesh({
    required BtRadio radio,
    required BtIdentity identity,
    this.maxPeers = 6,
    this.helloTimeout = const Duration(seconds: 10),
    this.retireDelay = const Duration(seconds: 2),
    this.retryBase = const Duration(seconds: 2),
    this.yieldFor = const Duration(seconds: 8),
    this.timing = const BtTiming(),
    Random? random,
  })  : _radio = radio,
        _identity = identity,
        _random = random ?? Random();

  final BtRadio _radio;
  final Random _random;
  final int maxPeers;
  final Duration helloTimeout;
  final Duration retireDelay;
  final Duration retryBase;

  /// Сколько устройство с большим id ждёт, что знакомый сосед
  /// переподключится сам, прежде чем стучаться к нему.
  final Duration yieldFor;

  /// Как часто менять свободные каналы.
  final BtTiming timing;

  BtIdentity _identity;
  Map<String, dynamic> _status = const {};
  bool _running = false;
  bool _discovery = true;
  bool _disposed = false;

  final List<_Session> _sessions = [];
  final Map<String, _Session> _primary = {};
  final Map<String, BtPeer> _peers = {};
  final Map<String, String> _handleDevice = {};
  final Set<String> _connecting = {};
  final Map<String, int> _failures = {};
  final Map<String, DateTime> _retryAt = {};
  final Map<String, DateTime> _lostAt = {};
  final Map<String, DateTime> _connectedAt = {};
  final Map<String, DateTime> _lastLinkAt = {};
  final Map<String, DateTime> _seenAt = {};
  final Map<String, int> _rssi = {};
  final Map<String, String> _deviceHandle = {};
  final Set<String> _awaitFresh = {};
  final Set<String> _banned = {};
  BtSchedule _schedule = const BtSchedule();
  BtChannelHints _hints = const BtChannelHints();
  String _hintSig = '';
  String _rangeSig = '';
  Timer? _stepTimer;

  final StreamController<BtMessage> _messages = StreamController.broadcast();
  final StreamController<BtPeer> _found = StreamController.broadcast();
  final StreamController<String> _lost = StreamController.broadcast();

  StreamSubscription<BtSighting>? _sightingSub;
  StreamSubscription<BtLink>? _incomingSub;
  StreamSubscription<BtRadioState>? _stateSub;

  BtIdentity get identity => _identity;
  bool get running => _running;
  BtRadioState get radioState => _radio.state;
  Map<String, dynamic> get status => _status;

  List<BtPeer> get peers => List.unmodifiable(_peers.values);

  BtPeer? peer(String deviceId) => _peers[deviceId];

  bool isConnected(String deviceId) => _peers.containsKey(deviceId);

  /// Телефон виден, даже если канал сейчас занят кем-то другим.
  bool isInRange(String deviceId) => _inRangeNow(deviceId);

  /// Чат и партия говорят, кого не снимать и у кого лежит неотправленное.
  void applyProfileSnap(String deviceId, Map<String, dynamic> body) {
    final peer = _peers[deviceId];
    if (peer == null) return;
    final name = (body['name'] ?? '').toString().trim();
    final uid = (body['uid'] ?? peer.accountId)?.toString();
    _peers[deviceId] = BtPeer(
      deviceId: deviceId,
      name: name.isEmpty ? peer.name : name,
      avatarKind: (body['ak'] ?? peer.avatarKind).toString(),
      avatarValue:
          body.containsKey('av') ? body['av']?.toString() : peer.avatarValue,
      frameCode:
          body.containsKey('fc') ? body['fc']?.toString() : peer.frameCode,
      frameColor:
          body.containsKey('fl') ? body['fl']?.toString() : peer.frameColor,
      accountId: uid,
      status: peer.status,
    );
    notifyListeners();
  }

  void setChannelHints(BtChannelHints hints) {
    final sig = _hintSignature(hints);
    if (sig == _hintSig) return;
    _hintSig = sig;
    _hints = hints;
    if (!_running || _disposed) return;
    scheduleMicrotask(() {
      if (_disposed) return;
      _steer();
    });
  }

  /// Сразу пересчитать каналы (отправка в очереди, открытый диалог).
  void nudgeLinks() {
    if (!_running || _disposed) return;
    _steer();
  }

  Stream<BtMessage> get messages => _messages.stream;

  /// Сообщения одной темы.
  Stream<BtMessage> on(String topic) =>
      _messages.stream.where((message) => message.topic == topic);

  Stream<BtPeer> get peerFound => _found.stream;

  Stream<String> get peerLost => _lost.stream;

  /// Спрашивает разрешения и начинает искать соседей.
  Future<BtRadioState> start() async {
    if (_disposed) return _radio.state;
    final state = await _radio.prepare();
    if (_disposed) return state;
    _stateSub ??= _radio.states.listen(_onRadioState);
    _sightingSub ??= _radio.sightings.listen(_onSighting);
    _incomingSub ??= _radio.incoming.listen(_attach);
    _running = true;
    _stepTimer ??= Timer.periodic(timing.step, (_) {
      _syncRange();
      _steer();
    });
    if (state == BtRadioState.ready) await _applyDiscovery();
    notifyListeners();
    return state;
  }

  Future<void> stop() async {
    if (!_running) return;
    _running = false;
    _stopStep();
    await _stopDiscovery();
    for (final session in List.of(_sessions)) {
      unawaited(session.link.close().catchError((_) {}));
    }
    notifyListeners();
  }

  /// Партия идёт — эфир нужен ходам: поиск и рекламу ставим на паузу,
  /// открытые каналы остаются.
  Future<void> setDiscovery(bool enabled) async {
    if (_discovery == enabled) return;
    _discovery = enabled;
    if (!_running || _radio.state != BtRadioState.ready) return;
    await _applyDiscovery();
    if (enabled) _steer();
  }

  void setIdentity(BtIdentity identity) {
    if (identity.deviceId == _identity.deviceId &&
        identity.name == _identity.name &&
        identity.avatarKind == _identity.avatarKind &&
        identity.avatarValue == _identity.avatarValue &&
        identity.frameCode == _identity.frameCode &&
        identity.frameColor == _identity.frameColor &&
        identity.accountId == _identity.accountId) {
      return;
    }
    _identity = identity;
    for (final session in _primary.values) {
      _sendHello(session);
    }
  }

  void setStatus(Map<String, dynamic> status) {
    _status = Map.unmodifiable(status);
    for (final session in _primary.values) {
      _write(session, {'t': _statusTopic, 'st': _status});
    }
    if (status.containsKey('lobby')) {
      scheduleMicrotask(() {
        if (_disposed || !_running) return;
        nudgeLinks();
      });
    }
  }

  /// Завершается, когда сообщение ушло в канал. Бросает
  /// [BtPeerUnreachable], если соседа уже нет рядом.
  Future<void> send(
    String deviceId,
    String topic,
    Map<String, dynamic> body, {
    BtSendPriority priority = BtSendPriority.high,
  }) async {
    final session = _primary[deviceId];
    if (session == null || !session.link.isOpen) {
      throw BtPeerUnreachable(deviceId);
    }
    try {
      await session.link.send(
        btEncodeMessage({'t': topic, 'b': body}),
        priority: priority,
      );
    } on BtLinkClosed {
      throw BtPeerUnreachable(deviceId);
    }
  }

  bool get _discoveryWanted => _running && _discovery && !_disposed;

  Future<void> _applyDiscovery() async {
    if (!_discoveryWanted) {
      await _stopDiscovery();
      return;
    }
    try {
      await _radio.startAdvertising();
    } catch (error) {
      debugPrint('bt: advertising failed: $error');
    }
    if (_discoveryWanted) {
      try {
        await _radio.startScan();
      } catch (error) {
        debugPrint('bt: scan failed: $error');
      }
    }
    // Пока радио включалось, сеть могли остановить или поставить на паузу:
    // иначе телефон остался бы виден и искал соседей при выключенном режиме.
    if (!_discoveryWanted) await _stopDiscovery();
  }

  Future<void> _stopDiscovery() async {
    try {
      await _radio.stopScan();
    } catch (_) {}
    try {
      await _radio.stopAdvertising();
    } catch (_) {}
  }

  void _onRadioState(BtRadioState state) {
    if (_disposed) return;
    if (state == BtRadioState.ready && _running) {
      unawaited(_applyDiscovery());
    }
    notifyListeners();
  }

  void _onSighting(BtSighting sighting) {
    if (!_running || _disposed) return;
    _noteSighting(sighting);
    if (!_discovery) return;
    _steer();
  }

  void _noteSighting(BtSighting sighting) {
    _seenAt[sighting.handle] = DateTime.now();
    _rssi[sighting.handle] = sighting.rssi;
    final known = _handleDevice[sighting.handle];
    if (known != null) _awaitFresh.remove(known);
    _syncRange();
  }

  bool _inRangeNow(String deviceId) {
    if (isConnected(deviceId)) return true;
    final handle = _deviceHandle[deviceId];
    if (handle != null) {
      final seen = _seenAt[handle];
      if (seen != null &&
          DateTime.now().difference(seen) <= timing.inRangeFor) {
        return true;
      }
    }
    // Канал только что был открыт: короткая пауза рекламы не значит «ушёл».
    final lastLink = _lastLinkAt[deviceId];
    if (lastLink != null &&
        DateTime.now().difference(lastLink) <= timing.inRangeFor) {
      return true;
    }
    return false;
  }

  void _syncRange() {
    final now = DateTime.now();
    for (final id in _peers.keys) {
      final handle = _deviceHandle[id];
      if (handle != null) _seenAt[handle] = now;
    }
    final ids = {
      ..._deviceHandle.keys,
      ..._lastLinkAt.keys,
    }.where(_inRangeNow).toList()
      ..sort();
    final sig = ids.join(',');
    if (sig == _rangeSig) return;
    _rangeSig = sig;
    if (!_disposed) notifyListeners();
  }

  void _steer() {
    if (!_running || !_discovery || _disposed || _hints.gameActive) return;
    final now = DateTime.now();
    final choice = btChooseLink(
      now: now,
      maxPeers: maxPeers,
      slots: _slots(now),
      waiters: _waiters(now),
      schedule: _schedule,
      gameActive: false,
      timing: timing,
    );
    _schedule = choice.schedule;
    final drop = choice.dropId;
    if (drop != null) {
      _release(drop);
      return;
    }
    final handle = choice.dialHandle;
    if (handle != null) _dial(handle);
  }

  List<BtLiveSlot> _slots(DateTime now) {
    return [
      for (final peer in _peers.values)
        BtLiveSlot(
          deviceId: peer.deviceId,
          connectedAt: _connectedAt[peer.deviceId] ?? now,
          // Открытый канал с соседом рядом не снимаем ни ротацией,
          // ни срочным дозвоном к другому человеку.
          protected: true,
          lastMessageAt: _hints.heat[peer.deviceId]?.lastMessageAt,
          messagesIn10Min: _hints.heat[peer.deviceId]?.messagesIn10Min ?? 0,
        ),
    ];
  }

  bool _dialUrgentFor(String? deviceId) {
    if (_hints.lobbyPulse) return true;
    if (deviceId == null || deviceId.isEmpty) return false;
    if (deviceId == _hints.openDialog) return true;
    if (_hints.heat[deviceId]?.unsent ?? false) return true;
    return _hints.protected.contains(deviceId);
  }

  List<BtWaiter> _waiters(DateTime now) {
    final list = <BtWaiter>[];
    final lobbyPulse = _hints.lobbyPulse;
    for (final seen in _seenAt.entries) {
      if (now.difference(seen.value) > timing.inRangeFor) continue;
      final handle = seen.key;
      if (_banned.contains(handle) || _connecting.contains(handle)) continue;
      final device = _handleDevice[handle];
      final retryAt = _retryAt[handle];
      if (retryAt != null &&
          now.isBefore(retryAt) &&
          !_dialUrgentFor(device)) {
        continue;
      }
      if (_sessions.any((s) => s.link.isOpen && s.link.handle == handle)) {
        continue;
      }
      if (device != null && isConnected(device)) continue;
      final heat = device == null ? null : _hints.heat[device];
      list.add(BtWaiter(
        handle: handle,
        deviceId: device,
        rssi: _rssi[handle] ?? 0,
        unsent: heat?.unsent ?? false,
        opened: device != null && device == _hints.openDialog,
        lobbyScan: lobbyPulse,
        lastLinkAt: device == null ? null : _lastLinkAt[device],
      ));
    }
    return list;
  }

  void _dial(String handle) {
    if (_connecting.contains(handle) || _banned.contains(handle)) return;
    if (_sessions.any((s) => s.link.isOpen && s.link.handle == handle)) return;
    final now = DateTime.now();
    final known = _handleDevice[handle];
    final urgent = _dialUrgentFor(known);
    final retryAt = _retryAt[handle];
    if (retryAt != null && now.isBefore(retryAt) && !urgent) {
      return;
    }
    if (known != null) {
      if (_primary[known]?.link.isOpen == true) return;
      // Знакомого соседа после разрыва переподключает устройство с меньшим
      // id. Если стучаться навстречу с обеих сторон, каждый раз получаются
      // два канала, лишний закрывается — а на части телефонов вместе с ним
      // рвётся и основной, и всё начинается заново.
      // Пока сосед рядом, не ждём полные yieldFor: больший id даёт меньшему
      // один шаг форы, чтобы не открыть встречный канал и не уронить общий.
      final lostAt = _lostAt[known];
      if (_identity.deviceId.compareTo(known) > 0 && lostAt != null) {
        final wait = (urgent || _inRangeNow(known)) ? timing.step : yieldFor;
        if (now.difference(lostAt) < wait) return;
      }
    }
    if (_peers.length + _connecting.length >= maxPeers) return;
    _connecting.add(handle);
    unawaited(_connect(handle));
  }

  /// Слот освобождаем сразу, чтобы следующий шаг занял его через паузу.
  void _release(String deviceId) {
    final session = _primary.remove(deviceId);
    final removed = _peers.remove(deviceId);
    _forgetLink(deviceId);
    if (session != null) {
      unawaited(session.link.close().catchError((Object _) {}));
    }
    if (removed != null && !_disposed) {
      _lost.add(deviceId);
      notifyListeners();
    }
    _syncRange();
  }

  void _forgetLink(String deviceId) {
    _connectedAt.remove(deviceId);
    final now = DateTime.now();
    _lastLinkAt[deviceId] = now;
    _lostAt[deviceId] = now;
    final handle = _deviceHandle[deviceId];
    if (handle != null) _seenAt[handle] = now;
    _awaitFresh.add(deviceId);
  }

  void _stopStep() {
    _stepTimer?.cancel();
    _stepTimer = null;
  }

  String? _accountOf(Object? raw) {
    final id = raw?.toString().trim() ?? '';
    if (id.isEmpty) return null;
    return id;
  }

  String _hintSignature(BtChannelHints hints) {
    final heat = hints.heat.entries
        .map(
          (e) =>
              '${e.key}:${e.value.unsent}:${e.value.messagesIn10Min}:${e.value.lastMessageAt?.millisecondsSinceEpoch ?? 0}',
        )
        .toList()
      ..sort();
    final protected = hints.protected.toList()..sort();
    return '${hints.gameActive}|${hints.openDialog}|${hints.lobbyPulse}|${protected.join(',')}|${heat.join(',')}';
  }

  Future<void> _connect(String handle) async {
    try {
      final link = await _radio.connect(handle);
      if (_disposed || !_running) {
        unawaited(link.close().catchError((_) {}));
        return;
      }
      _attach(link);
    } catch (error) {
      _penalize(handle);
    } finally {
      _connecting.remove(handle);
    }
  }

  /// Сосед мог уйти или радио занято: пробуем позже, с растущей паузой
  /// и случайной добавкой, чтобы два телефона не стучались синхронно.
  void _penalize(String handle) {
    final failures = (_failures[handle] ?? 0) + 1;
    _failures[handle] = failures;
    final factor = 1 << (failures > 4 ? 4 : failures - 1);
    final jitter = _random.nextInt(retryBase.inMilliseconds + 1);
    _retryAt[handle] = DateTime.now().add(
      Duration(milliseconds: retryBase.inMilliseconds * factor + jitter),
    );
  }

  void _attach(BtLink link) {
    if (_disposed || !_running) {
      unawaited(link.close().catchError((_) {}));
      return;
    }
    final known = _handleDevice[link.handle];
    final alreadyConnected =
        known != null && _primary[known]?.link.isOpen == true;
    final decision = btDecideIncoming(
      gameActive: _hints.gameActive,
      alreadyConnected: alreadyConnected,
      protected: known != null &&
          (known == _hints.openDialog ||
              _hints.protected.contains(known) ||
              isConnected(known)),
      occupied: _peers.length,
      maxPeers: maxPeers,
      slots: _slots(DateTime.now()),
      now: DateTime.now(),
      timing: timing,
    );
    if (!decision.accept) {
      unawaited(link.close().catchError((Object _) {}));
      return;
    }
    final drop = decision.dropId;
    if (drop != null) _release(drop);
    final session = _Session(link);
    _sessions.add(session);
    session.sub = link.messages.listen(
      (bytes) => _onBytes(session, bytes),
      onError: (_) {},
    );
    session.helloTimer = Timer(helloTimeout, () {
      if (session.peerId == null) {
        unawaited(link.close().catchError((_) {}));
      }
    });
    unawaited(link.done.whenComplete(() => _onClosed(session)));
    _sendHello(session);
  }

  void _sendHello(_Session session) {
    _write(session, {
      't': _helloTopic,
      'v': btProtocolVersion,
      ..._identity.toJson(),
      'st': _status,
    });
  }

  void _write(_Session session, Map<String, dynamic> message) {
    if (!session.link.isOpen) return;
    unawaited(
      session.link
          .send(
            btEncodeMessage(message),
            priority: BtSendPriority.high,
          )
          .catchError((_) {}),
    );
  }

  void _onBytes(_Session session, Uint8List bytes) {
    if (_disposed) return;
    final Map<String, dynamic> message;
    try {
      message = btDecodeMessage(bytes);
    } on FormatException {
      return;
    }
    final topic = message['t'];
    if (topic is! String) return;
    if (topic == _helloTopic) {
      _onHello(session, message);
      return;
    }
    final peerId = session.peerId;
    if (peerId == null) return;
    if (topic == _statusTopic) {
      final peer = _peers[peerId];
      final status = message['st'];
      if (peer == null || status is! Map) return;
      _peers[peerId] =
          peer.copyWith(status: Map<String, dynamic>.from(status));
      notifyListeners();
      return;
    }
    final body = message['b'];
    _messages.add(BtMessage(
      from: peerId,
      topic: topic,
      body: body is Map ? Map<String, dynamic>.from(body) : const {},
    ));
  }

  void _onHello(_Session session, Map<String, dynamic> message) {
    final peerId = (message['id'] ?? '').toString();
    final version = message['v'];
    if (peerId.isEmpty ||
        peerId == _identity.deviceId ||
        version != btProtocolVersion) {
      // Чужая версия или собственное эхо: к этому адресу больше не стучимся,
      // пока приложение не перезапустят.
      _banned.add(session.link.handle);
      unawaited(session.link.close().catchError((_) {}));
      return;
    }
    final known = session.peerId;
    if (known != null && known != peerId) return;
    session.helloTimer?.cancel();
    _failures.remove(session.link.handle);
    _retryAt.remove(session.link.handle);
    final status = message['st'];
    final existing = _peers[peerId];
    final helloKind = (message['ak'] ?? 'letter').toString();
    final helloValue = message['av']?.toString();
    final avatar = btRicherAvatar(
      kindA: existing?.avatarKind ?? 'letter',
      valueA: existing?.avatarValue,
      kindB: helloKind,
      valueB: helloValue,
    );
    final peer = BtPeer(
      deviceId: peerId,
      name: (message['n'] ?? '').toString(),
      avatarKind: avatar.kind,
      avatarValue: avatar.value,
      frameCode: btRicherOptionalField(
        message['fc']?.toString(),
        existing?.frameCode,
      ),
      frameColor: btRicherOptionalField(
        message['fl']?.toString(),
        existing?.frameColor,
      ),
      accountId: _accountOf(message['uid']),
      status: status is Map ? Map<String, dynamic>.from(status) : const {},
    );
    final fresh = !_peers.containsKey(peerId);
    if (known == null) {
      session.peerId = peerId;
      _handleDevice[session.link.handle] = peerId;
      _deviceHandle[peerId] = session.link.handle;
      _adopt(session, peerId);
      if (!session.link.isOpen) return;
    }
    if (fresh || !_connectedAt.containsKey(peerId)) {
      _connectedAt[peerId] = DateTime.now();
    }
    _awaitFresh.remove(peerId);
    // Седьмого не пускаем: уже открытые каналы с соседями рядом не снимаем.
    if (fresh && _peers.length >= maxPeers) {
      unawaited(session.link.close().catchError((Object _) {}));
      return;
    }
    _peers[peerId] = peer;
    notifyListeners();
    if (fresh) _found.add(peer);
  }

  /// Два телефона могут соединиться навстречу друг другу одновременно.
  /// Оставляем канал, где центральным выступает устройство с меньшим id —
  /// так обе стороны выбирают один и тот же канал без переговоров.
  void _adopt(_Session session, String peerId) {
    final current = _primary[peerId];
    if (current == null || !current.link.isOpen) {
      _primary[peerId] = session;
      return;
    }
    // Канал уже в работе: повторное входящее его не подменяет.
    if (_peers.containsKey(peerId)) {
      if (current != session) _retire(session);
      return;
    }
    final preferInitiator = _identity.deviceId.compareTo(peerId) < 0;
    final sessionPreferred = session.link.isInitiator == preferInitiator;
    final currentPreferred = current.link.isInitiator == preferInitiator;
    if (sessionPreferred && !currentPreferred) {
      _primary[peerId] = session;
      _retire(current);
    } else {
      _retire(session);
    }
  }

  /// Лишний канал закрываем не сразу: в нём ещё могут лететь сообщения,
  /// отправленные до того, как сосед переключился на основной.
  void _retire(_Session session) {
    session.retireTimer?.cancel();
    session.retireTimer = Timer(retireDelay, () {
      unawaited(session.link.close().catchError((_) {}));
    });
  }

  void _onClosed(_Session session) {
    session.helloTimer?.cancel();
    session.retireTimer?.cancel();
    unawaited(session.sub?.cancel());
    _sessions.remove(session);
    final peerId = session.peerId;
    if (peerId == null) {
      // Соединились, но знакомства не вышло (старая сборка, чужое
      // устройство, обрыв): не стучимся в ту же дверь без паузы.
      if (session.link.isInitiator && !_disposed) {
        _penalize(session.link.handle);
      }
      return;
    }
    if (_primary[peerId] != session) return;
    _Session? spare;
    for (final other in _sessions) {
      if (other.peerId == peerId && other.link.isOpen) {
        spare = other;
        break;
      }
    }
    if (spare != null) {
      spare.retireTimer?.cancel();
      _primary[peerId] = spare;
      return;
    }
    _primary.remove(peerId);
    _forgetLink(peerId);
    if (_peers.remove(peerId) == null || _disposed) return;
    _lost.add(peerId);
    notifyListeners();
  }

  @override
  void dispose() {
    if (_disposed) return;
    _disposed = true;
    _running = false;
    _stopStep();
    unawaited(_sightingSub?.cancel());
    unawaited(_incomingSub?.cancel());
    unawaited(_stateSub?.cancel());
    for (final session in List.of(_sessions)) {
      session.helloTimer?.cancel();
      session.retireTimer?.cancel();
      unawaited(session.link.close().catchError((_) {}));
    }
    unawaited(_stopDiscovery());
    unawaited(_messages.close());
    unawaited(_found.close());
    unawaited(_lost.close());
    super.dispose();
  }
}
