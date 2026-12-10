import 'dart:async';
import 'dart:convert';
import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_slidable/flutter_slidable.dart';
import 'package:go_router/go_router.dart';
import 'package:image_picker/image_picker.dart';
import 'package:multigames_client/auth/auth_provider.dart';
import 'package:multigames_client/bluetooth/bt_chat.dart';
import 'package:multigames_client/bluetooth/bt_hub.dart';
import 'package:multigames_client/bluetooth/bt_providers.dart';
import 'package:multigames_client/chats/chat_image_pick.dart';
import 'package:multigames_client/chats/chat_image_widgets.dart';
import 'package:multigames_client/core/gamepad/gamepad_confirm_dialog.dart';
import 'package:multigames_client/core/locale_provider.dart';
import 'package:multigames_client/core/offline_disk_cache.dart';
import 'package:multigames_client/l10n/l10n.dart';
import 'package:multigames_client/shop/animated_emoji_util.dart';
import 'package:multigames_client/shop/flag_emojis.dart';
import 'package:multigames_client/shop/shop_provider.dart';
import 'package:multigames_client/shop/shop_repository.dart';
import 'package:multigames_client/ui/app_theme.dart';
import 'package:multigames_client/ui/keyboard_inset.dart';
import 'package:multigames_client/ui/mobile_toolbar_provider.dart';
import 'package:multigames_client/ui/responsive.dart';
import 'package:multigames_client/ui/widgets/game_screen_widgets.dart';
import 'package:multigames_client/ui/widgets/message_status_ticks.dart';
import 'package:multigames_client/ui/widgets/ui_kit.dart';
import 'package:multigames_client/widgets/bt_status_panel.dart';
import 'package:multigames_game_kit/theme/game_palette.dart';

const Color _btComposerIconPurple = Color(0xFF8B5CF6);

/// «Сообщения» в офлайн режиме: люди рядом и переписка с ними по Bluetooth.
/// На телефоне — список или диалог, на широком экране — оба рядом.
class BtChatsScreen extends ConsumerWidget {
  const BtChatsScreen({super.key, this.deviceId, this.gameReturnPath});

  /// Открытый диалог; null — список.
  final String? deviceId;

  /// Переписку открыли из партии: «назад» возвращает за стол.
  final String? gameReturnPath;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final hub = ref.watch(btHubProvider);
    final peer = deviceId;
    final Widget body;
    if (!hub.ready) {
      body = const Center(
        child: CircularProgressIndicator(
          strokeWidth: 2,
          color: AppColors.accentStart,
        ),
      );
    } else if (isWide(context)) {
      // Как онлайн-чаты: список слева на цветной панели, диалог справа.
      final panelColor = AppColors.accentSoft.withValues(alpha: 0.6);
      body = Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          ColoredBox(
            color: panelColor,
            child: SizedBox(
              width: 360,
              child: _BtChatList(hub: hub, selected: peer),
            ),
          ),
          ColoredBox(
            color: panelColor,
            child: const SizedBox(width: 2),
          ),
          Expanded(
            child: peer == null
                ? const _SelectChatHint()
                : _BtChatRoom(
                    key: ValueKey('bt-room-$peer'),
                    hub: hub,
                    deviceId: peer,
                    backPath: gameReturnPath,
                  ),
          ),
        ],
      );
    } else if (peer != null) {
      body = _BtChatRoom(
        key: ValueKey('bt-room-$peer'),
        hub: hub,
        deviceId: peer,
        backPath: gameReturnPath ?? '/chats',
      );
    } else {
      body = _BtChatList(hub: hub, selected: null);
    }
    return Scaffold(
      backgroundColor: Colors.transparent,
      // На телефоне клавиатуру уже вычла оболочка — второй раз нельзя.
      resizeToAvoidBottomInset: !KeyboardInsetScope.handledOf(context),
      body: SafeArea(child: body),
    );
  }
}

class _SelectChatHint extends StatelessWidget {
  const _SelectChatHint();

