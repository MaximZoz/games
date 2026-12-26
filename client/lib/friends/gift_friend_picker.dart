import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:multigames_client/core/gamepad/gamepad_action.dart';
import 'package:multigames_client/core/gamepad/gamepad_auth.dart';
import 'package:multigames_client/core/gamepad/gamepad_focus_block.dart';
import 'package:multigames_client/core/gamepad/gamepad_keyboard.dart';
import 'package:multigames_client/core/gamepad/gamepad_scope.dart';
import 'package:multigames_client/core/gamepad/gamepad_family.dart';
import 'package:multigames_client/core/gamepad/gamepad_scroll_pager.dart';
import 'package:multigames_client/core/gamepad/gamepad_ui.dart';
import 'package:multigames_client/core/presence_provider.dart';
import 'package:multigames_client/core/presence_repository.dart';
import 'package:multigames_client/core/presence_sort.dart';
import 'package:multigames_client/friends/friends_provider.dart';
import 'package:multigames_client/friends/friends_repository.dart';
import 'package:multigames_client/core/locale_provider.dart';
import 'package:multigames_client/l10n/l10n.dart';
import 'package:multigames_client/ui/app_theme.dart';
import 'package:multigames_client/ui/avatar_memory_cache.dart';
import 'package:multigames_client/ui/widgets/framed_avatar.dart';
import 'package:multigames_client/ui/widgets/gradient_card.dart';
import 'package:multigames_client/ui/widgets/user_profile_dialog.dart';
import 'package:multigames_client/ui/widgets/ui_kit.dart';

/// Диалог выбора друга для подарка.
/// Список как во вкладке «Друзья»: аватар (клик → карточка), статус,
/// «Дружите с», тот же порядок, поиск и подгрузка при скролле.
Future<String?> showGiftFriendPicker(BuildContext context) {
  return showSeasonalDialog<String>(
    context: context,
    builder: (_) => const GiftFriendPickerDialog(),
  );
}

class GiftFriendPickerDialog extends ConsumerStatefulWidget {
  const GiftFriendPickerDialog({super.key});

  @override
  ConsumerState<GiftFriendPickerDialog> createState() =>
      _GiftFriendPickerDialogState();
}

