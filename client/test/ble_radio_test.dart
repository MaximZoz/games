// Запуск BLE-радио на подставных менеджерах плагина. Подставки повторяют
// поведение bluetooth_low_energy, из-за которого на Android «Включаем
// Bluetooth…» не кончалось: менеджер запускается отложенно и при запуске
// забывает ответы, которых ждёт приложение.

import 'dart:async';

import 'package:bluetooth_low_energy/bluetooth_low_energy.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart' hide ConnectionState;
import 'package:flutter_test/flutter_test.dart';
import 'package:multigames_client/bluetooth/ble_radio.dart';
import 'package:multigames_client/bluetooth/bt_radio.dart';

typedef _State = BluetoothLowEnergyState;

/// Общее у обоих менеджеров плагина на Android.
mixin _FakeManager on WidgetsBindingObserver {
  _State _state = _State.unknown;
  final StreamController<BluetoothLowEnergyStateChangedEventArgs> _states =
      StreamController.broadcast();

  /// Разрешения выданы.
  bool granted = false;

  /// Что ответит пользователь на запрос. `null` — не отвечает вовсе.
  bool? answer = true;

  /// Адаптер включён.
  bool powered = true;

  /// Сколько длится отложенный запуск менеджера.
  Duration bootAfter = Duration.zero;

  bool booted = false;
  int authorizeCalls = 0;
  bool askedBeforeBoot = false;
  Completer<bool>? _pendingAnswer;

  _State get state => _state;

  Stream<BluetoothLowEnergyStateChangedEventArgs> get stateChanged =>
      _states.stream;

  void set(_State next) {
    if (_state == next) return;
    _state = next;
    _states.add(BluetoothLowEnergyStateChangedEventArgs(next));
  }

  _State read() =>
      granted ? (powered ? _State.poweredOn : _State.poweredOff) : denied;

  /// Что менеджер сообщает без разрешений.
  _State get denied => _State.unauthorized;

  /// Как `initialize()` плагина: идёт позже создания и сбрасывает ответ,
  /// которого ждёт запрос разрешений.
  void boot() {
    Timer(bootAfter, () {
      _pendingAnswer = null;
      booted = true;
      set(read());
    });
  }

  Future<bool> authorize() {
    authorizeCalls++;
    if (!booted) askedBeforeBoot = true;
    final pending = Completer<bool>();
    _pendingAnswer = pending;
    Timer(const Duration(milliseconds: 300), () {
      // Ответ, сброшенный запуском, до приложения не доходит никогда.
      if (!identical(_pendingAnswer, pending) || answer == null) return;
      _pendingAnswer = null;
      granted = answer!;
      pending.complete(granted);
    });
    return pending.future;
  }

  /// Менеджер перечитывает состояние, когда приложение вернулось на экран.
  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (booted && state == AppLifecycleState.resumed) set(read());
  }
}

