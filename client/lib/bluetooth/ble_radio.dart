import 'dart:async';

import 'package:bluetooth_low_energy/bluetooth_low_energy.dart';
import 'package:flutter/foundation.dart';
import 'package:multigames_client/bluetooth/bt_frame.dart';
import 'package:multigames_client/bluetooth/bt_radio.dart';

/// Сервис приложения в эфире. По нему телефоны узнают друг друга:
/// iOS умеет рекламировать только UUID сервиса и короткое имя, поэтому
/// всё остальное (кто это, во что играет) идёт уже по каналу.
final UUID bleServiceUuid =
    UUID.fromString('7a6f7a75-6761-4d65-b1e0-000000000001');

/// Сюда центральное устройство пишет свои куски.
final UUID bleRxUuid = UUID.fromString('7a6f7a75-6761-4d65-b1e0-000000000002');

/// Отсюда периферия шлёт свои куски уведомлениями.
final UUID bleTxUuid = UUID.fromString('7a6f7a75-6761-4d65-b1e0-000000000003');

/// Больше в одну запись не кладём, даже если стек обещает 512:
/// запись длиннее MTU превращается в «длинную запись» из нескольких
/// пакетов, а её Android и iOS собирают по-разному.
const int _maxChunkBytes = 244;
const int _fallbackChunkBytes = 20;

const Duration _connectTimeout = Duration(seconds: 12);
const Duration _setupTimeout = Duration(seconds: 10);
const Duration _writeTimeout = Duration(seconds: 8);

/// iOS сообщает о соседе один раз за сканирование, а слою соседей нужны
/// повторы: по ним он переподключается после разрыва. Перезапускаем
/// поиск и сами напоминаем о тех, кого видели недавно.
const Duration _scanRestartEvery = Duration(seconds: 12);
const Duration _resightEvery = Duration(seconds: 3);
const Duration _seenFor = Duration(seconds: 30);

bool get bleSupportedPlatform =>
    !kIsWeb &&
    (defaultTargetPlatform == TargetPlatform.android ||
        defaultTargetPlatform == TargetPlatform.iOS);

bool get _isAndroid => defaultTargetPlatform == TargetPlatform.android;

class _Seen {
  _Seen(this.peripheral, this.at, this.rssi);
  final Peripheral peripheral;
  DateTime at;
  int rssi;
}

/// Радио поверх BLE GATT. Один телефон одновременно реклама (периферия)
/// и сканер (центральное): кто первым увидел соседа, тот и соединяется.
class BleRadio implements BtRadio {
  CentralManager? _central;
  PeripheralManager? _peripheral;

  BtRadioState _state = bleSupportedPlatform
      ? BtRadioState.poweredOff
      : BtRadioState.unsupported;
  bool _disposed = false;
  bool _serviceAdded = false;
  bool _advertising = false;
  bool _wantAdvertising = false;
  bool _scanning = false;
  Future<void> _scanOps = Future<void>.value();

  GATTCharacteristic? _tx;

  Timer? _scanRestartTimer;
  Timer? _resightTimer;

  final Map<String, _Seen> _seen = {};
  final Map<String, _CentralLink> _centralLinks = {};
  final Map<String, _PeripheralLink> _peripheralLinks = {};
  final List<StreamSubscription<dynamic>> _subs = [];

  final StreamController<BtRadioState> _states = StreamController.broadcast();
  final StreamController<BtSighting> _sightings = StreamController.broadcast();
  final StreamController<BtLink> _incoming = StreamController.broadcast();

  @override
  BtRadioState get state => _state;

  @override
  Stream<BtRadioState> get states => _states.stream;

  @override
  Stream<BtSighting> get sightings => _sightings.stream;

  @override
  Stream<BtLink> get incoming => _incoming.stream;

