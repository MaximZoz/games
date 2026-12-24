import 'dart:convert';
import 'dart:typed_data';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:multigames_client/auth/auth_provider.dart';
import 'package:multigames_client/bluetooth/bt_chat.dart';
import 'package:multigames_client/bluetooth/bt_group_chat.dart';
import 'package:multigames_client/bluetooth/bt_providers.dart';
import 'package:multigames_client/chats/bt_chat_bridge.dart';
import 'package:multigames_client/chats/chat_image_pick.dart';
import 'package:multigames_client/chats/chats_repository.dart';
import 'package:multigames_client/core/locale_provider.dart';
import 'package:multigames_client/core/presence_provider.dart';

/// Единая точка доступа: серверные чаты и офлайн Bluetooth по id `bt-…`.
class ChatsRepositoryDelegate {
  ChatsRepositoryDelegate(this._ref)
      : _online = ChatsRepository(
          authRepository: _ref.read(authRepositoryProvider),
        );

  final Ref _ref;
  final ChatsRepository _online;

  String? _selfId() => _ref.read(authStateProvider).valueOrNull?.id;

  bool _btSession() => _ref.read(btChatSessionProvider);

  bool _btActive(String chatID) {
    if (!_btSession()) return false;
    return btChatDeviceId(chatID) != null || btIsGroupChatId(chatID);
  }

  String? _groupId(String chatID) => btGroupChatKey(chatID);

  final Map<String, String> _chatPeerIds = {};

  BtChatController get _btChat => _ref.read(btHubProvider).chat;

  String? _btDevice(String chatID) => btChatDeviceId(chatID);

  Future<String> startChat(String targetUserID) async {
    final id = await _online.startChat(targetUserID);
    if (id.isNotEmpty && targetUserID.trim().isNotEmpty) {
      _chatPeerIds[id] = targetUserID.trim();
    }
    return id;
  }

  Future<List<ChatPreviewItem>> listChats({
    int limit = 100,
    int offset = 0,
  }) async {
    if (!_ref.read(btAvailableProvider)) {
      final online = await _online.listChats(limit: limit, offset: offset);
      for (final chat in online) {
        if (!chat.isGroup) _chatPeerIds[chat.chatID] = chat.user.id;
      }
      return online;
    }
    final self = _selfId();
    if (self == null || self.isEmpty) return const [];
    final all = btHubChatPreviews(_ref.read(btHubProvider), self);
    if (offset >= all.length) return const [];
    final end = (offset + limit).clamp(0, all.length);
    return all.sublist(offset, end);
  }

  Future<void> clearChat(String chatID) async {
    final device = _btDevice(chatID);
    if (device != null && _btSession()) {
      _btChat.deleteThread(device);
      return;
    }
    return _online.clearChat(chatID);
  }

  Future<void> blockUser(String targetUserID) async {
    if (_ref.read(btAvailableProvider)) {
      _btChat.block(targetUserID);
      return;
    }
    return _online.blockUser(targetUserID);
  }

  Future<void> unblockUser(String targetUserID) async {
    if (_ref.read(btAvailableProvider)) {
      _btChat.unblock(targetUserID);
      return;
    }
    return _online.unblockUser(targetUserID);
  }

  Future<List<BlockedChatUserItem>> listBlockedUsers() async {
    if (!_ref.read(btAvailableProvider)) {
      return _online.listBlockedUsers();
    }
    return [
      for (final peer in _btChat.blockedPeers) btBlockedPeerToItem(peer),
    ];
  }

  Future<List<ChatMessageItem>> listMessages(
    String chatID, {
    int limit = 20,
    DateTime? before,
  }) async {
    final device = _btDevice(chatID);
    final group = _groupId(chatID);
    final self = _selfId();
    if (group != null &&
        self != null &&
        self.isNotEmpty &&
        _btSession()) {
      return _groupMessages(group, chatID, self, limit: limit, before: before);
    }
    if (device != null &&
        self != null &&
        self.isNotEmpty &&
        _btSession()) {
      return btListMessages(
        chat: _btChat,
        deviceId: device,
        chatID: chatID,
        selfUserId: self,
        limit: limit,
        before: before,
      );
    }
    try {
      final online =
          await _online.listMessages(chatID, limit: limit, before: before);
      return _mergeNearbyMessages(chatID, online, self, limit: limit);
    } catch (error) {
      final merged =
          _mergeNearbyMessages(chatID, const [], self, limit: limit);
      if (merged.isNotEmpty) return merged;
      rethrow;
    }
  }

