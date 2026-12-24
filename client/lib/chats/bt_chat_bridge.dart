import 'dart:convert';
import 'dart:typed_data';

import 'package:flutter/foundation.dart';
import 'package:multigames_client/bluetooth/bt_chat.dart';
import 'package:multigames_client/bluetooth/bt_group_chat.dart';
import 'package:multigames_client/bluetooth/bt_hub.dart';
import 'package:multigames_client/bluetooth/bt_providers.dart';
import 'package:multigames_client/chats/chats_repository.dart';
import 'package:multigames_client/core/locale_provider.dart';

/// Байты фото офлайн-сообщений (ключ: `messageId#index`).
final Map<String, Uint8List> btChatImageBytesStore = {};

void _registerBtMessageImages(BtChatMessage message) {
  for (var i = 0; i < message.images.length; i++) {
    final raw = message.images[i].base64.trim();
    if (raw.isEmpty) continue;
    try {
      btChatImageBytesStore['${message.id}#$i'] =
          Uint8List.fromList(base64Decode(raw));
    } catch (_) {}
  }
}

void registerBtMessageImages(Iterable<BtChatMessage> messages) {
  for (final m in messages) {
    _registerBtMessageImages(m);
  }
}

/// Сообщение Bluetooth → формат онлайн-комнаты.
ChatMessageItem btChatMessageToItem({
  required BtChatMessage message,
  required String chatID,
  required String selfUserId,
  required String peerDeviceId,
}) {
  _registerBtMessageImages(message);
  final mine = message.mine;
  final sender = mine ? selfUserId : peerDeviceId;
  String? deliveredAt;
  String? readAt;
  switch (message.state) {
    case BtChatState.read:
      readAt = message.at.toUtc().toIso8601String();
      deliveredAt = readAt;
      break;
    case BtChatState.delivered:
    case BtChatState.sent:
      deliveredAt = message.at.toUtc().toIso8601String();
      break;
    case BtChatState.waiting:
      break;
  }
  final edited =
      message.editedAt?.toUtc().toIso8601String();
  return ChatMessageItem(
    id: message.id,
    chatID: chatID,
    senderUserID: sender,
    body: message.text,
    createdAt: message.at.toUtc().toIso8601String(),
    deliveredAt: deliveredAt,
    readAt: readAt,
    editedAt: edited,
    replyToMessageID: message.replyToId,
    hasImage: message.hasImage,
    imageCount: message.imageCount,
    replyToBody: message.replyToText,
    replyToHasImage: message.replyToHasImage,
    replyToSenderID: message.replyToMine ? sender : (mine ? peerDeviceId : selfUserId),
  );
}

ChatPreviewItem btEntryToPreview({
  required BtChatEntry entry,
  required String selfUserId,
}) {
  final chatID = '$btChatPathPrefix${entry.deviceId}';
  final last = entry.last;
  return ChatPreviewItem(
    chatID: chatID,
    user: ChatUserItem(
      id: entry.deviceId,
      displayName: entry.name.isEmpty ? null : entry.name,
      avatarKind: entry.avatarKind,
      avatarValue: entry.avatarValue,
      frameCode: entry.frameCode,
      frameColor: entry.frameColor,
      isOnline: entry.nearby || entry.linked,
    ),
    lastMessage: last == null
        ? null
        : btChatMessageToItem(
            message: last,
            chatID: chatID,
            selfUserId: selfUserId,
            peerDeviceId: entry.deviceId,
          ),
    unreadCount: entry.unread,
    createdAt: last?.at.toUtc().toIso8601String() ??
        DateTime.fromMillisecondsSinceEpoch(0).toUtc().toIso8601String(),
    updatedAt: last?.at.toUtc().toIso8601String() ??
        DateTime.fromMillisecondsSinceEpoch(0).toUtc().toIso8601String(),
    nearbyBluetooth: entry.nearby,
    nearbyNow: entry.nearby,
  );
}

List<ChatPreviewItem> btHubChatPreviews(BtHub hub, String selfUserId) {
  return [
    for (final group in hub.ready ? hub.groupChat.chats : const <BtGroupChat>[])
      ChatPreviewItem(
        chatID: group.chatId,
        user: ChatUserItem(
          id: group.chatId,
          displayName: group.members.map((s) => s.name).join(', '),
        ),
        kind: 'group',
        title: group.members.map((s) => s.name).join(', '),
        members: [
          for (final seat in group.members)
            ChatUserItem(
              id: seat.publicId,
              displayName: seat.name,
              avatarKind: seat.avatarKind,
              avatarValue: seat.avatarValue,
            ),
        ],
        lastMessage: group.last == null
            ? null
            : btChatMessageToItem(
                message: group.last!,
                chatID: group.chatId,
                selfUserId: selfUserId,
                peerDeviceId: group.gameId,
              ),
        unreadCount: group.unread,
        createdAt: group.last?.at.toUtc().toIso8601String() ??
            DateTime.fromMillisecondsSinceEpoch(0).toUtc().toIso8601String(),
        updatedAt: group.last?.at.toUtc().toIso8601String() ??
            DateTime.fromMillisecondsSinceEpoch(0).toUtc().toIso8601String(),
      ),
    for (final entry in hub.chat.entries)
      btEntryToPreview(entry: entry, selfUserId: selfUserId),
  ];
}

List<ChatMessageItem> btListMessages({
  required BtChatController chat,
  required String deviceId,
  required String chatID,
  required String selfUserId,
  int limit = 20,
  DateTime? before,
}) {
  var all = chat.messages(deviceId);
  registerBtMessageImages(all);
  if (before != null) {
    all = all.where((m) => m.at.isBefore(before)).toList();
  }
  if (all.length > limit) {
    all = all.sublist(all.length - limit);
  }
  return [
    for (final m in all)
      btChatMessageToItem(
        message: m,
        chatID: chatID,
        selfUserId: selfUserId,
        peerDeviceId: deviceId,
      ),
  ];
}

BlockedChatUserItem btBlockedPeerToItem(BtBlockedPeer peer) {
  return BlockedChatUserItem(
    user: ChatUserItem(
      id: peer.deviceId,
      displayName: peer.name.isEmpty ? null : peer.name,
      avatarKind: peer.avatarKind,
      avatarValue: peer.avatarValue,
      frameCode: peer.frameCode,
      frameColor: peer.frameColor,
    ),
    blockedAt: peer.blockedAt.toUtc().toIso8601String(),
  );
}

ChatException btChatFailed([String? message]) {
  return ChatException(
    400,
    message ?? LocaleService.l10n.chatSendFailed,
  );
}