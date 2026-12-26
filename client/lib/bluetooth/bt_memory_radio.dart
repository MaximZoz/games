import 'dart:async';
import 'dart:typed_data';

import 'package:multigames_client/bluetooth/bt_frame.dart';
import 'package:multigames_client/bluetooth/bt_radio.dart';

/// Эфир в памяти процесса: несколько [BtMemoryRadio] видят друг друга и
/// соединяются без железа. На нём проверяется всё, что выше радио, —
/// соседи, чат, лобби и партии. Куски режутся тем же кодом, что в BLE.
class BtMemoryAir {
  BtMemoryAir({
    this.beacon = const Duration(milliseconds: 20),
    this.chunkBytes = 20,
    this.sharedPhysicalLink = false,
    this.chunkDelay = Duration.zero,
  });

  /// Как часто сканер видит рекламу соседа.
  final Duration beacon;

  /// Размер одной записи. 20 байт — худший случай BLE без согласования MTU.
  final int chunkBytes;

  /// Встречные соединения делят одно физическое: закрыли одно — упали оба.
  /// Так ведёт себя часть телефонов, слой соседей обязан это пережить.
  final bool sharedPhysicalLink;

  /// Пауза на каждый кусок: так в тесте видно, что фон не держит чат.
  final Duration chunkDelay;

  final Map<String, BtMemoryRadio> _radios = {};
  final Set<String> _blocked = {};
  final List<_MemoryLink> _links = [];

  BtMemoryRadio join(
    String address, {
    BtRadioState state = BtRadioState.ready,
  }) {
    final radio = BtMemoryRadio._(this, address, state);
    _radios[address] = radio;
    return radio;
  }

  String _pair(String a, String b) => a.compareTo(b) < 0 ? '$a|$b' : '$b|$a';

  bool _reachable(String a, String b) => !_blocked.contains(_pair(a, b));

  /// Развести или свести два устройства. Разведённые теряют открытые каналы.
  void setReachable(String a, String b, bool reachable) {
    if (reachable) {
      _blocked.remove(_pair(a, b));
      return;
    }
    _blocked.add(_pair(a, b));
    for (final link in List.of(_links)) {
      if (_pair(link._owner.address, link._peer!._owner.address) ==
          _pair(a, b)) {
        link._drop();
      }
    }
  }

  int get openLinkPairs => _links.where((l) => l.isInitiator).length;
}

class BtMemoryRadio implements BtRadio {
  BtMemoryRadio._(this._air, this.address, this._state);

  final BtMemoryAir _air;
  final String address;
  BtRadioState _state;
  bool _advertising = false;
  bool _scanning = false;
  bool _disposed = false;
  Timer? _scanTimer;

  /// Сколько раз спрашивали разрешение — для тестов.
  int prepareCalls = 0;
  bool settingsOpened = false;

  /// Следующие соединения упадут — так проверяется повтор.
  int failNextConnects = 0;

  final StreamController<BtRadioState> _states = StreamController.broadcast();
  final StreamController<BtSighting> _sightings = StreamController.broadcast();
  final StreamController<BtLink> _incoming = StreamController.broadcast();

  bool get isAdvertising => _advertising;
  bool get isScanning => _scanning;

  @override
  BtRadioState get state => _state;

  @override
  Stream<BtRadioState> get states => _states.stream;

  void setState(BtRadioState state) {
    if (_state == state) return;
    _state = state;
    if (state != BtRadioState.ready) {
      _advertising = false;
      _stopScanTimer();
      for (final link in List.of(_air._links)) {
        if (link._owner == this) link._drop();
      }
    }
    if (!_states.isClosed) _states.add(state);
  }

  @override
  Future<BtRadioState> prepare() async {
    prepareCalls++;
    return _state;
  }

  @override
  Future<void> openSettings() async {
    settingsOpened = true;
  }

  @override
  Future<void> startAdvertising() async {
    if (_state != BtRadioState.ready) throw StateError('radio is not ready');
    _advertising = true;
  }

  @override
  Future<void> stopAdvertising() async {
    _advertising = false;
  }

  @override
  Future<void> startScan() async {
    if (_state != BtRadioState.ready) throw StateError('radio is not ready');
    if (_scanning) return;
    _scanning = true;
    _scanTimer = Timer.periodic(_air.beacon, (_) => _sweep());
    scheduleMicrotask(_sweep);
  }

