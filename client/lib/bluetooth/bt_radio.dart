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

/// Приоритет записи в канал. Фон (профиль, фото) уступает играм и сообщениям.
enum BtSendPriority {
  /// Рукопожатие, статус, лобби, чат и ход партии.
  high,

  /// Аватар, фото, статистика и остальной снимок профиля.
  low,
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
  /// [priority] high обгоняет уже стоящие в очереди фоновые записи.
  Future<void> send(
    Uint8List message, {
    BtSendPriority priority = BtSendPriority.high,
  });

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

class _QueuedSend {
  _QueuedSend(this.message, this.completer);

  final Uint8List message;
  final Completer<void> completer;
}

/// Пишет в канал по одному сообщению. Ещё не начатый фон уступает
/// играм, лобби и чату; уже начатая запись не рвётся посередине.
class BtPrioritySendQueue {
  final List<_QueuedSend> _high = [];
  final List<_QueuedSend> _low = [];
  bool _pumping = false;
  bool _closed = false;
  Completer<void> _idle = Completer<void>()..complete();

  /// Завершается, когда очередь пуста.
  Future<void> get idle => _idle.future;

  Future<void> enqueue({
    required Uint8List message,
    required BtSendPriority priority,
    required Future<void> Function(Uint8List message) write,
    required bool Function() isOpen,
  }) {
    if (_closed || !isOpen()) {
      return Future<void>.error(const BtLinkClosed());
    }
    final completer = Completer<void>();
    final job = _QueuedSend(message, completer);
    if (priority == BtSendPriority.low) {
      _low.add(job);
    } else {
      _high.add(job);
    }
    if (_idle.isCompleted) _idle = Completer<void>();
    unawaited(_pump(write, isOpen));
    return completer.future;
  }

  Future<void> _pump(
    Future<void> Function(Uint8List message) write,
    bool Function() isOpen,
  ) async {
    if (_pumping) return;
    _pumping = true;
    try {
      while (!_closed && isOpen()) {
        final job = _high.isNotEmpty
            ? _high.removeAt(0)
            : (_low.isNotEmpty ? _low.removeAt(0) : null);
        if (job == null) break;
        try {
          await write(job.message);
          if (!job.completer.isCompleted) job.completer.complete();
        } catch (error, stack) {
          if (!job.completer.isCompleted) {
            job.completer.completeError(error, stack);
          }
          break;
        }
      }
    } finally {
      _pumping = false;
      if (_high.isEmpty && _low.isEmpty && !_idle.isCompleted) {
        _idle.complete();
      } else if (!_closed &&
          isOpen() &&
          (_high.isNotEmpty || _low.isNotEmpty)) {
        unawaited(_pump(write, isOpen));
      }
    }
  }

  void close() {
    if (_closed) return;
    _closed = true;
    for (final job in [..._high, ..._low]) {
      if (!job.completer.isCompleted) {
        job.completer.completeError(const BtLinkClosed());
      }
    }
    _high.clear();
    _low.clear();
    if (!_idle.isCompleted) _idle.complete();
  }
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
