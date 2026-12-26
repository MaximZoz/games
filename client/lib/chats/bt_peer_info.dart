import 'dart:async';

import 'package:flutter/material.dart';
import 'package:multigames_client/chats/bt_offline_avatar.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:multigames_client/bluetooth/bt_chat.dart';
import 'package:multigames_client/bluetooth/bt_ids.dart';
import 'package:multigames_client/bluetooth/bt_providers.dart';
import 'package:multigames_client/core/sfx.dart';
import 'package:multigames_client/friends/friends_provider.dart';
import 'package:multigames_client/core/gamepad/gamepad_action.dart';
import 'package:multigames_client/core/gamepad/gamepad_focus_block.dart';
import 'package:multigames_client/core/gamepad/gamepad_scope.dart';
import 'package:multigames_client/core/gamepad/gamepad_ui.dart';
import 'package:multigames_client/l10n/l10n.dart';
import 'package:multigames_client/ui/app_theme.dart';
import 'package:multigames_client/ui/avatar_memory_cache.dart';
import 'package:multigames_client/ui/widgets/framed_avatar.dart';
import 'package:multigames_client/ui/widgets/presence_avatar_badge.dart';
import 'package:multigames_client/ui/widgets/ui_kit.dart';
import 'package:multigames_client/ui/widgets/user_profile_dialog.dart';

const List<IconData> _btPresetAvatarIcons = [
  Icons.face_rounded,
  Icons.face_2_rounded,
  Icons.face_3_rounded,
  Icons.face_4_rounded,
  Icons.face_5_rounded,
  Icons.face_6_rounded,
];

String btPeerDisplayTitle(String name, AppLocalizations l10n) {
  final trimmed = name.trim();
  return trimmed.isEmpty ? l10n.commonUser : trimmed;
}

/// Статус соседа: на связи, рядом или не рядом — один и тот же в списке и в комнате.
String btPeerPresenceLabel(BtChatEntry entry, AppLocalizations l10n) {
  if (entry.linked) return l10n.btOnLink;
  if (entry.nearby) return l10n.btNearby;
  return l10n.btAway;
}

final Set<String> _btExclusiveOpens = {};

/// Одно нажатие — одно окно: повтор, пока то же окно открывается или открыто, пропускаем.
Future<void> runBtExclusiveOpen(
  String key,
  Future<void> Function() action,
) async {
  if (key.isEmpty || !_btExclusiveOpens.add(key)) return;
  try {
    await action();
  } finally {
    _btExclusiveOpens.remove(key);
  }
}

/// Аватар соседа по Bluetooth (как в списке офлайн-чатов).
class BtPeerAvatar extends StatelessWidget {
  const BtPeerAvatar({
    super.key,
    required this.entry,
    this.radius = 20,
    this.showNearby = true,
  });

  final BtChatEntry entry;
  final double radius;
  final bool showNearby;

  @override
  Widget build(BuildContext context) {
    Widget avatar;
    final kind = entry.avatarKind;
    final value = entry.avatarValue;
    if (kind == 'file') {
      final rawValue = value?.trim() ?? '';
      if (rawValue.isEmpty) {
        avatar = _loadingAvatar();
      } else {
        final memoryImage = AvatarMemoryCache.fromAvatarValue(value);
        avatar = memoryImage != null
            ? CircleAvatar(radius: radius, backgroundImage: memoryImage)
            : _letterAvatar();
      }
    } else if (kind == 'preset') {
      final iconIndex = int.tryParse(value ?? '');
      if (iconIndex != null) {
        final idx = iconIndex % _btPresetAvatarIcons.length;
        avatar = CircleAvatar(
          radius: radius,
          backgroundColor: AppColors.accentSoft,
          child: Icon(
            _btPresetAvatarIcons[idx],
            color: AppColors.accentStart,
            size: radius,
          ),
        );
      } else {
        avatar = _letterAvatar();
      }
    } else {
      avatar = _letterAvatar();
    }
    avatar = FramedAvatar(
      size: radius * 2,
      borderWidth: radius < 18 ? 2.2 : 2.8,
      frameCode: entry.frameCode,
      frameColor: entry.frameColor,
      child: avatar,
    );
    return wrapPresenceAvatar(
      avatar: avatar,
      radius: radius,
      nearbyBluetooth: showNearby && entry.linked,
    );
  }

  Widget _loadingAvatar() {
    return CircleAvatar(
      radius: radius,
      backgroundColor: AppColors.accentSoft,
      child: SizedBox(
        width: radius,
        height: radius,
        child: const ThemeGradientLoader(),
      ),
    );
  }

  Widget _letterAvatar() {
    final raw = entry.name.trim();
    if (raw.isEmpty) return _loadingAvatar();
    final letter = raw.substring(0, 1).toUpperCase();
    return CircleAvatar(
      radius: radius,
      backgroundColor: AppColors.accentSoft,
      child: Text(
        letter,
        style: TextStyle(
          color: AppColors.accentStart,
          fontWeight: FontWeight.w700,
          fontSize: radius * 0.8,
        ),
      ),
    );
  }
}