class _FakeCentral
    with WidgetsBindingObserver, _FakeManager
    implements CentralManager {
  final List<String> calls = [];

  @override
  Stream<DiscoveredEventArgs> get discovered => const Stream.empty();

  @override
  Stream<PeripheralConnectionStateChangedEventArgs>
      get connectionStateChanged => const Stream.empty();

  @override
  Stream<GATTCharacteristicNotifiedEventArgs> get characteristicNotified =>
      const Stream.empty();

  @override
  Future<void> startDiscovery({List<UUID>? serviceUUIDs}) async {
    calls.add('startDiscovery');
  }

  @override
  Future<void> stopDiscovery() async {
    calls.add('stopDiscovery');
  }

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class _FakePeripheral
    with WidgetsBindingObserver, _FakeManager
    implements PeripheralManager {
  final List<String> calls = [];

  /// Плагин не отвечает на добавление сервиса.
  bool addServiceHangs = false;

  /// Устройство без рекламы или с выключенным адаптером.
  bool reportsUnsupported = false;

  @override
  _State get denied =>
      reportsUnsupported ? _State.unsupported : _State.unauthorized;

  @override
  Stream<GATTCharacteristicWriteRequestedEventArgs>
      get characteristicWriteRequested => const Stream.empty();

  @override
  Stream<GATTCharacteristicNotifyStateChangedEventArgs>
      get characteristicNotifyStateChanged => const Stream.empty();

  @override
  Stream<CentralConnectionStateChangedEventArgs> get connectionStateChanged =>
      const Stream.empty();

  @override
  Future<void> removeAllServices() async {
    // GATT-сервер открыт только у включённой периферии.
    if (state != _State.poweredOn) throw StateError('gatt server is closed');
    calls.add('removeAllServices');
  }

  @override
  Future<void> addService(GATTService service) {
    calls.add('addService');
    // Как на iOS: вызов до включения периферии остаётся без ответа.
    if (addServiceHangs || state != _State.poweredOn) {
      return Completer<void>().future;
    }
    return Future<void>.value();
  }

  @override
  Future<void> startAdvertising(Advertisement advertisement) async {
    calls.add('startAdvertising');
  }

  @override
  Future<void> stopAdvertising() async {
    calls.add('stopAdvertising');
  }

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class _Bench {
  final _FakeCentral central = _FakeCentral();
  final _FakePeripheral peripheral = _FakePeripheral();

  /// Радио создаёт менеджеры при первом запуске — тогда же идёт их запуск.
  late final BleRadio radio = BleRadio(
    central: () => central..boot(),
    peripheral: () => peripheral..boot(),
  );
}

/// Двигает подставное время, пока действие не кончится. `null` — не
/// кончилось за [limit]: на телефоне это бесконечное ожидание.
Future<T?> _finish<T>(
  WidgetTester tester,
  Future<T> action, {
  Duration limit = const Duration(minutes: 5),
}) async {
  var done = false;
  T? result;
  Object? failure;
  unawaited(action.then<void>((value) {
    result = value;
    done = true;
  }, onError: (Object error) {
    failure = error;
    done = true;
  }));
  const step = Duration(milliseconds: 100);
  for (var passed = Duration.zero; !done && passed < limit; passed += step) {
    await tester.pump(step);
  }
  expect(done, isTrue, reason: 'действие не завершилось за $limit');
  if (failure != null) throw failure!;
  return result;
}

void _onPlatform(
  String name,
  TargetPlatform platform,
  Future<void> Function(WidgetTester tester, _Bench bench) body,
) {
  testWidgets(name, (tester) async {
    debugDefaultTargetPlatformOverride = platform;
    final bench = _Bench();
    try {
      await body(tester, bench);
      unawaited(bench.radio.dispose());
      await tester.pump(const Duration(seconds: 30));
    } finally {
      debugDefaultTargetPlatformOverride = null;
    }
  });
}

void main() {
  group('Android: включение', () {
    _onPlatform(
      'запрос разрешений уходит после запуска плагина и получает ответ',
      TargetPlatform.android,
      (tester, bench) async {
        final state = await _finish(tester, bench.radio.prepare());

        expect(state, BtRadioState.ready);
        expect(bench.central.askedBeforeBoot, isFalse);
        expect(bench.peripheral.askedBeforeBoot, isFalse);
        expect(bench.central.authorizeCalls, 1);
        expect(bench.peripheral.authorizeCalls, 1);
      },
    );

    _onPlatform(
      'плагин запускается не сразу — запрос его дожидается',
      TargetPlatform.android,
      (tester, bench) async {
        bench.central.bootAfter = const Duration(seconds: 2);
        bench.peripheral.bootAfter = const Duration(seconds: 2);

        final state = await _finish(tester, bench.radio.prepare());

        expect(state, BtRadioState.ready);
        expect(bench.central.askedBeforeBoot, isFalse);
        expect(bench.peripheral.askedBeforeBoot, isFalse);
      },
    );

    _onPlatform(
      'разрешения уже выданы — диалог не открываем',
      TargetPlatform.android,
      (tester, bench) async {
        bench.central.granted = true;
        bench.peripheral.granted = true;

        final state = await _finish(tester, bench.radio.prepare());

        expect(state, BtRadioState.ready);
        expect(bench.central.authorizeCalls, 0);
        expect(bench.peripheral.authorizeCalls, 0);
      },
    );

    _onPlatform(
      'отказ в разрешении — «нет доступа», а не вечное ожидание',
      TargetPlatform.android,
      (tester, bench) async {
        bench.central.answer = false;

        final state = await _finish(tester, bench.radio.prepare());

        expect(state, BtRadioState.unauthorized);
        expect(bench.peripheral.authorizeCalls, 0);
      },
    );

    _onPlatform(
      'система не ответила на запрос — включение всё равно кончается',
      TargetPlatform.android,
      (tester, bench) async {
        bench.central.answer = null;

        final state = await _finish(tester, bench.radio.prepare());

        expect(state, BtRadioState.unauthorized);
      },
    );

    _onPlatform(
      'Bluetooth выключен — просим включить, реклама стартует после включения',
      TargetPlatform.android,
      (tester, bench) async {
        bench.central.powered = false;
        bench.peripheral
          ..powered = false
          ..reportsUnsupported = true;

        final state = await _finish(tester, bench.radio.prepare());
        expect(state, BtRadioState.poweredOff);
        // Разрешение на рекламу спросили заранее, хотя периферия молчала.
        expect(bench.peripheral.authorizeCalls, 1);

        await _finish(tester, bench.radio.startAdvertising());
        expect(bench.peripheral.calls, isEmpty);

        // Пользователь включил Bluetooth: система сообщает обоим менеджерам.
        bench.central
          ..powered = true
          ..set(_State.poweredOn);
        bench.peripheral
          ..powered = true
          ..set(_State.poweredOn);
        await tester.pump(const Duration(milliseconds: 200));

        expect(bench.radio.state, BtRadioState.ready);
        expect(bench.peripheral.calls, contains('startAdvertising'));
      },
    );
  });

  group('реклама', () {
    _onPlatform(
      'ждёт периферию и стартует, когда та включилась',
      TargetPlatform.iOS,
      (tester, bench) async {
        bench.central.granted = true;
        bench.peripheral
          ..granted = true
          // Периферия iOS сообщает состояние заметно позже центрального.
          ..bootAfter = const Duration(seconds: 20);

        final state = await _finish(tester, bench.radio.prepare());
        expect(state, BtRadioState.ready);
        // На iOS разрешения спрашивает система, а не приложение.
        expect(bench.central.authorizeCalls, 0);

        await _finish(tester, bench.radio.startAdvertising());
        expect(bench.peripheral.calls, isEmpty,
            reason: 'сервис нельзя добавлять выключенной периферии');

        await tester.pump(const Duration(seconds: 20));
        expect(
          bench.peripheral.calls,
          ['removeAllServices', 'addService', 'startAdvertising'],
        );
      },
    );

    _onPlatform(
      'плагин не ответил на добавление сервиса — вызов кончается ошибкой',
      TargetPlatform.android,
      (tester, bench) async {
        bench.central.granted = true;
        bench.peripheral
          ..granted = true
          ..addServiceHangs = true;
        await _finish(tester, bench.radio.prepare());

        Object? failure;
        try {
          await _finish(tester, bench.radio.startAdvertising());
        } catch (error) {
          failure = error;
        }
        expect(failure, isA<TimeoutException>());

        // Поиск рекламу не ждёт и идёт дальше.
        await _finish(tester, bench.radio.startScan());
        expect(bench.central.calls, contains('startDiscovery'));

        // Плагин ожил — реклама поднимается при очередном перезапуске поиска.
        bench.peripheral.addServiceHangs = false;
        await tester.pump(const Duration(seconds: 13));
        expect(bench.peripheral.calls, contains('startAdvertising'));
      },
    );

    _onPlatform(
      'выключение останавливает рекламу',
      TargetPlatform.android,
      (tester, bench) async {
        bench.central.granted = true;
        bench.peripheral.granted = true;
        await _finish(tester, bench.radio.prepare());
        await _finish(tester, bench.radio.startAdvertising());
        expect(bench.peripheral.calls.last, 'startAdvertising');

        await _finish(tester, bench.radio.stopAdvertising());
        expect(bench.peripheral.calls.last, 'stopAdvertising');
      },
    );
  });
}