  Future<ChatMessageItem> sendMessage(
    String chatID,
    String message, {
    String? replyToMessageID,
    String? imageBase64,
    String? imageMime,
    List<({String base64, String mime})>? images,
    DateTime? createdAt,
  }) async {
    final device = _btDevice(chatID);
    final group = _groupId(chatID);
    final self = _selfId();
    if (group != null &&
        self != null &&
        self.isNotEmpty &&
        _btSession()) {
      final album = <BtChatImage>[];
      if (images != null && images.isNotEmpty) {
        for (final img in images.take(btChatMaxImages)) {
          album.add(BtChatImage(base64: img.base64, mime: img.mime));
        }
      } else if (imageBase64 != null && imageBase64.trim().isNotEmpty) {
        album.add(BtChatImage(
          base64: imageBase64.trim(),
          mime: imageMime ?? 'image/jpeg',
        ));
      }
      final hub = _ref.read(btHubProvider);
      final ok = hub.groupChat.send(
        group,
        message,
        images: album.isEmpty ? null : album,
      );
      if (!ok) throw btChatFailed();
      final list = hub.groupChat.messages(group);
      if (list.isEmpty) throw btChatFailed();
      return btChatMessageToItem(
        message: list.last,
        chatID: chatID,
        selfUserId: self,
        peerDeviceId: group,
      );
    }
    if (device != null &&
        self != null &&
        self.isNotEmpty &&
        _btSession()) {
      final album = <BtChatImage>[];
      if (images != null && images.isNotEmpty) {
        for (final img in images.take(btChatMaxImages)) {
          album.add(BtChatImage(base64: img.base64, mime: img.mime));
        }
      } else if (imageBase64 != null && imageBase64.trim().isNotEmpty) {
        album.add(BtChatImage(
          base64: imageBase64.trim(),
          mime: imageMime ?? 'image/jpeg',
        ));
      }
      final ok = _btChat.send(
        device,
        message,
        images: album.isEmpty ? null : album,
        replyToMessageId: replyToMessageID,
      );
      if (!ok) throw btChatFailed();
      final list = _btChat.messages(device);
      if (list.isEmpty) throw btChatFailed();
      return btChatMessageToItem(
        message: list.last,
        chatID: chatID,
        selfUserId: self,
        peerDeviceId: device,
      );
    }
    try {
      final sent = await _online.sendMessage(
        chatID,
        message,
        replyToMessageID: replyToMessageID,
        imageBase64: imageBase64,
        imageMime: imageMime,
        images: images,
        createdAt: createdAt,
      );
      if (_peerOffline(chatID)) {
        _relayNearby(
          chatID,
          message,
          imageBase64: imageBase64,
          imageMime: imageMime,
          images: images,
        );
      }
      return sent;
    } catch (error) {
      final relayed = _relayNearby(
        chatID,
        message,
        imageBase64: imageBase64,
        imageMime: imageMime,
        images: images,
      );
      if (relayed != null && self != null) {
        return btChatMessageToItem(
          message: relayed,
          chatID: chatID,
          selfUserId: self,
          peerDeviceId: _nearbyDevice(chatID) ?? '',
        );
      }
      rethrow;
    }
  }

  String? _nearbyDevice(String chatID) {
    if (!_ref.read(btRadioOnProvider) && !_ref.read(btAvailableProvider)) {
      return null;
    }
    final hub = _ref.read(btHubProvider);
    if (!hub.ready) return null;
    final peerId = _chatPeerIds[chatID];
    if (peerId == null || peerId.isEmpty) return null;
    return hub.chat.deviceIdForAccount(peerId);
  }

  bool _peerOffline(String chatID) {
    final peerId = _chatPeerIds[chatID];
    if (peerId == null || peerId.isEmpty) return false;
    final presence = _ref.read(presenceMapProvider).valueOrNull;
    if (presence == null) return _nearbyDevice(chatID) != null;
    return presence[peerId]?.online != true;
  }

  BtChatMessage? _relayNearby(
    String chatID,
    String message, {
    String? imageBase64,
    String? imageMime,
    List<({String base64, String mime})>? images,
  }) {
    final device = _nearbyDevice(chatID);
    if (device == null) return null;
    final album = <BtChatImage>[];
    if (images != null) {
      for (final img in images.take(btChatMaxImages)) {
        final packed = _btAlbumImage(img.base64, img.mime);
        if (packed == null) return null;
        album.add(packed);
      }
    } else if (imageBase64 != null && imageBase64.trim().isNotEmpty) {
      final packed = _btAlbumImage(imageBase64.trim(), imageMime ?? 'image/jpeg');
      if (packed == null) return null;
      album.add(packed);
    }
    final ok = _btChat.send(
      device,
      message,
      images: album.isEmpty ? null : album,
    );
    if (!ok) return null;
    final list = _btChat.messages(device);
    return list.isEmpty ? null : list.last;
  }

  BtChatImage? _btAlbumImage(String base64, String mime) {
    try {
      final raw = Uint8List.fromList(base64Decode(base64));
      if (raw.isEmpty) return null;
      if (raw.lengthInBytes <= btChatImageMaxBytes) {
        return BtChatImage(base64: base64, mime: mime);
      }
      final compressed = compressBtChatImageBytes(raw);
      if (compressed.isEmpty ||
          compressed.lengthInBytes > btChatImageMaxBytes) {
        return null;
      }
      return BtChatImage(
        base64: base64Encode(compressed),
        mime: 'image/jpeg',
      );
    } catch (_) {
      return null;
    }
  }