class _GiftFriendPickerDialogState
    extends ConsumerState<GiftFriendPickerDialog> {
  static const int _pageSize = 10;
  static const List<IconData> _presetAvatarIcons = [
    Icons.face_rounded,
    Icons.face_2_rounded,
    Icons.face_3_rounded,
    Icons.face_4_rounded,
    Icons.face_5_rounded,
    Icons.face_6_rounded,
    Icons.man_rounded,
    Icons.woman_rounded,
  ];

  final TextEditingController _searchController = TextEditingController();
  final FocusNode _searchFocus = FocusNode();
  int _visibleCount = _pageSize;

  @override
  void initState() {
    super.initState();
    _searchController.addListener(_onSearchChanged);
  }

  @override
  void dispose() {
    _searchController.removeListener(_onSearchChanged);
    _searchController.dispose();
    _searchFocus.dispose();
    super.dispose();
  }

  void _onSearchChanged() {
    setState(() => _visibleCount = _pageSize);
  }

  void _maybeLoadMore(double extentAfter) {
    if (extentAfter > 120) return;
    final total = _filteredSorted().length;
    if (_visibleCount >= total) return;
    setState(() {
      _visibleCount = (_visibleCount + _pageSize).clamp(0, total);
    });
  }

  void _pick(String userId) {
    dismissGamepadKeyboard();
    Navigator.of(context).pop(userId);
  }

  void _close() {
    dismissGamepadKeyboard();
    Navigator.of(context).pop();
  }

  String _displayName(FriendUserItem user) {
    final name = user.displayName?.trim();
    if (name != null && name.isNotEmpty) return name;
    return LocaleService.l10n.commonUser;
  }

  bool _matchesSearch(FriendUserItem user, String query) {
    if (query.isEmpty) return true;
    final q = query.trim().toLowerCase();
    return _displayName(user).toLowerCase().contains(q);
  }

  String _formatDateTime(String raw) {
    final dt = DateTime.tryParse(raw);
    if (dt == null) return raw;
    final local = dt.toLocal();
    String two(int n) => n.toString().padLeft(2, '0');
    return '${two(local.day)}.${two(local.month)}.${local.year} '
        '${two(local.hour)}:${two(local.minute)}';
  }

  List<FriendItem> _filteredSorted() {
    final friends =
        ref.read(friendsSnapshotProvider).valueOrNull?.friends ?? const [];
    final presence = ref.read(presenceMapProvider).valueOrNull ??
        const <String, PresenceEntry>{};
    final query = _searchController.text.trim();
    final list = friends.where((f) => _matchesSearch(f.user, query)).toList();
    sortByPresenceOnlineFirst(list, (f) => f.user.id, presence);
    return list;
  }

  Future<void> _showUserInfo(
    FriendUserItem user,
    PresenceEntry? presence,
  ) async {
    await showUserProfileDialog(
      context: context,
      ref: ref,
      userId: user.id,
      displayName: _displayName(user),
      avatarKind: user.avatarKind,
      avatarValue: user.avatarValue,
      frameCode: user.frameCode,
      frameColor: user.frameColor,
      age: user.age,
      gender: user.gender,
      about: user.about,
      messageFrom: 'friends',
    );
  }

  Widget _buildAvatar(
    FriendUserItem user, {
    bool? isOnline,
    VoidCallback? onTap,
  }) {
    Widget avatar;
    if (user.avatarKind == 'file' &&
        user.avatarValue != null &&
        user.avatarValue!.isNotEmpty) {
      final memoryImage = AvatarMemoryCache.fromAvatarValue(user.avatarValue);
      if (memoryImage != null) {
        avatar = CircleAvatar(
          radius: 20,
          backgroundImage: memoryImage,
        );
      } else {
        avatar = _letterAvatar(user);
      }
    } else if (user.avatarKind == 'preset' && user.avatarValue != null) {
      final index = int.tryParse(user.avatarValue!);
      if (index != null && index >= 0 && index < _presetAvatarIcons.length) {
        avatar = CircleAvatar(
          radius: 20,
          backgroundColor: AppColors.accentSoft,
          child: Icon(_presetAvatarIcons[index], color: AppColors.accentStart),
        );
      } else {
        avatar = _letterAvatar(user);
      }
    } else {
      avatar = _letterAvatar(user);
    }
    avatar = FramedAvatar(
      size: 40,
      borderWidth: 2.8,
      frameCode: user.frameCode,
      frameColor: user.frameColor,
      child: avatar,
    );
    if (isOnline == true) {
      avatar = Stack(
        clipBehavior: Clip.none,
        children: [
          avatar,
          Positioned(
            right: -1,
            bottom: -1,
            child: Container(
              width: 8,
              height: 8,
              decoration: BoxDecoration(
                color: const Color(0xFF4CAF50),
                shape: BoxShape.circle,
                border: Border.all(color: AppColors.surfaceCard, width: 1),
              ),
            ),
          ),
        ],
      );
    }
    if (onTap == null) return avatar;
    return Tooltip(
      message: LocaleService.l10n.userInfoTitle,
      child: MouseRegion(
        cursor: SystemMouseCursors.click,
        child: AppMagnifySurface(
          fillColor: Colors.transparent,
          child: GestureDetector(
            onTap: onTap,
            behavior: HitTestBehavior.opaque,
            child: avatar,
          ),
        ),
      ),
    );
  }

  Widget _letterAvatar(FriendUserItem user) {
    final first = _displayName(user).trim();
    final letter = first.isEmpty ? '?' : first.substring(0, 1).toUpperCase();
    return CircleAvatar(
      radius: 20,
      backgroundColor: AppColors.accentSoft,
      child: Text(
        letter,
        style: TextStyle(
          color: AppColors.textPrimary,
          fontWeight: FontWeight.w700,
        ),
      ),
    );
  }

  Widget _friendTile(FriendItem item, PresenceEntry? presence) {
    final statusText = presence == null ? null : formatPresenceStatus(presence);
    return GradientCard(
      margin: EdgeInsets.zero,
      padding: const EdgeInsets.all(14),
      animate: false,
      child: GamepadNavGroup(
        name: 'gift-friend-${item.user.id}',
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            Row(
              children: [
                GamepadFocusBlock(
                  radius: 22,
                  shape: GamepadHighlightShape.circle,
                  onActivate: () => _showUserInfo(item.user, presence),
                  child: _buildAvatar(
                    item.user,
                    isOnline: presence?.online,
                    onTap: () => _showUserInfo(item.user, presence),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        _displayName(item.user),
                        style: TextStyle(
                          fontWeight: FontWeight.w700,
                          color: AppColors.textPrimary,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                      if (statusText != null && statusText.isNotEmpty)
                        Padding(
                          padding: const EdgeInsets.only(top: 2),
                          child: Text(
                            statusText,
                            style: TextStyle(
                              color: AppColors.textSecondary,
                              fontSize: 12,
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                    ],
                  ),
                ),
                GamepadFocusBlock(
                  radius: 20,
                  shape: GamepadHighlightShape.circle,
                  onActivate: () => _pick(item.user.id),
                  child: AppIconButton(
                    tooltip: LocaleService.l10n.inventoryGift,
                    onPressed: () => _pick(item.user.id),
                    icon: Icon(
                      Icons.card_giftcard_rounded,
                      color: AppColors.accentStart,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 10),
            Text(
              LocaleService.l10n.friendsSince(_formatDateTime(item.createdAt)),
              style: TextStyle(
                color: AppColors.textSecondary,
                fontSize: 12,
              ),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    ref.watch(friendsSnapshotProvider);
    ref.watch(presenceMapProvider);
    final presence = ref.watch(presenceMapProvider).valueOrNull ??
        const <String, PresenceEntry>{};
    final items = _filteredSorted();
    final visibleCount =
        _visibleCount > items.length ? items.length : _visibleCount;
    final visible = items.take(visibleCount).toList();
    final hasMore = visibleCount < items.length;

    return GamepadScope(
      exclusive: true,
      onAction: (action) {
        if (action == GamepadAction.cancel) {
          if (GamepadKeyboardController.instance.visible) {
            dismissGamepadKeyboard();
            return true;
          }
          _close();
          return true;
        }
        if (action.isScroll) {
          return scrollGamepadByPage(
            action == GamepadAction.scrollUp ||
                    action == GamepadAction.scrollLeft
                ? -1
                : 1,
            context: context,
          );
        }
        return handleGamepadUiAction(context, action);
      },
      child: Dialog(
        insetPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 24),
        backgroundColor: Colors.transparent,
        child: ConstrainedBox(
          constraints: BoxConstraints(
            maxWidth: 420,
            maxHeight: MediaQuery.sizeOf(context).height * 0.78,
          ),
          child: GradientCard(
            animate: false,
            opaque: true,
            margin: EdgeInsets.zero,
            padding: const EdgeInsets.fromLTRB(14, 10, 14, 14),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        context.l10n.giftFriendTitle,
                        style: TextStyle(
                          color: AppColors.textPrimary,
                          fontSize: 18,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                    GamepadFocusBlock(
                      radius: 20,
                      shape: GamepadHighlightShape.circle,
                      includeInEdgeFocus: false,
                      onActivate: _close,
                      child: AppIconButton(
                        tooltip: context.l10n.commonClose,
                        onPressed: _close,
                        icon: const Icon(Icons.close_rounded),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 4),
                GamepadFieldBlock(
                  inputFocus: _searchFocus,
                  child: TextField(
                    controller: _searchController,
                    focusNode: _searchFocus,
                    readOnly: gamepadConnected(),
                    showCursor: true,
                    autofillHints: null,
                    enableSuggestions: false,
                    autocorrect: false,
                    textInputAction: TextInputAction.search,
                    decoration: InputDecoration(
                      hintText: context.l10n.friendsSearchHint,
                      prefixIcon: const Icon(Icons.search_rounded),
                      suffixIcon: _searchController.text.isEmpty
                          ? null
                          : AppIconButton(
                              tooltip: context.l10n.commonClear,
                              onPressed: () {
                                _searchController.clear();
                              },
                              icon: const Icon(Icons.close_rounded, size: 18),
                            ),
                      isDense: true,
                    ),
                  ),
                ),
                const SizedBox(height: 12),
                Expanded(
                  child: visible.isEmpty
                      ? Center(
                          child: Text(
                            context.l10n.chatsFriendsNotFound,
                            style:
                                TextStyle(color: AppColors.textSecondary),
                          ),
                        )
                      : GamepadScrollPager(
                          builder: (context, controller) {
                            return NotificationListener<ScrollNotification>(
                              onNotification: (n) {
                                _maybeLoadMore(n.metrics.extentAfter);
                                return false;
                              },
                              child: ListView.separated(
                                controller: controller,
                                itemCount: visible.length + (hasMore ? 1 : 0),
                                separatorBuilder: (_, __) =>
                                    const SizedBox(height: 10),
                                itemBuilder: (context, index) {
                                  if (index >= visible.length) {
                                    return const Padding(
                                      padding:
                                          EdgeInsets.symmetric(vertical: 12),
                                      child: Center(
                                        child: SizedBox(
                                          width: 22,
                                          height: 22,
                                          child: CircularProgressIndicator(
                                            strokeWidth: 2,
                                          ),
                                        ),
                                      ),
                                    );
                                  }
                                  final item = visible[index];
                                  return _friendTile(
                                    item,
                                    presence[item.user.id],
                                  );
                                },
                              ),
                            );
                          },
                        ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
