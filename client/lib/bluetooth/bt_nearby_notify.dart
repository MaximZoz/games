import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:multigames_client/auth/auth_provider.dart';
import 'package:multigames_client/bluetooth/bt_hub.dart';
import 'package:multigames_client/bluetooth/bt_lobby.dart';
import 'package:multigames_client/bluetooth/bt_nav.dart';
import 'package:multigames_client/bluetooth/bt_providers.dart';
import 'package:multigames_client/core/locale_provider.dart';
import 'package:multigames_client/core/local_notify.dart';
import 'package:multigames_client/core/push_nav_paths.dart';
import 'package:multigames_client/games/framework/game_registry.dart';
import 'package:multigames_client/ui/mobile_toolbar_provider.dart';

/// Уведомления: человек рядом, чужое Bluetooth-лобби и приглашение.
final btNearbyNotifyProvider = Provider<void>((ref) {
  if (!ref.watch(btSupportedProvider)) return;
  final hub = ref.watch(btHubProvider);
  if (!hub.ready) return;

  final seenPeers = <String>{};
  final seenLobbies = <String>{};
  var primed = false;

  void scan({required bool trayOnly, bool lobbySnapshotOnly = false}) {
    if (ref.read(authStateProvider).valueOrNull == null) return;
    if (hub.phase != BtHubPhase.on) return;
    final l10n = LocaleService.l10n;
    final path = ref.read(currentRoutePathProvider);

    final nearbyNow = {
      for (final entry in hub.chat.entries)
        if (entry.nearby) entry.deviceId,
    };
    if (!primed) {
      seenPeers.addAll(nearbyNow);
    } else {
      for (final id in nearbyNow) {
        if (!seenPeers.add(id)) continue;
        final entry = hub.chat.entry(id);
        final name = entry.name.trim().isEmpty ? l10n.commonPlayer : entry.name;
        if (kIsWeb || !localNotificationsSupported()) continue;
        final chatId = '$btChatPathPrefix$id';
        final url = attachChatPeerName('/chats/$chatId', name);
        if (pathsMatch(path, url.split('?').first)) {
          continue;
        }
        final tag = 'bt_nearby_$id';
        unawaited(
          showLocalNotification(
            title: l10n.btNearbyPlayerNotifyTitle,
            body: l10n.btNearbyPlayerNotifyBody(name),
            tag: tag,
            id: notificationIdForTag(tag),
            payload: encodeNotificationPayload(url: url, tag: tag, chatId: chatId),
          ),
        );
      }
    }
    seenPeers.removeWhere((id) => !nearbyNow.contains(id));

    final lobbies = nearbyLobbiesOf(hub.mesh);
    String lobbyKey(BtNearbyLobby lobby) => '${lobby.hostId}:${lobby.nonce}';
    final lobbyIds = {for (final lobby in lobbies) lobbyKey(lobby)};
    // Снимок при старте — только запомнить; новые host:nonce после — баннер.
    for (final lobby in lobbies) {
      final key = lobbyKey(lobby);
      if (!seenLobbies.add(key)) continue;
      if (lobbySnapshotOnly) continue;
      if (kIsWeb || !localNotificationsSupported()) continue;
      final settings = <String, String>{
        for (final entry in lobby.settings.entries)
          entry.key.toString(): entry.value.toString(),
      };
      final url = btLobbyPath(lobby.game, settings, joinHostId: lobby.hostId);
      if (pathsMatch(path, url.split('?').first)) continue;
      final gameName =
          gameRegistry.find(lobby.game)?.localizedName(l10n) ?? lobby.game;
      final tag = 'bt_lobby_$key';
      unawaited(
        showLocalNotification(
          title: l10n.btLobbyNotifyTitle,
          body: l10n.btLobbyNotifyBody(lobby.hostName, gameName),
          tag: tag,
          id: notificationIdForTag(tag),
          payload: encodeNotificationPayload(url: url, tag: tag),
        ),
      );
    }
    seenLobbies.removeWhere((id) => !lobbyIds.contains(id));
    primed = true;
  }

  void onHub() => scan(trayOnly: true);
  hub.addListener(onHub);
  hub.chat.addListener(onHub);
  hub.mesh.addListener(onHub);
  hub.lobby.addListener(onHub);
  ref.onDispose(() {
    hub.removeListener(onHub);
    hub.chat.removeListener(onHub);
    hub.mesh.removeListener(onHub);
    hub.lobby.removeListener(onHub);
  });

  StreamSubscription<BtLobbyInvite>? inviteSub;
  if (hub.ready) {
    inviteSub = hub.lobby.invites.listen((invite) {
      final l10n = LocaleService.l10n;
      final settings = <String, String>{
        for (final entry in invite.settings.entries)
          entry.key.toString(): entry.value.toString(),
      };
      final url =
          btLobbyPath(invite.game, settings, joinHostId: invite.from);
      if (!kIsWeb && localNotificationsSupported()) {
        final tag = 'bt_invite_${invite.from}';
        unawaited(
          showLocalNotification(
            title: l10n.btInviteNotifyTitle,
            body: l10n.btInviteNotifyBody(invite.fromName),
            tag: tag,
            id: notificationIdForTag(tag),
            payload: encodeNotificationPayload(url: url, tag: tag),
          ),
        );
      }
    });
  }
  ref.onDispose(() => unawaited(inviteSub?.cancel()));

  scan(trayOnly: true, lobbySnapshotOnly: true);
});
