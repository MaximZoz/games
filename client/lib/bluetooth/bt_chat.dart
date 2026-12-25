import 'dart:async';
import 'dart:convert';
import 'dart:math';

import 'package:flutter/foundation.dart';
import 'package:multigames_client/bluetooth/bt_channels.dart';
import 'package:multigames_client/bluetooth/bt_codec.dart';
import 'package:multigames_client/bluetooth/bt_ids.dart';
import 'package:multigames_client/bluetooth/bt_frame.dart';
import 'package:multigames_client/bluetooth/bt_mesh.dart';

const String btChatTopic = 'chat';
const String _ackTopic = 'chat_ack';
const String _readTopic = 'chat_read';
const String _editTopic = 'chat_edit';
const String _deleteTopic = 'chat_delete';

/// Длиннее сообщение не шлём: одно сообщение — несколько записей BLE.
const int btChatMaxTextLength = 1000;

/// Картинка в офлайн-чате компактнее онлайн: BLE медленный.
const int btChatImageMaxBytes = 48 * 1024;

/// Столько фото в одном сообщении, как в онлайн-чате.
const int btChatMaxImages = 3;
const int _maxMessagesPerThread = 300;
const int _maxThreads = 40;

/// Одно фото альбома. В эфире и на диске лежит base64, как у онлайн-чата.
@immutable
class BtChatImage {
  const BtChatImage({
    required this.base64,
    this.mime = 'image/jpeg',
  });

  final String base64;
  final String mime;
}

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
    this.images = const [],
    this.replyToId,
    this.replyToText,
    this.replyToHasImage = false,
    this.replyToMine = false,
    this.editedAt,
  });

  final String id;
  final bool mine;
  final String text;
  final DateTime at;
  final BtChatState state;

  /// До [btChatMaxImages] фото в одном пузыре, как `images` онлайн-чата.
  final List<BtChatImage> images;

  /// Первое фото — то, что видит сосед со старым разбором одного `img`.
  String? get imageBase64 => images.isEmpty ? null : images.first.base64;

  String? get imageMime => images.isEmpty ? null : images.first.mime;

  int get imageCount => images.length;

  /// Ответ на сообщение: id исходного, превью текста и флаги.
  final String? replyToId;
  final String? replyToText;
  final bool replyToHasImage;

  /// Исходное сообщение написал автор этого ответа (с его точки зрения).
  final bool replyToMine;

  /// Когда текст правили после отправки (как `editedAt` в онлайне).
  final DateTime? editedAt;

  bool get hasImage => images.isNotEmpty;

  bool get hasReply =>
      replyToId != null && replyToId!.isNotEmpty;

  bool get wasEdited => editedAt != null;

  BtChatMessage withState(BtChatState next) => BtChatMessage(
        id: id,
        mine: mine,
        text: text,
        at: at,
        state: next,
        images: images,
        replyToId: replyToId,
        replyToText: replyToText,
        replyToHasImage: replyToHasImage,
        replyToMine: replyToMine,
        editedAt: editedAt,
      );

  BtChatMessage withText(String next, {required DateTime editedAt}) =>
      BtChatMessage(
        id: id,
        mine: mine,
        text: next,
        at: at,
        state: state,
        images: images,
        replyToId: replyToId,
        replyToText: replyToText,
        replyToHasImage: replyToHasImage,
        replyToMine: replyToMine,
        editedAt: editedAt,
      );

  Map<String, dynamic> toJson() => {
        'id': id,
        'm': mine,
        't': text,
        'at': at.millisecondsSinceEpoch,
        's': state.name,
        if (images.isNotEmpty) 'img': images.first.base64,
        if (images.isNotEmpty) 'mime': images.first.mime,
        if (images.length > 1)
          'imgs': [
            for (final image in images)
              {'b': image.base64, 'm': image.mime},
          ],
        if (replyToId != null && replyToId!.isNotEmpty) 'rid': replyToId,
        if (replyToText != null && replyToText!.isNotEmpty) 'rt': replyToText,
        if (replyToHasImage) 'ri': true,
        if (replyToMine) 'rm': true,
        if (editedAt != null) 'ea': editedAt!.millisecondsSinceEpoch,
      };

  static BtChatMessage? fromJson(Object? raw) {
    if (raw is! Map) return null;
    final id = (raw['id'] ?? '').toString();
    final at = raw['at'];
    if (id.isEmpty || at is! num) return null;
    final rid = raw['rid']?.toString();
    final rt = raw['rt']?.toString();
    final edited = raw['ea'];
    return BtChatMessage(
      id: id,
      mine: raw['m'] == true,
      text: (raw['t'] ?? '').toString(),
      at: DateTime.fromMillisecondsSinceEpoch(at.toInt()),
      state: BtChatState.values.firstWhere(
        (s) => s.name == raw['s'],
        orElse: () => BtChatState.delivered,
      ),
      images: _storedImages(raw),
      replyToId: (rid != null && rid.isNotEmpty) ? rid : null,
      replyToText: (rt != null && rt.isNotEmpty) ? rt : null,
      replyToHasImage: raw['ri'] == true,
      replyToMine: raw['rm'] == true,
      editedAt: edited is num
          ? DateTime.fromMillisecondsSinceEpoch(edited.toInt())
          : null,
    );
  }
}

class BtChatThread {
  BtChatThread({
    required this.deviceId,
    required this.name,
    this.avatarKind = 'letter',
    this.avatarValue,
    this.frameCode,
    this.frameColor,
    this.accountId,
    List<BtChatMessage>? messages,
    this.unread = 0,
    Set<String>? synced,
  })  : messages = messages ?? [],
        synced = synced ?? <String>{};

  final String deviceId;
  String name;
  String avatarKind;
  String? avatarValue;
  String? frameCode;
  String? frameColor;

  /// Id аккаунта соседа из рукопожатия. Нужен, чтобы унести переписку на сервер.
  String? accountId;
  final List<BtChatMessage> messages;
  int unread;

  /// Сообщения, которые уже ушли на сервер после выхода в онлайн.
  final Set<String> synced;

  BtChatMessage? get last => messages.isEmpty ? null : messages.last;

  Map<String, dynamic> toJson() => {
        'id': deviceId,
        'n': name,
        'ak': avatarKind,
        if (avatarValue != null) 'av': avatarValue,
        if (frameCode != null && frameCode!.isNotEmpty) 'fc': frameCode,
        if (frameColor != null && frameColor!.isNotEmpty) 'fl': frameColor,
        if (accountId != null && accountId!.isNotEmpty) 'ac': accountId,
        'u': unread,
        'ms': [for (final m in messages) m.toJson()],
        if (synced.isNotEmpty) 'sy': synced.toList(),
      };

