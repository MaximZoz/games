import 'dart:async';
import 'dart:convert';
import 'dart:math';

import 'package:flutter/foundation.dart';
import 'package:multigames_client/bluetooth/bt_mesh.dart';

const String btChatTopic = 'chat';
const String _ackTopic = 'chat_ack';
const String _readTopic = 'chat_read';

/// Длиннее сообщение не шлём: одно сообщение — несколько записей BLE.
const int btChatMaxTextLength = 1000;

/// Картинка в офлайн-чате компактнее онлайн: BLE медленный.
const int btChatImageMaxBytes = 48 * 1024;
const int _maxMessagesPerThread = 300;
const int _maxThreads = 40;

enum BtChatState {
  /// Собеседника нет рядом — уйдёт, когда он появится.
  waiting,

  /// Ушло в канал, подтверждения ещё нет.
  sent,

  /// Телефон собеседника получил сообщение.
  delivered,

  /// Собеседник открыл переписку.
  read,
}

@immutable
class BtChatMessage {
  const BtChatMessage({
    required this.id,
    required this.mine,
    required this.text,
    required this.at,
    this.state = BtChatState.delivered,
    this.imageBase64,
    this.imageMime,
  });

  final String id;
  final bool mine;
  final String text;
  final DateTime at;
  final BtChatState state;

  /// JPEG (или иной) в base64 — лежит на телефоне и уходит по BLE целиком.
  final String? imageBase64;
  final String? imageMime;

  bool get hasImage =>
      imageBase64 != null && imageBase64!.isNotEmpty;

  BtChatMessage withState(BtChatState next) => BtChatMessage(
        id: id,
        mine: mine,
        text: text,
        at: at,
        state: next,
        imageBase64: imageBase64,
        imageMime: imageMime,
      );

  Map<String, dynamic> toJson() => {
        'id': id,
        'm': mine,
        't': text,
        'at': at.millisecondsSinceEpoch,
        's': state.name,
        if (imageBase64 != null && imageBase64!.isNotEmpty) 'img': imageBase64,
        if (imageMime != null && imageMime!.isNotEmpty) 'mime': imageMime,
      };

  static BtChatMessage? fromJson(Object? raw) {
    if (raw is! Map) return null;
    final id = (raw['id'] ?? '').toString();
    final at = raw['at'];
    if (id.isEmpty || at is! num) return null;
    final img = raw['img']?.toString();
    final mime = raw['mime']?.toString();
    return BtChatMessage(
      id: id,
      mine: raw['m'] == true,
      text: (raw['t'] ?? '').toString(),
      at: DateTime.fromMillisecondsSinceEpoch(at.toInt()),
      state: BtChatState.values.firstWhere(
        (s) => s.name == raw['s'],
        orElse: () => BtChatState.delivered,
      ),
      imageBase64: (img != null && img.isNotEmpty) ? img : null,
      imageMime: (mime != null && mime.isNotEmpty) ? mime : null,
    );
  }
}

class BtChatThread {
  BtChatThread({
    required this.deviceId,
    required this.name,
    this.avatarKind = 'letter',
    this.avatarValue,
    List<BtChatMessage>? messages,
    this.unread = 0,
  }) : messages = messages ?? [];

  final String deviceId;
  String name;
  String avatarKind;
  String? avatarValue;
  final List<BtChatMessage> messages;
  int unread;

  BtChatMessage? get last => messages.isEmpty ? null : messages.last;

  Map<String, dynamic> toJson() => {
        'id': deviceId,
        'n': name,
        'ak': avatarKind,
        if (avatarValue != null) 'av': avatarValue,
        'u': unread,
        'ms': [for (final m in messages) m.toJson()],
      };

  static BtChatThread? fromJson(Object? raw) {
    if (raw is! Map) return null;
    final id = (raw['id'] ?? '').toString();
    if (id.isEmpty) return null;
    final list = raw['ms'];
    return BtChatThread(
      deviceId: id,
      name: (raw['n'] ?? '').toString(),
      avatarKind: (raw['ak'] ?? 'letter').toString(),
      avatarValue: raw['av']?.toString(),
      unread: raw['u'] is num ? (raw['u'] as num).toInt() : 0,
      messages: [
        if (list is List)
          for (final item in list)
            if (BtChatMessage.fromJson(item) case final message?) message,
      ],
    );
  }
}

/// Строка списка: сосед рядом и/или сохранённая переписка.
@immutable
class BtChatEntry {
  const BtChatEntry({
    required this.deviceId,
    required this.name,
    required this.avatarKind,
    required this.avatarValue,
    required this.nearby,
    required this.unread,
    this.last,
  });

  final String deviceId;
  final String name;
  final String avatarKind;
  final String? avatarValue;
  final bool nearby;
  final int unread;
  final BtChatMessage? last;
}