  @override
  Future<BtRadioState> prepare() async {
    if (!bleSupportedPlatform || _disposed) return _state;
    try {
      // Менеджеры создаём только здесь: на iOS их создание показывает
      // системный запрос доступа к Bluetooth.
      final central = _central ??= CentralManager();
      final peripheral = _peripheral ??= PeripheralManager();
      if (_subs.isEmpty) _listen(central, peripheral);
      if (_isAndroid) {
        final scan = await central.authorize();
        final advertise = scan && await peripheral.authorize();
        if (!scan || !advertise) {
          _setState(BtRadioState.unauthorized);
          return _state;
        }
      }
      // После диалога разрешений состояние адаптера приходит не сразу.
      final deadline = DateTime.now().add(const Duration(seconds: 4));
      while (_pending(central.state) && DateTime.now().isBefore(deadline)) {
        await Future<void>.delayed(const Duration(milliseconds: 150));
      }
      _setState(_map(central.state));
    } catch (error) {
      debugPrint('ble: prepare failed: $error');
      _setState(BtRadioState.unsupported);
    }
    return _state;
  }

  bool _pending(BluetoothLowEnergyState state) =>
      state == BluetoothLowEnergyState.unknown ||
      (_isAndroid && state == BluetoothLowEnergyState.unauthorized);

  BtRadioState _map(BluetoothLowEnergyState state) {
    switch (state) {
      case BluetoothLowEnergyState.poweredOn:
        return BtRadioState.ready;
      case BluetoothLowEnergyState.unauthorized:
        return BtRadioState.unauthorized;
      case BluetoothLowEnergyState.unsupported:
        return BtRadioState.unsupported;
      case BluetoothLowEnergyState.poweredOff:
      case BluetoothLowEnergyState.unknown:
        return BtRadioState.poweredOff;
    }
  }

  void _setState(BtRadioState state) {
    if (_state == state || _disposed) return;
    _state = state;
    if (state != BtRadioState.ready) {
      // Адаптер выключили: система уже уронила рекламу и соединения.
      _advertising = false;
      _serviceAdded = false;
      _seen.clear();
      for (final link in List.of(_centralLinks.values)) {
        link._dropped();
      }
      for (final link in List.of(_peripheralLinks.values)) {
        link._dropped();
      }
    }
    _states.add(state);
  }

  void _listen(CentralManager central, PeripheralManager peripheral) {
    _subs
      ..add(central.stateChanged.listen((event) {
        _setState(_map(event.state));
      }))
      ..add(central.discovered.listen(_onDiscovered))
      ..add(central.connectionStateChanged.listen((event) {
        if (event.state == ConnectionState.connected) return;
        _centralLinks[event.peripheral.uuid.toString()]?._dropped();
      }))
      ..add(central.characteristicNotified.listen((event) {
        if (event.characteristic.uuid != bleTxUuid) return;
        _centralLinks[event.peripheral.uuid.toString()]?._onChunk(event.value);
      }))
      ..add(peripheral.characteristicWriteRequested.listen(_onWrite))
      ..add(peripheral.characteristicNotifyStateChanged.listen(_onSubscribe));
    if (_isAndroid) {
      // На iOS этого потока нет: там разрыв приходит как отписка.
      _subs.add(peripheral.connectionStateChanged.listen((event) {
        if (event.state == ConnectionState.connected) return;
        _peripheralLinks[event.central.uuid.toString()]?._dropped();
      }));
    }
  }

  @override
  Future<void> openSettings() async {
    try {
      await (_central ?? CentralManager()).showAppSettings();
    } catch (error) {
      debugPrint('ble: settings failed: $error');
    }
  }

  // ---- Периферия: реклама и входящие каналы ----

  Future<void> _ensureService(PeripheralManager peripheral) async {
    if (_serviceAdded) return;
    final tx = GATTCharacteristic.mutable(
      uuid: bleTxUuid,
      properties: [GATTCharacteristicProperty.notify],
      permissions: [GATTCharacteristicPermission.read],
      descriptors: [],
    );
    final rx = GATTCharacteristic.mutable(
      uuid: bleRxUuid,
      properties: [GATTCharacteristicProperty.write],
      permissions: [GATTCharacteristicPermission.write],
      descriptors: [],
    );
    await peripheral.removeAllServices();
    await peripheral.addService(GATTService(
      uuid: bleServiceUuid,
      isPrimary: true,
      includedServices: [],
      characteristics: [rx, tx],
    ));
    _tx = tx;
    _serviceAdded = true;
  }

