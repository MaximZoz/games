import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:multigames_client/bluetooth/bt_chat.dart';
import 'package:multigames_client/bluetooth/bt_hub.dart';
import 'package:multigames_client/bluetooth/bt_ids.dart';
import 'package:multigames_client/shop/shop_provider.dart';
import 'package:multigames_client/ui/widgets/game_screen_widgets.dart';
import 'package:multigames_client/bluetooth/bt_profile_sync.dart';
import 'package:multigames_client/bluetooth/bt_providers.dart';
import 'package:multigames_client/chats/bt_offline_avatar.dart';
import 'package:multigames_client/auth/auth_provider.dart';
import 'package:multigames_client/chats/chats_provider.dart';
import 'package:multigames_client/core/gamepad/gamepad_action.dart';
import 'package:multigames_client/core/gamepad/gamepad_focus_block.dart';
import 'package:multigames_client/core/gamepad/gamepad_keyboard.dart';
import 'package:multigames_client/core/gamepad/gamepad_scope.dart';
import 'package:multigames_client/core/gamepad/gamepad_ui.dart';
import 'package:multigames_client/core/presence_provider.dart';
import 'package:multigames_client/friends/friends_provider.dart';
import 'package:multigames_client/friends/friends_repository.dart';
import 'package:multigames_client/games/games_provider.dart';
import 'package:multigames_client/games/head_to_head_section.dart';
import 'package:multigames_client/pets/pets_provider.dart';
import 'package:multigames_client/l10n/display_names.dart';
import 'package:multigames_client/l10n/l10n.dart';
import 'package:multigames_client/profile/profile_gallery_widgets.dart';
import 'package:multigames_client/profile/profile_photos.dart';
import 'package:multigames_client/pets/pet_profile_block.dart';
import 'package:multigames_client/shop/collection_widgets.dart';
import 'package:multigames_client/ui/app_theme.dart';
import 'package:multigames_client/ui/widgets/ui_kit.dart';
import 'package:multigames_client/utils/relative_time.dart';