/// Где лежит переписка между запусками.
abstract class BtChatStorage {
  Future<String?> read();
  Future<void> write(String value);
}

class BtMemoryChatStorage implements BtChatStorage {
  String? value;

  @override
  Future<String?> read() async => value;

  @override
  Future<void> write(String value) async => this.value = value;
}

/// Переписка с соседями по Bluetooth. Сервера нет: сообщения лежат только
/// на двух телефонах, а неотправленные ждут, пока собеседник снова рядом.
class BtChatController extends ChangeNotifier {
  BtChatController({
    required BtMesh mesh,
    required BtChatStorage storage,
    DateTime Function()? now,
    Random? random,
  })  : _mesh = mesh,
        _storage = storage,
        _now = now ?? DateTime.now,
        _random = random ?? Random() {
    _subs
      ..add(mesh.on(btChatTopic).listen(_onChat))
      ..add(mesh.on(_ackTopic).listen(_onAck))
      ..add(mesh.on(_readTopic).listen(_onRead))
      ..add(mesh.peerFound.listen(_onPeerFound));
    mesh.addListener(_onMeshChanged);
  }

  final BtMesh _mesh;
  final BtChatStorage _storage;
  final DateTime Function() _now;
  final Random _random;
  final List<StreamSubscription<dynamic>> _subs = [];
  final Map<String, BtChatThread> _threads = {};
  final Set<String> _blocked = {};
  final Set<String> _flushing = {};
  String? _openThread;
  bool _loaded = false;
  bool _saveQueued = false;
  bool _disposed = false;

  bool get loaded => _loaded;

  /// Локальный чёрный список deviceId (без сервера).
  Set<String> get blockedIds => Set.unmodifiable(_blocked);

  bool isBlocked(String deviceId) => _blocked.contains(deviceId);

  Future<void> load() async {
    if (_loaded) return;
    try {
      final raw = await _storage.read();
      if (raw != null && raw.isNotEmpty) {
        final decoded = jsonDecode(raw);
        final list = decoded is Map ? decoded['threads'] : null;
        if (list is List) {
          for (final item in list) {
            final thread = BtChatThread.fromJson(item);
            // Сообщение могло прийти, пока читался диск: оно новее.
            if (thread != null) {
              _threads.putIfAbsent(thread.deviceId, () => thread);
            }
          }
        }
        final blocked = decoded is Map ? decoded['blocked'] : null;
        if (blocked is List) {
          for (final item in blocked) {
            final id = item?.toString() ?? '';
            if (id.isNotEmpty) _blocked.add(id);
          }
        }
      }
    } catch (error) {
      debugPrint('bt chat: load failed: $error');
    }
    _loaded = true;
    if (_disposed) return;
    // Прошлый запуск мог закрыться до подтверждения доставки.
    for (final thread in _threads.values) {
      _requeueUnconfirmed(thread);
    }
    notifyListeners();
    _queueSave();
    for (final peer in _mesh.peers) {
      if (_blocked.contains(peer.deviceId)) continue;
      unawaited(_flush(peer.deviceId));
    }
  }

  /// Канал мог оборваться до подтверждения — такие сообщения шлём снова,
  /// получатель отбросит повтор по id.
  void _requeueUnconfirmed(BtChatThread thread) {
    for (var i = 0; i < thread.messages.length; i++) {
      final message = thread.messages[i];
      if (message.mine && message.state == BtChatState.sent) {
        thread.messages[i] = message.withState(BtChatState.waiting);
      }
    }
  }

  /// Соседи рядом — сверху, дальше переписки по времени последнего сообщения.
  /// Заблокированные deviceId в список не попадают.
  List<BtChatEntry> get entries {
    final ids = <String>{
      for (final peer in _mesh.peers) peer.deviceId,
      ..._threads.keys,
    }..removeAll(_blocked);
    final list = <BtChatEntry>[
      for (final id in ids) _entry(id),
    ];
    list.sort((a, b) {
      if (a.nearby != b.nearby) return a.nearby ? -1 : 1;
      final at = a.last?.at.millisecondsSinceEpoch ?? 0;
      final bt = b.last?.at.millisecondsSinceEpoch ?? 0;
      if (at != bt) return bt.compareTo(at);
      return a.name.toLowerCase().compareTo(b.name.toLowerCase());
    });
    return list;
  }

  BtChatEntry entry(String deviceId) => _entry(deviceId);

  BtChatEntry _entry(String deviceId) {
    final peer = _mesh.peer(deviceId);
    final thread = _threads[deviceId];
    return BtChatEntry(
      deviceId: deviceId,
      name: peer?.name ?? thread?.name ?? '',
      avatarKind: peer?.avatarKind ?? thread?.avatarKind ?? 'letter',
      avatarValue: peer != null ? peer.avatarValue : thread?.avatarValue,
      nearby: peer != null,
      unread: thread?.unread ?? 0,
      last: thread?.last,
    );
  }

