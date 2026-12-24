import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:multigames_client/bluetooth/bt_chat.dart';
import 'package:multigames_client/bluetooth/bt_mesh.dart';
import 'package:multigames_client/bluetooth/bt_table.dart';

const String btGroupChatTopic = 'gchat';
const String btGroupChatPathPrefix = 'bt-group-';

/// Живой групповой чат текущей Bluetooth-партии. Офлайн-сессии читают его
/// как `chatId`, экраны открывают `/chats/<id>`.
String? btLiveGroupChatId;

String btGroupChatIdFor(String gameId) => '$btGroupChatPathPrefix$gameId';

String? btGroupChatKey(String? chatId) {
  if (chatId == null || !chatId.startsWith(btGroupChatPathPrefix)) return null;
  final id = chatId.substring(btGroupChatPathPrefix.length);
  return id.isEmpty ? null : id;
}

bool btIsGroupChatId(String? chatId) => btGroupChatKey(chatId) != null;

@immutable
class BtGroupChat {
  const BtGroupChat({
    required this.gameId,
    required this.hostDeviceId,
    required this.members,
    required this.messages,
    this.unread = 0,
  });

  final String gameId;
  final String hostDeviceId;
  final List<BtSeat> members;
  final List<BtChatMessage> messages;
  final int unread;

  String get chatId => btGroupChatIdFor(gameId);

  BtChatMessage? get last => messages.isEmpty ? null : messages.last;
}

/// Групповой чат Bluetooth-партии на 3+ игроков. Хост раздаёт сообщения всем.
class BtGroupChatController extends ChangeNotifier {
  BtGroupChatController({
    required BtMesh mesh,
    required String Function() selfId,
  })  : _mesh = mesh,
        _selfId = selfId {
    _subs.add(_mesh.on(btGroupChatTopic).listen(_onMessage));
  }

  final BtMesh _mesh;
  final String Function() _selfId;
  final List<StreamSubscription<dynamic>> _subs = [];
  final Map<String, _GroupThread> _groups = {};
  String? _openId;
  bool _disposed = false;

  List<BtGroupChat> get chats => [
        for (final thread in _groups.values) thread.snapshot(),
      ];

  BtGroupChat? chat(String gameId) => _groups[gameId]?.snapshot();

  List<BtChatMessage> messages(String gameId) =>
      List.unmodifiable(_groups[gameId]?.messages ?? const []);

  void openLive({
    required String gameId,
    required List<BtSeat> seats,
  }) {
    if (seats.length < 3 || gameId.isEmpty) return;
    final host = seats.first.deviceId;
    _groups[gameId] = _GroupThread(
      gameId: gameId,
      hostDeviceId: host,
      members: List.of(seats),
    );
    btLiveGroupChatId = btGroupChatIdFor(gameId);
    notifyListeners();
  }

  void updateMembers(String gameId, List<BtSeat> seats) {
    final thread = _groups[gameId];
    if (thread == null || seats.isEmpty) return;
    if (thread.members.length == seats.length) {
      var same = true;
      for (var i = 0; i < seats.length; i++) {
        if (thread.members[i].deviceId != seats[i].deviceId) {
          same = false;
          break;
        }
      }
      if (same) return;
    }
    thread.members
      ..clear()
      ..addAll(seats);
    notifyListeners();
  }

  void closeLive([String? gameId]) {
    final before = _groups.length;
    if (gameId == null || gameId.isEmpty) {
      _groups.clear();
    } else {
      _groups.remove(gameId);
    }
    if (_groups.isEmpty) {
      btLiveGroupChatId = null;
    } else {
      btLiveGroupChatId = _groups.values.last.snapshot().chatId;
    }
    if (before == _groups.length && gameId != null) return;
    if (before == 0) return;
    notifyListeners();
  }

  void open(String gameId) {
    _openId = gameId;
    final thread = _groups[gameId];
    if (thread == null) return;
    if (thread.unread == 0) return;
    thread.unread = 0;
    notifyListeners();
  }

  void close(String gameId) {
    if (_openId != gameId) return;
    _openId = null;
  }

