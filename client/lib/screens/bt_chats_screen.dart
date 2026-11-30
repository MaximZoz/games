import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:multigames_client/bluetooth/bt_chat.dart';
import 'package:multigames_client/bluetooth/bt_hub.dart';
import 'package:multigames_client/bluetooth/bt_providers.dart';
import 'package:multigames_client/l10n/l10n.dart';
import 'package:multigames_client/ui/app_theme.dart';
import 'package:multigames_client/ui/keyboard_inset.dart';
import 'package:multigames_client/ui/mobile_toolbar_provider.dart';
import 'package:multigames_client/ui/responsive.dart';
import 'package:multigames_client/ui/widgets/framed_icon_button.dart';
import 'package:multigames_client/ui/widgets/game_screen_widgets.dart';
import 'package:multigames_client/ui/widgets/message_status_ticks.dart';
import 'package:multigames_client/widgets/bt_status_panel.dart';
import 'package:multigames_game_kit/theme/game_palette.dart';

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
      body = Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          SizedBox(
            width: 360,
            child: _BtChatList(hub: hub, selected: peer),
          ),
          const VerticalDivider(width: 2, color: AppColors.buttonBorder),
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
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.lg),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              Icons.chat_bubble_outline_rounded,
              size: 56,
              color: AppColors.accentStart.withValues(alpha: 0.7),
            ),
            const SizedBox(height: AppSpacing.md),
            Text(
              context.l10n.chatsSelectChat,
              textAlign: TextAlign.center,
              style: const TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.w700,
                color: AppColors.textPrimary,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

String _two(int value) => value < 10 ? '0$value' : '$value';

String _clock(DateTime at) => '${_two(at.hour)}:${_two(at.minute)}';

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
                ),
            ],
          ),
        ),
      ],
    );
  }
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
  });

  final BtChatEntry entry;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final last = entry.last;
    final preview = last == null
        ? (entry.nearby ? l10n.btNearby : l10n.btAway)
        : last.text.replaceAll('\n', ' ');
    return Material(
      color: selected ? AppColors.accentSoft : Colors.transparent,
      child: InkWell(
        key: ValueKey('bt-chat-${entry.deviceId}'),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(
            horizontal: AppSpacing.md,
            vertical: 10,
          ),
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
                        color: AppColors.textSecondary.withValues(alpha: 0.7),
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

class _BtChatRoom extends StatefulWidget {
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
  State<_BtChatRoom> createState() => _BtChatRoomState();
}

class _BtChatRoomState extends State<_BtChatRoom> {
  final TextEditingController _input = TextEditingController();
  final FocusNode _focus = FocusNode();
  late final BtChatController _chat = widget.hub.chat;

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

  void _send() {
    if (!_chat.send(widget.deviceId, _input.text)) return;
    _input.clear();
    _focus.requestFocus();
  }

  Future<void> _delete(BtChatEntry entry) async {
    final l10n = context.l10n;
    final ok = await confirmGameActionDialog(
      context: context,
      title: l10n.btDeleteChat,
      message: entry.name,
      cancelLabel: l10n.commonCancel,
      confirmLabel: l10n.commonDelete,
    );
    if (!ok || !mounted) return;
    _chat.deleteThread(widget.deviceId);
    context.go('/chats');
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final entry = _chat.entry(widget.deviceId);
    final messages = _chat.messages(widget.deviceId);
    final canSend = _input.text.trim().isNotEmpty;
    final now = DateTime.now();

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
              if (messages.isNotEmpty)
                FramedIconButton(
                  key: const ValueKey('bt-room-delete'),
                  icon: Icons.delete_outline_rounded,
                  tooltip: l10n.btDeleteChat,
                  onPressed: () => unawaited(_delete(entry)),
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
                            Icons.bluetooth_connected_rounded,
                            size: 44,
                            color:
                                AppColors.accentStart.withValues(alpha: 0.7),
                          ),
                          const SizedBox(height: AppSpacing.sm),
                          Text(
                            l10n.btRoomEmpty,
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
        Padding(
          padding: const EdgeInsets.fromLTRB(
            AppSpacing.md,
            AppSpacing.sm,
            AppSpacing.sm,
            AppSpacing.sm,
          ),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Expanded(
                child: TextField(
                  key: const ValueKey('bt-room-input'),
                  controller: _input,
                  focusNode: _focus,
                  minLines: 1,
                  maxLines: 4,
                  maxLength: btChatMaxTextLength,
                  textCapitalization: TextCapitalization.sentences,
                  decoration: InputDecoration(
                    hintText: l10n.chatMessageHint,
                    counterText: '',
                    isDense: true,
                    filled: true,
                    fillColor: AppColors.surfaceCard,
                    contentPadding: const EdgeInsets.symmetric(
                      horizontal: 14,
                      vertical: 10,
                    ),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(AppRadius.input),
                      borderSide:
                          const BorderSide(color: AppColors.buttonBorder),
                    ),
                    enabledBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(AppRadius.input),
                      borderSide:
                          const BorderSide(color: AppColors.buttonBorder),
                    ),
                  ),
                ),
              ),
              const SizedBox(width: AppSpacing.sm),
              FramedIconButton(
                key: const ValueKey('bt-room-send'),
                icon: Icons.send_rounded,
                tooltip: l10n.commonSend,
                iconColor: canSend ? AppColors.accentStart : null,
                onPressed: canSend ? _send : null,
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
    const corner = Radius.circular(16);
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
              Align(
                alignment: Alignment.centerLeft,
                widthFactor: 1,
                child: SelectableText(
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