  List<BtChatMessage> messages(String deviceId) =>
      List.unmodifiable(_threads[deviceId]?.messages ?? const []);

  int get totalUnread =>
      _threads.values.fold(0, (sum, thread) => sum + thread.unread);

  /// Переписка открыта на экране: входящие сразу считаются прочитанными.
  void open(String deviceId) {
    _openThread = deviceId;
    final thread = _threads[deviceId];
    if (thread == null) return;
    final hadUnread = thread.unread > 0;
    thread.unread = 0;
    if (hadUnread) {
      _changed();
      _sendQuietly(deviceId, _readTopic);
    }
  }

  void close(String deviceId) {
    if (_openThread == deviceId) _openThread = null;
  }

  /// Возвращает false, если нечего отправлять или собеседник в блоке.
  bool send(
    String deviceId,
    String text, {
    String? imageBase64,
    String? imageMime,
  }) {
    if (_blocked.contains(deviceId)) return false;
    var body = text.trim();
    final img = (imageBase64 ?? '').trim();
    final hasImage = img.isNotEmpty;
    if (body.isEmpty && !hasImage) return false;
    if (body.length > btChatMaxTextLength) {
      body = body.substring(0, btChatMaxTextLength);
    }
    // Старые клиенты видят хотя бы подпись, если картинка им неизвестна.
    if (hasImage && body.isEmpty) body = '📷';
    String? mime;
    if (hasImage) {
      mime = (imageMime ?? '').trim();
      if (mime.isEmpty) mime = 'image/jpeg';
    }
    final thread = _thread(deviceId);
    thread.messages.add(BtChatMessage(
      id: _newId(),
      mine: true,
      text: body,
      at: _now(),
      state: BtChatState.waiting,
      imageBase64: hasImage ? img : null,
      imageMime: hasImage ? mime : null,
    ));
    _trim(thread);
    _changed();
    unawaited(_flush(deviceId));
    return true;
  }

  void deleteThread(String deviceId) {
    if (_threads.remove(deviceId) == null) return;
    _changed();
  }

  /// Скрыть соседа, стереть локальную переписку и отбрасывать входящие.
  void block(String deviceId) {
    final added = _blocked.add(deviceId);
    final removed = _threads.remove(deviceId) != null;
    if (_openThread == deviceId) _openThread = null;
    if (!added && !removed) return;
    _changed();
  }

  void unblock(String deviceId) {
    if (!_blocked.remove(deviceId)) return;
    _changed();
  }

  String _newId() {
    final stamp = _now().microsecondsSinceEpoch.toRadixString(36);
    final salt = _random.nextInt(1 << 32).toRadixString(36);
    return '$stamp-$salt';
  }

  BtChatThread _thread(String deviceId) {
    final peer = _mesh.peer(deviceId);
    final thread = _threads.putIfAbsent(
      deviceId,
      () => BtChatThread(deviceId: deviceId, name: peer?.name ?? ''),
    );
    if (peer != null) {
      thread
        ..name = peer.name
        ..avatarKind = peer.avatarKind
        ..avatarValue = peer.avatarValue;
    }
    return thread;
  }

  void _trim(BtChatThread thread) {
    final extra = thread.messages.length - _maxMessagesPerThread;
    if (extra > 0) thread.messages.removeRange(0, extra);
    if (_threads.length <= _maxThreads) return;
    // Лишние переписки убираем с конца: самые давние и без соседа рядом.
    final stale = _threads.values
        .where((t) =>
            t.deviceId != thread.deviceId && !_mesh.isConnected(t.deviceId))
        .toList()
      ..sort((a, b) => (a.last?.at.millisecondsSinceEpoch ?? 0)
          .compareTo(b.last?.at.millisecondsSinceEpoch ?? 0));
    for (final old in stale) {
      if (_threads.length <= _maxThreads) break;
      _threads.remove(old.deviceId);
    }
  }

  /// Шлёт всё, что ещё не подтверждено, строго по порядку.
  Future<void> _flush(String deviceId) async {
    if (_disposed || _blocked.contains(deviceId) || !_flushing.add(deviceId)) {
      return;
    }
    try {
      while (!_disposed &&
          !_blocked.contains(deviceId) &&
          _mesh.isConnected(deviceId)) {
        final thread = _threads[deviceId];
        if (thread == null) return;
        final index = thread.messages
            .indexWhere((m) => m.mine && m.state == BtChatState.waiting);
        if (index < 0) return;
        final message = thread.messages[index];
        try {
          final body = <String, dynamic>{
            'id': message.id,
            'text': message.text,
            'at': message.at.millisecondsSinceEpoch,
          };
          if (message.hasImage) {
            body['img'] = message.imageBase64;
            body['mime'] = message.imageMime ?? 'image/jpeg';
          }
          await _mesh.send(deviceId, btChatTopic, body);
        } on BtPeerUnreachable {
          return;
        }
        _setState(deviceId, message.id, BtChatState.sent);
      }
    } finally {
      _flushing.remove(deviceId);
    }
  }