  List<ChatMessageItem> _mergeNearbyMessages(
    String chatID,
    List<ChatMessageItem> online,
    String? self, {
    required int limit,
  }) {
    final device = _nearbyDevice(chatID);
    if (device == null || self == null || self.isEmpty) return online;
    final extra = btListMessages(
      chat: _btChat,
      deviceId: device,
      chatID: chatID,
      selfUserId: self,
      limit: limit,
    );
    if (extra.isEmpty) return online;
    final seen = {for (final m in online) m.id};
    final merged = [...online];
    for (final item in extra) {
      if (seen.contains(item.id)) continue;
      final duplicate = online.any((m) =>
          m.senderUserID == item.senderUserID &&
          m.body == item.body &&
          m.hasImage == item.hasImage);
      if (duplicate) continue;
      merged.add(item);
    }
    merged.sort((a, b) => a.createdAt.compareTo(b.createdAt));
    if (merged.length > limit) {
      return merged.sublist(merged.length - limit);
    }
    return merged;
  }

  List<ChatMessageItem> _groupMessages(
    String groupId,
    String chatID,
    String self, {
    required int limit,
    DateTime? before,
  }) {
    final hub = _ref.read(btHubProvider);
    var all = hub.groupChat.messages(groupId);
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
          selfUserId: self,
          peerDeviceId: groupId,
        ),
    ];
  }

  Future<ChatMessageItem> editMessage(String messageID, String message) async {
    if (_btSession()) {
      final device = _btChat.deviceIdForMessage(messageID);
      if (device != null) {
        final self = _selfId();
        if (self == null || self.isEmpty) {
          throw btChatFailed(LocaleService.l10n.chatEditFailed);
        }
        if (!_btChat.editMessage(device, messageID, message)) {
          throw btChatFailed(LocaleService.l10n.chatEditFailed);
        }
        for (final m in _btChat.messages(device)) {
          if (m.id == messageID) {
            return btChatMessageToItem(
              message: m,
              chatID: '$btChatPathPrefix$device',
              selfUserId: self,
              peerDeviceId: device,
            );
          }
        }
        throw btChatFailed(LocaleService.l10n.chatEditFailed);
      }
      if (_ref.read(btAvailableProvider)) {
        throw btChatFailed(LocaleService.l10n.chatEditFailed);
      }
    }
    return _online.editMessage(messageID, message);
  }

  Future<void> deleteMessage(String messageID) async {
    if (_btSession()) {
      final device = _btChat.deviceIdForMessage(messageID);
      if (device != null) {
        if (!_btChat.deleteMessage(device, messageID)) {
          throw btChatFailed(LocaleService.l10n.chatDeleteFailed);
        }
        return;
      }
      if (_ref.read(btAvailableProvider)) {
        throw btChatFailed(LocaleService.l10n.chatDeleteFailed);
      }
    }
    return _online.deleteMessage(messageID);
  }

  Future<List<int>> fetchMessageImageBytes(
    String messageID, {
    int index = 0,
  }) async {
    final key = '$messageID#$index';
    final cached = btChatImageBytesStore[key];
    if (cached != null) return cached;
    if (_btSession()) {
      final hub = _ref.read(btHubProvider);
      if (hub.ready) {
        for (final group in hub.groupChat.chats) {
          for (final m in group.messages) {
            if (m.id != messageID) continue;
            if (index < 0 || index >= m.images.length) break;
            registerBtMessageImages([m]);
            final again = btChatImageBytesStore[key];
            if (again != null) return again;
          }
        }
      }
      final device = _btChat.deviceIdForMessage(messageID);
      if (device != null) {
        for (final m in _btChat.messages(device)) {
          if (m.id != messageID) continue;
          if (index < 0 || index >= m.images.length) break;
          registerBtMessageImages([m]);
          final again = btChatImageBytesStore[key];
          if (again != null) return again;
        }
        throw btChatFailed();
      }
      if (_ref.read(btAvailableProvider)) {
        throw btChatFailed();
      }
    }
    return _online.fetchMessageImageBytes(messageID, index: index);
  }

  Future<int> markRead(String chatID) async {
    final device = _btDevice(chatID);
    if (device != null && _btSession()) {
      _btChat.open(device);
      return 0;
    }
    final group = _groupId(chatID);
    if (group != null && _btSession()) {
      _ref.read(btHubProvider).groupChat.open(group);
      return 0;
    }
    return _online.markRead(chatID);
  }

  Future<int> markDelivered(String chatID) async {
    if (_btActive(chatID)) return 0;
    return _online.markDelivered(chatID);
  }

  Future<Map<String, String>> translateMessages({
    required List<({String id, String text})> items,
    required String targetLang,
    String? sourceLang,
    String? chatID,
  }) async {
    if (chatID != null && _btActive(chatID)) return const {};
    return _online.translateMessages(
      items: items,
      targetLang: targetLang,
      sourceLang: sourceLang,
      chatID: chatID,
    );
  }

  Future<ChatCapabilities> getCapabilities(String chatID) async {
    if (_btActive(chatID)) {
      return const ChatCapabilities(canSendText: true, emojiOnly: false);
    }
    return _online.getCapabilities(chatID);
  }
}