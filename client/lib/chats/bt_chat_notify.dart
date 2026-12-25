import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:multigames_client/auth/auth_provider.dart';
import 'package:multigames_client/bluetooth/bt_chat.dart';
import 'package:multigames_client/bluetooth/bt_hub.dart';
import 'package:multigames_client/bluetooth/bt_providers.dart';
import 'package:multigames_client/core/android_notify_map.dart';
import 'package:multigames_client/core/locale_provider.dart';
import 'package:multigames_client/core/local_notify.dart';
import 'package:multigames_client/core/push_nav_paths.dart';
import 'package:multigames_client/core/web_push_provider.dart';
import 'package:multigames_client/l10n/display_names.dart';
import 'package:multigames_client/l10n/l10n.dart';
import 'package:multigames_client/shop/animated_emoji_util.dart';
import 'package:multigames_client/ui/mobile_toolbar_provider.dart';

class _BtNotifyLifecycle with WidgetsBindingObserver {
  AppLifecycleState state = AppLifecycleState.resumed;
  void Function(AppLifecycleState)? onChange;

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    this.state = state;
    onChange?.call(state);
  }
}

/// Как онлайн-баннер (`mapAndroidNotifyEvent`): только непрочитанный входящий
/// и не на экране этого чата; повторно то же сообщение не шлём.
@visibleForTesting
bool btChatTrayNotifyAllowed({
  required bool webPushEnabled,
  required bool chatCategory,
}) {
  if (webPushEnabled && !chatCategory) return false;
  return true;
}

@visibleForTesting
bool shouldShowBtChatTrayNotification({
  required BtChatEntry entry,
  required String currentPath,
  required String? lastNotifiedMessageId,
}) {
  final last = entry.last;
  if (last == null || last.mine) return false;
  if (entry.unread <= 0) return false;
  final chatId = '$btChatPathPrefix${entry.deviceId}';
  final url = attachChatPeerName('/chats/$chatId', entry.name);
  if (pathsMatch(currentPath, url.split('?').first)) return false;
  if (lastNotifiedMessageId == last.id) return false;
  return true;
}

@visibleForTesting
String btChatNotifyBody(BtChatMessage message, AppLocalizations l10n) {
  var text = message.text.trim();
  if (text == '📷') text = '';
  final preview =
      text.isEmpty ? '' : formatChatMessagePreview(text).replaceAll('\n', ' ');
  final n = message.imageCount;
  if (n > 1 && preview.isEmpty) return l10n.photoCount(n);
  if (n > 1) return l10n.photoCountWithText(n, preview);
  if (n == 1 && preview.isEmpty) return l10n.photo;
  if (n == 1) return l10n.photoWithText(preview);
  if (preview.isEmpty) return l10n.settingsNotifications;
  return preview;
}

/// Локальные баннеры для входящих по Bluetooth, когда приложение вне чата.
final btChatLocalNotifyProvider = Provider<void>((ref) {
  if (!ref.watch(btChatSessionProvider) && !ref.watch(btRadioOnProvider)) {
    return;
  }
  if (kIsWeb || !localNotificationsSupported()) return;

  final hub = ref.watch(btHubProvider);
  if (!hub.ready) return;

  final lifecycle = _BtNotifyLifecycle();
  WidgetsBinding.instance.addObserver(lifecycle);
  ref.onDispose(() => WidgetsBinding.instance.removeObserver(lifecycle));

  final chat = hub.chat;
  final lastNotifiedMessageId = <String, String>{};

  void scan({required bool trayOnly}) {
    if (ref.read(authStateProvider).valueOrNull == null) return;
    if (hub.phase != BtHubPhase.on) return;
    if (!btChatTrayNotifyAllowed(
      webPushEnabled: ref.read(webPushEnabledProvider),
      chatCategory: ref.read(webPushCategoriesProvider).chat,
    )) {
      return;
    }

    final ios = defaultTargetPlatform == TargetPlatform.iOS;
    if (trayOnly &&
        !shouldShowPhoneTrayBanner(lifecycle.state, ios: ios)) {
      return;
    }

    final path = ref.read(currentRoutePathProvider);
    final l10n = LocaleService.l10n;

    for (final entry in chat.entries) {
      final last = entry.last;
      if (last == null) continue;
      if (!shouldShowBtChatTrayNotification(
        entry: entry,
        currentPath: path,
        lastNotifiedMessageId: lastNotifiedMessageId[entry.deviceId],
      )) {
        continue;
      }
      lastNotifiedMessageId[entry.deviceId] = last.id;

      final chatId = '$btChatPathPrefix${entry.deviceId}';
      final url = attachChatPeerName('/chats/$chatId', entry.name);
      final tag = 'chat_$chatId';
      final title = localizeDisplayName(entry.name);
      unawaited(
        showLocalNotification(
          title: title.isNotEmpty ? title : l10n.settingsPushChat,
          body: btChatNotifyBody(last, l10n),
          tag: tag,
          id: notificationIdForTag(tag),
          payload: encodeNotificationPayload(
            url: url,
            tag: tag,
            chatId: chatId,
          ),
        ),
      );
    }

    if (!hub.ready) return;
    for (final group in hub.groupChat.chats) {
      final last = group.last;
      if (last == null || last.mine || group.unread <= 0) continue;
      if (lastNotifiedMessageId[group.chatId] == last.id) continue;
      final url = '/chats/${group.chatId}';
      if (pathsMatch(path, url)) continue;
      lastNotifiedMessageId[group.chatId] = last.id;
      final tag = 'chat_${group.chatId}';
      unawaited(
        showLocalNotification(
          title: l10n.settingsPushChat,
          body: btChatNotifyBody(last, l10n),
          tag: tag,
          id: notificationIdForTag(tag),
          payload: encodeNotificationPayload(
            url: url,
            tag: tag,
            chatId: group.chatId,
          ),
        ),
      );
    }
  }

  void onChatChanged() => scan(trayOnly: true);

  chat.addListener(onChatChanged);
  hub.groupChat.addListener(onChatChanged);
  ref.onDispose(() {
    chat.removeListener(onChatChanged);
    hub.groupChat.removeListener(onChatChanged);
  });

  lifecycle.onChange = (_) => scan(trayOnly: true);
});