  void _setState(String deviceId, String id, BtChatState state) {
    final thread = _threads[deviceId];
    if (thread == null) return;
    final index = thread.messages.indexWhere((m) => m.id == id && m.mine);
    if (index < 0) return;
    final current = thread.messages[index];
    if (current.state.index >= state.index) return;
    thread.messages[index] = current.withState(state);
    _changed();
  }

  void _onPeerFound(BtPeer peer) {
    if (_blocked.contains(peer.deviceId)) return;
    final thread = _threads[peer.deviceId];
    if (thread != null) {
      _requeueUnconfirmed(thread);
      if (thread.name != peer.name ||
          thread.avatarKind != peer.avatarKind ||
          thread.avatarValue != peer.avatarValue) {
        thread
          ..name = peer.name
          ..avatarKind = peer.avatarKind
          ..avatarValue = peer.avatarValue;
        _queueSave();
      }
    }
    unawaited(_flush(peer.deviceId));
  }

  void _onChat(BtMessage message) {
    if (_blocked.contains(message.from)) return;
    final id = (message.body['id'] ?? '').toString();
    var text = (message.body['text'] ?? '').toString();
    final img = message.body['img']?.toString();
    final hasImage = img != null && img.isNotEmpty;
    if (id.isEmpty || (text.isEmpty && !hasImage)) return;
    if (text.length > btChatMaxTextLength) {
      text = text.substring(0, btChatMaxTextLength);
    }
    if (hasImage && text.isEmpty) text = '📷';
    _sendQuietly(message.from, _ackTopic, {'id': id});
    final thread = _thread(message.from);
    if (thread.messages.any((m) => m.id == id && !m.mine)) return;
    final at = message.body['at'];
    final mime = message.body['mime']?.toString();
    thread.messages.add(BtChatMessage(
      id: id,
      mine: false,
      text: text,
      // Часы соседа могут врать: в ленте сообщение стоит по времени приёма.
      at: at is num && at.toInt() <= _now().millisecondsSinceEpoch
          ? _later(thread, DateTime.fromMillisecondsSinceEpoch(at.toInt()))
          : _now(),
      imageBase64: hasImage ? img : null,
      imageMime: hasImage
          ? ((mime != null && mime.isNotEmpty) ? mime : 'image/jpeg')
          : null,
    ));
    _trim(thread);
    if (_openThread == message.from) {
      _sendQuietly(message.from, _readTopic);
    } else {
      thread.unread++;
    }
    _changed();
  }

  /// Не даёт входящему встать раньше уже показанных сообщений.
  DateTime _later(BtChatThread thread, DateTime at) {
    final last = thread.last;
    if (last == null || !at.isBefore(last.at)) return at;
    return _now();
  }

  void _onAck(BtMessage message) {
    if (_blocked.contains(message.from)) return;
    final id = (message.body['id'] ?? '').toString();
    if (id.isEmpty) return;
    _setState(message.from, id, BtChatState.delivered);
  }

  void _onRead(BtMessage message) {
    if (_blocked.contains(message.from)) return;
    final thread = _threads[message.from];
    if (thread == null) return;
    var changed = false;
    for (var i = 0; i < thread.messages.length; i++) {
      final item = thread.messages[i];
      if (!item.mine) continue;
      if (item.state == BtChatState.sent ||
          item.state == BtChatState.delivered) {
        thread.messages[i] = item.withState(BtChatState.read);
        changed = true;
      }
    }
    if (changed) _changed();
  }

  void _sendQuietly(
    String deviceId,
    String topic, [
    Map<String, dynamic> body = const {},
  ]) {
    unawaited(_mesh.send(deviceId, topic, body).catchError((_) {}));
  }

  void _onMeshChanged() {
    if (!_disposed) notifyListeners();
  }

  void _changed() {
    if (_disposed) return;
    notifyListeners();
    _queueSave();
  }

  void _queueSave() {
    if (_saveQueued || !_loaded) return;
    _saveQueued = true;
    scheduleMicrotask(() async {
      _saveQueued = false;
      try {
        await _storage.write(jsonEncode({
          'v': 1,
          'threads': [for (final thread in _threads.values) thread.toJson()],
          'blocked': _blocked.toList()..sort(),
        }));
      } catch (error) {
        debugPrint('bt chat: save failed: $error');
      }
    });
  }

  @override
  void dispose() {
    if (_disposed) return;
    _disposed = true;
    _mesh.removeListener(_onMeshChanged);
    for (final sub in _subs) {
      unawaited(sub.cancel());
    }
    super.dispose();
  }
}