/// Адрес переписки с соседом. С партии — те же `from` и `game`, что у
/// кнопки «Написать» и онлайн-профиля, чтобы «Назад» вернуло на стол.
String btPeerChatLocation({
  required String deviceId,
  String messageFrom = 'chats',
  String? messageReturnPath,
}) {
  final params = <String, String>{};
  final from = messageFrom.trim();
  final back = messageReturnPath?.trim() ?? '';
  if (from == 'games' || from == 'friends') {
    params['from'] = from;
  }
  if (back.isNotEmpty) params['game'] = back;
  return Uri(path: btChatPath(deviceId), queryParameters: params).toString();
}

/// Полный профиль соседа по Bluetooth, если известен аккаунт; иначе компактная карточка.
Future<void> openBtPeerProfile({
  required BuildContext context,
  required WidgetRef ref,
  required BtChatEntry entry,
  bool showMessage = true,
  String messageFrom = 'chats',
  String? messageReturnPath,
}) async {
  await runBtExclusiveOpen('profile:${entry.deviceId}', () async {
    final hub = ref.read(btHubProvider);
    if (hub.ready) {
      unawaited(
        hub.profileSync.request(entry.deviceId, force: true),
      );
    }
    final fresh = hub.ready ? hub.chat.entry(entry.deviceId) : entry;
    final account =
        hub.ready ? hub.chat.accountIdFor(entry.deviceId) : null;
    if (!context.mounted) return;
    if (btIsAccountId(account)) {
      await showUserProfileDialog(
        context: context,
        ref: ref,
        userId: account!,
        displayName: fresh.name,
        avatarKind: fresh.avatarKind,
        avatarValue: fresh.avatarValue,
        frameCode: fresh.frameCode,
        frameColor: fresh.frameColor,
        messageFrom: messageFrom,
        messageReturnPath: messageReturnPath,
        showMessageButton: showMessage,
      );
      return;
    }
    await showBtPeerInfoDialog(
      context: context,
      ref: ref,
      entry: fresh,
      showMessage: showMessage,
      messageFrom: messageFrom,
      messageReturnPath: messageReturnPath,
    );
  });
}

