import 'package:multigames_client/bluetooth/bt_chat.dart';
import 'package:multigames_client/bluetooth/bt_hub.dart';
import 'package:multigames_client/bluetooth/bt_ids.dart';
import 'package:multigames_client/chats/bt_chat_bridge.dart';
import 'package:multigames_client/chats/chats_repository.dart';

/// Онлайн-чаты и люди рядом по Bluetooth в одном списке.
///
/// Друг, который сейчас рядом, остаётся своей строкой: к зелёному онлайну
/// добавляется значок Bluetooth. Незнакомый сосед встаёт в начало списка.
/// После ухода из зоны он остаётся в сообщениях, уже не среди тех, кто рядом.
List<ChatPreviewItem> mergeOnlineChatsWithBluetooth({
  required List<ChatPreviewItem> online,
  required BtHub hub,
  required String selfUserId,
}) {
  if (!hub.ready) return online;
  final btEntries = hub.chat.entries;
  if (btEntries.isEmpty) return online;

  final byAccount = <String, BtChatEntry>{};
  for (final entry in btEntries) {
    final account = hub.chat.accountIdFor(entry.deviceId);
    if (btIsAccountId(account)) byAccount[account!] = entry;
  }

  final usedDevices = <String>{};
  final mergedOnline = <ChatPreviewItem>[
    for (final chat in online)
      _attachNearby(chat, byAccount, usedDevices),
  ];

  final extras = <ChatPreviewItem>[
    for (final entry in btEntries)
      if (!usedDevices.contains(entry.deviceId))
        btEntryToPreview(entry: entry, selfUserId: selfUserId),
  ];

  return sortChatsNearbyFirst([...extras, ...mergedOnline]);
}

ChatPreviewItem _attachNearby(
  ChatPreviewItem chat,
  Map<String, BtChatEntry> byAccount,
  Set<String> usedDevices,
) {
  if (chat.isGroup) return chat;
  final entry = byAccount[chat.user.id];
  if (entry == null) return chat;
  usedDevices.add(entry.deviceId);
  return chat.copyWith(
    nearbyBluetooth: entry.nearby,
    nearbyNow: entry.nearby,
    unreadCount: chat.unreadCount + entry.unread,
  );
}

/// Сначала те, кто рядом, затем остальные в исходном порядке групп.
List<ChatPreviewItem> sortChatsNearbyFirst(List<ChatPreviewItem> chats) {
  final nearby = <ChatPreviewItem>[];
  final rest = <ChatPreviewItem>[];
  for (final chat in chats) {
    if (chat.nearbyNow) {
      nearby.add(chat);
    } else {
      rest.add(chat);
    }
  }
  return [...nearby, ...rest];
}

int nearbyChatsCount(List<ChatPreviewItem> chats) {
  var count = 0;
  for (final chat in chats) {
    if (!chat.nearbyNow) break;
    count++;
  }
  return count;
}