  static BtChatThread? fromJson(Object? raw) {
    if (raw is! Map) return null;
    final id = (raw['id'] ?? '').toString();
    if (id.isEmpty) return null;
    final list = raw['ms'];
    final syncedRaw = raw['sy'];
    return BtChatThread(
      deviceId: id,
      name: (raw['n'] ?? '').toString(),
      avatarKind: (raw['ak'] ?? 'letter').toString(),
      avatarValue: raw['av']?.toString(),
      frameCode: raw['fc']?.toString(),
      frameColor: raw['fl']?.toString(),
      accountId: raw['ac']?.toString(),
      unread: raw['u'] is num ? (raw['u'] as num).toInt() : 0,
      messages: [
        if (list is List)
          for (final item in list)
            if (BtChatMessage.fromJson(item) case final message?) message,
      ],
      synced: {
        if (syncedRaw is List)
          for (final item in syncedRaw)
            if (item.toString().isNotEmpty) item.toString(),
      },
    );
  }
}

/// Своё сообщение, которое ещё не ушло на сервер.
class BtPendingUpload {
  const BtPendingUpload({
    required this.deviceId,
    required this.accountId,
    required this.message,
  });

  final String deviceId;
  final String accountId;
  final BtChatMessage message;
}

/// Строка списка: сосед рядом и/или сохранённая переписка.
@immutable
class BtChatEntry {
  const BtChatEntry({
    required this.deviceId,
    required this.name,
    required this.avatarKind,
    required this.avatarValue,
    this.frameCode,
    this.frameColor,
    required this.nearby,
    this.linked = false,
    required this.unread,
    this.last,
  });

  final String deviceId;
  final String name;
  final String avatarKind;
  final String? avatarValue;
  final String? frameCode;
  final String? frameColor;

  /// Телефон виден: канал может быть занят, текст ждёт следующий заход.
  final bool nearby;

  /// Канал открыт — сообщение уходит сразу. Только тогда зелёная точка.
  final bool linked;
  final int unread;
  final BtChatMessage? last;
}

/// Локально заблокированный сосед — имя/аватар для списка «Заблокированные».
@immutable
class BtBlockedPeer {
  const BtBlockedPeer({
    required this.deviceId,
    required this.name,
    this.avatarKind = 'letter',
    this.avatarValue,
    this.frameCode,
    this.frameColor,
    required this.blockedAt,
  });

  final String deviceId;
  final String name;
  final String avatarKind;
  final String? avatarValue;
  final String? frameCode;
  final String? frameColor;
  final DateTime blockedAt;

  Map<String, dynamic> toJson() => {
        'id': deviceId,
        'n': name,
        'ak': avatarKind,
        if (avatarValue != null) 'av': avatarValue,
        if (frameCode != null && frameCode!.isNotEmpty) 'fc': frameCode,
        if (frameColor != null && frameColor!.isNotEmpty) 'fl': frameColor,
        'at': blockedAt.millisecondsSinceEpoch,
      };

  static BtBlockedPeer? fromJson(Object? raw) {
    if (raw is! Map) return null;
    final id = (raw['id'] ?? '').toString();
    if (id.isEmpty) return null;
    final at = raw['at'];
    return BtBlockedPeer(
      deviceId: id,
      name: (raw['n'] ?? '').toString(),
      avatarKind: (raw['ak'] ?? 'letter').toString(),
      avatarValue: raw['av']?.toString(),
      frameCode: raw['fc']?.toString(),
      frameColor: raw['fl']?.toString(),
      blockedAt: at is num
          ? DateTime.fromMillisecondsSinceEpoch(at.toInt())
          : DateTime.fromMillisecondsSinceEpoch(0),
    );
  }
}

/// Фото с диска: альбом `imgs`, иначе одно старое поле `img`.
List<BtChatImage> _storedImages(Map raw) {
  final list = raw['imgs'];
  if (list is List && list.isNotEmpty) {
    final out = <BtChatImage>[];
    for (final item in list) {
      if (item is! Map) continue;
      final bytes = (item['b'] ?? '').toString();
      if (bytes.isEmpty) continue;
      var mime = (item['m'] ?? '').toString().trim();
      if (mime.isEmpty) mime = 'image/jpeg';
      out.add(BtChatImage(base64: bytes, mime: mime));
      if (out.length >= btChatMaxImages) break;
    }
    if (out.isNotEmpty) return out;
  }
  final img = (raw['img'] ?? '').toString();
  if (img.isEmpty) return const [];
  var mime = (raw['mime'] ?? '').toString().trim();
  if (mime.isEmpty) mime = 'image/jpeg';
  return [BtChatImage(base64: img, mime: mime)];
}

/// Размер декодированного JPEG из base64; null — битые данные.
int? btChatDecodedImageBytes(String base64) {
  final trimmed = base64.trim();
  if (trimmed.isEmpty) return 0;
  try {
    return base64Decode(trimmed).lengthInBytes;
  } catch (_) {
    return null;
  }
}

class _BtPendingEdit {
  const _BtPendingEdit({required this.text, required this.at});

  final String text;
  final DateTime at;

  Map<String, dynamic> toJson() => {
        't': text,
        'at': at.millisecondsSinceEpoch,
      };

