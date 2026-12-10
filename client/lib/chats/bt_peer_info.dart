import 'package:flutter/material.dart';
import 'package:multigames_client/bluetooth/bt_chat.dart';
import 'package:multigames_client/core/gamepad/gamepad_action.dart';
import 'package:multigames_client/core/gamepad/gamepad_focus_block.dart';
import 'package:multigames_client/core/gamepad/gamepad_scope.dart';
import 'package:multigames_client/core/gamepad/gamepad_ui.dart';
import 'package:multigames_client/l10n/l10n.dart';
import 'package:multigames_client/ui/app_theme.dart';
import 'package:multigames_client/ui/avatar_memory_cache.dart';
import 'package:multigames_client/ui/widgets/framed_avatar.dart';
import 'package:multigames_client/ui/widgets/ui_kit.dart';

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
    if (kind == 'file' && value != null && value.trim().isNotEmpty) {
      final memoryImage = AvatarMemoryCache.fromAvatarValue(value);
      avatar = memoryImage != null
          ? CircleAvatar(radius: radius, backgroundImage: memoryImage)
          : _letterAvatar();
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
    if (showNearby && entry.nearby) {
      return Stack(
        clipBehavior: Clip.none,
        children: [
          avatar,
          Positioned(
            right: -1,
            bottom: -1,
            child: Container(
              width: radius * 0.4,
              height: radius * 0.4,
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
    return avatar;
  }

  Widget _letterAvatar() {
    final raw = entry.name.trim();
    final letter = raw.isNotEmpty ? raw.substring(0, 1).toUpperCase() : '?';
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

/// Карточка соседа — как профиль в онлайн-чате, без серверных разделов.
Future<void> showBtPeerInfoDialog({
  required BuildContext context,
  required BtChatEntry entry,
}) {
  final l10n = context.l10n;
  final title = btPeerDisplayTitle(entry.name, l10n);
  final future = showDialog<void>(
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
                margin: EdgeInsets.zero,
                padding: const EdgeInsets.all(14),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    BtPeerAvatar(
                      entry: entry,
                      radius: 22,
                      showNearby: entry.nearby,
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
                            style: const TextStyle(
                              color: AppColors.textPrimary,
                              fontSize: 17,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                          Padding(
                            padding: const EdgeInsets.only(top: 2),
                            child: Text(
                              entry.nearby ? l10n.btNearby : l10n.btAway,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                color: AppColors.textSecondary,
                                fontSize: 13,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    GamepadFocusBlock(
                      autofocus: true,
                      radius: 18,
                      onActivate: close,
                      child: IconButton(
                        key: const ValueKey('bt-peer-info-close'),
                        tooltip: l10n.commonClose,
                        visualDensity: VisualDensity.compact,
                        padding: const EdgeInsets.all(6),
                        constraints: const BoxConstraints(
                          minWidth: 36,
                          minHeight: 36,
                        ),
                        onPressed: close,
                        icon: const Icon(Icons.close_rounded),
                      ),
                    ),
                  ],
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