  bool send(
    String gameId,
    String text, {
    List<BtChatImage>? images,
  }) {
    final thread = _groups[gameId];
    if (thread == null) return false;
    var body = text.trim();
    final album = images ?? const <BtChatImage>[];
    if (body.isEmpty && album.isEmpty) return false;
    if (album.isNotEmpty && body.isEmpty) body = '📷';
    final message = BtChatMessage(
      id: '${DateTime.now().microsecondsSinceEpoch}',
      mine: true,
      text: body,
      at: DateTime.now(),
      state: BtChatState.waiting,
      images: album,
    );
    thread.messages.add(message);
    notifyListeners();
    unawaited(_deliver(thread, message));
    return true;
  }

  Future<void> _deliver(_GroupThread thread, BtChatMessage message) async {
    final me = _selfId();
    final payload = {
      'gid': thread.gameId,
      'id': message.id,
      'text': message.text,
      'at': message.at.millisecondsSinceEpoch,
      'from': me,
      if (message.hasImage) 'img': message.imageBase64,
      if (message.hasImage) 'mime': message.imageMime ?? 'image/jpeg',
      if (message.imageCount > 1)
        'imgs': [
          for (final image in message.images) {'b': image.base64, 'm': image.mime},
        ],
    };
    final targets = <String>{
      if (me != thread.hostDeviceId) thread.hostDeviceId,
      for (final seat in thread.members)
        if (seat.deviceId != me) seat.deviceId,
    };
    var sentAny = false;
    for (final deviceId in targets) {
      try {
        await _mesh.send(deviceId, btGroupChatTopic, payload);
        sentAny = true;
      } catch (_) {}
    }
    if (_disposed) return;
    final index = thread.messages.indexWhere((m) => m.id == message.id);
    if (index < 0) return;
    if (sentAny) {
      thread.messages[index] = message.withState(BtChatState.sent);
      notifyListeners();
    }
  }

  void _onMessage(BtMessage incoming) {
    if (_disposed) return;
    final body = incoming.body;
    final gameId = (body['gid'] ?? '').toString();
    final thread = _groups[gameId];
    if (thread == null) return;
    final id = (body['id'] ?? '').toString();
    if (id.isEmpty) return;
    if (thread.messages.any((m) => m.id == id)) {
      _relayIfHost(thread, incoming.from, body);
      return;
    }
    final images = _imagesOf(body);
    final from = (body['from'] ?? incoming.from).toString();
    final atMs = body['at'];
    final message = BtChatMessage(
      id: id,
      mine: from == _selfId(),
      text: (body['text'] ?? '').toString(),
      at: atMs is int
          ? DateTime.fromMillisecondsSinceEpoch(atMs)
          : DateTime.now(),
      images: images,
    );
    thread.messages.add(message);
    if (_openId != gameId && !message.mine) thread.unread++;
    notifyListeners();
    _relayIfHost(thread, incoming.from, body);
  }

  void _relayIfHost(
    _GroupThread thread,
    String from,
    Map<String, dynamic> body,
  ) {
    if (_selfId() != thread.hostDeviceId) return;
    for (final seat in thread.members) {
      if (seat.deviceId == _selfId() || seat.deviceId == from) continue;
      unawaited(
        _mesh.send(seat.deviceId, btGroupChatTopic, body).catchError((_) {}),
      );
    }
  }

  List<BtChatImage> _imagesOf(Map<String, dynamic> body) {
    final album = body['imgs'];
    if (album is List && album.isNotEmpty) {
      return [
        for (final item in album)
          if (item is Map && (item['b'] ?? '').toString().isNotEmpty)
            BtChatImage(
              base64: item['b'].toString(),
              mime: (item['m'] ?? 'image/jpeg').toString(),
            ),
      ];
    }
    final single = (body['img'] ?? '').toString();
    if (single.isEmpty) return const [];
    return [
      BtChatImage(
        base64: single,
        mime: (body['mime'] ?? 'image/jpeg').toString(),
      ),
    ];
  }

  @override
  void dispose() {
    if (_disposed) return;
    _disposed = true;
    for (final sub in _subs) {
      unawaited(sub.cancel());
    }
    btLiveGroupChatId = null;
    super.dispose();
  }
}

class _GroupThread {
  _GroupThread({
    required this.gameId,
    required this.hostDeviceId,
    required this.members,
  });

  final String gameId;
  final String hostDeviceId;
  final List<BtSeat> members;
  final List<BtChatMessage> messages = [];
  int unread = 0;

  BtGroupChat snapshot() => BtGroupChat(
        gameId: gameId,
        hostDeviceId: hostDeviceId,
        members: members,
        messages: List.of(messages),
        unread: unread,
      );
}