  static _BtPendingEdit? fromJson(Object? raw) {
    if (raw is! Map) return null;
    final text = (raw['t'] ?? '').toString();
    final at = raw['at'];
    if (text.isEmpty || at is! num) return null;
    return _BtPendingEdit(
      text: text,
      at: DateTime.fromMillisecondsSinceEpoch(at.toInt()),
    );
  }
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
      ..add(mesh.on(_editTopic).listen(_onEdit))
      ..add(mesh.on(_deleteTopic).listen(_onDelete))
      ..add(mesh.peerFound.listen(_onPeerFound));
    mesh.addListener(_onMeshChanged);
  }

  final BtMesh _mesh;
  final BtChatStorage _storage;
  final DateTime Function() _now;
  final Random _random;
  final List<StreamSubscription<dynamic>> _subs = [];
  final Map<String, BtChatThread> _threads = {};
  final Map<String, BtBlockedPeer> _blocked = {};
  /// Устройство сейчас в `_pushOutgoing` (chat → edits → deletes).
  final Set<String> _outgoingBusy = {};
  /// Пока шёл sync, снова позвали `_pushOutgoing` — нужен ещё один проход.
  final Set<String> _outgoingAgain = {};
  /// Правки, которые ещё не ушли соседу (тот был вне зоны).
  final Map<String, Map<String, _BtPendingEdit>> _pendingEdits = {};
  /// Входящий `chat_edit` пришёл раньше самого сообщения — применим после `chat`.
  final Map<String, Map<String, _BtPendingEdit>> _earlyEdits = {};
  /// Удаления своих сообщений, ещё не дошедшие до соседа.
  final Map<String, Set<String>> _pendingDeletes = {};
  /// Входящий `chat_delete` раньше самого `chat` — сообщение не принимаем.
  final Map<String, Set<String>> _earlyDeletes = {};
  final List<String> _friendQueue = [];
  final List<String> _emojiQueue = [];
  String? _openThread;
  bool _loaded = false;
  bool _saveQueued = false;
  bool _disposed = false;

  /// Тестовый крюк: пауза перед отправкой `chat` (гонка правки во время flush).
  @visibleForTesting
  Future<void> Function(String deviceId, String messageId)? debugHoldChatSend;

  bool get loaded => _loaded;

  /// Локальный чёрный список deviceId (без сервера).
  Set<String> get blockedIds => Set.unmodifiable(_blocked.keys);

  /// Заблокированные с именем/аватаром — для списка «Заблокированные».
  List<BtBlockedPeer> get blockedPeers {
    final list = _blocked.values.toList();
    list.sort((a, b) => b.blockedAt.compareTo(a.blockedAt));
    return list;
  }

  bool isBlocked(String deviceId) => _blocked.containsKey(deviceId);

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
              _keepLoadedThread(thread);
            }
          }
        }
        final blocked = decoded is Map ? decoded['blocked'] : null;
        if (blocked is List) {
          for (final item in blocked) {
            // Старый формат — просто id; новый — объект с именем.
            if (item is String) {
              if (item.isNotEmpty) {
                _blocked.putIfAbsent(
                  item,
                  () => BtBlockedPeer(
                    deviceId: item,
                    name: '',
                    blockedAt: DateTime.fromMillisecondsSinceEpoch(0),
                  ),
                );
              }
              continue;
            }
            final peer = BtBlockedPeer.fromJson(item);
            if (peer != null) {
              _blocked.putIfAbsent(peer.deviceId, () => peer);
            }
          }
        }
        // Недоставленные правки: сосед был вне зоны или приложение закрыли.
        final edits = decoded is Map ? decoded['edits'] : null;
        if (edits is Map) {
          edits.forEach((deviceKey, byMessage) {
            final deviceId = deviceKey.toString();
            if (deviceId.isEmpty || byMessage is! Map) return;
            if (_blocked.containsKey(deviceId)) return;
            final bucket = _pendingEdits.putIfAbsent(deviceId, () => {});
            byMessage.forEach((messageKey, rawEdit) {
              final messageId = messageKey.toString();
              final edit = _BtPendingEdit.fromJson(rawEdit);
              if (messageId.isEmpty || edit == null) return;
              final existing = bucket[messageId];
              if (existing == null || edit.at.isAfter(existing.at)) {
                bucket[messageId] = edit;
              }
            });
            if (bucket.isEmpty) _pendingEdits.remove(deviceId);
          });
        }
        // Недоставленные удаления — как правки, переживают перезапуск.
        final deletes = decoded is Map ? decoded['deletes'] : null;
        final friends = decoded is Map ? decoded['friends'] : null;
        if (friends is List) {
          for (final item in friends) {
            final id = item.toString().trim();
            if (btIsAccountId(id) && !_friendQueue.contains(id)) {
              _friendQueue.add(id);
            }
          }
        }
        final emojis = decoded is Map ? decoded['emojis'] : null;
        if (emojis is List) {
          for (final item in emojis) {
            final code = item.toString().trim();
            if (code.isNotEmpty) _emojiQueue.add(code);
          }
        }
        if (deletes is Map) {
          deletes.forEach((deviceKey, idsRaw) {
            final deviceId = deviceKey.toString();
            if (deviceId.isEmpty || idsRaw is! List) return;
            if (_blocked.containsKey(deviceId)) return;
            final bucket = _pendingDeletes.putIfAbsent(deviceId, () => {});
            for (final item in idsRaw) {
              final messageId = item.toString();
              if (messageId.isNotEmpty) bucket.add(messageId);
            }
            if (bucket.isEmpty) _pendingDeletes.remove(deviceId);
          });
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
    // Сообщение могло прийти с диска, а chat_edit — раньше в _earlyEdits.
    _applyBufferedEarlyEdits();
    _applyBufferedEarlyDeletes();
    notifyListeners();
    _queueSave();
    for (final peer in _mesh.peers) {
      if (_blocked.containsKey(peer.deviceId)) continue;
      unawaited(_pushOutgoing(peer.deviceId));
    }
  }

  void _applyBufferedEarlyEdits() {
    for (final from in _earlyEdits.keys.toList()) {
      final bucket = _earlyEdits[from];
      if (bucket == null || bucket.isEmpty) continue;
      for (final entry in bucket.entries.toList()) {
        final thread = _threads[from];
        if (thread == null ||
            !thread.messages.any((m) => m.id == entry.key && !m.mine)) {
          continue;
        }
        bucket.remove(entry.key);
        _applyIncomingEdit(from, entry.key, entry.value.text, entry.value.at);
      }
      if (bucket.isEmpty) _earlyEdits.remove(from);
    }
  }

  void _applyBufferedEarlyDeletes() {
    for (final from in _earlyDeletes.keys.toList()) {
      final bucket = _earlyDeletes[from];
      if (bucket == null || bucket.isEmpty) continue;
      for (final id in bucket.toList()) {
        final thread = _threads[from];
        if (thread == null ||
            !thread.messages.any((m) => m.id == id && !m.mine)) {
          continue;
        }
        bucket.remove(id);
        _applyIncomingDelete(from, id);
      }
      if (bucket.isEmpty) _earlyDeletes.remove(from);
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
    }..removeAll(_blocked.keys);
    final list = <BtChatEntry>[
      for (final id in ids) _entry(id),
    ];
    list.sort((a, b) {
      if (a.linked != b.linked) return a.linked ? -1 : 1;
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
    final avatar = btRicherAvatar(
      kindA: thread?.avatarKind ?? 'letter',
      valueA: thread?.avatarValue,
      kindB: peer?.avatarKind ?? 'letter',
      valueB: peer?.avatarValue,
    );
    return BtChatEntry(
      deviceId: deviceId,
      name: peer?.name ?? thread?.name ?? '',
      avatarKind: avatar.kind,
      avatarValue: avatar.value,
      frameCode: btRicherOptionalField(peer?.frameCode, thread?.frameCode),
      frameColor: btRicherOptionalField(peer?.frameColor, thread?.frameColor),
      nearby: _mesh.isInRange(deviceId),
      linked: peer != null,
      unread: thread?.unread ?? 0,
      last: thread?.last,
    );
  }

  List<BtChatMessage> messages(String deviceId) =>
      List.unmodifiable(_threads[deviceId]?.messages ?? const []);

  /// В каком диалоге лежит сообщение (для правки/удаления без chat_id).
  String? deviceIdForMessage(String messageId) {
    final id = messageId.trim();
    if (id.isEmpty) return null;
    for (final thread in _threads.values) {
      for (final m in thread.messages) {
        if (m.id == id) return thread.deviceId;
      }
    }
    return null;
  }

  int get totalUnread =>
      _threads.values.fold(0, (sum, thread) => sum + thread.unread);

  /// Какой диалог открыт: его канал не отдаём под чужой заход.
  String? get openDeviceId => _openThread;

  /// Переписка открыта на экране: входящие сразу считаются прочитанными.
  void open(String deviceId) {
    final changed = _openThread != deviceId;
    _openThread = deviceId;
    final thread = _threads[deviceId];
    if (thread == null) {
      if (changed) notifyListeners();
      return;
    }
    final hadUnread = thread.unread > 0;
    thread.unread = 0;
    if (hadUnread) {
      _changed();
      _sendQuietly(deviceId, _readTopic);
    } else if (changed) {
      notifyListeners();
    }
  }

  void close(String deviceId) {
    if (_openThread != deviceId) return;
    _openThread = null;
    // Комната зовёт close из dispose. Синхронный notify попадает в элемент,
    // который уже снимают.
    scheduleMicrotask(() {
      if (!_disposed) notifyListeners();
    });
  }

  /// Сводка для круга каналов: тепло, очередь, открытый диалог.
  Map<String, BtPeerHeat> heatMap() {
    final now = _now();
    final window = now.subtract(const Duration(minutes: 10));
    final map = <String, BtPeerHeat>{};
    for (final thread in _threads.values) {
      DateTime? last;
      var count = 0;
      var unsent = false;
      for (final message in thread.messages) {
        if (last == null || message.at.isAfter(last)) last = message.at;
        if (!message.at.isBefore(window)) count++;
        if (message.mine && message.state == BtChatState.waiting) {
          unsent = true;
        }
      }
      if (_pendingEdits[thread.deviceId]?.isNotEmpty == true) unsent = true;
      if (_pendingDeletes[thread.deviceId]?.isNotEmpty == true) unsent = true;
      map[thread.deviceId] = BtPeerHeat(
        lastMessageAt: last,
        messagesIn10Min: count,
        unsent: unsent,
      );
    }
    return map;
  }

  String? accountIdFor(String deviceId) {
    final stored = _threads[deviceId]?.accountId?.trim();
    if (btIsAccountId(stored)) return stored!.trim();
    final live = _mesh.peer(deviceId)?.accountId?.trim();
    if (btIsAccountId(live)) return live!.trim();
    return null;
  }

  List<String> get pendingFriends => List.unmodifiable(_friendQueue);

  bool isFriendQueued(String? accountId) {
    final id = accountId?.trim() ?? '';
    return id.isNotEmpty && _friendQueue.contains(id);
  }

  void queueFriend(String accountId) {
    final id = accountId.trim();
    if (!btIsAccountId(id) || _friendQueue.contains(id)) return;
    _friendQueue.add(id);
    _changed();
  }

  void ackFriend(String accountId) {
    if (_friendQueue.remove(accountId.trim())) _changed();
  }

  List<String> get pendingEmojis => List.unmodifiable(_emojiQueue);

  void queueEmoji(String code) {
    final id = code.trim();
    if (id.isEmpty) return;
    _emojiQueue.add(id);
    _changed();
  }

  void ackEmoji(String code) {
    final id = code.trim();
    final index = _emojiQueue.indexOf(id);
    if (index < 0) return;
    _emojiQueue.removeAt(index);
    _changed();
  }

  /// Свои сообщения, которые сервер ещё не видел.
  List<BtPendingUpload> pendingUploads() {
    final out = <BtPendingUpload>[];
    for (final thread in _threads.values) {
      final account = accountIdFor(thread.deviceId);
      if (!btIsAccountId(account)) continue;
      for (final message in thread.messages) {
        if (!message.mine || thread.synced.contains(message.id)) continue;
        out.add(BtPendingUpload(
          deviceId: thread.deviceId,
          accountId: account!.trim(),
          message: message,
        ));
      }
    }
    return out;
  }

  void markSynced(String deviceId, String messageId) {
    final thread = _threads[deviceId];
    if (thread == null || messageId.isEmpty) return;
    if (!thread.synced.add(messageId)) return;
    _changed();
  }

  /// Возвращает false, если нечего отправлять, собеседник в блоке,
  /// альбом не влезает в одно BLE-сообщение или фото битое.
  ///
  /// [images] — до [btChatMaxImages] фото одним пузырём (как онлайн).
  /// [imageBase64] — прежний путь одного фото.
  bool send(
    String deviceId,
    String text, {
    String? imageBase64,
    String? imageMime,
    List<BtChatImage>? images,
    String? replyToMessageId,
  }) {
    if (_blocked.containsKey(deviceId)) return false;
    var body = text.trim();
    final album = _acceptAlbum(
      images: images,
      imageBase64: imageBase64,
      imageMime: imageMime,
    );
    if (album == null) return false;
    if (body.isEmpty && album.isEmpty) return false;
    if (body.length > btChatMaxTextLength) {
      body = body.substring(0, btChatMaxTextLength);
    }
    // Старые клиенты видят хотя бы подпись, если картинка им неизвестна.
    if (album.isNotEmpty && body.isEmpty) body = '📷';
    final thread = _thread(deviceId);
    String? replyId;
    String? replyText;
    var replyHasImage = false;
    var replyMine = false;
    final wantReply = (replyToMessageId ?? '').trim();
    if (wantReply.isNotEmpty) {
      BtChatMessage? source;
      for (final m in thread.messages) {
        if (m.id == wantReply) {
          source = m;
          break;
        }
      }
      if (source != null) {
        replyId = source.id;
        replyText = _replyPreviewText(source);
        replyHasImage = source.hasImage;
        replyMine = source.mine;
      }
    }
    final message = BtChatMessage(
      id: _newId(),
      mine: true,
      text: body,
      at: _now(),
      state: BtChatState.waiting,
      images: album,
      replyToId: replyId,
      replyToText: replyText,
      replyToHasImage: replyHasImage,
      replyToMine: replyMine,
    );
    if (_encodedChat(message).length > btMaxMessageBytes) return false;
    thread.messages.add(message);
    _trim(thread);
    _changed();
    if (!_mesh.isConnected(deviceId)) {
      _mesh.nudgeLinks();
    }
    unawaited(_pushOutgoing(deviceId));
    return true;
  }

  /// null — хотя бы одно фото битое или больше лимита.
  /// Пустой список — сообщения без фото.
  List<BtChatImage>? _acceptAlbum({
    required List<BtChatImage>? images,
    required String? imageBase64,
    required String? imageMime,
  }) {
    final raw = <BtChatImage>[];
    if (images != null) {
      raw.addAll(images.take(btChatMaxImages));
    } else {
      final single = (imageBase64 ?? '').trim();
      if (single.isNotEmpty) {
        raw.add(BtChatImage(
          base64: single,
          mime: (imageMime ?? '').trim().isEmpty
              ? 'image/jpeg'
              : imageMime!.trim(),
        ));
      }
    }
    final out = <BtChatImage>[];
    for (final image in raw) {
      final checked = _checkedImage(image.base64, image.mime);
      if (checked == null) return null;
      out.add(checked);
    }
    return out;
  }

  BtChatImage? _checkedImage(String base64, String? mime) {
    final img = base64.trim();
    if (img.isEmpty) return null;
    final bytes = btChatDecodedImageBytes(img);
    if (bytes == null || bytes <= 0 || bytes > btChatImageMaxBytes) {
      return null;
    }
    var nextMime = (mime ?? '').trim();
    if (nextMime.isEmpty) nextMime = 'image/jpeg';
    return BtChatImage(base64: img, mime: nextMime);
  }

  List<BtChatImage> _incomingImages(Map<String, dynamic> body) {
    final raw = body['imgs'];
    if (raw is List && raw.isNotEmpty) {
      final out = <BtChatImage>[];
      for (final item in raw) {
        if (out.length >= btChatMaxImages) break;
        if (item is! Map) continue;
        final checked = _checkedImage(
          (item['b'] ?? '').toString(),
          item['m']?.toString(),
        );
        if (checked != null) out.add(checked);
      }
      if (out.isNotEmpty) return out;
    }
    final single = _checkedImage(
      (body['img'] ?? '').toString(),
      body['mime']?.toString(),
    );
    if (single == null) return const [];
    return [single];
  }

  Map<String, dynamic> _outgoingBody(BtChatMessage message) {
    final body = <String, dynamic>{
      'id': message.id,
      'text': message.text,
      'at': message.at.millisecondsSinceEpoch,
    };
    if (message.hasImage) {
      body['img'] = message.imageBase64;
      body['mime'] = message.imageMime ?? 'image/jpeg';
      if (message.imageCount > 1) {
        body['imgs'] = [
          for (final image in message.images)
            {'b': image.base64, 'm': image.mime},
        ];
      }
    }
    if (message.hasReply) {
      body['rid'] = message.replyToId;
      if (message.replyToText != null && message.replyToText!.isNotEmpty) {
        body['rt'] = message.replyToText;
      }
      if (message.replyToHasImage) body['ri'] = true;
      if (message.replyToMine) body['rm'] = true;
    }
    if (message.wasEdited) {
      body['ea'] = message.editedAt!.millisecondsSinceEpoch;
    }
    return body;
  }

  Uint8List _encodedChat(BtChatMessage message) {
    return btEncodeMessage({
      't': btChatTopic,
      'b': _outgoingBody(message),
    });
  }

  /// Короткое превью исходного сообщения для цитаты в ответе.
  static String _replyPreviewText(BtChatMessage source) {
    var text = source.text.trim();
    if (text == '📷') text = '';
    if (text.length > 120) text = text.substring(0, 120);
    return text;
  }

  void deleteThread(String deviceId) {
    final removed = _threads.remove(deviceId) != null;
    final cleared = _pendingEdits.remove(deviceId) != null;
    final clearedEarly = _earlyEdits.remove(deviceId) != null;
    final clearedDeletes = _pendingDeletes.remove(deviceId) != null;
    final clearedEarlyDeletes = _earlyDeletes.remove(deviceId) != null;
    if (!removed &&
        !cleared &&
        !clearedEarly &&
        !clearedDeletes &&
        !clearedEarlyDeletes) {
      return;
    }
    _changed();
  }

  /// Удалить своё сообщение у себя и у соседа (как удаление в онлайн-чате).
  bool deleteMessage(String deviceId, String messageId) {
    final thread = _threads[deviceId];
    if (thread == null) return false;
    final index = thread.messages.indexWhere((m) => m.id == messageId);
    if (index < 0) return false;
    final message = thread.messages.removeAt(index);
    _pendingEdits[deviceId]?.remove(messageId);
    if (_pendingEdits[deviceId]?.isEmpty == true) {
      _pendingEdits.remove(deviceId);
    }
    _earlyEdits[deviceId]?.remove(messageId);
    if (_earlyEdits[deviceId]?.isEmpty == true) {
      _earlyEdits.remove(deviceId);
    }
    // Своё — уведомляем соседа; чужое локально не трогаем через UI.
    if (message.mine) {
      _queueDelete(deviceId, messageId);
      _changed();
      unawaited(_pushOutgoing(deviceId));
      return true;
    }
    _changed();
    return true;
  }

  void _queueDelete(String deviceId, String messageId) {
    _pendingDeletes.putIfAbsent(deviceId, () => {}).add(messageId);
  }

  /// Правит своё текстовое сообщение (подпись к фото тоже). Как в онлайне.
  bool editMessage(String deviceId, String messageId, String text) {
    if (_blocked.containsKey(deviceId)) return false;
    final thread = _threads[deviceId];
    if (thread == null) return false;
    final index = thread.messages.indexWhere((m) => m.id == messageId);
    if (index < 0) return false;
    final current = thread.messages[index];
    if (!current.mine) return false;
    var body = text.trim();
    if (body.length > btChatMaxTextLength) {
      body = body.substring(0, btChatMaxTextLength);
    }
    // Пустой текст оставляем только у фото (подпись сняли).
    if (body.isEmpty && !current.hasImage) return false;
    if (body.isEmpty && current.hasImage) body = '📷';
    if (body == current.text) return true;
    final editedAt = _now();
    thread.messages[index] = current.withText(body, editedAt: editedAt);
    // Цитаты у ответов на это сообщение обновляем локально.
    _refreshReplyPreviews(thread, messageId, body, current.hasImage);
    // Сначала очередь — иначе _changed() сохранит диск без правки.
    _queueEdit(deviceId, messageId, body, editedAt);
    _changed();
    // Через общий sync: если сообщение ещё waiting — уйдёт вместе с chat.
    unawaited(_pushOutgoing(deviceId));
    return true;
  }

  void _refreshReplyPreviews(
    BtChatThread thread,
    String sourceId,
    String body,
    bool hasImage,
  ) {
    var preview = body.trim();
    if (preview == '📷') preview = '';
    if (preview.length > 120) preview = preview.substring(0, 120);
    for (var i = 0; i < thread.messages.length; i++) {
      final m = thread.messages[i];
      if (m.replyToId != sourceId) continue;
      thread.messages[i] = BtChatMessage(
        id: m.id,
        mine: m.mine,
        text: m.text,
        at: m.at,
        state: m.state,
        images: m.images,
        replyToId: m.replyToId,
        replyToText: preview.isEmpty ? null : preview,
        replyToHasImage: hasImage,
        replyToMine: m.replyToMine,
        editedAt: m.editedAt,
      );
    }
  }

  void _queueEdit(
    String deviceId,
    String messageId,
    String text,
    DateTime editedAt,
  ) {
    _pendingEdits
        .putIfAbsent(deviceId, () => {})[messageId] = _BtPendingEdit(
      text: text,
      at: editedAt,
    );
  }

  Future<void> _flushEdits(String deviceId) async {
    if (_disposed ||
        _blocked.containsKey(deviceId) ||
        !_mesh.isConnected(deviceId)) {
      return;
    }
    final pending = _pendingEdits[deviceId];
    if (pending == null || pending.isEmpty) return;
    final thread = _threads[deviceId];
    final entries = pending.entries.toList();
    var deliveredAny = false;
    for (final entry in entries) {
      if (_disposed || !_mesh.isConnected(deviceId)) break;
      // Waiting ещё уйдёт через chat с актуальным текстом и ea.
      BtChatMessage? local;
      if (thread != null) {
        for (final m in thread.messages) {
          if (m.id == entry.key && m.mine) {
            local = m;
            break;
          }
        }
      }
      if (local != null && local.state == BtChatState.waiting) {
        continue;
      }
      try {
        await _mesh.send(deviceId, _editTopic, {
          'id': entry.key,
          'text': entry.value.text,
          'at': entry.value.at.millisecondsSinceEpoch,
        });
        pending.remove(entry.key);
        deliveredAny = true;
      } on BtPeerUnreachable {
        break;
      } catch (_) {
        break;
      }
    }
    if (pending.isEmpty) _pendingEdits.remove(deviceId);
    // Сняли с очереди — сразу пишем диск, иначе рестарт шлёт снова.
    if (deliveredAny && !_disposed) _queueSave();
  }

  Future<void> _flushDeletes(String deviceId) async {
    if (_disposed ||
        _blocked.containsKey(deviceId) ||
        !_mesh.isConnected(deviceId)) {
      return;
    }
    final pending = _pendingDeletes[deviceId];
    if (pending == null || pending.isEmpty) return;
    final ids = pending.toList();
    var deliveredAny = false;
    for (final id in ids) {
      if (_disposed || !_mesh.isConnected(deviceId)) break;
      try {
        await _mesh.send(deviceId, _deleteTopic, {'id': id});
        pending.remove(id);
        deliveredAny = true;
      } on BtPeerUnreachable {
        break;
      } catch (_) {
        break;
      }
    }
    if (pending.isEmpty) _pendingDeletes.remove(deviceId);
    if (deliveredAny && !_disposed) _queueSave();
  }

  /// Сначала chat, потом правки, потом удаления — без гонки «delete раньше chat».
  Future<void> _pushOutgoing(String deviceId) async {
    if (_disposed || _blocked.containsKey(deviceId)) return;
    if (!_outgoingBusy.add(deviceId)) {
      _outgoingAgain.add(deviceId);
      return;
    }
    try {
      do {
        _outgoingAgain.remove(deviceId);
        await _flush(deviceId);
        await _flushEdits(deviceId);
        await _flushDeletes(deviceId);
      } while (!_disposed &&
          !_blocked.containsKey(deviceId) &&
          _outgoingAgain.remove(deviceId));
    } finally {
      _outgoingBusy.remove(deviceId);
    }
  }

  void applyProfileSnap(String deviceId, Map<String, dynamic> body) {
    final thread = _threads[deviceId];
    if (thread != null) {
      final name = (body['name'] ?? '').toString().trim();
      if (name.isNotEmpty) thread.name = name;
      final ak = (body['ak'] ?? '').toString();
      if (ak.isNotEmpty) thread.avatarKind = ak;
      if (body.containsKey('av')) {
        thread.avatarValue = body['av']?.toString();
      }
      if (body.containsKey('fc')) {
        thread.frameCode = body['fc']?.toString();
      }
      if (body.containsKey('fl')) {
        thread.frameColor = body['fl']?.toString();
      }
      final uid = (body['uid'] ?? '').toString();
      if (btIsAccountId(uid)) thread.accountId = uid.trim();
      _changed();
    }
  }

  /// Скрыть соседа, стереть локальную переписку и отбрасывать входящие.
  void block(String deviceId) {
    final snap = _entry(deviceId);
    final already = _blocked.containsKey(deviceId);
    if (!already) {
      _blocked[deviceId] = BtBlockedPeer(
        deviceId: deviceId,
        name: snap.name,
        avatarKind: snap.avatarKind,
        avatarValue: snap.avatarValue,
        frameCode: snap.frameCode,
        frameColor: snap.frameColor,
        blockedAt: _now(),
      );
    }
    final removed = _threads.remove(deviceId) != null;
    final clearedEdits = _pendingEdits.remove(deviceId) != null;
    final clearedEarly = _earlyEdits.remove(deviceId) != null;
    final clearedDeletes = _pendingDeletes.remove(deviceId) != null;
    final clearedEarlyDeletes = _earlyDeletes.remove(deviceId) != null;
    if (_openThread == deviceId) _openThread = null;
    if (already &&
        !removed &&
        !clearedEdits &&
        !clearedEarly &&
        !clearedDeletes &&
        !clearedEarlyDeletes) {
      return;
    }
    _changed();
  }

  void unblock(String deviceId) {
    if (_blocked.remove(deviceId) == null) return;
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
      final avatar = btRicherAvatar(
        kindA: thread.avatarKind,
        valueA: thread.avatarValue,
        kindB: peer.avatarKind,
        valueB: peer.avatarValue,
      );
      thread
        ..name = peer.name.trim().isNotEmpty ? peer.name : thread.name
        ..avatarKind = avatar.kind
        ..avatarValue = avatar.value
        ..frameCode = btRicherOptionalField(peer.frameCode, thread.frameCode)
        ..frameColor = btRicherOptionalField(peer.frameColor, thread.frameColor);
      if (btIsAccountId(peer.accountId)) {
        thread.accountId = peer.accountId!.trim();
      }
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
    if (!_mesh.isConnected(deviceId)) {
      if (_threads[deviceId]?.messages.any(
            (m) => m.mine && m.state == BtChatState.waiting,
          ) ==
          true) {
        _mesh.nudgeLinks();
      }
      return;
    }
    while (!_disposed &&
        !_blocked.containsKey(deviceId) &&
        _mesh.isConnected(deviceId)) {
      final thread = _threads[deviceId];
      if (thread == null) return;
      final index = thread.messages
          .indexWhere((m) => m.mine && m.state == BtChatState.waiting);
      if (index < 0) return;
      // Снимок того, что уйдёт в chat; правка во время await останется в pending.
      final message = thread.messages[index];
      final messageId = message.id;
      try {
        final body = _outgoingBody(message);
        // Пауза после снимка — как долгий BLE send: правка не должна пропасть.
        final hold = debugHoldChatSend;
        if (hold != null) await hold(deviceId, messageId);
        if (_disposed ||
            _blocked.containsKey(deviceId) ||
            !_mesh.isConnected(deviceId)) {
          return;
        }
        // Удалили во время отправки — chat не шлём; delete уйдёт отдельно.
        final stillThere = _threads[deviceId]
            ?.messages
            .any((m) => m.id == messageId && m.mine);
        if (stillThere != true) {
          continue;
        }
        await _mesh.send(deviceId, btChatTopic, body);
      } on BtPeerUnreachable {
        return;
      } catch (_) {
        // Обрыв на большом фото не должен оставлять очередь без повтора:
        // канал переподключится, [_onMeshChanged] снова вызовет отправку.
        return;
      }
      _setState(deviceId, messageId, BtChatState.sent);
      // Только правку, уже ушедшую в этом chat (с ea); без ea — оставить pending.
      _dropPendingEditIfNotNewer(deviceId, messageId, message.editedAt);
    }
  }

  void _dropPendingEditIfNotNewer(
    String deviceId,
    String messageId,
    DateTime? sentEditedAt,
  ) {
    final pending = _pendingEdits[deviceId];
    if (pending == null) return;
    final edit = pending[messageId];
    if (edit == null) return;
    // Chat ушёл без ea — правку ещё доставит _flushEdits.
    if (sentEditedAt == null) return;
    if (edit.at.isAfter(sentEditedAt)) return;
    pending.remove(messageId);
    if (pending.isEmpty) _pendingEdits.remove(deviceId);
    _queueSave();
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
    if (_blocked.containsKey(peer.deviceId)) return;
    final created = !_threads.containsKey(peer.deviceId);
    final thread = _thread(peer.deviceId);
    _rememberAccount(thread, peer.accountId);
    _queueSave();
    if (created) notifyListeners();
    _requeueUnconfirmed(thread);
    unawaited(_pushOutgoing(peer.deviceId));
  }

  /// Рукопожатие могло создать пустой диалог, пока с диска ещё не прочитали
  /// переписку. Пустую оболочку наполняем диском, уже пришедшие сообщения
  /// не затираем.
  void _keepLoadedThread(BtChatThread loaded) {
    final existing = _threads[loaded.deviceId];
    if (existing == null) {
      _threads[loaded.deviceId] = loaded;
      return;
    }
    if (existing.messages.isEmpty && loaded.messages.isNotEmpty) {
      existing.messages.addAll(loaded.messages);
    }
    if (existing.unread == 0 && loaded.unread > 0) {
      existing.unread = loaded.unread;
    }
    if (!btIsAccountId(existing.accountId) && btIsAccountId(loaded.accountId)) {
      existing.accountId = loaded.accountId;
    }
    existing.synced.addAll(loaded.synced);
    if (existing.name.isEmpty && loaded.name.isNotEmpty) {
      existing.name = loaded.name;
    }
    final avatar = btRicherAvatar(
      kindA: existing.avatarKind,
      valueA: existing.avatarValue,
      kindB: loaded.avatarKind,
      valueB: loaded.avatarValue,
    );
    existing.avatarKind = avatar.kind;
    existing.avatarValue = avatar.value;
    existing.frameCode =
        btRicherOptionalField(loaded.frameCode, existing.frameCode);
    existing.frameColor =
        btRicherOptionalField(loaded.frameColor, existing.frameColor);
  }

  void _rememberAccount(BtChatThread thread, String? accountId) {
    if (!btIsAccountId(accountId)) return;
    final id = accountId!.trim();
    if (thread.accountId == id) return;
    thread.accountId = id;
    _queueSave();
  }

  void _onEdit(BtMessage message) {
    if (_blocked.containsKey(message.from)) return;
    final id = (message.body['id'] ?? '').toString();
    var text = (message.body['text'] ?? '').toString();
    if (id.isEmpty) return;
    if (text.length > btChatMaxTextLength) {
      text = text.substring(0, btChatMaxTextLength);
    }
    final atRaw = message.body['at'];
    final editedAt = atRaw is num
        ? DateTime.fromMillisecondsSinceEpoch(atRaw.toInt())
        : _now();
    final thread = _threads[message.from];
    if (thread == null ||
        !thread.messages.any((m) => m.id == id && !m.mine)) {
      // Сообщения ещё нет — запомним правку до прихода chat.
      _bufferEarlyEdit(message.from, id, text, editedAt);
      return;
    }
    _applyIncomingEdit(message.from, id, text, editedAt);
  }

  void _onDelete(BtMessage message) {
    if (_blocked.containsKey(message.from)) return;
    final id = (message.body['id'] ?? '').toString();
    if (id.isEmpty) return;
    final thread = _threads[message.from];
    if (thread == null ||
        !thread.messages.any((m) => m.id == id && !m.mine)) {
      _bufferEarlyDelete(message.from, id);
      return;
    }
    _applyIncomingDelete(message.from, id);
  }

  void _bufferEarlyDelete(String from, String id) {
    final bucket = _earlyDeletes.putIfAbsent(from, () => {});
    bucket.add(id);
    if (bucket.length > 40) {
      bucket.remove(bucket.first);
    }
  }

  void _applyIncomingDelete(String from, String id) {
    final thread = _threads[from];
    if (thread == null) return;
    final before = thread.messages.length;
    thread.messages.removeWhere((m) => m.id == id && !m.mine);
    if (thread.messages.length == before) return;
    _earlyEdits[from]?.remove(id);
    if (_earlyEdits[from]?.isEmpty == true) {
      _earlyEdits.remove(from);
    }
    _changed();
  }

  void _bufferEarlyEdit(
    String from,
    String id,
    String text,
    DateTime editedAt,
  ) {
    final bucket = _earlyEdits.putIfAbsent(from, () => {});
    final existing = bucket[id];
    if (existing != null && !editedAt.isAfter(existing.at)) return;
    bucket[id] = _BtPendingEdit(text: text, at: editedAt);
    // Не раздуваем память, если chat так и не придёт.
    if (bucket.length > 40) {
      final oldest = bucket.entries.reduce(
        (a, b) => a.value.at.isBefore(b.value.at) ? a : b,
      );
      bucket.remove(oldest.key);
    }
  }

  void _applyIncomingEdit(
    String from,
    String id,
    String text,
    DateTime editedAt,
  ) {
    final thread = _threads[from];
    if (thread == null) return;
    final index = thread.messages.indexWhere((m) => m.id == id && !m.mine);
    if (index < 0) return;
    final current = thread.messages[index];
    // Пустой текст принимаем только у фото.
    if (text.trim().isEmpty && !current.hasImage) return;
    var body = text.trim();
    if (body.isEmpty && current.hasImage) body = '📷';
    // Более старую правку игнорируем.
    if (current.editedAt != null && !editedAt.isAfter(current.editedAt!)) {
      return;
    }
    if (body == current.text && current.wasEdited) return;
    thread.messages[index] = current.withText(body, editedAt: editedAt);
    _refreshReplyPreviews(thread, id, body, current.hasImage);
    _changed();
  }

  void _onChat(BtMessage message) {
    if (_blocked.containsKey(message.from)) return;
    final id = (message.body['id'] ?? '').toString();
    var text = (message.body['text'] ?? '').toString();
    final images = _incomingImages(message.body);
    final hasImage = images.isNotEmpty;
    if (id.isEmpty || (text.isEmpty && !hasImage)) return;
    if (text.length > btChatMaxTextLength) {
      text = text.substring(0, btChatMaxTextLength);
    }
    if (hasImage && text.isEmpty) text = '📷';
    _sendQuietly(message.from, _ackTopic, {'id': id});
    // Удаление успело прийти раньше — сообщение не принимаем.
    if (_earlyDeletes[message.from]?.remove(id) == true) {
      if (_earlyDeletes[message.from]?.isEmpty == true) {
        _earlyDeletes.remove(message.from);
      }
      _earlyEdits[message.from]?.remove(id);
      if (_earlyEdits[message.from]?.isEmpty == true) {
        _earlyEdits.remove(message.from);
      }
      return;
    }
    final thread = _thread(message.from);
    final eaRaw = message.body['ea'];
    final editedAt = eaRaw is num
        ? DateTime.fromMillisecondsSinceEpoch(eaRaw.toInt())
        : null;
    if (thread.messages.any((m) => m.id == id && !m.mine)) {
      // Повтор chat: могли прийти только ранняя правка — применим её.
      final earlyDup = _earlyEdits[message.from]?.remove(id);
      if (earlyDup != null) {
        _applyIncomingEdit(
          message.from,
          id,
          earlyDup.text,
          earlyDup.at,
        );
      } else if (editedAt != null) {
        _applyIncomingEdit(message.from, id, text, editedAt);
      }
      if (_earlyEdits[message.from]?.isEmpty == true) {
        _earlyEdits.remove(message.from);
      }
      return;
    }
    final at = message.body['at'];
    final rid = message.body['rid']?.toString();
    final rt = message.body['rt']?.toString();
    // У отправителя replyToMine — «исходное его»; у нас mine входящего
    // ложно, поэтому «исходное моё» = !rm (он ответил на наше).
    final replyFromAuthor = message.body['rm'] == true;
    thread.messages.add(BtChatMessage(
      id: id,
      mine: false,
      text: text,
      // Часы соседа могут врать: в ленте сообщение стоит по времени приёма.
      at: at is num && at.toInt() <= _now().millisecondsSinceEpoch
          ? _later(thread, DateTime.fromMillisecondsSinceEpoch(at.toInt()))
          : _now(),
      images: images,
      replyToId: (rid != null && rid.isNotEmpty) ? rid : null,
      replyToText: (rt != null && rt.isNotEmpty) ? rt : null,
      replyToHasImage: message.body['ri'] == true,
      // Храним с точки зрения локального зрителя: чьё исходное.
      replyToMine: (rid != null && rid.isNotEmpty) ? !replyFromAuthor : false,
      editedAt: editedAt,
    ));
    _trim(thread);
    if (_openThread == message.from) {
      _sendQuietly(message.from, _readTopic);
    } else {
      thread.unread++;
    }
    _changed();
    // Правка успела прийти раньше самого сообщения.
    final early = _earlyEdits[message.from]?.remove(id);
    if (early != null) {
      _applyIncomingEdit(message.from, id, early.text, early.at);
    }
    if (_earlyEdits[message.from]?.isEmpty == true) {
      _earlyEdits.remove(message.from);
    }
  }

  /// Не даёт входящему встать раньше уже показанных сообщений.
  DateTime _later(BtChatThread thread, DateTime at) {
    final last = thread.last;
    if (last == null || !at.isBefore(last.at)) return at;
    return _now();
  }

  void _onAck(BtMessage message) {
    if (_blocked.containsKey(message.from)) return;
    final id = (message.body['id'] ?? '').toString();
    if (id.isEmpty) return;
    _setState(message.from, id, BtChatState.delivered);
  }

  void _onRead(BtMessage message) {
    if (_blocked.containsKey(message.from)) return;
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
    if (_disposed) return;
    for (final peer in _mesh.peers) {
      final thread = _threads[peer.deviceId];
      if (thread == null) continue;
      _rememberAccount(thread, peer.accountId);
      if (thread.messages.any(
        (m) => m.mine && m.state == BtChatState.waiting,
      )) {
        unawaited(_pushOutgoing(peer.deviceId));
      }
    }
    notifyListeners();
  }

  /// Сосед с этим аккаунтом, если он уже встречался по Bluetooth.
  String? deviceIdForAccount(String accountId) {
    final id = accountId.trim();
    if (!btIsAccountId(id)) return null;
    for (final entry in entries) {
      if (accountIdFor(entry.deviceId) == id) return entry.deviceId;
    }
    for (final thread in _threads.values) {
      if (thread.accountId == id) return thread.deviceId;
    }
    return null;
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
        final blocked = blockedPeers;
        await _storage.write(jsonEncode({
          'v': 1,
          'threads': [for (final thread in _threads.values) thread.toJson()],
          'blocked': [for (final peer in blocked) peer.toJson()],
          if (_pendingEdits.isNotEmpty)
            'edits': {
              for (final device in _pendingEdits.entries)
                if (device.value.isNotEmpty)
                  device.key: {
                    for (final edit in device.value.entries)
                      edit.key: edit.value.toJson(),
                  },
            },
          if (_pendingDeletes.isNotEmpty)
            'deletes': {
              for (final device in _pendingDeletes.entries)
                if (device.value.isNotEmpty)
                  device.key: device.value.toList(),
            },
          if (_friendQueue.isNotEmpty) 'friends': _friendQueue,
          if (_emojiQueue.isNotEmpty) 'emojis': _emojiQueue,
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