  @override
  Future<void> startAdvertising() async {
    _wantAdvertising = true;
    final peripheral = _peripheral;
    if (peripheral == null || _state != BtRadioState.ready || _advertising) {
      return;
    }
    await _ensureService(peripheral);
    if (!_wantAdvertising || _advertising) return;
    // Имя не передаём: на Android оно переименовало бы сам телефон.
    await peripheral.startAdvertising(
      Advertisement(serviceUUIDs: [bleServiceUuid]),
    );
    _advertising = true;
  }

  @override
  Future<void> stopAdvertising() async {
    _wantAdvertising = false;
    final peripheral = _peripheral;
    if (peripheral == null || !_advertising) return;
    _advertising = false;
    try {
      await peripheral.stopAdvertising();
    } catch (error) {
      debugPrint('ble: stop advertising failed: $error');
    }
  }

  void _onSubscribe(GATTCharacteristicNotifyStateChangedEventArgs event) {
    if (event.characteristic.uuid != bleTxUuid) return;
    final key = event.central.uuid.toString();
    final current = _peripheralLinks[key];
    if (!event.state) {
      current?._dropped();
      return;
    }
    final peripheral = _peripheral;
    final tx = _tx;
    if (peripheral == null || tx == null) return;
    current?._dropped();
    final link = _PeripheralLink(this, peripheral, event.central, tx, key);
    _peripheralLinks[key] = link;
    _incoming.add(link);
  }

  Future<void> _onWrite(GATTCharacteristicWriteRequestedEventArgs event) async {
    final peripheral = _peripheral;
    if (peripheral == null) return;
    if (event.characteristic.uuid != bleRxUuid || event.request.offset != 0) {
      try {
        await peripheral.respondWriteRequestWithError(
          event.request,
          error: GATTError.requestNotSupported,
        );
      } catch (_) {}
      return;
    }
    // Сначала отдаём кусок каналу, потом подтверждаем запись: центральное
    // шлёт следующий кусок только после подтверждения, порядок сохраняется.
    _peripheralLinks[event.central.uuid.toString()]
        ?._onChunk(event.request.value);
    try {
      await peripheral.respondWriteRequest(event.request);
    } catch (error) {
      debugPrint('ble: write response failed: $error');
    }
  }

  // ---- Центральное: поиск и исходящие каналы ----

  @override
  Future<void> startScan() {
    _scanning = true;
    _scanRestartTimer ??= Timer.periodic(_scanRestartEvery, (_) {
      if (_scanning) unawaited(_queueScan(restart: true));
    });
    _resightTimer ??= Timer.periodic(_resightEvery, (_) => _resight());
    return _queueScan(restart: true);
  }

  @override
  Future<void> stopScan() {
    _scanning = false;
    _scanRestartTimer?.cancel();
    _scanRestartTimer = null;
    _resightTimer?.cancel();
    _resightTimer = null;
    return _queueScan(restart: false);
  }

  /// Запуски и остановки поиска идут строго по очереди: плагин держит
  /// один колбэк на операцию, наложение двух вызовов его теряет.
  Future<void> _queueScan({required bool restart}) {
    final next = _scanOps.then((_) async {
      final central = _central;
      if (central == null || _state != BtRadioState.ready) return;
      try {
        await central.stopDiscovery();
      } catch (_) {}
      if (!restart || !_scanning) return;
      try {
        await central.startDiscovery(serviceUUIDs: [bleServiceUuid]);
      } catch (error) {
        debugPrint('ble: scan failed: $error');
      }
    });
    _scanOps = next.catchError((_) {});
    return next;
  }