/// Карточка соседа — как профиль в онлайн-чате, без серверных разделов.
/// «Написать» открывает переписку, даже если человек сейчас не рядом.
Future<void> showBtPeerInfoDialog({
  required BuildContext context,
  required WidgetRef ref,
  required BtChatEntry entry,
  bool showMessage = true,
  String messageFrom = 'chats',
  String? messageReturnPath,
}) {
  final hostContext = context;
  final future = showSeasonalDialog<void>(
    context: context,
    builder: (dialogContext) {
      void close() {
        final nav = Navigator.of(dialogContext);
        if (nav.canPop()) nav.pop();
      }

      return GamepadScope(
        exclusive: true,
        onAction: (action) {
          if (action == GamepadAction.cancel) {
            close();
            return true;
          }
          if (action == GamepadAction.confirm || action.isDirection) {
            return handleGamepadUiAction(dialogContext, action);
          }
          return true;
        },
        child: GamepadNavGroup(
          name: 'bt-peer-info',
          exclusive: true,
          child: Dialog(
            insetPadding:
                const EdgeInsets.symmetric(horizontal: 14, vertical: 20),
            backgroundColor: Colors.transparent,
            child: ConstrainedBox(
              constraints: BoxConstraints(
                maxWidth: 420,
                maxHeight: MediaQuery.sizeOf(dialogContext).height * 0.85,
              ),
              child: GradientCard(
                animate: false,
                opaque: true,
                margin: EdgeInsets.zero,
                padding: const EdgeInsets.all(14),
                child: Consumer(
                  builder: (context, dialogRef, _) {
                    final l10n = context.l10n;
                    final hub = dialogRef.watch(btHubProvider);
                    final live = hub.ready
                        ? hub.chat.entry(entry.deviceId)
                        : entry;
                    final shown = live.name.trim().isEmpty ? entry : live;
                    final title = btPeerDisplayTitle(shown.name, l10n);
                    final account = hub.ready
                        ? hub.chat.accountIdFor(shown.deviceId)
                        : null;
                    final friends =
                        dialogRef.watch(friendsSnapshotProvider).valueOrNull;
                    var isFriend = false;
                    var hasOutgoing = false;
                    String? incomingRequestId;
                    if (account != null) {
                      isFriend = friends?.friends
                              .any((f) => f.user.id == account) ==
                          true;
                      hasOutgoing = friends?.outgoing
                              .any((r) => r.user.id == account) ==
                          true;
                      final incoming = friends?.incoming;
                      if (incoming != null) {
                        for (final request in incoming) {
                          if (request.user.id == account) {
                            incomingRequestId = request.requestId;
                            break;
                          }
                        }
                      }
                    }
                    final queued = account != null &&
                        hub.ready &&
                        hub.chat.isFriendQueued(account);
                    // Входящая заявка важнее своей очереди: её можно принять,
                    // как в онлайн-профиле.
                    final sent = incomingRequestId == null &&
                        (queued || hasOutgoing);
                    final status = btPeerPresenceLabel(shown, l10n);
                    final snapPending = hub.ready &&
                        shown.linked &&
                        !hub.hasProfileSnap(shown.deviceId);
                    return Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        AppMagnifySurface(
                          fillColor: Colors.transparent,
                          child: GestureDetector(
                            onTap: () {
                              unawaited(openBtEntryPhotos(
                                context: context,
                                ref: dialogRef,
                                entry: shown,
                              ));
                            },
                            child: BtPeerAvatar(
                              entry: shown,
                              radius: 22,
                              showNearby: shown.linked,
                            ),
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Text(
                                title,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: TextStyle(
                                  color: AppColors.textPrimary,
                                  fontSize: 17,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                              Padding(
                                padding: const EdgeInsets.only(top: 2),
                                child: Text(
                                  status,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: TextStyle(
                                    color: AppColors.textSecondary,
                                    fontSize: 13,
                                  ),
                                ),
                              ),
                              if (snapPending)
                                const Padding(
                                  padding: EdgeInsets.only(top: 6),
                                  child: SizedBox(
                                    width: 18,
                                    height: 18,
                                    child: ThemeGradientLoader(),
                                  ),
                                ),
                            ],
                          ),
                        ),
                        if (account != null && !isFriend)
                          _peerIcon(
                            tooltip: incomingRequestId != null
                                ? l10n.friendsAcceptRequest
                                : (sent
                                    ? l10n.friendsRequestSent
                                    : l10n.friendsAdd),
                            icon: Icons.person_add_alt_1_rounded,
                            color: sent
                                ? AppColors.accentStart.withValues(alpha: 0.35)
                                : AppColors.accentStart,
                            buttonKey: const ValueKey('bt-peer-add-friend'),
                            onPressed: sent
                                ? null
                                : () async {
                                    final incoming = incomingRequestId;
                                    if (incoming != null &&
                                        incoming.isNotEmpty) {
                                      try {
                                        await ref
                                            .read(friendsRepositoryProvider)
                                            .acceptRequest(incoming);
                                        await refreshFriendsSnapshot(ref);
                                        if (!hostContext.mounted) return;
                                        showAppSnackBar(
                                          hostContext,
                                          message:
                                              l10n.friendsRequestAccepted,
                                          kind: AppSnackKind.success,
                                        );
                                      } catch (_) {
                                        if (!hostContext.mounted) return;
                                        showAppSnackBar(
                                          hostContext,
                                          message: l10n.commonError,
                                          kind: AppSnackKind.error,
                                        );
                                      }
                                      return;
                                    }
                                    ref
                                        .read(btHubProvider)
                                        .chat
                                        .queueFriend(account);
                                    AlertSfx.playNotify();
                                    if (!hostContext.mounted) return;
                                    showAppSnackBar(
                                      hostContext,
                                      message: l10n.btFriendWhenOnline,
                                      kind: AppSnackKind.info,
                                    );
                                  },
                          ),
                        if (showMessage)
                          _peerIcon(
                            tooltip: l10n.navChats,
                            icon: Icons.chat_bubble_outline_rounded,
                            color: AppColors.accentStart,
                            buttonKey: const ValueKey('bt-peer-open-chat'),
                            onPressed: () {
                              final location = btPeerChatLocation(
                                deviceId: shown.deviceId,
                                messageFrom: messageFrom,
                                messageReturnPath: messageReturnPath,
                              );
                              close();
                              if (!hostContext.mounted) return;
                              hostContext.push(location);
                            },
                          ),
                        _peerIcon(
                          tooltip: l10n.commonClose,
                          icon: Icons.close_rounded,
                          buttonKey: const ValueKey('bt-peer-info-close'),
                          autofocus: true,
                          onPressed: close,
                        ),
                      ],
                    );
                  },
                ),
              ),
            ),
          ),
        ),
      );
    },
  );
  WidgetsBinding.instance.addPostFrameCallback((_) {
    focusFirstVisibleGamepadTarget();
  });
  return future;
}

Widget _peerIcon({
  required String tooltip,
  required IconData icon,
  required VoidCallback? onPressed,
  Key? buttonKey,
  Color? color,
  bool autofocus = false,
}) {
  return GamepadFocusBlock(
    autofocus: autofocus,
    radius: 18,
    onActivate: onPressed,
    child: AppIconButton(
      key: buttonKey,
      tooltip: tooltip,
      visualDensity: VisualDensity.compact,
      padding: const EdgeInsets.all(6),
      constraints: const BoxConstraints(minWidth: 36, minHeight: 36),
      onPressed: onPressed,
      icon: Icon(icon, color: color),
    ),
  );
}