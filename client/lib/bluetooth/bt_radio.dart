import 'dart:async';
import 'dart:typed_data';

/// Готовность Bluetooth глазами приложения.
enum BtRadioState {
  /// Платформа или устройство не умеют BLE (веб, десктоп, старый адаптер).
  unsupported,

  /// Пользователь не дал разрешение.
  unauthorized,

  /// Bluetooth выключен в системе.
  poweredOff,

  /// Можно рекламировать себя, искать соседей и соединяться.
  ready,
}

/// Сосед, которого увидел сканер. Соединения ещё нет.
class BtSighting {
  const BtSighting({required this.handle, this.rssi = 0});

  /// Системный идентификатор периферии. Живёт только на этом устройстве
  /// и может смениться, когда сосед поменяет случайный адрес.
  final String handle;
  final int rssi;
}

/// Открытый канал с одним соседом. Сообщения приходят целиком и по порядку.
abstract class BtLink {
  /// Системный идентификатор второй стороны на этом устройстве.
  String get handle;

  /// Соединение начали мы (роль GATT central).
  bool get isInitiator;

  bool get isOpen;

  Stream<Uint8List> get messages;

  /// Бросает [BtLinkClosed], если канал уже закрыт.
  Future<void> send(Uint8List message);

  Future<void> close();

  /// Завершается, когда канал закрылся с любой стороны.
  Future<void> get done;
}

class BtLinkClosed implements Exception {
  const BtLinkClosed([this.reason = '']);
  final String reason;

  @override
  String toString() => 'BtLinkClosed($reason)';
}

/// Радио: реклама, поиск и каналы. Вся логика «кто с кем» живёт выше,
/// в [BtMesh] — поэтому её можно проверить на подставном радио.
abstract class BtRadio {
  BtRadioState get state;

  Stream<BtRadioState> get states;

  /// Спрашивает разрешения и ждёт адаптер. Вызывать по действию
  /// пользователя: на Android это системный диалог.
  Future<BtRadioState> prepare();

  /// Системные настройки приложения — когда разрешение уже отклонено.
  Future<void> openSettings();

  Future<void> startAdvertising();

  Future<void> stopAdvertising();

  Future<void> startScan();

  Future<void> stopScan();

  Stream<BtSighting> get sightings;

  /// Каналы, которые открыли соседи.
  Stream<BtLink> get incoming;

  Future<BtLink> connect(String handle);

  Future<void> dispose();
}