  void _onDiscovered(DiscoveredEventArgs event) {
    final handle = event.peripheral.uuid.toString();
    final seen = _seen[handle];
    if (seen == null) {
      _seen[handle] = _Seen(event.peripheral, DateTime.now(), event.rssi);
    } else {
      seen
        ..at = DateTime.now()
        ..rssi = event.rssi;
    }
    if (_scanning) {
      _sightings.add(BtSighting(handle: handle, rssi: event.rssi));
    }
  }

  void _resight() {
    if (!_scanning || _disposed) return;
    final now = DateTime.now();
    _seen.removeWhere((_, seen) => now.difference(seen.at) > _seenFor);
    for (final entry in _seen.entries) {
      if (_centralLinks.containsKey(entry.key)) continue;
      _sightings.add(BtSighting(handle: entry.key, rssi: entry.value.rssi));
    }
  }

  @override
  Future<BtLink> connect(String handle) async {
    final central = _central;
    final seen = _seen[handle];
    if (central == null || seen == null || _state != BtRadioState.ready) {
      throw StateError('peer is out of range');
    }
    if (_centralLinks.containsKey(handle)) {
      throw StateError('already connected');
    }
    final peripheral = seen.peripheral;
    try {
      await central.connect(peripheral).timeout(_connectTimeout);
      if (_isAndroid) {
        try {
          await central.requestMTU(peripheral, mtu: 517).timeout(_setupTimeout);
        } catch (error) {
          debugPrint('ble: mtu request failed: $error');
        }
      }
      final services =
          await central.discoverGATT(peripheral).timeout(_setupTimeout);
      GATTCharacteristic? rx;
      GATTCharacteristic? tx;
      for (final service in services) {
        if (service.uuid != bleServiceUuid) continue;
        for (final characteristic in service.characteristics) {
          if (characteristic.uuid == bleRxUuid) rx = characteristic;
          if (characteristic.uuid == bleTxUuid) tx = characteristic;
        }
      }
      if (rx == null || tx == null) {
        throw StateError('peer has no app service');
      }
      var chunk = _fallbackChunkBytes;
      try {
        chunk = await central.getMaximumWriteLength(
          peripheral,
          type: GATTCharacteristicWriteType.withoutResponse,
        );
      } catch (error) {
        debugPrint('ble: write length failed: $error');
      }
      final link = _CentralLink(
        this,
        central,
        peripheral,
        rx,
        handle,
        chunk.clamp(_fallbackChunkBytes, _maxChunkBytes),
      );
      // Канал регистрируем до подписки: первое уведомление соседа может
      // прийти раньше, чем вернётся вызов подписки.
      _centralLinks[handle] = link;
      try {
        await central
            .setCharacteristicNotifyState(peripheral, tx, state: true)
            .timeout(_setupTimeout);
      } catch (_) {
        _centralLinks.remove(handle);
        rethrow;
      }
      if (!link.isOpen) throw StateError('peer disconnected');
      return link;
    } catch (error) {
      try {
        await central.disconnect(peripheral).timeout(_setupTimeout);
      } catch (_) {}
      rethrow;
    }
  }

  @override
  Future<void> dispose() async {
    if (_disposed) return;
    await stopScan().catchError((_) {});
    await stopAdvertising().catchError((_) {});
    for (final link in List.of(_centralLinks.values)) {
      await link.close().catchError((_) {});
    }
    for (final link in List.of(_peripheralLinks.values)) {
      await link.close().catchError((_) {});
    }
    _disposed = true;
    for (final sub in _subs) {
      unawaited(sub.cancel());
    }
    _subs.clear();
    unawaited(_states.close());
    unawaited(_sightings.close());
    unawaited(_incoming.close());
  }
}

abstract class _BleLink implements BtLink {
  _BleLink(this.handle);

  @override
  final String handle;

  bool _open = true;
  final StreamController<Uint8List> _messages = StreamController();
  final Completer<void> _done = Completer<void>();
  final BtFrameAssembler _assembler = BtFrameAssembler();
  Future<void> _tail = Future<void>.value();

  @override
  bool get isOpen => _open;

  @override
  Stream<Uint8List> get messages => _messages.stream;

  @override
  Future<void> get done => _done.future;

  Future<int> _chunkBytes();