  @override
  Widget build(BuildContext context) {
    return Container(
      color: AppColors.surfaceUnified.withValues(alpha: 0.5),
      child: Center(
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.lg),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                padding: const EdgeInsets.all(24),
                decoration: BoxDecoration(
                  color: AppColors.accentSoft.withValues(alpha: 0.5),
                  shape: BoxShape.circle,
                  border: Border.all(
                    color: AppColors.accentStart.withValues(alpha: 0.3),
                    width: 2,
                  ),
                ),
                child: Icon(
                  Icons.chat_bubble_outline_rounded,
                  size: 64,
                  color: AppColors.accentStart.withValues(alpha: 0.7),
                ),
              ),
              const SizedBox(height: 24),
              Text(
                context.l10n.chatsSelectChat,
                textAlign: TextAlign.center,
                style: Theme.of(context).textTheme.titleLarge?.copyWith(
                      color: AppColors.textPrimary,
                      fontWeight: FontWeight.w600,
                    ),
              ),
              const SizedBox(height: 8),
              Text(
                context.l10n.chatsSelectHint,
                textAlign: TextAlign.center,
                style: TextStyle(
                  color: AppColors.textSecondary.withValues(alpha: 0.9),
                  fontSize: 14,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

Future<bool> _btConfirmAction({
  required BuildContext context,
  required String title,
  required String description,
  required String confirmText,
}) {
  // cancelLabel сразу: иначе диалог тянет l10n с context комнаты
  // после context.go и падает на deactivated ancestor.
  final cancelLabel = context.l10n.commonCancel;
  return showGamepadChoiceDialog(
    context: context,
    title: title,
    message: description,
    confirmLabel: confirmText,
    cancelLabel: cancelLabel,
  );
}

/// Кнопки свайпа как в онлайн-списке: иконка в рамке, без подписи.
Widget _btSlidableActionIcon({
  required IconData icon,
  required Color iconColor,
}) {
  return Container(
    width: 44,
    height: 44,
    padding: const EdgeInsets.all(2),
    decoration: BoxDecoration(
      border: Border.all(color: AppColors.buttonBorder),
      borderRadius: BorderRadius.circular(12),
    ),
    child: DecoratedBox(
      decoration: BoxDecoration(
        color: AppColors.surfaceCard,
        borderRadius: BorderRadius.circular(10),
      ),
      child: Center(
        child: Icon(icon, color: iconColor, size: 22),
      ),
    ),
  );
}

String _two(int value) => value < 10 ? '0$value' : '$value';

String _clock(DateTime at) => '${_two(at.hour)}:${_two(at.minute)}';

String _btFormatDateTime(DateTime at) {
  final local = at.toLocal();
  return '${_two(local.day)}.${_two(local.month)}.${local.year} '
      '${_two(local.hour)}:${_two(local.minute)}';
}

/// Сегодня — время, раньше — дата.
String _shortStamp(DateTime at, DateTime now) {
  final sameDay =
      at.year == now.year && at.month == now.month && at.day == now.day;
  return sameDay ? _clock(at) : '${_two(at.day)}.${_two(at.month)}';
}

class _BtChatList extends ConsumerStatefulWidget {
  const _BtChatList({required this.hub, required this.selected});

  final BtHub hub;
  final String? selected;

  @override
  ConsumerState<_BtChatList> createState() => _BtChatListState();
}

class _BtChatListState extends ConsumerState<_BtChatList> {
  @override
  void initState() {
    super.initState();
    // Кнопки тулбара остались от серверных чатов — здесь они не работают.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      ref.read(mobileToolbarLeadingProvider.notifier).state = null;
    });
  }

  @override
  Widget build(BuildContext context) {
    final hub = widget.hub;
    final l10n = context.l10n;
    final phase = hub.phase;
    final entries = hub.chat.entries;
    final blocked = hub.chat.blockedPeers;
    final on = phase == BtHubPhase.on;
    final nearby = entries.where((e) => e.nearby).length;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(
            AppSpacing.md,
            AppSpacing.sm,
            AppSpacing.sm,
            AppSpacing.sm,
          ),
          child: Row(
            children: [
              Icon(
                on
                    ? Icons.bluetooth_searching_rounded
                    : Icons.bluetooth_disabled_rounded,
                color: on ? AppColors.accentStart : AppColors.textSecondary,
              ),
              const SizedBox(width: AppSpacing.sm),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      l10n.btEnableTitle,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w800,
                        color: AppColors.textPrimary,
                      ),
                    ),
                    if (on)
                      Text(
                        nearby == 0
                            ? l10n.btSearching
                            : '${l10n.btNearby}: $nearby',
                        key: const ValueKey('bt-list-status'),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontSize: 12,
                          color: AppColors.textSecondary,
                        ),
                      ),
                  ],
                ),
              ),
              if (blocked.isNotEmpty)
                IconButton(
                  key: const ValueKey('bt-blocked-open'),
                  tooltip: l10n.chatsBlockedUsers,
                  onPressed: () => unawaited(_openBlockedPeers()),
                  icon: const Icon(
                    Icons.block_rounded,
                    color: AppColors.textPrimary,
                  ),
                ),
              Tooltip(
                message: hub.wanted ? l10n.btDisable : l10n.btEnable,
                child: Switch(
                  key: const ValueKey('bt-switch'),
                  value: hub.wanted,
                  activeTrackColor: AppColors.accentStart,
                  onChanged: (value) =>
                      unawaited(value ? hub.enable() : hub.disable()),
                ),
              ),
            ],
          ),
        ),
        const Divider(height: 1, color: AppColors.buttonBorder),
        Expanded(
          child: SlidableAutoCloseBehavior(
            child: ListView(
              padding: const EdgeInsets.symmetric(vertical: AppSpacing.sm),
              children: [
                if (!on) BtStatusPanel(compact: entries.isNotEmpty),
                if (on && entries.isEmpty) const _SearchingHint(),
                for (final entry in entries)
                  _BtChatTile(
                    entry: entry,
                    selected: entry.deviceId == widget.selected,
                    onTap: () => context.go(btChatPath(entry.deviceId)),
                    onClear: () => unawaited(_clearThread(entry)),
                    onBlock: () => unawaited(_blockPeer(entry)),
                  ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Future<void> _clearThread(BtChatEntry entry) async {
    final l10n = context.l10n;
    final ok = await _btConfirmAction(
      context: context,
      title: l10n.chatsClearTitle,
      description: l10n.chatsClearDesc,
      confirmText: l10n.chatsClearConfirm,
    );
    if (!ok || !mounted) return;
    widget.hub.chat.deleteThread(entry.deviceId);
    if (widget.selected == entry.deviceId) {
      context.go('/chats');
    }
  }

  Future<void> _blockPeer(BtChatEntry entry) async {
    final l10n = context.l10n;
    final ok = await _btConfirmAction(
      context: context,
      title: l10n.chatsBlockTitle,
      description: l10n.chatsBlockDesc,
      confirmText: l10n.chatsBlockConfirm,
    );
    if (!ok || !mounted) return;
    widget.hub.chat.block(entry.deviceId);
    if (widget.selected == entry.deviceId) {
      context.go('/chats');
    }
  }

  Future<void> _openBlockedPeers() async {
    final wide = isWide(context);
    if (wide) {
      await showDialog<void>(
        context: context,
        builder: (dialogContext) {
          return Dialog(
            alignment: Alignment.center,
            backgroundColor: Colors.transparent,
            insetPadding: const EdgeInsets.symmetric(horizontal: 24),
            child: ConstrainedBox(
              constraints: BoxConstraints(
                maxWidth: 420,
                maxHeight: MediaQuery.sizeOf(dialogContext).height * 0.85,
              ),
              child: _BtBlockedPeersSheet(hub: widget.hub),
            ),
          );
        },
      );
      return;
    }
    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (sheetContext) {
        return SafeArea(
          child: Padding(
            padding: EdgeInsets.only(
              left: 12,
              right: 12,
              bottom: MediaQuery.viewInsetsOf(context).bottom + 10,
            ),
            child: ConstrainedBox(
              constraints: BoxConstraints(
                maxHeight: MediaQuery.sizeOf(sheetContext).height * 0.85,
              ),
              child: _BtBlockedPeersSheet(hub: widget.hub),
            ),
          ),
        );
      },
    );
  }
}

class _BtBlockedPeersSheet extends StatelessWidget {
  const _BtBlockedPeersSheet({required this.hub});

  final BtHub hub;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final maxListHeight = MediaQuery.sizeOf(context).height * 0.5;
    return ListenableBuilder(
      listenable: hub.chat,
      builder: (context, _) {
        final blocked = hub.chat.blockedPeers;
        return GradientCard(
          animate: false,
          margin: EdgeInsets.zero,
          padding: const EdgeInsets.all(12),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                l10n.chatsBlockedUsers,
                style: const TextStyle(
                  color: AppColors.textPrimary,
                  fontSize: 22,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 12),
              ConstrainedBox(
                constraints: BoxConstraints(
                  maxHeight: maxListHeight.clamp(160.0, 420.0),
                ),
                child: blocked.isEmpty
                    ? Center(
                        child: Padding(
                          padding: const EdgeInsets.symmetric(vertical: 48),
                          child: Text(
                            l10n.chatsBlockedEmpty,
                            style: const TextStyle(
                              color: AppColors.textSecondary,
                            ),
                          ),
                        ),
                      )
                    : ListView.separated(
                        shrinkWrap: true,
                        itemCount: blocked.length,
                        separatorBuilder: (_, __) => const SizedBox(height: 8),
                        itemBuilder: (context, index) {
                          final peer = blocked[index];
                          return Container(
                            key: ValueKey('bt-blocked-${peer.deviceId}'),
                            padding: const EdgeInsets.symmetric(
                              horizontal: 8,
                              vertical: 8,
                            ),
                            decoration: BoxDecoration(
                              borderRadius: BorderRadius.circular(12),
                              border: Border.all(
                                color: Colors.black.withValues(alpha: 0.08),
                              ),
                            ),
                            child: Row(
                              children: [
                                GamePlayerAvatar(
                                  displayName: peer.name,
                                  avatarKind: peer.avatarKind,
                                  avatarValue: peer.avatarValue,
                                  compact: true,
                                ),
                                const SizedBox(width: 10),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      Text(
                                        peer.name.isEmpty
                                            ? peer.deviceId
                                            : peer.name,
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                        style: const TextStyle(
                                          color: AppColors.textPrimary,
                                          fontSize: 15,
                                          fontWeight: FontWeight.w600,
                                        ),
                                      ),
                                      if (peer.blockedAt
                                              .millisecondsSinceEpoch >
                                          0)
                                        Text(
                                          l10n.chatsBlockedAt(
                                            _btFormatDateTime(peer.blockedAt),
                                          ),
                                          style: const TextStyle(
                                            color: AppColors.textSecondary,
                                            fontSize: 12,
                                          ),
                                        ),
                                    ],
                                  ),
                                ),
                                TextButton(
                                  key: ValueKey(
                                    'bt-unblock-${peer.deviceId}',
                                  ),
                                  onPressed: () =>
                                      hub.chat.unblock(peer.deviceId),
                                  child: Text(l10n.chatsUnblock),
                                ),
                              ],
                            ),
                          );
                        },
                      ),
              ),
            ],
          ),
        );
      },
    );
  }
}