  @override
  Future<void> stopScan() async => _stopScanTimer();

  void _stopScanTimer() {
    _scanning = false;
    _scanTimer?.cancel();
    _scanTimer = null;
  }

  void _sweep() {
    if (!_scanning || _disposed) return;
    for (final other in _air._radios.values) {
      if (other == this || !other._advertising || other._disposed) continue;
      if (!_air._reachable(address, other.address)) continue;
      _sightings.add(BtSighting(handle: other.address));
    }
  }

  @override
  Stream<BtSighting> get sightings => _sightings.stream;

  @override
  Stream<BtLink> get incoming => _incoming.stream;

  @override
  Future<BtLink> connect(String handle) async {
    await Future<void>.delayed(Duration.zero);
    if (_state != BtRadioState.ready || _disposed) {
      throw StateError('radio is not ready');
    }
    if (failNextConnects > 0) {
      failNextConnects--;
      throw StateError('connect failed');
    }
    final other = _air._radios[handle];
    if (other == null ||
        other._disposed ||
        !other._advertising ||
        other._state != BtRadioState.ready ||
        !_air._reachable(address, handle)) {
      throw StateError('peer is out of range');
    }
    // Центральное устройство видно периферии под другим идентификатором,
    // чем её собственный рекламный адрес, — как в настоящем BLE.
    final mine = _MemoryLink(this, handle, isInitiator: true);
    final theirs = _MemoryLink(other, 'central:$address', isInitiator: false);
    mine._peer = theirs;
    theirs._peer = mine;
    _air._links
      ..add(mine)
      ..add(theirs);
    other._incoming.add(theirs);
    return mine;
  }

  @override
  Future<void> dispose() async {
    if (_disposed) return;
    _disposed = true;
    _advertising = false;
    _stopScanTimer();
    for (final link in List.of(_air._links)) {
      if (link._owner == this) link._drop();
    }
    _air._radios.remove(address);
    await _states.close();
    await _sightings.close();
    await _incoming.close();
  }
}

class _MemoryLink implements BtLink {
  _MemoryLink(this._owner, this.handle, {required this.isInitiator});

  final BtMemoryRadio _owner;
  _MemoryLink? _peer;

  @override
  final String handle;

  @override
  final bool isInitiator;

  bool _open = true;
  final StreamController<Uint8List> _messages = StreamController();
  final Completer<void> _done = Completer<void>();
  final BtFrameAssembler _assembler = BtFrameAssembler();
  final BtPrioritySendQueue _queue = BtPrioritySendQueue();

  @override
  bool get isOpen => _open;

  @override
  Stream<Uint8List> get messages => _messages.stream;

  @override
  Future<void> get done => _done.future;

  @override
  Future<void> send(
    Uint8List message, {
    BtSendPriority priority = BtSendPriority.high,
  }) {
    return _queue.enqueue(
      message: message,
      priority: priority,
      isOpen: () => _open,
      write: (bytes) async {
        final chunks = btSplitMessage(bytes, _owner._air.chunkBytes);
        for (final chunk in chunks) {
          final delay = _owner._air.chunkDelay;
          await Future<void>.delayed(
            delay == Duration.zero ? Duration.zero : delay,
          );
          final peer = _peer;
          if (!_open || peer == null || !peer._open) {
            throw const BtLinkClosed();
          }
          final whole = peer._assembler.add(chunk);
          if (whole != null) peer._messages.add(whole);
        }
      },
    );
  }

  @override
  Future<void> close() async => _drop();

  void _drop() {
    if (!_open) return;
    _open = false;
    _queue.close();
    _owner._air._links.remove(this);
    unawaited(_messages.close());
    if (!_done.isCompleted) _done.complete();
    final peer = _peer;
    peer?._drop();
    final air = _owner._air;
    if (!air.sharedPhysicalLink || peer == null) return;
    final pair = air._pair(_owner.address, peer._owner.address);
    for (final link in List.of(air._links)) {
      final other = link._peer;
      if (other == null) continue;
      if (air._pair(link._owner.address, other._owner.address) == pair) {
        link._drop();
      }
    }
  }
}