  Future<void> _writeChunk(Uint8List chunk);

  void _forget();

  @override
  Future<void> send(Uint8List message) {
    if (!_open) return Future.error(const BtLinkClosed());
    final result = _tail.then((_) async {
      if (!_open) throw const BtLinkClosed();
      try {
        final chunks = btSplitMessage(message, await _chunkBytes());
        for (final chunk in chunks) {
          if (!_open) throw const BtLinkClosed();
          await _writeChunk(chunk).timeout(_writeTimeout);
        }
      } on BtLinkClosed {
        rethrow;
      } catch (error) {
        // Запись не прошла — канал считаем мёртвым: половина сообщения
        // уже ушла, продолжать в него нельзя.
        unawaited(close());
        throw BtLinkClosed('$error');
      }
    });
    _tail = result.catchError((_) {});
    return result;
  }

  void _onChunk(Uint8List chunk) {
    if (!_open) return;
    final Uint8List? whole;
    try {
      whole = _assembler.add(chunk);
    } on FormatException catch (error) {
      debugPrint('ble: broken frame: $error');
      unawaited(close());
      return;
    }
    if (whole == null) return;
    if (whole.isEmpty) {
      // Пустое сообщение — просьба закрыть канал: периферия не может
      // разорвать соединение сама.
      unawaited(close());
      return;
    }
    _messages.add(whole);
  }

  void _dropped() {
    if (!_open) return;
    _open = false;
    _forget();
    unawaited(_messages.close());
    if (!_done.isCompleted) _done.complete();
  }
}

class _CentralLink extends _BleLink {
  _CentralLink(
    this._radio,
    this._central,
    this._peripheral,
    this._rx,
    String handle,
    this._chunk,
  ) : super(handle);

  final BleRadio _radio;
  final CentralManager _central;
  final Peripheral _peripheral;
  final GATTCharacteristic _rx;
  final int _chunk;

  @override
  bool get isInitiator => true;

  @override
  Future<int> _chunkBytes() async => _chunk;

  @override
  Future<void> _writeChunk(Uint8List chunk) => _central.writeCharacteristic(
        _peripheral,
        _rx,
        value: chunk,
        type: GATTCharacteristicWriteType.withResponse,
      );

  @override
  void _forget() {
    if (_radio._centralLinks[handle] == this) {
      _radio._centralLinks.remove(handle);
    }
  }

  @override
  Future<void> close() async {
    if (!_open) return;
    _dropped();
    try {
      await _central.disconnect(_peripheral).timeout(_setupTimeout);
    } catch (error) {
      debugPrint('ble: disconnect failed: $error');
    }
  }
}

class _PeripheralLink extends _BleLink {
  _PeripheralLink(
    this._radio,
    this._peripheral,
    this._central,
    this._tx,
    String handle,
  ) : super(handle);

  final BleRadio _radio;
  final PeripheralManager _peripheral;
  final Central _central;
  final GATTCharacteristic _tx;

  @override
  bool get isInitiator => false;

  @override
  Future<int> _chunkBytes() async {
    try {
      final length = await _peripheral.getMaximumNotifyLength(_central);
      return length.clamp(_fallbackChunkBytes, _maxChunkBytes);
    } catch (_) {
      return _fallbackChunkBytes;
    }
  }

  @override
  Future<void> _writeChunk(Uint8List chunk) =>
      _peripheral.notifyCharacteristic(_central, _tx, value: chunk);

  @override
  void _forget() {
    if (_radio._peripheralLinks[handle] == this) {
      _radio._peripheralLinks.remove(handle);
    }
  }

  @override
  Future<void> close() async {
    if (!_open) return;
    // Просим центральное отключиться и ждём, пока просьба уйдёт.
    final farewell = _tail.then((_) async {
      for (final chunk in btSplitMessage(Uint8List(0), _fallbackChunkBytes)) {
        await _writeChunk(chunk).timeout(_writeTimeout);
      }
    });
    _dropped();
    try {
      await farewell;
    } catch (_) {}
  }
}