String _btPreviewText(BtChatMessage? last, AppLocalizations l10n) {
  if (last == null) return '';
  if (last.hasImage) {
    final body = last.text.trim();
    if (body.isEmpty || body == '📷') return l10n.photo;
    if (isAnimatedEmojiMessage(body)) {
      return '${l10n.photo}: ${formatChatMessagePreview(body)}';
    }
    return l10n.photoWithText(formatChatMessagePreview(body));
  }
  return formatChatMessagePreview(last.text).replaceAll('\n', ' ');
}

class _SearchingHint extends StatelessWidget {
  const _SearchingHint();

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return Padding(
      padding: const EdgeInsets.all(AppSpacing.lg),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 84,
            height: 84,
            decoration: BoxDecoration(
              color: AppColors.accentSoft,
              shape: BoxShape.circle,
              border: Border.all(
                color: AppColors.accentStart.withValues(alpha: 0.3),
                width: 2,
              ),
            ),
            child: const Icon(
              Icons.radar_rounded,
              size: 40,
              color: AppColors.accentStart,
            ),
          ),
          const SizedBox(height: AppSpacing.md),
          Text(
            l10n.btSearching,
            textAlign: TextAlign.center,
            style: const TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w700,
              color: AppColors.textPrimary,
            ),
          ),
          const SizedBox(height: AppSpacing.sm),
          ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 360),
            child: Text(
              l10n.btSearchingHint,
              textAlign: TextAlign.center,
              style: const TextStyle(
                fontSize: 14,
                height: 1.35,
                color: AppColors.textSecondary,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Аватар соседа с отметкой «рядом».
class _BtAvatar extends StatelessWidget {
  const _BtAvatar({required this.entry});

  final BtChatEntry entry;

  @override
  Widget build(BuildContext context) {
    return Stack(
      clipBehavior: Clip.none,
      children: [
        GamePlayerAvatar(
          displayName: entry.name,
          avatarKind: entry.avatarKind,
          avatarValue: entry.avatarValue,
          compact: true,
        ),
        if (entry.nearby)
          Positioned(
            right: -1,
            bottom: -1,
            child: Container(
              width: 12,
              height: 12,
              decoration: BoxDecoration(
                color: GamePalette.goDeep,
                shape: BoxShape.circle,
                border: Border.all(color: AppColors.surfaceCard, width: 2),
              ),
            ),
          ),
      ],
    );
  }
}

class _BtChatTile extends StatelessWidget {
  const _BtChatTile({
    required this.entry,
    required this.selected,
    required this.onTap,
    required this.onClear,
    required this.onBlock,
  });

  final BtChatEntry entry;
  final bool selected;
  final VoidCallback onTap;
  final VoidCallback onClear;
  final VoidCallback onBlock;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final last = entry.last;
    final preview = last == null
        ? (entry.nearby ? l10n.btNearby : l10n.btAway)
        : _btPreviewText(last, l10n);
    final tile = Padding(
      padding: const EdgeInsets.symmetric(horizontal: 10),
      child: GradientCard(
        margin: EdgeInsets.zero,
        animate: false,
        child: Material(
          color: selected ? AppColors.accentSoft : Colors.transparent,
          borderRadius: BorderRadius.circular(AppRadius.card),
          child: InkWell(
            key: ValueKey('bt-chat-${entry.deviceId}'),
            onTap: onTap,
            borderRadius: BorderRadius.circular(AppRadius.card),
            child: Row(
              children: [
                _BtAvatar(entry: entry),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        entry.name,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.w700,
                          color: AppColors.textPrimary,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Row(
                        children: [
                          if (last != null && last.mine) ...[
                            _BtTicks(state: last.state, size: 14),
                            const SizedBox(width: 4),
                          ],
                          Expanded(
                            child: Text(
                              preview,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                fontSize: 13,
                                color: AppColors.textSecondary
                                    .withValues(alpha: 0.85),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: AppSpacing.sm),
                Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    if (last != null)
                      Text(
                        _shortStamp(last.at, DateTime.now()),
                        style: TextStyle(
                          fontSize: 11,
                          color:
                              AppColors.textSecondary.withValues(alpha: 0.7),
                        ),
                      ),
                    if (entry.unread > 0) ...[
                      const SizedBox(height: 4),
                      Container(
                        key: ValueKey('bt-unread-${entry.deviceId}'),
                        padding: const EdgeInsets.symmetric(
                          horizontal: 7,
                          vertical: 2,
                        ),
                        decoration: BoxDecoration(
                          color: AppColors.accentStart,
                          borderRadius: BorderRadius.circular(999),
                        ),
                        child: Text(
                          entry.unread > 99 ? '99+' : '${entry.unread}',
                          style: const TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.w800,
                            color: AppColors.surfaceCard,
                          ),
                        ),
                      ),
                    ],
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );

    return Padding(
      padding: const EdgeInsets.only(top: 10),
      child: Slidable(
        key: ValueKey('bt-slide-${entry.deviceId}'),
        endActionPane: ActionPane(
          motion: const DrawerMotion(),
          extentRatio: 0.40,
          children: [
            CustomSlidableAction(
              onPressed: (_) => onClear(),
              backgroundColor: Colors.transparent,
              padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 8),
              child: _btSlidableActionIcon(
                icon: Icons.delete_sweep_rounded,
                iconColor: const Color(0xFF1E88E5),
              ),
            ),
            CustomSlidableAction(
              onPressed: (_) => onBlock(),
              backgroundColor: Colors.transparent,
              padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 8),
              child: _btSlidableActionIcon(
                icon: Icons.block_rounded,
                iconColor: const Color(0xFFD32F2F),
              ),
            ),
          ],
        ),
        child: tile,
      ),
    );
  }
}

/// Галочки доставки. Часы — сообщение ждёт, пока сосед появится рядом.
class _BtTicks extends StatelessWidget {
  const _BtTicks({required this.state, this.size = 14});

  final BtChatState state;
  final double size;

  @override
  Widget build(BuildContext context) {
    if (state == BtChatState.waiting) {
      return Icon(
        Icons.schedule_rounded,
        size: size,
        color: AppColors.textSecondary.withValues(alpha: 0.65),
      );
    }
    return MessageStatusTicks(
      deliveredAt: state == BtChatState.sent ? null : 'delivered',
      readAt: state == BtChatState.read ? 'read' : null,
      size: size,
    );
  }
}

enum _BtRoomAction { clearChat, blockUser }

class _BtPendingImage {
  const _BtPendingImage.loading(this.id) : image = null;
  const _BtPendingImage.ready(this.id, this.image);

  final String id;
  final PickedChatImage? image;

  bool get isLoading => image == null;
}

class _BtChatRoom extends ConsumerStatefulWidget {
  const _BtChatRoom({
    super.key,
    required this.hub,
    required this.deviceId,
    required this.backPath,
  });

  final BtHub hub;
  final String deviceId;

  /// Куда ведёт «назад»; null — кнопки нет (список открыт рядом).
  final String? backPath;

  @override
  ConsumerState<_BtChatRoom> createState() => _BtChatRoomState();
}

class _BtChatRoomState extends ConsumerState<_BtChatRoom> {
  final TextEditingController _input = TextEditingController();
  final FocusNode _focus = FocusNode();
  late final BtChatController _chat = widget.hub.chat;
  final List<_BtPendingImage> _pending = [];
  int _pendingSeq = 0;
  bool _sending = false;

  @override
  void initState() {
    super.initState();
    // open() снимает непрочитанные и оповещает слушателей — во время
    // построения дерева этого делать нельзя.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) _chat.open(widget.deviceId);
    });
    _input.addListener(_onInput);
  }

  void _onInput() => setState(() {});

  @override
  void dispose() {
    _chat.close(widget.deviceId);
    _input.dispose();
    _focus.dispose();
    super.dispose();
  }

  bool get _canSend {
    if (_sending) return false;
    if (_pending.any((e) => e.isLoading)) return false;
    if (_pending.any((e) => e.image != null)) return true;
    return _input.text.trim().isNotEmpty;
  }

  Future<void> _send() async {
    if (!_canSend) return;
    final text = _input.text;
    final images = [
      for (final e in _pending)
        if (e.image != null) e.image!,
    ];
    setState(() => _sending = true);
    try {
      var sentAny = false;
      if (images.isEmpty) {
        sentAny = _chat.send(widget.deviceId, text);
      } else {
        // Как в онлайне: одно фото на сообщение, текст — к первому.
        for (var i = 0; i < images.length; i++) {
          final img = images[i];
          final body = i == 0 ? text : '';
          if (_chat.send(
            widget.deviceId,
            body,
            imageBase64: img.base64,
            imageMime: img.mime,
          )) {
            sentAny = true;
          }
        }
      }
      if (!mounted) return;
      if (!sentAny) {
        showAppSnackBar(
          context,
          message: context.l10n.chatSendFailed,
          kind: AppSnackKind.error,
        );
        return;
      }
      setState(() {
        _input.clear();
        _pending.clear();
      });
      _focus.requestFocus();
    } finally {
      if (mounted) setState(() => _sending = false);
    }
  }

  Future<void> _sendEmoji(InventoryItem item) async {
    final name = item.animatedName;
    if (name == null || name.isEmpty || _sending) return;
    if (item.quantity <= 0) return;
    setState(() => _sending = true);
    try {
      // Сначала отправка: при false (блок и т.п.) quantity не трогаем.
      final sent =
          _chat.send(widget.deviceId, encodeAnimatedEmojiMessage(name));
      if (!sent || !mounted) return;
      await _consumeEmojiLocally(item);
    } finally {
      if (mounted) setState(() => _sending = false);
    }
  }

  /// В офлайне сервера нет — уменьшаем кэш инвентаря на устройстве.
  Future<void> _consumeEmojiLocally(InventoryItem item) async {
    final user = ref.read(authStateProvider).valueOrNull;
    if (user == null) return;
    final cached =
        List<InventoryItem>.from(ref.read(inventoryListProvider).valueOrNull ??
            await OfflineDiskCache.loadInventory(user.id) ??
            const []);
    final next = <InventoryItem>[];
    for (final it in cached) {
      if (it.code != item.code) {
        next.add(it);
        continue;
      }
      final qty = it.quantity - 1;
      if (qty > 0) {
        next.add(InventoryItem(
          code: it.code,
          kind: it.kind,
          title: it.title,
          description: it.description,
          payload: it.payload,
          acquiredAt: it.acquiredAt,
          quantity: qty,
          conditionShift: it.conditionShift,
          vintageAt: it.vintageAt,
        ));
      }
    }
    await OfflineDiskCache.saveInventory(user.id, next);
    ref.invalidate(inventoryListProvider);
  }

  Future<void> _pickPhoto() async {
    if (_sending || _pending.length >= 3) return;
    final raw = await pickChatImageRawBytes(ImageSource.gallery);
    if (!mounted || raw == null) return;
    if (_pending.length >= 3) return;
    final entryId = 'bt_pending_${_pendingSeq++}';
    setState(() => _pending.add(_BtPendingImage.loading(entryId)));
    await WidgetsBinding.instance.endOfFrame;
    PickedChatImage? picked;
    try {
      picked = await compressRawBtChatImageAsync(raw);
    } catch (_) {
      picked = null;
    }
    if (!mounted) return;
    setState(() {
      final index = _pending.indexWhere((e) => e.id == entryId);
      if (index < 0) return;
      if (picked == null) {
        _pending.removeAt(index);
      } else {
        _pending[index] = _BtPendingImage.ready(entryId, picked);
      }
    });
    if (picked == null && mounted) {
      showAppSnackBar(
        context,
        message: context.l10n.commonGenericError,
        kind: AppSnackKind.error,
      );
    }
  }

  Future<void> _openEmojiPicker() async {
    _focus.unfocus();
    final cached = ref.read(inventoryListProvider).valueOrNull;
    if (cached == null) {
      unawaited(ref
          .read(inventoryListProvider.future)
          .then((_) {}, onError: (_, __) {}));
    }
    if (!mounted) return;
    await showModalBottomSheet<void>(
      context: context,
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      builder: (sheetContext) {
        return Consumer(
          builder: (context, ref, _) {
            final items = ref.watch(inventoryListProvider).valueOrNull ??
                cached ??
                const [];
            final emojis = items
                .where((e) => e.kind == 'emoji' && e.quantity > 0)
                .toList();
            return _BtEmojiPickerSheet(
              emojis: emojis,
              onPick: (it) {
                Navigator.of(sheetContext).pop();
                unawaited(_sendEmoji(it));
              },
            );
          },
        );
      },
    );
  }

  Future<void> _showRoomMenu(BtChatEntry entry) async {
    final l10n = context.l10n;
    final action = await showGeneralDialog<_BtRoomAction>(
      context: context,
      barrierDismissible: true,
      barrierLabel: MaterialLocalizations.of(context).modalBarrierDismissLabel,
      barrierColor: Colors.black26,
      transitionDuration: const Duration(milliseconds: 120),
      pageBuilder: (ctx, animation, secondaryAnimation) {
        return Stack(
          children: [
            Positioned(
              right: 12,
              top: MediaQuery.paddingOf(ctx).top + 48,
              child: FadeTransition(
                opacity: CurvedAnimation(
                  parent: animation,
                  curve: Curves.easeOut,
                ),
                child: Material(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(AppRadius.input),
                  elevation: 8,
                  clipBehavior: Clip.antiAlias,
                  child: IntrinsicWidth(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        InkWell(
                          key: const ValueKey('bt-room-menu-clear'),
                          onTap: () =>
                              Navigator.of(ctx).pop(_BtRoomAction.clearChat),
                          child: Padding(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 18,
                              vertical: 12,
                            ),
                            child: Text(
                              l10n.chatsClearConfirm,
                              style: const TextStyle(
                                color: AppColors.textPrimary,
                                fontSize: 15,
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                          ),
                        ),
                        InkWell(
                          key: const ValueKey('bt-room-menu-block'),
                          onTap: () =>
                              Navigator.of(ctx).pop(_BtRoomAction.blockUser),
                          child: Padding(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 18,
                              vertical: 12,
                            ),
                            child: Text(
                              l10n.chatsBlockConfirm,
                              style: TextStyle(
                                color: Colors.red.shade700,
                                fontSize: 15,
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ],
        );
      },
    );
    if (!mounted || action == null) return;
    if (action == _BtRoomAction.clearChat) {
      final ok = await _btConfirmAction(
        context: context,
        title: l10n.chatsClearTitle,
        description: l10n.chatsClearDesc,
        confirmText: l10n.chatsClearConfirm,
      );
      if (!ok || !mounted) return;
      _chat.deleteThread(widget.deviceId);
      context.go('/chats');
      return;
    }
    final ok = await _btConfirmAction(
      context: context,
      title: l10n.chatsBlockTitle,
      description: l10n.chatsBlockDesc,
      confirmText: l10n.chatsBlockConfirm,
    );
    if (!ok || !mounted) return;
    _chat.block(widget.deviceId);
    context.go('/chats');
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final entry = _chat.entry(widget.deviceId);
    final messages = _chat.messages(widget.deviceId);
    final now = DateTime.now();
    final narrowLandscape = isNarrow(context) &&
        MediaQuery.orientationOf(context) == Orientation.landscape;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(
            horizontal: AppSpacing.sm,
            vertical: 6,
          ),
          child: Row(
            children: [
              if (widget.backPath != null) ...[
                FramedIconButton(
                  key: const ValueKey('bt-room-back'),
                  icon: Icons.arrow_back_rounded,
                  tooltip: l10n.commonBack,
                  onPressed: () => context.go(widget.backPath!),
                ),
                const SizedBox(width: AppSpacing.sm),
              ],
              _BtAvatar(entry: entry),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      entry.name,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w800,
                        color: AppColors.textPrimary,
                      ),
                    ),
                    Text(
                      entry.nearby ? l10n.btNearby : l10n.btAway,
                      key: const ValueKey('bt-room-status'),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                        color: entry.nearby
                            ? GamePalette.goDeep
                            : AppColors.textSecondary,
                      ),
                    ),
                  ],
                ),
              ),
              IconButton(
                key: const ValueKey('bt-room-menu'),
                tooltip: l10n.chatActions,
                onPressed: () => unawaited(_showRoomMenu(entry)),
                icon: const Icon(
                  Icons.more_vert_rounded,
                  color: AppColors.textPrimary,
                ),
              ),
            ],
          ),
        ),
        const Divider(height: 1, color: AppColors.buttonBorder),
        Expanded(
          child: messages.isEmpty
              ? Center(
                  child: Padding(
                    padding: const EdgeInsets.all(AppSpacing.lg),
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(maxWidth: 360),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            Icons.chat_bubble_outline_rounded,
                            size: 44,
                            color:
                                AppColors.accentStart.withValues(alpha: 0.7),
                          ),
                          const SizedBox(height: AppSpacing.sm),
                          Text(
                            l10n.chatEmpty,
                            textAlign: TextAlign.center,
                            style: const TextStyle(
                              fontSize: 14,
                              height: 1.35,
                              color: AppColors.textSecondary,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                )
              : ListView.builder(
                  reverse: true,
                  padding: const EdgeInsets.symmetric(
                    horizontal: AppSpacing.md,
                    vertical: AppSpacing.sm,
                  ),
                  itemCount: messages.length,
                  itemBuilder: (context, index) {
                    final message = messages[messages.length - 1 - index];
                    return _BtBubble(message: message, now: now);
                  },
                ),
        ),
        if (!entry.nearby)
          Container(
            key: const ValueKey('bt-room-away'),
            width: double.infinity,
            color: AppColors.accentSoft,
            padding: const EdgeInsets.symmetric(
              horizontal: AppSpacing.md,
              vertical: 6,
            ),
            child: Text(
              l10n.btRoomAway,
              textAlign: TextAlign.center,
              style: const TextStyle(
                fontSize: 12,
                color: AppColors.textSecondary,
              ),
            ),
          ),
        if (_pending.isNotEmpty)
          Padding(
            padding: const EdgeInsets.fromLTRB(12, 0, 12, 6),
            child: Align(
              alignment: Alignment.centerLeft,
              child: Wrap(
                spacing: 10,
                runSpacing: 8,
                children: [
                  for (var i = 0; i < _pending.length; i++)
                    SizedBox(
                      width: 64,
                      height: 64,
                      child: Stack(
                        clipBehavior: Clip.none,
                        children: [
                          Positioned.fill(
                            child: ClipRRect(
                              borderRadius: BorderRadius.circular(10),
                              child: _pending[i].image == null
                                  ? ColoredBox(
                                      color: const Color(0xFFE9E4F8),
                                      child: Center(
                                        child: SizedBox(
                                          width: 28,
                                          height: 28,
                                          child: CircularProgressIndicator(
                                            strokeWidth: 3,
                                            color: _btComposerIconPurple,
                                            backgroundColor: Colors.white
                                                .withValues(alpha: 0.85),
                                          ),
                                        ),
                                      ),
                                    )
                                  : GestureDetector(
                                      onTap: () => ChatImageFullscreenViewer
                                          .open(
                                        context,
                                        _pending[i].image!.bytes,
                                      ),
                                      child: Image.memory(
                                        _pending[i].image!.bytes,
                                        fit: BoxFit.cover,
                                      ),
                                    ),
                            ),
                          ),
                          Positioned(
                            top: -4,
                            right: -4,
                            child: Material(
                              color: Colors.white,
                              shape: const CircleBorder(),
                              child: InkWell(
                                customBorder: const CircleBorder(),
                                onTap: () => setState(
                                  () => _pending.removeAt(i),
                                ),
                                child: const Padding(
                                  padding: EdgeInsets.all(2),
                                  child: Icon(
                                    Icons.close_rounded,
                                    size: 16,
                                    color: _btComposerIconPurple,
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                ],
              ),
            ),
          ),
        Padding(
          padding: const EdgeInsets.fromLTRB(6, 0, 6, 6),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              IconButton(
                key: const ValueKey('bt-room-photo'),
                onPressed: (_sending || _pending.length >= 3) ? null : _pickPhoto,
                tooltip: l10n.photo,
                padding: const EdgeInsets.all(10),
                constraints: const BoxConstraints(
                  minWidth: 48,
                  minHeight: 48,
                ),
                icon: Icon(
                  Icons.image_outlined,
                  color: (_sending || _pending.length >= 3)
                      ? _btComposerIconPurple.withValues(alpha: 0.35)
                      : _btComposerIconPurple,
                  size: 28,
                ),
              ),
              Expanded(
                child: Container(
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(26),
                  ),
                  clipBehavior: Clip.antiAlias,
                  child: TextField(
                    key: const ValueKey('bt-room-input'),
                    controller: _input,
                    focusNode: _focus,
                    minLines: 1,
                    maxLines: narrowLandscape ? 1 : 4,
                    maxLength: btChatMaxTextLength,
                    textCapitalization: TextCapitalization.sentences,
                    style: const TextStyle(
                      fontSize: 16,
                      height: 1.3,
                      color: AppColors.textPrimary,
                    ),
                    decoration: InputDecoration(
                      hintText: l10n.chatMessageHint,
                      hintStyle: TextStyle(
                        fontSize: 16,
                        color: AppColors.textSecondary.withValues(alpha: 0.85),
                      ),
                      counterText: '',
                      filled: false,
                      isDense: true,
                      border: InputBorder.none,
                      enabledBorder: InputBorder.none,
                      focusedBorder: InputBorder.none,
                      contentPadding: const EdgeInsets.fromLTRB(16, 14, 16, 14),
                    ),
                    textInputAction: TextInputAction.send,
                    onEditingComplete: () => unawaited(_send()),
                  ),
                ),
              ),
              IconButton(
                key: const ValueKey('bt-room-emoji'),
                onPressed: _sending ? null : () => unawaited(_openEmojiPicker()),
                tooltip: l10n.chatEmoji,
                padding: const EdgeInsets.all(10),
                constraints: const BoxConstraints(
                  minWidth: 48,
                  minHeight: 48,
                ),
                icon: const Icon(
                  Icons.emoji_emotions_outlined,
                  color: _btComposerIconPurple,
                  size: 28,
                ),
              ),
              IconButton(
                key: const ValueKey('bt-room-send'),
                onPressed: _canSend ? () => unawaited(_send()) : null,
                tooltip: l10n.commonSend,
                padding: const EdgeInsets.all(10),
                constraints: const BoxConstraints(
                  minWidth: 48,
                  minHeight: 48,
                ),
                icon: _sending
                    ? const SizedBox(
                        width: 22,
                        height: 22,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          color: _btComposerIconPurple,
                        ),
                      )
                    : const Icon(
                        Icons.send_rounded,
                        color: _btComposerIconPurple,
                        size: 28,
                      ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _BtBubble extends StatelessWidget {
  const _BtBubble({required this.message, required this.now});

  final BtChatMessage message;
  final DateTime now;

  @override
  Widget build(BuildContext context) {
    final mine = message.mine;
    final at = message.at;
    final sameDay =
        at.year == now.year && at.month == now.month && at.day == now.day;
    final stamp = sameDay
        ? _clock(at)
        : '${_two(at.day)}.${_two(at.month)} ${_clock(at)}';
    final isEmoji = isAnimatedEmojiMessage(message.text) && !message.hasImage;

    if (isEmoji) {
      return Align(
        alignment: mine ? Alignment.centerRight : Alignment.centerLeft,
        child: Padding(
          padding: const EdgeInsets.only(bottom: 12, top: 4),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment:
                mine ? CrossAxisAlignment.end : CrossAxisAlignment.start,
            children: [
              ShopAnimatedEmoji(
                animatedName: parseAnimatedEmojiName(message.text)!,
                size: 72,
                fallback: formatChatMessagePreview(message.text),
                animate: true,
              ),
              const SizedBox(height: 4),
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    stamp,
                    style: TextStyle(
                      fontSize: 11,
                      color: AppColors.textSecondary.withValues(alpha: 0.7),
                    ),
                  ),
                  if (mine) ...[
                    const SizedBox(width: 4),
                    _BtTicks(state: message.state),
                  ],
                ],
              ),
            ],
          ),
        ),
      );
    }

    const corner = Radius.circular(16);
    Uint8List? imageBytes;
    if (message.hasImage) {
      try {
        imageBytes = base64Decode(message.imageBase64!);
      } catch (_) {
        imageBytes = null;
      }
    }
    final showCaption = message.text.trim().isNotEmpty &&
        message.text.trim() != '📷' &&
        !isAnimatedEmojiMessage(message.text);

    return Align(
      alignment: mine ? Alignment.centerRight : Alignment.centerLeft,
      child: ConstrainedBox(
        constraints: BoxConstraints(
          maxWidth: MediaQuery.sizeOf(context).width * 0.78,
        ),
        child: Container(
          margin: const EdgeInsets.symmetric(vertical: 3),
          padding: const EdgeInsets.fromLTRB(12, 8, 10, 6),
          decoration: BoxDecoration(
            color: mine ? AppColors.accentSoft : AppColors.surfaceCard,
            border: Border.all(color: AppColors.buttonBorder),
            borderRadius: BorderRadius.only(
              topLeft: corner,
              topRight: corner,
              bottomLeft: mine ? corner : const Radius.circular(4),
              bottomRight: mine ? const Radius.circular(4) : corner,
            ),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            mainAxisSize: MainAxisSize.min,
            children: [
              if (imageBytes != null) ...[
                GestureDetector(
                  onTap: () =>
                      ChatImageFullscreenViewer.open(context, imageBytes!),
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(12),
                    child: Image.memory(
                      imageBytes,
                      width: 220,
                      height: 220,
                      fit: BoxFit.cover,
                    ),
                  ),
                ),
                if (showCaption) const SizedBox(height: 6),
              ],
              if (showCaption || imageBytes == null)
                Align(
                  alignment: Alignment.centerLeft,
                  widthFactor: 1,
                  child: isAnimatedEmojiMessage(message.text) ||
                          animatedEmojiTokenAnywhereRe.hasMatch(message.text)
                      ? _BtRichText(body: message.text)
                      : SelectableText(
                          message.text,
                          style: const TextStyle(
                            fontSize: 15,
                            height: 1.3,
                            color: AppColors.textPrimary,
                          ),
                        ),
                ),
              const SizedBox(height: 2),
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    stamp,
                    style: TextStyle(
                      fontSize: 11,
                      color: AppColors.textSecondary.withValues(alpha: 0.7),
                    ),
                  ),
                  if (mine) ...[
                    const SizedBox(width: 4),
                    _BtTicks(state: message.state),
                  ],
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _BtRichText extends StatelessWidget {
  const _BtRichText({required this.body});

  final String body;

  @override
  Widget build(BuildContext context) {
    final name = parseAnimatedEmojiName(body);
    if (name != null) {
      return ShopAnimatedEmoji(
        animatedName: name,
        size: 56,
        fallback: formatChatMessagePreview(body),
        animate: true,
      );
    }
    if (!animatedEmojiTokenAnywhereRe.hasMatch(body)) {
      return SelectableText(
        body,
        style: const TextStyle(
          fontSize: 15,
          height: 1.3,
          color: AppColors.textPrimary,
        ),
      );
    }
    final spans = <InlineSpan>[];
    var start = 0;
    for (final m in animatedEmojiTokenAnywhereRe.allMatches(body)) {
      if (m.start > start) {
        spans.add(TextSpan(text: body.substring(start, m.start)));
      }
      final tokenName = m.group(1) ?? '';
      spans.add(
        WidgetSpan(
          alignment: PlaceholderAlignment.middle,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 1),
            child: ShopAnimatedEmoji(
              animatedName: tokenName,
              size: 22,
              fallback: unicodeEmojiFromAnimatedName(tokenName) ?? '🙂',
              animate: true,
            ),
          ),
        ),
      );
      start = m.end;
    }
    if (start < body.length) {
      spans.add(TextSpan(text: body.substring(start)));
    }
    return Text.rich(
      TextSpan(
        style: const TextStyle(
          color: AppColors.textPrimary,
          fontSize: 15,
          height: 1.3,
        ),
        children: spans,
      ),
    );
  }
}

class _BtEmojiPickerSheet extends StatefulWidget {
  const _BtEmojiPickerSheet({
    required this.emojis,
    required this.onPick,
  });

  final List<InventoryItem> emojis;
  final ValueChanged<InventoryItem> onPick;

  @override
  State<_BtEmojiPickerSheet> createState() => _BtEmojiPickerSheetState();
}

class _BtEmojiPickerSheetState extends State<_BtEmojiPickerSheet> {
  Map<String, String> get _groupTitles {
    final l10n = LocaleService.l10n;
    return {
      'emotions': l10n.emojiGroupEmotions,
      'game': l10n.emojiGroupGame,
      'flags': l10n.emojiGroupFlags,
      'animals': l10n.emojiGroupAnimals,
      'food': l10n.emojiGroupFood,
      'travel': l10n.emojiGroupTravel,
      'party': l10n.emojiGroupParty,
      'objects': l10n.emojiGroupObjects,
    };
  }

  @override
  Widget build(BuildContext context) {
    final bottom = MediaQuery.paddingOf(context).bottom;
    final preferredFlagIso = preferredFlagIsoForLocale(LocaleService.locale);
    final emojis = List<InventoryItem>.from(widget.emojis);
    preferFlagIsoFirstInMixedList<InventoryItem>(
      emojis,
      preferredIso: preferredFlagIso,
      isFlag: (e) => (e.group ?? '') == 'flags',
      codeOf: (e) => e.code,
      animatedNameOf: (e) => e.animatedName,
    );
    final grouped = <String, List<InventoryItem>>{};
    for (final e in emojis) {
      grouped.putIfAbsent(e.group ?? 'other', () => []).add(e);
    }
    const known = [
      'emotions',
      'game',
      'flags',
      'animals',
      'food',
      'travel',
      'party',
      'objects',
    ];
    final groupOrder = [
      ...known.where(grouped.containsKey),
      ...grouped.keys.where((k) => !known.contains(k)),
    ];

    return DraggableScrollableSheet(
      expand: false,
      initialChildSize: 0.28,
      minChildSize: 0.22,
      maxChildSize: 0.72,
      builder: (context, scrollController) {
        return Container(
          decoration: const BoxDecoration(
            color: AppColors.surfaceCard,
            borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
          ),
          child: CustomScrollView(
            controller: scrollController,
            slivers: [
              SliverToBoxAdapter(
                child: Column(
                  children: [
                    const SizedBox(height: 8),
                    Center(
                      child: Container(
                        width: 40,
                        height: 4,
                        decoration: BoxDecoration(
                          color: Colors.black.withValues(alpha: 0.18),
                          borderRadius: BorderRadius.circular(999),
                        ),
                      ),
                    ),
                    const SizedBox(height: 4),
                  ],
                ),
              ),
              if (emojis.isEmpty)
                SliverFillRemaining(
                  hasScrollBody: false,
                  child: Center(
                    child: Padding(
                      padding: const EdgeInsets.all(24),
                      child: Text(
                        context.l10n.chatBuyEmojiHint,
                        textAlign: TextAlign.center,
                        style: const TextStyle(
                          color: AppColors.textSecondary,
                          fontSize: 13,
                        ),
                      ),
                    ),
                  ),
                )
              else
                SliverPadding(
                  padding: EdgeInsets.fromLTRB(8, 4, 8, 12 + bottom),
                  sliver: SliverList(
                    delegate: SliverChildBuilderDelegate(
                      (context, index) {
                        final key = groupOrder[index];
                        final items = grouped[key]!;
                        return Padding(
                          padding: const EdgeInsets.only(bottom: 12),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              Padding(
                                padding: const EdgeInsets.fromLTRB(4, 0, 4, 6),
                                child: Text(
                                  _groupTitles[key] ?? context.l10n.chatEmoji,
                                  style: const TextStyle(
                                    fontSize: 13,
                                    fontWeight: FontWeight.w700,
                                    color: AppColors.textSecondary,
                                  ),
                                ),
                              ),
                              Wrap(
                                spacing: 4,
                                runSpacing: 4,
                                children: [
                                  for (final it in items)
                                    InkWell(
                                      onTap: () => widget.onPick(it),
                                      borderRadius: BorderRadius.circular(12),
                                      child: SizedBox(
                                        width: 64,
                                        child: Padding(
                                          padding: const EdgeInsets.symmetric(
                                            horizontal: 4,
                                            vertical: 2,
                                          ),
                                          child: Column(
                                            mainAxisSize: MainAxisSize.min,
                                            children: [
                                              ShopAnimatedEmoji(
                                                animatedName:
                                                    it.animatedName ?? 'smile',
                                                size: 40,
                                                fallback: it.emoji,
                                              ),
                                              Text(
                                                '${it.quantity}',
                                                style: const TextStyle(
                                                  fontSize: 11,
                                                  fontWeight: FontWeight.w700,
                                                  color:
                                                      AppColors.textSecondary,
                                                ),
                                              ),
                                            ],
                                          ),
                                        ),
                                      ),
                                    ),
                                ],
                              ),
                            ],
                          ),
                        );
                      },
                      childCount: groupOrder.length,
                    ),
                  ),
                ),
            ],
          ),
        );
      },
    );
  }
}