/// Стандартная карточка пользователя: аватар, о себе, счёт, коллекции,
/// у крестика — «в друзья» (если ещё не друг) и «написать».
Future<void> showUserProfileDialog({
  required BuildContext context,
  required WidgetRef ref,
  required String userId,
  String? displayName,
  String avatarKind = 'letter',
  String? avatarValue,
  String? frameCode,
  String? frameColor,
  int? age,
  String? gender,
  String? about,
  /// Куда вернуться из чата (например путь к игре).
  String? messageReturnPath,
  String messageFrom = 'games',
  /// В комнате чата «написать» не нужно — уже в переписке.
  bool showMessageButton = true,
  bool isSupport = false,
}) async {
  final id = userId.trim();
  if (id.isEmpty || id.startsWith('bot:') || isBtPlayerId(id)) return;

  final hubOpen = ref.read(btHubProvider);
  if (hubOpen.ready) {
    final btDeviceId = hubOpen.chat.deviceIdForAccount(id);
    if (btDeviceId != null && btDeviceId.isNotEmpty) {
      unawaited(requestBtProfileSync(ref, btDeviceId));
    }
  }

  final future = showSeasonalDialog<void>(
    context: context,
    builder: (dialogContext) {
      return GamepadScope(
        exclusive: true,
        onAction: (action) {
          if (action == GamepadAction.cancel) {
            final nav = Navigator.of(dialogContext);
            if (nav.canPop()) nav.pop();
            return true;
          }
          if (action.isScroll) {
            scrollGamepadHorizontalStrip(action, context: dialogContext);
            return true;
          }
          if (action == GamepadAction.confirm || action.isDirection) {
            return handleGamepadUiAction(dialogContext, action);
          }
          return true;
        },
        child: GamepadNavGroup(
          name: 'user-profile-popup',
          exclusive: true,
          child: Dialog(
        insetPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 20),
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
              builder: (context, ref, _) {
                final hub = ref.watch(btHubProvider);
                ref.listen<int>(
                  btHubProvider.select((BtHub h) => h.profileSnapSeq),
                  (prev, next) {
                    if (prev != next) {
                      ref.invalidate(profilePhotosProvider(id));
                      ref.invalidate(peerCollectionsShowcaseProvider(id));
                      ref.invalidate(gameStatsProvider(id));
                      ref.invalidate(headToHeadProvider(id));
                      ref.invalidate(peerPetProvider(id));
                    }
                  },
                );
                BtChatEntry? btPeer;
                if (hub.ready) {
                  final btDeviceId = hub.chat.deviceIdForAccount(id);
                  if (btDeviceId != null) {
                    btPeer = hub.chat.entry(btDeviceId);
                  }
                }

                final friendsSnapshot =
                    ref.watch(friendsSnapshotProvider).valueOrNull;
                final presence =
                    ref.watch(presenceMapProvider).valueOrNull ?? const {};
                final fallbackPresence =
                    ref.watch(profilePresenceProvider(id)).valueOrNull;
                final chatsList =
                    ref.watch(chatsListProvider).valueOrNull ?? const [];

                FriendUserItem? friendUser;
                String? incomingRequestId;
                var isFriend = false;
                var hasOutgoing = false;

                for (final f in friendsSnapshot?.friends ?? const []) {
                  if (f.user.id == id) {
                    friendUser = f.user;
                    isFriend = true;
                    break;
                  }
                }
                if (!isFriend) {
                  for (final r in friendsSnapshot?.incoming ?? const []) {
                    if (r.user.id == id) {
                      friendUser = r.user;
                      incomingRequestId = r.requestId;
                      break;
                    }
                  }
                }
                if (!isFriend && incomingRequestId == null) {
                  for (final r in friendsSnapshot?.outgoing ?? const []) {
                    if (r.user.id == id) {
                      friendUser = r.user;
                      hasOutgoing = true;
                      break;
                    }
                  }
                }
                if (friendUser == null) {
                  for (final chat in chatsList) {
                    if (chat.user.id == id) {
                      friendUser = FriendUserItem(
                        id: chat.user.id,
                        email: '',
                        displayName: chat.user.displayName,
                        avatarKind: chat.user.avatarKind,
                        avatarValue: chat.user.avatarValue,
                        age: chat.user.age,
                        gender: chat.user.gender,
                        about: chat.user.about,
                      );
                      break;
                    }
                    for (final m in chat.members) {
                      if (m.id != id) continue;
                      friendUser = FriendUserItem(
                        id: m.id,
                        email: '',
                        displayName: m.displayName,
                        avatarKind: m.avatarKind,
                        avatarValue: m.avatarValue,
                        age: m.age,
                        gender: m.gender,
                        about: m.about,
                      );
                      break;
                    }
                    if (friendUser != null) break;
                  }
                }

                final btName = btPeer?.name.trim();
                final rawName = (friendUser?.displayName?.trim().isNotEmpty ==
                        true)
                    ? friendUser!.displayName!.trim()
                    : (btName != null && btName.isNotEmpty
                        ? btName
                        : (displayName?.trim().isNotEmpty == true
                            ? displayName!.trim()
                            : ''));
                final supportPeer =
                    isSupport || isSupportDisplayName(rawName);
                final name = supportPeer
                    ? context.l10n.supportTitle
                    : localizeDisplayName(rawName, context.l10n);
                final meUser = ref.watch(authStateProvider).valueOrNull;
                final myId = meUser?.id.trim() ?? '';
                final isSelf = myId.isNotEmpty && myId == id;
                String? nonempty(String? raw) {
                  final trimmed = raw?.trim() ?? '';
                  return trimmed.isEmpty ? null : trimmed;
                }

                final resolvedAge =
                    friendUser?.age ?? age ?? (isSelf ? meUser?.age : null);
                final resolvedGender = nonempty(friendUser?.gender) ??
                    nonempty(gender) ??
                    (isSelf ? nonempty(meUser?.gender) : null);
                final resolvedAbout = nonempty(friendUser?.about) ??
                    nonempty(about) ??
                    (isSelf ? nonempty(meUser?.about) : null);
                final presenceEntry = presence[id] ?? fallbackPresence;
                final statusText = presenceEntry == null
                    ? null
                    : (presenceEntry.online
                        ? context.l10n.commonOnlineCap
                        : formatLastSeen(presenceEntry.lastSeenAt));
                final genderIcon = _genderIcon(resolvedGender);
                final female = _isFemaleGender(resolvedGender);
                // «В друзья» — если ещё не друг и нет исходящей заявки.
                final showAddFriend =
                    !supportPeer && !isSelf && !isFriend && !hasOutgoing;
                // «Написать» — везде, кроме комнаты текущего чата.
                final showMessage = showMessageButton && !isSelf;
                var resolvedFrameCode = friendUser?.frameCode ?? frameCode;
                var resolvedFrameColor = friendUser?.frameColor ?? frameColor;

                var avatarKindResolved = friendUser?.avatarKind ?? avatarKind;
                var avatarValueResolved =
                    friendUser?.avatarValue ?? avatarValue;
                if (btPeer != null) {
                  final avatar = btRicherAvatar(
                    kindA: avatarKindResolved,
                    valueA: avatarValueResolved,
                    kindB: btPeer.avatarKind,
                    valueB: btPeer.avatarValue,
                  );
                  avatarKindResolved = avatar.kind;
                  avatarValueResolved = avatar.value;
                  final fc = btRicherOptionalField(
                    btPeer.frameCode,
                    resolvedFrameCode,
                  );
                  if (fc != null) resolvedFrameCode = fc;
                  final fl = btRicherOptionalField(
                    btPeer.frameColor,
                    resolvedFrameColor,
                  );
                  if (fl != null) resolvedFrameColor = fl;
                }
                final avatarLetter = name.trim().isEmpty
                    ? '?'
                    : name.trim()[0].toUpperCase();
                Future<void> openAvatarGallery() async {
                  if (btPeer != null) {
                    final deviceId = btPeer.deviceId;
                    if (deviceId.isNotEmpty) {
                      await openOfflinePeerPhotos(
                        context: dialogContext,
                        ref: ref,
                        name: name,
                        avatarKind: avatarKindResolved,
                        avatarValue: avatarValueResolved,
                        accountId: id,
                        deviceId: deviceId,
                      );
                      return;
                    }
                  }
                  final count = ref
                          .read(profilePhotosProvider(id))
                          .valueOrNull
                          ?.length ??
                      0;
                  if (!isProfileFileAvatar(
                          avatarKindResolved, avatarValueResolved) &&
                      count <= 0) {
                    return;
                  }
                  await showProfilePhotosGallery(
                    context: dialogContext,
                    userId: id,
                    canManage: isSelf,
                    avatarKind: avatarKindResolved,
                    avatarValue: avatarValueResolved,
                    letter: avatarLetter,
                    photoCount: count,
                  );
                }

                return SingleChildScrollView(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          GamepadFocusBlock(
                            autofocus: true,
                            radius: 24,
                            shape: GamepadHighlightShape.circle,
                            onActivate: openAvatarGallery,
                            child: TappableProfileAvatar(
                            userId: id,
                            canManage: isSelf,
                            avatarKind: avatarKindResolved,
                            avatarValue: avatarValueResolved,
                            letter: avatarLetter,
                            onOpen: btPeer != null
                                ? () => unawaited(openAvatarGallery())
                                : null,
                            child: GamePlayerAvatar(
                              displayName: name,
                              avatarKind: avatarKindResolved,
                              avatarValue: avatarValueResolved,
                              userId: id,
                              frameCode: resolvedFrameCode,
                              frameColor: resolvedFrameColor,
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
                                  name,
                                  style: TextStyle(
                                    color: AppColors.textPrimary,
                                    fontSize: 17,
                                    fontWeight: FontWeight.w700,
                                  ),
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                ),
                                if (statusText != null &&
                                    statusText.isNotEmpty)
                                  Padding(
                                    padding: const EdgeInsets.only(top: 2),
                                    child: Text(
                                      statusText,
                                      style: TextStyle(
                                        color: AppColors.textSecondary,
                                        fontSize: 13,
                                      ),
                                    ),
                                  ),
                              ],
                            ),
                          ),
                          if (showAddFriend)
                            _profileGamepadIconButton(
                              tooltip: incomingRequestId != null
                                  ? context.l10n.commonAccept
                                  : context.l10n.friendsAdd,
                              icon: Icons.person_add_alt_1_rounded,
                              color: AppColors.accentStart,
                              onPressed: () async {
                                try {
                                  final incoming = incomingRequestId;
                                  if (incoming != null &&
                                      incoming.isNotEmpty) {
                                    await ref
                                        .read(friendsRepositoryProvider)
                                        .acceptRequest(incoming);
                                    if (context.mounted) {
                                      showAppSnackBar(
                                        context,
                                        message: context
                                            .l10n.friendsRequestAccepted,
                                        kind: AppSnackKind.success,
                                      );
                                    }
                                  } else {
                                    await ref
                                        .read(friendsRepositoryProvider)
                                        .sendRequest(id);
                                    if (context.mounted) {
                                      showAppSnackBar(
                                        context,
                                        message: context
                                            .l10n.friendsRequestSent,
                                        kind: AppSnackKind.success,
                                      );
                                    }
                                  }
                                  await refreshFriendsSnapshot(ref);
                                } catch (_) {
                                  if (context.mounted) {
                                    showAppSnackBar(
                                      context,
                                      message: context.l10n.commonError,
                                      kind: AppSnackKind.error,
                                    );
                                  }
                                }
                              },
                            ),
                          if (showMessage)
                            _profileGamepadIconButton(
                              tooltip: context.l10n.navChats,
                              icon: Icons.chat_bubble_outline_rounded,
                              color: AppColors.accentStart,
                              onPressed: () async {
                                try {
                                  final chatId = await ref
                                      .read(chatsRepositoryProvider)
                                      .startChat(id);
                                  if (!dialogContext.mounted) return;
                                  GamepadKeyboardController.instance.hide();
                                  Navigator.of(dialogContext).pop();
                                  if (!context.mounted || chatId.isEmpty) {
                                    return;
                                  }
                                  final params = <String, String>{
                                    'name': name,
                                    'from': messageFrom,
                                  };
                                  final ret =
                                      messageReturnPath?.trim() ?? '';
                                  if (ret.isNotEmpty) {
                                    params['game'] = ret;
                                  }
                                  context.push(
                                    Uri(
                                      path: '/chats/$chatId',
                                      queryParameters: params,
                                    ).toString(),
                                  );
                                } catch (_) {
                                  if (context.mounted) {
                                    showAppSnackBar(
                                      context,
                                      message: context.l10n.commonError,
                                      kind: AppSnackKind.error,
                                    );
                                  }
                                }
                              },
                            ),
                          const SizedBox(width: 4),
                          _profileGamepadIconButton(
                            tooltip: context.l10n.commonClose,
                            icon: Icons.close_rounded,
                            onPressed: () =>
                                Navigator.of(dialogContext).pop(),
                          ),
                        ],
                      ),
                      if ((resolvedAge != null && resolvedAge > 0) ||
                          genderIcon != null) ...[
                        const SizedBox(height: 6),
                        Wrap(
                          spacing: 6,
                          runSpacing: 6,
                          children: [
                            if (resolvedAge != null && resolvedAge > 0)
                              _infoPill(
                                text: context.l10n
                                    .profileAgeYears(resolvedAge),
                                minWidth: 72,
                              ),
                            if (genderIcon != null)
                              _infoPill(
                                icon: genderIcon,
                                minWidth: 46,
                                backgroundColor: female
                                    ? const Color(0xFFFCE7F3)
                                    : AppColors.accentSoft,
                                foregroundColor: female
                                    ? const Color(0xFFBE185D)
                                    : AppColors.textPrimary,
                              ),
                          ],
                        ),
                      ],
                      if (resolvedAbout != null &&
                          resolvedAbout.isNotEmpty) ...[
                        const SizedBox(height: 10),
                        Text(
                          context.l10n.commonAboutMe,
                          style: TextStyle(
                            color: AppColors.textPrimary,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        const SizedBox(height: 8),
                        Container(
                          width: double.infinity,
                          padding: const EdgeInsets.symmetric(
                            horizontal: 12,
                            vertical: 8,
                          ),
                          decoration: BoxDecoration(
                            color: AppColors.accentSoft.withValues(alpha: 0.55),
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Text(
                            resolvedAbout,
                            style: TextStyle(
                              color: AppColors.textPrimary,
                              fontSize: 13,
                              height: 1.35,
                            ),
                            maxLines: 4,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                      ],
                      if (btPeer != null &&
                          btPeer.linked &&
                          !hub.hasProfileSnap(btPeer.deviceId))
                        const Padding(
                          padding: EdgeInsets.only(top: 12),
                          child: Center(
                            child: SizedBox(
                              width: 22,
                              height: 22,
                              child: ThemeGradientLoader(),
                            ),
                          ),
                        ),
                      HeadToHeadSection(
                        opponentId: id,
                        opponentName: name,
                      ),
                      PeerCollectionsSection(userId: id),
                      PeerPetSection(userId: id),
                    ],
                  ),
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
  await future;
}

Widget _profileGamepadIconButton({
  required String tooltip,
  required IconData icon,
  required VoidCallback onPressed,
  Color? color,
}) {
  return GamepadFocusBlock(
    radius: 18,
    onActivate: onPressed,
    child: AppIconButton(
      tooltip: tooltip,
      visualDensity: VisualDensity.compact,
      padding: const EdgeInsets.all(6),
      constraints: const BoxConstraints(minWidth: 36, minHeight: 36),
      icon: Icon(icon, color: color),
      onPressed: onPressed,
    ),
  );
}


Widget _infoPill({
  String? text,
  IconData? icon,
  double minWidth = 0,
  Color? backgroundColor,
  Color? foregroundColor,
}) {
  return Container(
    constraints: BoxConstraints(minWidth: minWidth),
    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
    decoration: BoxDecoration(
      color: backgroundColor ?? AppColors.accentSoft,
      borderRadius: BorderRadius.circular(999),
    ),
    child: icon != null
        ? Icon(icon, size: 16, color: foregroundColor ?? AppColors.textPrimary)
        : Text(
            text ?? '',
            textAlign: TextAlign.center,
            style: TextStyle(
              color: foregroundColor ?? AppColors.textPrimary,
              fontSize: 12,
              fontWeight: FontWeight.w600,
            ),
          ),
  );
}

IconData? _genderIcon(String? gender) {
  final g = (gender ?? '').trim().toLowerCase();
  if (g == 'male' || g == 'm' || g == 'муж' || g == 'мужской') {
    return Icons.male_rounded;
  }
  if (g == 'female' || g == 'f' || g == 'жен' || g == 'женский') {
    return Icons.female_rounded;
  }
  return null;
}

bool _isFemaleGender(String? gender) {
  final g = (gender ?? '').trim().toLowerCase();
  return g == 'female' || g == 'f' || g == 'жен' || g == 'женский';
}
