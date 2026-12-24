import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:multigames_client/auth/auth_provider.dart';
import 'package:multigames_client/bluetooth/bt_chat.dart';
import 'package:multigames_client/bluetooth/bt_providers.dart';
import 'package:multigames_client/chats/bt_chat_bridge.dart';
import 'package:multigames_client/chats/chats_repository.dart';
import 'package:multigames_client/core/locale_provider.dart';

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
    return btChatDeviceId(chatID) != null;
  }

  BtChatController get _btChat => _ref.read(btHubProvider).chat;

  String? _btDevice(String chatID) => btChatDeviceId(chatID);

  Future<String> startChat(String targetUserID) =>
      _online.startChat(targetUserID);

  Future<List<ChatPreviewItem>> listChats({
    int limit = 100,
    int offset = 0,
  }) async {
    if (!_ref.read(btAvailableProvider)) {
      return _online.listChats(limit: limit, offset: offset);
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
    final self = _selfId();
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
    return _online.listMessages(chatID, limit: limit, before: before);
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
    final self = _selfId();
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
    return _online.sendMessage(
      chatID,
      message,
      replyToMessageID: replyToMessageID,
      imageBase64: imageBase64,
      imageMime: imageMime,
      images: images,
      createdAt: createdAt,
    );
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