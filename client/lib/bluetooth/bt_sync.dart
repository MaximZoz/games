import 'package:multigames_client/bluetooth/bt_chat.dart';

/// Уносит на сервер то, что накопилось, пока не было интернета:
/// заявки в друзья, списанные смайлики и свои сообщения.
Future<void> flushBtOfflineQueue({
  required BtChatController chat,
  required Future<void> Function(String accountId) sendFriend,
  required Future<void> Function(String code) consumeEmoji,
  required Future<String> Function(String accountId) startChat,
  required Future<void> Function(String chatId, BtChatMessage message) sendMessage,
  Future<void> Function(String chatId)? markRead,
}) async {
  for (final id in chat.pendingFriends.toList()) {
    try {
      await sendFriend(id);
      chat.ackFriend(id);
    } catch (_) {}
  }
  for (final code in chat.pendingEmojis.toList()) {
    try {
      await consumeEmoji(code);
      chat.ackEmoji(code);
    } catch (_) {}
  }
  final rooms = <String, String>{};
  for (final item in chat.pendingUploads()) {
    try {
      final room = rooms[item.accountId] ??= await startChat(item.accountId);
      if (room.isEmpty) continue;
      await sendMessage(room, item.message);
      chat.markSynced(item.deviceId, item.message.id);
    } catch (_) {}
  }
  if (markRead == null) return;
  for (final entry in chat.entries) {
    if (entry.unread > 0 || entry.last == null) continue;
    final account = chat.accountIdFor(entry.deviceId);
    if (account == null || account.isEmpty) continue;
    try {
      final room = rooms[account] ?? await startChat(account);
      if (room.isEmpty) continue;
      rooms[account] = room;
      await markRead(room);
    } catch (_) {}
  }
}
