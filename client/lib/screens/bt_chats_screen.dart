import 'dart:async';
import 'dart:convert';
import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_slidable/flutter_slidable.dart';
import 'package:go_router/go_router.dart';
import 'package:image_picker/image_picker.dart';
import 'package:multigames_client/achievements/achievements_provider.dart';
import 'package:multigames_client/auth/auth_provider.dart';
import 'package:multigames_client/bluetooth/bt_chat.dart';
import 'package:multigames_client/bluetooth/bt_hub.dart';
import 'package:multigames_client/bluetooth/bt_providers.dart';
import 'package:multigames_client/chats/chat_image_pick.dart';
import 'package:multigames_client/chats/chat_image_widgets.dart';
import 'package:multigames_client/chats/chat_room_gamepad.dart';
import 'package:multigames_client/chats/chats_provider.dart';
import 'package:multigames_client/core/gamepad/gamepad_action.dart';
import 'package:multigames_client/core/gamepad/gamepad_auth.dart';
import 'package:multigames_client/core/gamepad/gamepad_confirm_dialog.dart';
import 'package:multigames_client/core/gamepad/gamepad_family.dart';
import 'package:multigames_client/core/gamepad/gamepad_focus_block.dart';
import 'package:multigames_client/core/gamepad/gamepad_keyboard.dart';
import 'package:multigames_client/core/gamepad/gamepad_scope.dart';
import 'package:multigames_client/core/gamepad/gamepad_service.dart';
import 'package:multigames_client/core/gamepad/gamepad_ui.dart';
import 'package:multigames_client/core/locale_provider.dart';
import 'package:multigames_client/core/offline_disk_cache.dart';
import 'package:multigames_client/l10n/l10n.dart';
import 'package:multigames_client/shop/animated_emoji_util.dart';
import 'package:multigames_client/shop/flag_emojis.dart';
import 'package:multigames_client/shop/shop_provider.dart';
import 'package:multigames_client/shop/shop_repository.dart';
import 'package:multigames_client/shop/unread_gifted_collections.dart';
import 'package:multigames_client/ui/app_theme.dart';
import 'package:multigames_client/ui/avatar_memory_cache.dart';
import 'package:multigames_client/ui/keyboard_inset.dart';
import 'package:multigames_client/ui/mobile_toolbar_provider.dart';
import 'package:multigames_client/ui/responsive.dart';
import 'package:multigames_client/ui/widgets/framed_avatar.dart';
import 'package:multigames_client/ui/widgets/message_status_ticks.dart';
import 'package:multigames_client/ui/widgets/swipe_back.dart';
import 'package:multigames_client/ui/widgets/ui_kit.dart';
import 'package:multigames_client/utils/relative_time.dart';
import 'package:multigames_client/widgets/bt_status_panel.dart';

const Color _btComposerIconPurple = Color(0xFF8B5CF6);

/// Сторона превью в ряду фото — как в онлайн-пузыре: 1 → 168, 2 → 128, 3 → 88.
@visibleForTesting
double btChatAlbumSide(int count) {
  if (count <= 1) return 168;
  if (count == 2) return 128;
  return 88;
}

/// Превью как [ChatMessageItem.previewText]: число фото и подпись.
String btChatPreviewLabel(
  BtChatMessage message,
  AppLocalizations l10n, {
  bool emptyHint = false,
}) {
  var text = message.text.trim();
  if (text == '📷') text = '';
  final preview =
      text.isEmpty ? '' : formatChatMessagePreview(text).replaceAll('\n', ' ');
  final n = message.imageCount;
  if (n > 1 && preview.isEmpty) return l10n.photoCount(n);
  if (n > 1) return l10n.photoCountWithText(n, preview);
  if (n == 1 && preview.isEmpty) return l10n.photo;
  if (n == 1) return l10n.photoWithText(preview);
  if (preview.isEmpty) return emptyHint ? l10n.chatMessageHint : '';
  return preview;
}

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
      body = _BtDesktopChatsLayout(
        hub: hub,
        peer: peer,
        gameReturnPath: gameReturnPath,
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

/// Кнопки свайпа как в онлайн-списке: иконка в анимированной рамке.
Widget _btSlidableActionIcon({
  required IconData icon,
  required Color iconColor,
  required AnimationController borderAnimation,
  required double phaseShift,
}) {
  return AnimatedBuilder(
    animation: borderAnimation,
    builder: (context, _) {
      final phase = (borderAnimation.value + phaseShift) % 1.0;
      return Container(
        width: 44,
        height: 44,
        padding: const EdgeInsets.all(2),
        decoration: BoxDecoration(
          gradient: AppGradients.borderAt(phase),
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
    },
  );
}

String _btPeerTitle(String name, AppLocalizations l10n) {
  final trimmed = name.trim();
  return trimmed.isEmpty ? l10n.commonUser : trimmed;
}

/// Карточка соседа в той же шапке, что профиль в онлайн-чате:
/// аватар слева, имя и статус, крестик справа. Серверных разделов нет.
Future<void> _showBtPeerInfo({
  required BuildContext context,
  required BtChatEntry entry,
}) {
  final l10n = context.l10n;
  final title = _btPeerTitle(entry.name, l10n);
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
                    _BtAvatar(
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

String _two(int value) => value < 10 ? '0$value' : '$value';

String _btFormatDateTime(DateTime at) {
  final local = at.toLocal();
  return '${_two(local.day)}.${_two(local.month)}.${local.year} '
      '${_two(local.hour)}:${_two(local.minute)}';
}

String _btBubbleDateTime(DateTime at) => _btFormatDateTime(at);

String _btDateGroupTitle(DateTime localDate, AppLocalizations l10n) {
  final today = DateTime.now();
  final todayKey = DateTime(today.year, today.month, today.day);
  final yesterdayKey = todayKey.subtract(const Duration(days: 1));
  final dateKey = DateTime(localDate.year, localDate.month, localDate.day);
  if (dateKey == todayKey) return l10n.chatToday;
  if (dateKey == yesterdayKey) return l10n.chatYesterday;
  return '${_two(localDate.day)}.${_two(localDate.month)}.${localDate.year}';
}

/// Десктоп: сворачиваемая панель списка, как у онлайн-чатов.
class _BtDesktopChatsLayout extends ConsumerStatefulWidget {
  const _BtDesktopChatsLayout({
    required this.hub,
    required this.peer,
    this.gameReturnPath,
  });

  final BtHub hub;
  final String? peer;
  final String? gameReturnPath;

  @override
  ConsumerState<_BtDesktopChatsLayout> createState() =>
      _BtDesktopChatsLayoutState();
}

class _BtDesktopChatsLayoutState extends ConsumerState<_BtDesktopChatsLayout> {
  double _swipeDx = 0;
  bool _swipeTriggered = false;

  void _resetSwipe() {
    _swipeDx = 0;
    _swipeTriggered = false;
  }

  void _toggleSidebar() {
    final collapsed = ref.read(chatsSidebarCollapsedProvider);
    ref.read(chatsSidebarCollapsedProvider.notifier).state = !collapsed;
  }

  @override
  Widget build(BuildContext context) {
    final sidebarCollapsed = ref.watch(chatsSidebarCollapsedProvider);
    final panelWidth =
        sidebarCollapsed ? _sidebarCollapsedWidth : _sidebarExpandedWidth;
    final dividerColor = _btSidebarDividerColor();
    final panelColor = _btSidebarPanelColor();
    final lineLeft = _btSidebarLineLeft(panelWidth);
    final peer = widget.peer;

    return Row(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SizedBox(
          width: panelWidth + 32,
          child: GestureDetector(
            behavior: HitTestBehavior.translucent,
            onHorizontalDragStart: (_) => _resetSwipe(),
            onHorizontalDragUpdate: (details) {
              if (_swipeTriggered) return;
              _swipeDx += details.delta.dx;
              if (_btSidebarSwipeShouldToggle(
                collapsed: sidebarCollapsed,
                dx: _swipeDx,
              )) {
                _swipeTriggered = true;
                _toggleSidebar();
              }
            },
            onHorizontalDragEnd: (_) => _resetSwipe(),
            child: Stack(
              clipBehavior: Clip.none,
              children: [
                Positioned(
                  left: 0,
                  top: 0,
                  bottom: 0,
                  width: panelWidth,
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 200),
                    curve: Curves.easeInOut,
                    width: panelWidth,
                    color: panelColor,
                    child: ClipRect(
                      child: _BtChatList(
                        hub: widget.hub,
                        selected: peer,
                        sidebarCompact: sidebarCollapsed,
                      ),
                    ),
                  ),
                ),
                Positioned(
                  left: lineLeft,
                  top: 0,
                  bottom: 0,
                  width: _btSidebarLineWidth,
                  child: ColoredBox(color: dividerColor),
                ),
                Positioned(
                  left: panelWidth - _btSidebarToggleLeftInset,
                  top: 0,
                  bottom: 0,
                  child: Center(
                    child: Material(
                      color: dividerColor,
                      borderRadius: BorderRadius.circular(10),
                      elevation: 1,
                      child: InkWell(
                        key: const ValueKey('bt-sidebar-toggle'),
                        borderRadius: BorderRadius.circular(10),
                        onTap: _toggleSidebar,
                        child: Tooltip(
                          message: sidebarCollapsed
                              ? context.l10n.chatsExpandPanel
                              : context.l10n.chatsCollapsePanel,
                          child: SizedBox(
                            width: _btSidebarToggleWidth,
                            height: _btSidebarToggleHeight,
                            child: Center(
                              child: Icon(
                                sidebarCollapsed
                                    ? Icons.chevron_right_rounded
                                    : Icons.chevron_left_rounded,
                                color: AppColors.textPrimary
                                    .withValues(alpha: 0.9),
                                size: 18,
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
        Expanded(
          child: peer == null
              ? const _SelectChatHint()
              : ClipRect(
                  child: _BtChatRoom(
                    key: ValueKey('bt-room-$peer'),
                    hub: widget.hub,
                    deviceId: peer,
                    backPath: widget.gameReturnPath,
                  ),
                ),
        ),
      ],
    );
  }
}

const double _sidebarExpandedWidth = 360;
const double _sidebarCollapsedWidth = 72;
const double _btSidebarToggleWidth = 20;
const double _btSidebarToggleHeight = 36;
const double _btSidebarToggleLeftInset = 14;
const double _btSidebarLineWidth = 2;
const double _btSidebarSwipeThreshold = 48;

Color _btSidebarDividerColor() => AppColors.accentSoft.withValues(alpha: 0.6);

Color _btSidebarPanelColor() => _btSidebarDividerColor();

double _btSidebarLineLeft(double panelWidth) {
  final toggleCenter =
      panelWidth - _btSidebarToggleLeftInset + _btSidebarToggleWidth / 2;
  return toggleCenter - _btSidebarLineWidth / 2;
}

bool _btSidebarSwipeShouldToggle({
  required bool collapsed,
  required double dx,
}) {
  if (dx.abs() < _btSidebarSwipeThreshold) return false;
  return collapsed ? dx > 0 : dx < 0;
}

class _BtChatList extends ConsumerStatefulWidget {
  const _BtChatList({
    required this.hub,
    required this.selected,
    this.sidebarCompact = false,
  });

  final BtHub hub;
  final String? selected;
  final bool sidebarCompact;

  @override
  ConsumerState<_BtChatList> createState() => _BtChatListState();
}

class _BtChatListState extends ConsumerState<_BtChatList>
    with SingleTickerProviderStateMixin {
  late final AnimationController _borderAnimationController;

  /// Кэш до dispose: в Flutter 3.27 `ref` уже закрыт в dispose.
  late final StateController<Widget?> _toolbarLeading;
  Widget? _publishedToolbar;

  @override
  void initState() {
    super.initState();
    _toolbarLeading = ref.read(mobileToolbarLeadingProvider.notifier);
    _borderAnimationController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 2600),
    )..repeat();
  }

  @override
  void dispose() {
    final toolbarLeading = _toolbarLeading;
    final published = _publishedToolbar;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      // Комната могла уже положить свою шапку — не затирать её.
      if (toolbarLeading.mounted && toolbarLeading.state == published) {
        toolbarLeading.state = null;
      }
    });
    _borderAnimationController.dispose();
    super.dispose();
  }

  Widget _buildToolbarActions({
    required AppLocalizations l10n,
    required BtHub hub,
    required bool blockedVisible,
  }) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Padding(
          padding: const EdgeInsets.only(right: 4),
          child: FramedIconButton(
            key: const ValueKey('bt-switch'),
            icon: hub.wanted
                ? Icons.bluetooth_connected_rounded
                : Icons.bluetooth_rounded,
            tooltip: hub.wanted ? l10n.btDisable : l10n.btEnable,
            iconColor:
                hub.wanted ? AppColors.accentStart : AppColors.textSecondary,
            onPressed: () => unawaited(
              hub.wanted ? hub.disable() : hub.enable(),
            ),
          ),
        ),
        if (blockedVisible)
          Padding(
            padding: const EdgeInsets.only(right: 4),
            child: FramedIconButton(
              key: const ValueKey('bt-blocked-open'),
              icon: Icons.block_rounded,
              tooltip: l10n.chatsBlockedUsers,
              onPressed: () => unawaited(_openBlockedPeers()),
            ),
          ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final hub = widget.hub;
    final l10n = context.l10n;
    final phase = hub.phase;
    final entries = hub.chat.entries;
    final blocked = hub.chat.blockedPeers;
    final on = phase == BtHubPhase.on;
    final blockedVisible = blocked.isNotEmpty;
    final toolbar = _buildToolbarActions(
      l10n: l10n,
      hub: hub,
      blockedVisible: blockedVisible,
    );
    // Как онлайн: на узком экране действия уходят в shell toolbar
    // только пока открыт список. Оболочка при уходе с «Сообщений»
    // обнуляет leading, а список в IndexedStack не пересоздаётся —
    // без watch маршрута кнопки не вернутся.
    final path = ref.watch(currentRoutePathProvider);
    final useShellToolbar = !isWide(context) && !widget.sidebarCompact;
    if (useShellToolbar && path == '/chats') {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        WidgetsBinding.instance.addPostFrameCallback((_) {
          if (!mounted || !_toolbarLeading.mounted) return;
          if (ref.read(currentRoutePathProvider) != '/chats') return;
          _publishedToolbar = toolbar;
          _toolbarLeading.state = toolbar;
        });
      });
    }

    final compact = widget.sidebarCompact;
    if (compact) {
      return Column(
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 8),
            child: Column(
              children: [
                FramedIconButton(
                  key: const ValueKey('bt-switch'),
                  icon: hub.wanted
                      ? Icons.bluetooth_connected_rounded
                      : Icons.bluetooth_rounded,
                  tooltip: hub.wanted ? l10n.btDisable : l10n.btEnable,
                  iconColor: hub.wanted
                      ? AppColors.accentStart
                      : AppColors.textSecondary,
                  onPressed: () => unawaited(
                    hub.wanted ? hub.disable() : hub.enable(),
                  ),
                ),
                if (blockedVisible)
                  Padding(
                    padding: const EdgeInsets.only(top: 4),
                    child: FramedIconButton(
                      key: const ValueKey('bt-blocked-open'),
                      icon: Icons.block_rounded,
                      tooltip: l10n.chatsBlockedUsers,
                      onPressed: () => unawaited(_openBlockedPeers()),
                    ),
                  ),
              ],
            ),
          ),
          Expanded(
            child: ListView(
              padding: const EdgeInsets.symmetric(vertical: 8),
              children: [
                for (final entry in entries)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 10),
                    child: Center(
                      child: InkWell(
                        key: ValueKey('bt-chat-${entry.deviceId}'),
                        onTap: () => context.go(btChatPath(entry.deviceId)),
                        customBorder: const CircleBorder(),
                        child: Stack(
                          clipBehavior: Clip.none,
                          children: [
                            _BtAvatar(entry: entry),
                            if (entry.unread > 0)
                              Positioned(
                                right: -2,
                                top: -2,
                                child: Container(
                                  key: ValueKey(
                                    'bt-unread-${entry.deviceId}',
                                  ),
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 5,
                                    vertical: 2,
                                  ),
                                  decoration: BoxDecoration(
                                    color: AppColors.accentStart,
                                    borderRadius: BorderRadius.circular(999),
                                  ),
                                  child: Text(
                                    entry.unread > 99
                                        ? '99+'
                                        : '${entry.unread}',
                                    style: const TextStyle(
                                      color: Colors.white,
                                      fontSize: 10,
                                      fontWeight: FontWeight.w700,
                                    ),
                                  ),
                                ),
                              ),
                          ],
                        ),
                      ),
                    ),
                  ),
              ],
            ),
          ),
        ],
      );
    }

    // Как онлайн: на телефоне шапки в теле нет (действия уже в shell toolbar).
    // На широком экране — полоса 56px, действия справа, без заголовка «Чаты».
    final desktopHeader = SizedBox(
      height: 56,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
        child: Row(
          children: [
            const Spacer(),
            toolbar,
          ],
        ),
      ),
    );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (!useShellToolbar) desktopHeader,
        Expanded(
          child: ListenableBuilder(
            listenable: hub.chat,
            builder: (context, _) {
              final liveEntries = hub.chat.entries;
              return SlidableAutoCloseBehavior(
                child: ListView(
                  // Как онлайн: запас сверху под тень GradientCard.
                  padding: const EdgeInsets.fromLTRB(0, 20, 0, 12),
                  children: [
                    // Без крупного BT-баннера: текст и кнопка включения,
                    // как вторичный empty-state онлайн-списка.
                    if (!on) const BtStatusPanel(compact: true),
                    if (on && liveEntries.isEmpty) const _SearchingHint(),
                    for (var i = 0; i < liveEntries.length; i++)
                      _BtChatTile(
                        entry: liveEntries[i],
                        isFirst: i == 0 && on,
                        borderAnimation: _borderAnimationController,
                        onTap: () =>
                            context.go(btChatPath(liveEntries[i].deviceId)),
                        onClear: () => unawaited(_clearThread(liveEntries[i])),
                        onBlock: () => unawaited(_blockPeer(liveEntries[i])),
                        onAvatarTap: () => unawaited(
                          _showBtPeerInfo(
                            context: context,
                            entry: liveEntries[i],
                          ),
                        ),
                      ),
                  ],
                ),
              );
            },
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
                  fontSize: 24,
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
                          final entry = BtChatEntry(
                            deviceId: peer.deviceId,
                            name: peer.name,
                            avatarKind: peer.avatarKind,
                            avatarValue: peer.avatarValue,
                            frameCode: peer.frameCode,
                            frameColor: peer.frameColor,
                            nearby: false,
                            unread: 0,
                          );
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
                                _BtAvatar(entry: entry, showNearby: false),
                                const SizedBox(width: 10),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      Text(
                                        _btPeerTitle(peer.name, l10n),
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
  return btChatPreviewLabel(last, l10n);
}

class _SearchingHint extends StatelessWidget {
  const _SearchingHint();

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    // Как онлайн chatsEmpty: простой текст без BT-иконки/радара.
    return Padding(
      padding: const EdgeInsets.fromLTRB(24, 24, 24, 12),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            l10n.btSearching,
            textAlign: TextAlign.center,
            style: const TextStyle(
              color: AppColors.textSecondary,
              fontSize: 14,
            ),
          ),
          const SizedBox(height: 8),
          ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 360),
            child: Text(
              l10n.btSearchingHint,
              textAlign: TextAlign.center,
              style: TextStyle(
                color: AppColors.textSecondary.withValues(alpha: 0.9),
                fontSize: 14,
                height: 1.35,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

const List<IconData> _btPresetAvatarIcons = <IconData>[
  Icons.face_rounded,
  Icons.face_2_rounded,
  Icons.face_3_rounded,
  Icons.face_4_rounded,
  Icons.face_5_rounded,
  Icons.face_6_rounded,
  Icons.man_rounded,
  Icons.woman_rounded,
  Icons.elderly_rounded,
  Icons.elderly_woman_rounded,
  Icons.person_rounded,
  Icons.child_care_rounded,
];

/// Аватар соседа как в онлайн-списке: рамка, буква/пресет/файл, зелёная точка.
class _BtAvatar extends StatelessWidget {
  const _BtAvatar({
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

class _BtChatTile extends StatelessWidget {
  const _BtChatTile({
    required this.entry,
    required this.isFirst,
    required this.borderAnimation,
    required this.onTap,
    required this.onClear,
    required this.onBlock,
    required this.onAvatarTap,
  });

  final BtChatEntry entry;
  final bool isFirst;
  final AnimationController borderAnimation;
  final VoidCallback onTap;
  final VoidCallback onClear;
  final VoidCallback onBlock;
  final VoidCallback onAvatarTap;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final last = entry.last;
    // Как онлайн: статус присутствия · превью последнего сообщения.
    final status = entry.nearby ? l10n.btNearby : l10n.btAway;
    final body = last == null ? null : _btPreviewText(last, l10n);
    final preview = body == null || body.isEmpty ? status : '$status · $body';
    final title = _btPeerTitle(entry.name, l10n);
    final tile = Padding(
      padding: const EdgeInsets.fromLTRB(16, 0, 20, 0),
      child: GradientCard(
        margin: EdgeInsets.zero,
        animate: false,
        child: Material(
          color: Colors.transparent,
          borderRadius: BorderRadius.circular(AppRadius.card),
          child: InkWell(
            key: ValueKey('bt-chat-${entry.deviceId}'),
            onTap: onTap,
            borderRadius: BorderRadius.circular(AppRadius.card),
            child: Row(
              children: [
                Tooltip(
                  message: l10n.userInfoTitle,
                  child: MouseRegion(
                    cursor: SystemMouseCursors.click,
                    child: GestureDetector(
                      onTap: onAvatarTap,
                      behavior: HitTestBehavior.opaque,
                      child: _BtAvatar(entry: entry),
                    ),
                  ),
                ),
                const SizedBox(width: 12),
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
                          fontSize: 15,
                          fontWeight: FontWeight.w600,
                          color: AppColors.textPrimary,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        preview,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontSize: 13,
                          color: AppColors.textSecondary,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 8),
                Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    if (last != null)
                      Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          if (last.mine) ...[
                            _BtTicks(state: last.state, size: 15),
                            const SizedBox(width: 3),
                          ],
                          Text(
                            formatChatListDateTimeFromDateTime(last.at),
                            style: const TextStyle(
                              fontSize: 12,
                              color: AppColors.textSecondary,
                            ),
                          ),
                        ],
                      ),
                    if (entry.unread > 0) ...[
                      const SizedBox(height: 6),
                      Container(
                        key: ValueKey('bt-unread-${entry.deviceId}'),
                        padding: const EdgeInsets.symmetric(
                          horizontal: 7,
                          vertical: 3,
                        ),
                        decoration: BoxDecoration(
                          color: AppColors.accentStart,
                          borderRadius: BorderRadius.circular(999),
                        ),
                        child: Text(
                          entry.unread > 99 ? '99+' : '${entry.unread}',
                          style: const TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.w700,
                            color: Colors.white,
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
      padding: EdgeInsets.only(top: isFirst ? 0 : 10),
      child: Slidable(
        key: ValueKey('bt-slide-${entry.deviceId}'),
        groupTag: 'bt_chats_list',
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
                borderAnimation: borderAnimation,
                phaseShift: 0.0,
              ),
            ),
            CustomSlidableAction(
              onPressed: (_) => onBlock(),
              backgroundColor: Colors.transparent,
              padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 8),
              child: _btSlidableActionIcon(
                icon: Icons.block_rounded,
                iconColor: const Color(0xFFD32F2F),
                borderAnimation: borderAnimation,
                phaseShift: 0.5,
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

/// Шапка BT-комнаты; строится на месте (в т.ч. в shell toolbar), чтобы
/// `Expanded` получил нормальные constraints родителя.
class _BtRoomToolbar extends StatelessWidget {
  const _BtRoomToolbar({
    required this.entry,
    required this.backPath,
    required this.leaving,
    required this.onBack,
    required this.onAvatarTap,
    required this.onMenu,
    required this.notifyCount,
    required this.gamepadActive,
  });

  final BtChatEntry entry;
  final String? backPath;
  final bool leaving;
  final VoidCallback onBack;
  final VoidCallback onAvatarTap;
  final VoidCallback onMenu;

  /// Другие диалоги и бейджи «Главной» — как счётчик у «назад» в онлайне.
  final int notifyCount;

  /// Рамка геймпада на шапке, пока зона — toolbar.
  final bool gamepadActive;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final backToGame = backPath != null && backPath != '/chats';
    final notifyLabel = notifyCount > 99 ? '99+' : '$notifyCount';
    return ChatRoomGamepadLaneHint(
      action: GamepadAction.actionY,
      leading: false,
      child: Padding(
        padding: const EdgeInsets.only(left: 4),
        child: GamepadNavGroup(
          name: 'bt-chat-toolbar',
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (backPath == null)
                const SizedBox(width: 8)
              else
                GamepadFocusBlock(
                  focusable: gamepadActive,
                  radius: 20,
                  onActivate: leaving ? null : onBack,
                  child: Tooltip(
                    message:
                        backToGame ? l10n.chatBackToGame : l10n.chatBackToChats,
                    child: Material(
                      color: Colors.transparent,
                      child: InkWell(
                        key: const ValueKey('bt-room-back'),
                        onTap: leaving ? null : onBack,
                        borderRadius: BorderRadius.circular(20),
                        child: Padding(
                          padding: EdgeInsets.fromLTRB(
                            8,
                            10,
                            notifyCount > 0 ? 6 : 8,
                            10,
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(
                                Icons.arrow_back_rounded,
                                color: leaving
                                    ? AppColors.textSecondary
                                        .withValues(alpha: 0.4)
                                    : null,
                              ),
                              if (notifyCount > 0) ...[
                                const SizedBox(width: 2),
                                Text(
                                  '($notifyLabel)',
                                  key: const ValueKey('bt-room-back-badge'),
                                  style: TextStyle(
                                    color: leaving
                                        ? AppColors.accentStart
                                            .withValues(alpha: 0.4)
                                        : AppColors.accentStart,
                                    fontWeight: FontWeight.w700,
                                    fontSize: 14,
                                    height: 1,
                                  ),
                                ),
                              ],
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              GamepadFocusBlock(
                focusable: gamepadActive,
                radius: 20,
                shape: GamepadHighlightShape.circle,
                onActivate: onAvatarTap,
                child: Tooltip(
                  message: l10n.userInfoTitle,
                  child: MouseRegion(
                    cursor: SystemMouseCursors.click,
                    child: GestureDetector(
                      key: const ValueKey('bt-room-avatar'),
                      onTap: onAvatarTap,
                      behavior: HitTestBehavior.opaque,
                      child: _BtAvatar(
                        entry: entry,
                        radius: 18,
                        showNearby: entry.nearby,
                      ),
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      _btPeerTitle(entry.name, l10n),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: Theme.of(context).textTheme.titleLarge?.copyWith(
                            color: AppColors.textPrimary,
                            fontWeight: FontWeight.w700,
                          ),
                    ),
                    Text(
                      entry.nearby ? l10n.btNearby : l10n.btAway,
                      key: const ValueKey('bt-room-status'),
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
              GamepadFocusBlock(
                focusable: gamepadActive,
                radius: 20,
                shape: GamepadHighlightShape.circle,
                onActivate: onMenu,
                child: IconButton(
                  key: const ValueKey('bt-room-menu'),
                  tooltip: l10n.chatActions,
                  onPressed: onMenu,
                  icon: const Icon(Icons.more_vert_rounded),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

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

class _BtChatRoomState extends ConsumerState<_BtChatRoom>
    with WidgetsBindingObserver {
  final TextEditingController _input = TextEditingController();
  final FocusNode _focus = FocusNode();
  final ScrollController _scrollController = ScrollController();

  /// Кнопка «Отправить» снаружи поля — не снимать фокус при тапе (как онлайн).
  final GlobalKey _sendButtonKey = GlobalKey();
  late final BtChatController _chat = widget.hub.chat;

  /// Кэш до dispose: в Flutter 3.27 `ref` уже закрыт в dispose.
  late final StateController<Widget?> _toolbarLeading;
  final List<_BtPendingImage> _pending = [];
  final Map<String, GlobalKey> _messageKeys = {};
  int _pendingSeq = 0;
  bool _sending = false;
  bool _showScrollToBottomButton = false;
  bool _jumpingToMessage = false;
  bool _leaving = false;
  BtChatMessage? _replyTo;
  BtChatMessage? _editingMessage;
  String? _highlightedMessageID;
  String? _composerAlert;
  ChatRoomGamepadZone _gamepadZone = ChatRoomGamepadZone.messages;
  int _gamepadMessageIndex = 0;

  /// В телефонном альбоме шапка уезжает в тулбар оболочки microtask'ом.
  /// Фокус на её кнопки — только после кадра, когда они уже в дереве.
  bool _focusShellToolbar = false;

  /// Пока пользователь не ушёл со хвоста, A и стик попадают в последнее
  /// сообщение — как `_gamepadMessageIndex = list.length - 1` при открытии
  /// онлайн-комнаты. Список Bluetooth идёт от старых к новым.
  bool _gamepadFollowsTail = true;
  static const double _scrollToBottomThreshold = 80;

  List<BtChatMessage> get _roomMessages => _chat.messages(widget.deviceId);

  /// Хвост ленты, пока выбор не сдвинули. Иначе индекс зажимается в список.
  void _anchorGamepadIndex() {
    final messages = _roomMessages;
    if (messages.isEmpty) {
      _gamepadMessageIndex = 0;
      return;
    }
    if (_gamepadFollowsTail) {
      _gamepadMessageIndex = messages.length - 1;
      return;
    }
    if (_gamepadMessageIndex >= messages.length) {
      _gamepadMessageIndex = messages.length - 1;
    }
  }

  void _rememberGamepadIndex(int index, int count) {
    if (count <= 0) {
      _gamepadMessageIndex = 0;
      _gamepadFollowsTail = true;
      return;
    }
    _gamepadMessageIndex = index.clamp(0, count - 1);
    _gamepadFollowsTail = _gamepadMessageIndex == count - 1;
  }

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _toolbarLeading = ref.read(mobileToolbarLeadingProvider.notifier);
    // open() снимает непрочитанные и оповещает слушателей — во время
    // построения дерева этого делать нельзя.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) _chat.open(widget.deviceId);
    });
    _focus.addListener(_onComposerFocusChanged);
    _input.addListener(_onInput);
    _scrollController.addListener(_onScroll);
  }

  void _onComposerFocusChanged() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      if (_focus.hasFocus) _scrollToBottom();
    });
    // Как онлайн: фокус поля (правка, тап, ответ) сразу отдаёт зону композеру.
    if (!_focus.hasFocus) return;
    if (gamepadConnected() && _gamepadZone != ChatRoomGamepadZone.composer) {
      setState(() => _gamepadZone = ChatRoomGamepadZone.composer);
    }
  }

  @override
  void didChangeMetrics() {
    super.didChangeMetrics();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      if (_focus.hasFocus) _scrollToBottom();
    });
  }

  void _onInput() {
    // Как онлайн: набор текста снимает алерт композера.
    if (_composerAlert == null) {
      setState(() {});
      return;
    }
    setState(() => _composerAlert = null);
  }

  void _onScroll() {
    if (!_scrollController.hasClients) return;
    final nearBottom =
        _scrollController.position.pixels <= _scrollToBottomThreshold;
    if (_showScrollToBottomButton != !nearBottom) {
      setState(() => _showScrollToBottomButton = !nearBottom);
    }
  }

  void _scrollToBottom() {
    if (!_scrollController.hasClients) return;
    unawaited(
      _scrollController.animateTo(
        0,
        duration: const Duration(milliseconds: 220),
        curve: Curves.easeOut,
      ),
    );
  }

  GlobalKey _keyForMessage(String id) =>
      _messageKeys.putIfAbsent(id, GlobalKey.new);

  void _startReply(BtChatMessage message) {
    setState(() {
      _replyTo = message;
      _editingMessage = null;
      _composerAlert = null;
      // Как онлайн: с геймпадом ответ сразу отдаёт фокус кнопкам композера.
      // Иначе зона остаётся «сообщения», пузырь подсвечен, а фото/смайл/отправка
      // не focusable.
      if (gamepadConnected()) {
        _gamepadZone = ChatRoomGamepadZone.composer;
      }
    });
    _focus.requestFocus();
  }

  void _cancelReply() {
    if (_replyTo == null) return;
    setState(() => _replyTo = null);
  }

  bool _canEditMessage(BtChatMessage message) {
    if (!message.mine) return false;
    if (isAnimatedEmojiMessage(message.text)) return false;
    return message.text.trim().isNotEmpty || message.hasImage;
  }

  void _startEdit(BtChatMessage message) {
    var body = message.text.trim();
    if (body == '📷') body = '';
    setState(() {
      _editingMessage = message;
      _replyTo = null;
      _pending.clear();
      _composerAlert = null;
      _input.text = body;
      _input.selection = TextSelection.collapsed(offset: _input.text.length);
    });
    _focus.requestFocus();
  }

  void _cancelComposerContext() {
    final wasEditing = _editingMessage != null;
    setState(() {
      _replyTo = null;
      _editingMessage = null;
      _composerAlert = null;
      if (wasEditing) _input.clear();
    });
  }

  Future<void> _jumpToMessage(String messageId) async {
    final targetId = messageId.trim();
    if (targetId.isEmpty || _jumpingToMessage) return;
    _jumpingToMessage = true;
    try {
      final messages = _chat.messages(widget.deviceId);
      final found = messages.any((m) => m.id == targetId);
      if (!mounted) return;
      if (!found) {
        setState(() => _composerAlert = context.l10n.chatReplySourceMissing);
        return;
      }
      setState(() {
        _highlightedMessageID = targetId;
        _composerAlert = null;
      });

      if (_scrollController.hasClients) {
        final timeline = _buildTimeline(messages);
        final ti = timeline.indexWhere((e) => e.message?.id == targetId);
        if (ti >= 0) {
          var itemsFromEnd = 0;
          for (var i = timeline.length - 1; i > ti; i--) {
            itemsFromEnd++;
          }
          final estimated = (itemsFromEnd * 96.0)
              .clamp(0.0, _scrollController.position.maxScrollExtent);
          _scrollController.jumpTo(estimated);
        }
      }

      for (var attempt = 0; attempt < 12; attempt++) {
        await Future<void>.delayed(Duration.zero);
        if (!mounted) return;
        await WidgetsBinding.instance.endOfFrame;
        final ctx = _keyForMessage(targetId).currentContext;
        if (ctx != null && ctx.mounted) {
          await Scrollable.ensureVisible(
            ctx,
            duration: attempt == 0
                ? Duration.zero
                : const Duration(milliseconds: 280),
            curve: Curves.easeOutCubic,
            alignment: 0.28,
          );
          break;
        }
        if (_scrollController.hasClients) {
          final next = (_scrollController.offset + 220)
              .clamp(0.0, _scrollController.position.maxScrollExtent);
          _scrollController.jumpTo(next);
        }
      }

      await Future<void>.delayed(const Duration(milliseconds: 1400));
      if (!mounted) return;
      if (_highlightedMessageID == targetId) {
        setState(() => _highlightedMessageID = null);
      }
    } finally {
      _jumpingToMessage = false;
    }
  }

  String _replyAuthorLabel(BtChatMessage message) {
    if (message.mine) return context.l10n.chatReplySelf;
    final name = _chat.entry(widget.deviceId).name.trim();
    if (name.isNotEmpty) return name;
    return context.l10n.chatReplyPeer;
  }

  String _replyPreviewLabel(BtChatMessage message) {
    return btChatPreviewLabel(
      message,
      context.l10n,
      emptyHint: true,
    );
  }

  void _goBack() {
    final path = widget.backPath;
    if (path == null || _leaving) return;
    setState(() => _leaving = true);
    context.go(path);
  }

  /// Системный/свайп «назад»: сначала снять reply/edit, как онлайн.
  /// Кнопка шапки (`onBack`) по-прежнему сразу выходит из комнаты.
  bool _handleRoomBack() {
    if (_replyTo != null || _editingMessage != null) {
      _cancelComposerContext();
      return true;
    }
    _goBack();
    return true;
  }

  @override
  void dispose() {
    final toolbarLeading = _toolbarLeading;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (toolbarLeading.mounted) toolbarLeading.state = null;
    });
    WidgetsBinding.instance.removeObserver(this);
    _chat.close(widget.deviceId);
    _scrollController.removeListener(_onScroll);
    _scrollController.dispose();
    _input.removeListener(_onInput);
    _input.dispose();
    _focus.removeListener(_onComposerFocusChanged);
    _focus.dispose();
    super.dispose();
  }

  /// Как `_shellNotificationCount` онлайн-комнаты, пока нижнее меню скрыто:
  /// другие Bluetooth-диалоги и бейджи «Главной». Друзья и сетевые инвайты
  /// в офлайне не опрашиваем — этих вкладок нет.
  int _backNotifyCount() {
    var otherChats = 0;
    for (final item in _chat.entries) {
      if (item.deviceId == widget.deviceId) continue;
      otherChats += item.unread;
    }
    final dailyReward =
        ref.watch(dailyRewardAvailableProvider).valueOrNull == true ? 1 : 0;
    final achievements =
        ref.watch(achievementsUnclaimedCountProvider).valueOrNull ?? 0;
    final tasks = ref.watch(tasksUnclaimedCountProvider).valueOrNull ?? 0;
    final collectionIncome =
        ref.watch(collectionIncomeAvailableProvider) ? 1 : 0;
    final gifted = ref.watch(unreadGiftedCollectionsCountProvider);
    return otherChats +
        dailyReward +
        achievements +
        tasks +
        collectionIncome +
        gifted;
  }

  /// Шапка комнаты: назад / аватар / имя / меню. В landscape уходит в shell.
  Widget _buildRoomToolbar({
    required BtChatEntry entry,
    required int notifyCount,
  }) {
    return _BtRoomToolbar(
      entry: entry,
      backPath: widget.backPath,
      leaving: _leaving,
      onBack: _goBack,
      onAvatarTap: () => unawaited(
        _showBtPeerInfo(context: context, entry: entry),
      ),
      onMenu: () => unawaited(_showRoomMenu(entry)),
      notifyCount: notifyCount,
      gamepadActive: _gamepadZone == ChatRoomGamepadZone.toolbar,
    );
  }

  bool _onGamepad(GamepadAction action) {
    if (action == GamepadAction.shoulderL ||
        action == GamepadAction.shoulderR) {
      return false;
    }
    if (chatRoomGoesToToolbar(action)) {
      _enterGamepadZone(ChatRoomGamepadZone.toolbar);
      return true;
    }
    if (chatRoomGoesToComposer(action)) {
      _enterGamepadZone(ChatRoomGamepadZone.composer);
      return true;
    }
    if (GamepadKeyboardController.instance.visible || isEditableTextFocused()) {
      if (action == GamepadAction.cancel &&
          !GamepadKeyboardController.instance.visible) {
        return _handleRoomBack();
      }
      if (action == GamepadAction.confirm &&
          !GamepadKeyboardController.instance.visible) {
        GamepadKeyboardController.instance.show();
        return true;
      }
      if (chatRoomStickReturnsToMessages(
            zone: ChatRoomGamepadZone.composer,
            action: action,
          ) &&
          !GamepadKeyboardController.instance.visible) {
        _enterGamepadZone(ChatRoomGamepadZone.messages);
        return true;
      }
      return false;
    }
    if (action == GamepadAction.cancel) {
      return _handleRoomBack();
    }
    _anchorGamepadIndex();
    final messages = _roomMessages;
    if (chatRoomStickReturnsToMessages(zone: _gamepadZone, action: action)) {
      _enterGamepadZone(ChatRoomGamepadZone.messages);
      return true;
    }
    if (action == GamepadAction.up || action == GamepadAction.down) {
      if (_gamepadZone == ChatRoomGamepadZone.messages && messages.isNotEmpty) {
        setState(() {
          _rememberGamepadIndex(
            chatRoomMessageIndexAfterMove(
              index: _gamepadMessageIndex,
              count: messages.length,
              action: action,
            ),
            messages.length,
          );
        });
        _ensureGamepadMessageVisible();
      }
      return true;
    }
    if (_gamepadZone == ChatRoomGamepadZone.messages) {
      if (chatRoomHorizontalIsReply(action) && messages.isNotEmpty) {
        _startReply(messages[_gamepadMessageIndex]);
        return true;
      }
      if (action == GamepadAction.scrollUp ||
          action == GamepadAction.scrollDown) {
        unawaited(
          _pageGamepadMessages(visualUp: action == GamepadAction.scrollUp),
        );
        return true;
      }
      if (action == GamepadAction.confirm) {
        if (messages.isEmpty) {
          _enterGamepadZone(ChatRoomGamepadZone.composer);
          return true;
        }
        unawaited(_showMessageActions(messages[_gamepadMessageIndex]));
        return true;
      }
      return true;
    }
    if (action == GamepadAction.left ||
        action == GamepadAction.right ||
        action == GamepadAction.confirm) {
      return handleGamepadUiAction(context, action);
    }
    return true;
  }

  void _enterGamepadZone(ChatRoomGamepadZone zone) {
    final shellToolbar = zone == ChatRoomGamepadZone.toolbar &&
        isNarrow(context) &&
        MediaQuery.orientationOf(context) == Orientation.landscape;
    setState(() {
      _gamepadZone = zone;
      if (shellToolbar) _focusShellToolbar = true;
    });
    if (zone == ChatRoomGamepadZone.messages) {
      FocusManager.instance.primaryFocus?.unfocus();
      _anchorGamepadIndex();
      if (_roomMessages.isNotEmpty) _ensureGamepadMessageVisible();
      return;
    }
    // В альбоме кнопки шапки ещё не focusable: их вставит microtask сборки.
    if (shellToolbar) return;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted || _gamepadZone != zone) return;
      focusFirstVisibleGamepadTarget();
    });
  }

  void _ensureGamepadMessageVisible() {
    final messages = _roomMessages;
    if (messages.isEmpty) return;
    final index = _gamepadMessageIndex.clamp(0, messages.length - 1);
    final ctx = _keyForMessage(messages[index].id).currentContext;
    if (ctx != null && ctx.mounted) {
      unawaited(
        Scrollable.ensureVisible(
          ctx,
          alignment: 0.12,
          duration: const Duration(milliseconds: 140),
        ),
      );
    }
  }

  Future<void> _pageGamepadMessages({required bool visualUp}) async {
    final messages = _roomMessages;
    if (messages.isEmpty || !_scrollController.hasClients) return;
    final pos = _scrollController.position;
    if (!pos.hasPixels || !pos.hasContentDimensions) return;
    final viewport = pos.viewportDimension;
    if (viewport <= 0) return;
    final delta = viewport * (visualUp ? 1.0 : -1.0);
    final next = (pos.pixels + delta).clamp(
      pos.minScrollExtent,
      pos.maxScrollExtent,
    );
    if ((next - pos.pixels).abs() >= 1) {
      await pos.animateTo(
        next,
        duration: const Duration(milliseconds: 160),
        curve: Curves.easeOut,
      );
    } else {
      final step = chatRoomPageStep(viewport: viewport, itemExtent: 72);
      setState(() {
        _rememberGamepadIndex(
          chatRoomPageIndex(
            index: _gamepadMessageIndex,
            count: messages.length,
            step: step,
            visualUp: visualUp,
          ),
          messages.length,
        );
      });
      _ensureGamepadMessageVisible();
      return;
    }
    if (!mounted) return;
    await WidgetsBinding.instance.endOfFrame;
    if (!mounted) return;
    _selectFirstVisibleGamepadMessage();
  }

  void _selectFirstVisibleGamepadMessage() {
    final messages = _roomMessages;
    if (messages.isEmpty) return;
    final scrollCtx = _scrollController.hasClients
        ? _scrollController.position.context.notificationContext
        : null;
    final listBox = scrollCtx?.findRenderObject();
    Rect? viewport;
    if (listBox is RenderBox && listBox.hasSize && listBox.attached) {
      final origin = listBox.localToGlobal(Offset.zero);
      viewport = origin & listBox.size;
    }
    String? firstId;
    var bestTop = double.infinity;
    for (final message in messages) {
      final ctx = _keyForMessage(message.id).currentContext;
      if (ctx == null || !ctx.mounted) continue;
      final box = ctx.findRenderObject();
      if (box is! RenderBox || !box.hasSize || !box.attached) continue;
      final origin = box.localToGlobal(Offset.zero);
      final rect = origin & box.size;
      if (viewport != null && !rect.overlaps(viewport)) continue;
      if (origin.dy < bestTop) {
        bestTop = origin.dy;
        firstId = message.id;
      }
    }
    if (firstId == null) return;
    final index = messages.indexWhere((m) => m.id == firstId);
    if (index < 0) return;
    setState(() {
      _gamepadZone = ChatRoomGamepadZone.messages;
      _rememberGamepadIndex(index, messages.length);
    });
  }

  Widget _messageActionTile({
    required String value,
    required String label,
    required void Function([String? value]) onSelect,
    bool danger = false,
    bool autofocus = false,
    Key? key,
  }) {
    return GamepadFocusBlock(
      autofocus: autofocus,
      radius: AppRadius.input,
      onActivate: () => onSelect(value),
      child: InkWell(
        key: key,
        onTap: () => onSelect(value),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 12),
          child: Text(
            label,
            style: TextStyle(
              color: danger ? Colors.red.shade700 : AppColors.textPrimary,
              fontSize: 15,
              fontWeight: FontWeight.w500,
            ),
          ),
        ),
      ),
    );
  }

  Future<void> _showMessageActions(BtChatMessage message) async {
    final mine = message.mine;
    final canEdit = _canEditMessage(message);
    final media = MediaQuery.of(context);
    final screen = media.size;
    final pad = media.padding;
    const menuWidth = 180.0;
    final menuMaxHeight = mine && canEdit ? 168.0 : 120.0;
    const gap = 6.0;

    double? left;
    double? right;
    var top = screen.height * 0.35;

    final box = _keyForMessage(message.id).currentContext?.findRenderObject()
        as RenderBox?;
    if (box != null && box.hasSize && box.attached) {
      final origin = box.localToGlobal(Offset.zero);
      final bubble = box.size;
      final spaceBelow =
          screen.height - pad.bottom - (origin.dy + bubble.height);
      if (spaceBelow >= menuMaxHeight + gap) {
        top = origin.dy + bubble.height + gap;
      } else {
        top = (origin.dy - menuMaxHeight - gap)
            .clamp(pad.top + 8.0, screen.height - pad.bottom - menuMaxHeight);
      }
      if (mine) {
        right = (screen.width - origin.dx - bubble.width)
            .clamp(8.0, screen.width - menuWidth - 8.0);
      } else {
        left = origin.dx.clamp(8.0, screen.width - menuWidth - 8.0);
      }
    } else if (mine) {
      right = 16;
    } else {
      left = 16;
    }

    final future = showGeneralDialog<String>(
      context: context,
      barrierDismissible: true,
      barrierLabel: MaterialLocalizations.of(context).modalBarrierDismissLabel,
      barrierColor: Colors.black26,
      transitionDuration: const Duration(milliseconds: 120),
      pageBuilder: (ctx, animation, secondaryAnimation) {
        var closed = false;
        void close([String? value]) {
          if (closed) return;
          closed = true;
          final nav = Navigator.of(ctx);
          if (nav.canPop()) nav.pop(value);
        }

        return GamepadScope(
          exclusive: true,
          onAction: (pad) {
            if (chatRoomActionMenuKeepsOpen(pad)) {
              final nav = pad == GamepadAction.scrollUp
                  ? GamepadAction.up
                  : pad == GamepadAction.scrollDown
                      ? GamepadAction.down
                      : pad;
              return handleGamepadUiAction(ctx, nav);
            }
            close();
            return true;
          },
          child: GamepadNavGroup(
            name: 'bt-chat-msg-actions',
            exclusive: true,
            child: Stack(
              children: [
                Positioned(
                  left: left,
                  right: right,
                  top: top,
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
                      child: ConstrainedBox(
                        constraints: const BoxConstraints(
                          minWidth: 148,
                          maxWidth: menuWidth,
                        ),
                        child: IntrinsicWidth(
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              _messageActionTile(
                                key: ValueKey('bt-msg-reply-${message.id}'),
                                value: 'reply',
                                label: context.l10n.commonReply,
                                onSelect: close,
                                autofocus: true,
                              ),
                              if (canEdit)
                                _messageActionTile(
                                  key: ValueKey('bt-msg-edit-${message.id}'),
                                  value: 'edit',
                                  label: context.l10n.commonEdit,
                                  onSelect: close,
                                ),
                              if (mine)
                                _messageActionTile(
                                  key: ValueKey('bt-msg-delete-${message.id}'),
                                  value: 'delete',
                                  label: context.l10n.commonDelete,
                                  danger: true,
                                  onSelect: close,
                                ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
    WidgetsBinding.instance.addPostFrameCallback((_) {
      focusFirstVisibleGamepadTarget();
    });
    final action = await future;
    if (!mounted || action == null) return;
    switch (action) {
      case 'reply':
        _startReply(message);
      case 'edit':
        _startEdit(message);
      case 'delete':
        if (_replyTo?.id == message.id) _cancelReply();
        if (_editingMessage?.id == message.id) _cancelComposerContext();
        _chat.deleteMessage(widget.deviceId, message.id);
    }
  }

  Widget _wrapSwipeReply({
    required BtChatMessage message,
    required AlignmentGeometry alignment,
    required Widget child,
  }) {
    final messages = _roomMessages;
    final gamepadHit = gamepadConnected() &&
        _gamepadZone == ChatRoomGamepadZone.messages &&
        messages.isNotEmpty &&
        messages[_gamepadMessageIndex.clamp(0, messages.length - 1)].id ==
            message.id;
    final highlighted = _highlightedMessageID == message.id || gamepadHit;
    return KeyedSubtree(
      key: _keyForMessage(message.id),
      child: Dismissible(
        key: ValueKey('bt-swipe-${message.id}'),
        direction: DismissDirection.endToStart,
        dismissThresholds: const {
          DismissDirection.endToStart: 0.15,
        },
        movementDuration: const Duration(milliseconds: 180),
        confirmDismiss: (_) async {
          _startReply(message);
          return false;
        },
        background: Container(
          alignment: Alignment.centerRight,
          padding: const EdgeInsets.only(right: 18),
          child: const Icon(
            Icons.reply_rounded,
            color: AppColors.accentStart,
            size: 26,
          ),
        ),
        child: Align(
          alignment: alignment,
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 220),
            decoration: highlighted
                ? BoxDecoration(
                    borderRadius: BorderRadius.circular(16),
                    boxShadow: [
                      BoxShadow(
                        color: AppColors.accentStart.withValues(alpha: 0.35),
                        blurRadius: 10,
                        spreadRadius: 1,
                      ),
                    ],
                  )
                : null,
            child: GestureDetector(
              onLongPress: () => unawaited(_showMessageActions(message)),
              behavior: HitTestBehavior.opaque,
              child: child,
            ),
          ),
        ),
      ),
    );
  }

  List<_BtTimelineEntry> _buildTimeline(List<BtChatMessage> messages) {
    final l10n = context.l10n;
    final entries = <_BtTimelineEntry>[];
    DateTime? previousDate;
    for (final message in messages) {
      final local = message.at.toLocal();
      final currentDate = DateTime(local.year, local.month, local.day);
      if (previousDate == null || currentDate != previousDate) {
        entries.add(
          _BtTimelineEntry.header(_btDateGroupTitle(local, l10n)),
        );
        previousDate = currentDate;
      }
      entries.add(_BtTimelineEntry.message(message));
    }
    return entries;
  }

  bool get _canSend {
    if (_sending) return false;
    if (_editingMessage != null) {
      final body = _input.text.trim();
      if (body.isNotEmpty) return true;
      return _editingMessage!.hasImage;
    }
    if (_pending.any((e) => e.isLoading)) return false;
    if (_pending.any((e) => e.image != null)) return true;
    return _input.text.trim().isNotEmpty;
  }

  Future<void> _send() async {
    if (!_canSend) return;
    final editing = _editingMessage;
    if (editing != null) {
      setState(() {
        _sending = true;
        _composerAlert = null;
      });
      try {
        final ok = _chat.editMessage(
          widget.deviceId,
          editing.id,
          _input.text,
        );
        if (!mounted) return;
        if (!ok) {
          setState(() => _composerAlert = context.l10n.chatEditFailed);
          return;
        }
        setState(() {
          _input.clear();
          _editingMessage = null;
          _replyTo = null;
          _pending.clear();
          _composerAlert = null;
        });
        // Как онлайн: после правки не requestFocus и ленту не уводим вниз.
      } finally {
        if (mounted) setState(() => _sending = false);
      }
      return;
    }
    final text = _input.text;
    final replyId = _replyTo?.id;
    final images = [
      for (final e in _pending)
        if (e.image != null)
          BtChatImage(base64: e.image!.base64, mime: e.image!.mime),
    ];
    setState(() {
      _sending = true;
      _composerAlert = null;
    });
    try {
      // До трёх фото в одном пузыре, как онлайн. По BLE уходит одним сообщением.
      final sentAny = _chat.send(
        widget.deviceId,
        text,
        images: images.isEmpty ? null : images,
        replyToMessageId: replyId,
      );
      if (!mounted) return;
      if (!sentAny) {
        setState(() => _composerAlert = context.l10n.chatSendFailed);
        return;
      }
      setState(() {
        _input.clear();
        _pending.clear();
        _replyTo = null;
        _composerAlert = null;
      });
      _focus.requestFocus();
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) _scrollToBottom();
      });
    } finally {
      if (mounted) setState(() => _sending = false);
    }
  }

  Future<void> _sendEmoji(InventoryItem item) async {
    final name = item.animatedName;
    if (name == null || name.isEmpty || _sending) return;
    if (item.quantity <= 0) return;
    setState(() {
      _sending = true;
      _composerAlert = null;
    });
    try {
      // Как онлайн (`_sendAnimatedEmoji`): без replyTo — смайл не «съедает»
      // режим ответа и не становится цитатой. Баннер ответа/правки остаётся.
      final sent = _chat.send(
        widget.deviceId,
        encodeAnimatedEmojiMessage(name),
      );
      if (!mounted) return;
      if (!sent) {
        // Как онлайн: ошибка отправки смайла не молчит.
        setState(() => _composerAlert = context.l10n.chatEmojiSendFailed);
        return;
      }
      setState(() => _composerAlert = null);
      await _consumeEmojiLocally(item);
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) _scrollToBottom();
      });
    } finally {
      if (mounted) setState(() => _sending = false);
    }
  }

  /// В офлайне сервера нет — уменьшаем кэш инвентаря на устройстве.
  Future<void> _consumeEmojiLocally(InventoryItem item) async {
    final user = ref.read(authStateProvider).valueOrNull;
    if (user == null) return;
    final cached = List<InventoryItem>.from(
        ref.read(inventoryListProvider).valueOrNull ??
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
    if (!mounted) return;
    ref.invalidate(inventoryListProvider);
  }

  Future<void> _pickPhoto() async {
    if (_sending || _editingMessage != null || _pending.length >= 3) return;
    final raw = await pickChatImageRawBytes(ImageSource.gallery);
    if (!mounted || raw == null) return;
    if (_pending.length >= 3) return;
    final entryId = 'bt_pending_${_pendingSeq++}';
    setState(() {
      _pending.add(_BtPendingImage.loading(entryId));
      _composerAlert = null;
    });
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
        _composerAlert = context.l10n.commonGenericError;
      } else {
        _pending[index] = _BtPendingImage.ready(entryId, picked);
      }
    });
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
    const menuWidth = 260.0;
    final future = showGeneralDialog<_BtRoomAction>(
      context: context,
      barrierDismissible: true,
      barrierLabel: MaterialLocalizations.of(context).modalBarrierDismissLabel,
      barrierColor: Colors.black26,
      transitionDuration: const Duration(milliseconds: 120),
      pageBuilder: (ctx, animation, secondaryAnimation) {
        var closed = false;
        void close([_BtRoomAction? value]) {
          if (closed) return;
          closed = true;
          final nav = Navigator.of(ctx);
          if (nav.canPop()) nav.pop(value);
        }

        Widget item({
          required Key key,
          required String label,
          required _BtRoomAction value,
          required bool autofocus,
          bool danger = false,
        }) {
          return GamepadFocusBlock(
            autofocus: autofocus,
            radius: AppRadius.input,
            onActivate: () => close(value),
            child: InkWell(
              key: key,
              onTap: () => close(value),
              child: Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: 18,
                  vertical: 12,
                ),
                child: Text(
                  label,
                  style: TextStyle(
                    color: danger ? Colors.red.shade700 : AppColors.textPrimary,
                    fontSize: 15,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ),
            ),
          );
        }

        return GamepadScope(
          exclusive: true,
          onAction: (pad) {
            if (chatRoomActionMenuKeepsOpen(pad)) {
              final nav = pad == GamepadAction.scrollUp
                  ? GamepadAction.up
                  : pad == GamepadAction.scrollDown
                      ? GamepadAction.down
                      : pad;
              return handleGamepadUiAction(ctx, nav);
            }
            close();
            return true;
          },
          child: GamepadNavGroup(
            name: 'bt-chat-room-actions',
            exclusive: true,
            child: Stack(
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
                      child: ConstrainedBox(
                        constraints: const BoxConstraints(
                          minWidth: 168,
                          maxWidth: menuWidth,
                        ),
                        child: IntrinsicWidth(
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              item(
                                key: const ValueKey('bt-room-menu-clear'),
                                label: l10n.chatsClearConfirm,
                                value: _BtRoomAction.clearChat,
                                autofocus: true,
                              ),
                              item(
                                key: const ValueKey('bt-room-menu-block'),
                                label: l10n.chatsBlockConfirm,
                                value: _BtRoomAction.blockUser,
                                danger: true,
                                autofocus: false,
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
    WidgetsBinding.instance.addPostFrameCallback((_) {
      focusFirstVisibleGamepadTarget();
    });
    final action = await future;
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
    _anchorGamepadIndex();
    final messages = _chat.messages(widget.deviceId);
    final timeline = _buildTimeline(messages);
    final narrowLandscape = isNarrow(context) &&
        MediaQuery.orientationOf(context) == Orientation.landscape;
    final canSwipeBack = widget.backPath != null && !_leaving;
    final notifyCount = _backNotifyCount();
    final inComposer = _gamepadZone == ChatRoomGamepadZone.composer;

    // Как онлайн: в phone landscape шапка уходит в shell toolbar.
    // Виджет собран здесь: в microtask ref.watch уже нельзя.
    // Фокус Y ждёт следующий кадр: иначе post-frame садится на поле,
    // пока кнопки шапки ещё не в дереве.
    if (narrowLandscape) {
      final toolbar = _buildRoomToolbar(
        entry: entry,
        notifyCount: notifyCount,
      );
      final focusToolbar = _focusShellToolbar;
      _focusShellToolbar = false;
      Future.microtask(() {
        if (!mounted || !_toolbarLeading.mounted) return;
        _toolbarLeading.state = toolbar;
        if (!focusToolbar) return;
        WidgetsBinding.instance.addPostFrameCallback((_) {
          if (!mounted || _gamepadZone != ChatRoomGamepadZone.toolbar) return;
          focusFirstVisibleGamepadTarget();
        });
      });
    }

    final room = Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (!narrowLandscape)
          Padding(
            padding: const EdgeInsets.fromLTRB(12, 8, 12, 10),
            child: _buildRoomToolbar(
              entry: entry,
              notifyCount: notifyCount,
            ),
          ),
        Expanded(
          child: Stack(
            children: [
              messages.isEmpty
                  ? ListView(
                      physics: const AlwaysScrollableScrollPhysics(
                        parent: ClampingScrollPhysics(),
                      ),
                      children: [
                        const SizedBox(height: 120),
                        Center(
                          child: Text(
                            l10n.chatEmpty,
                            textAlign: TextAlign.center,
                            style: const TextStyle(
                              color: AppColors.textSecondary,
                            ),
                          ),
                        ),
                      ],
                    )
                  : ListView.builder(
                      controller: _scrollController,
                      reverse: true,
                      physics: const AlwaysScrollableScrollPhysics(
                        parent: ClampingScrollPhysics(),
                      ),
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 10,
                      ),
                      itemCount: timeline.length,
                      itemBuilder: (context, index) {
                        final entryItem = timeline[timeline.length - 1 - index];
                        if (entryItem.isHeader) {
                          return _BtDateChip(label: entryItem.header!);
                        }
                        final message = entryItem.message!;
                        final isEmoji = isAnimatedEmojiMessage(message.text) &&
                            !message.hasImage;
                        return _wrapSwipeReply(
                          message: message,
                          alignment: message.mine
                              ? Alignment.centerRight
                              : (isEmoji
                                  ? Alignment.center
                                  : Alignment.centerLeft),
                          child: _BtBubble(
                            key: ValueKey('bt-bubble-${message.id}'),
                            message: message,
                            onJumpToReply: message.hasReply
                                ? () => unawaited(
                                      _jumpToMessage(message.replyToId!),
                                    )
                                : null,
                          ),
                        );
                      },
                    ),
              if (_showScrollToBottomButton && messages.isNotEmpty)
                Positioned(
                  bottom: 16,
                  left: 0,
                  right: 0,
                  child: Center(
                    child: Tooltip(
                      message: l10n.chatScrollToEnd,
                      child: Material(
                        color: Colors.transparent,
                        child: InkWell(
                          key: const ValueKey('bt-scroll-to-bottom'),
                          onTap: _scrollToBottom,
                          borderRadius: BorderRadius.circular(28),
                          child: Container(
                            padding: const EdgeInsets.all(2),
                            decoration: BoxDecoration(
                              gradient: AppGradients.borderAt(0.22),
                              borderRadius: BorderRadius.circular(28),
                            ),
                            child: Container(
                              padding: const EdgeInsets.all(10),
                              decoration: BoxDecoration(
                                color: Colors.transparent,
                                borderRadius: BorderRadius.circular(26),
                              ),
                              child: const Icon(
                                Icons.keyboard_double_arrow_down_rounded,
                                color: AppColors.accentStart,
                                size: 28,
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
            ],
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
        if (_composerAlert != null)
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 0, 20, 4),
            child: Text(
              key: const ValueKey('bt-composer-alert'),
              _composerAlert!,
              textAlign: TextAlign.center,
              style: TextStyle(
                color: Colors.red.shade700,
                fontSize: 13,
                fontWeight: FontWeight.w500,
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
                                      onTap: () =>
                                          ChatImageFullscreenViewer.open(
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
          child: ChatRoomGamepadLaneHint(
            action: GamepadAction.actionX,
            child: GamepadNavGroup(
              name: 'bt-chat-composer',
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  GamepadFocusBlock(
                    focusable: inComposer,
                    radius: 20,
                    shape: GamepadHighlightShape.circle,
                    onActivate: (_sending ||
                            _editingMessage != null ||
                            _pending.length >= 3)
                        ? null
                        : _pickPhoto,
                    child: IconButton(
                      key: const ValueKey('bt-room-photo'),
                      onPressed: (_sending ||
                              _editingMessage != null ||
                              _pending.length >= 3)
                          ? null
                          : _pickPhoto,
                      tooltip: l10n.photo,
                      padding: const EdgeInsets.all(10),
                      constraints: const BoxConstraints(
                        minWidth: 48,
                        minHeight: 48,
                      ),
                      icon: Icon(
                        Icons.image_outlined,
                        color: (_sending ||
                                _editingMessage != null ||
                                _pending.length >= 3)
                            ? _btComposerIconPurple.withValues(alpha: 0.35)
                            : _btComposerIconPurple,
                        size: 28,
                      ),
                    ),
                  ),
                  Expanded(
                    child: GamepadFieldBlock(
                      inputFocus: _focus,
                      openOnFocus: false,
                      child: Container(
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(26),
                        ),
                        clipBehavior: Clip.antiAlias,
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            if (_replyTo != null || _editingMessage != null)
                              Padding(
                                key: ValueKey(
                                  _editingMessage != null
                                      ? 'bt-edit-banner-${_editingMessage!.id}'
                                      : 'bt-reply-banner-${_replyTo!.id}',
                                ),
                                padding: const EdgeInsets.fromLTRB(12, 8, 4, 0),
                                child: Row(
                                  children: [
                                    Container(
                                      width: 3,
                                      height: 34,
                                      decoration: BoxDecoration(
                                        color: _btComposerIconPurple,
                                        borderRadius: BorderRadius.circular(2),
                                      ),
                                    ),
                                    const SizedBox(width: 8),
                                    Expanded(
                                      child: Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          Text(
                                            _editingMessage != null
                                                ? l10n.chatEditing
                                                : l10n.chatReplyingTo(
                                                    _replyAuthorLabel(
                                                        _replyTo!),
                                                  ),
                                            style: const TextStyle(
                                              color: _btComposerIconPurple,
                                              fontWeight: FontWeight.w600,
                                              fontSize: 12,
                                            ),
                                          ),
                                          Text(
                                            _replyPreviewLabel(
                                              _editingMessage ?? _replyTo!,
                                            ),
                                            maxLines: 1,
                                            overflow: TextOverflow.ellipsis,
                                            style: const TextStyle(
                                              color: AppColors.textSecondary,
                                              fontSize: 12,
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                    IconButton(
                                      key: ValueKey(
                                        _editingMessage != null
                                            ? 'bt-edit-cancel'
                                            : 'bt-reply-cancel',
                                      ),
                                      onPressed: _cancelComposerContext,
                                      visualDensity: VisualDensity.compact,
                                      icon: const Icon(
                                        Icons.close_rounded,
                                        size: 18,
                                        color: _btComposerIconPurple,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            TextField(
                              key: const ValueKey('bt-room-input'),
                              controller: _input,
                              focusNode: _focus,
                              readOnly: gamepadConnected(),
                              showCursor: true,
                              contextMenuBuilder: (ctx, editableTextState) {
                                return AdaptiveTextSelectionToolbar
                                    .editableText(
                                  editableTextState: editableTextState,
                                );
                              },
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
                                  color: AppColors.textSecondary
                                      .withValues(alpha: 0.85),
                                ),
                                counterText: '',
                                filled: false,
                                isDense: true,
                                border: InputBorder.none,
                                enabledBorder: InputBorder.none,
                                focusedBorder: InputBorder.none,
                                disabledBorder: InputBorder.none,
                                errorBorder: InputBorder.none,
                                focusedErrorBorder: InputBorder.none,
                                contentPadding:
                                    const EdgeInsets.fromLTRB(16, 14, 16, 14),
                              ),
                              textInputAction: TextInputAction.send,
                              onTap: () {
                                _scrollToBottom();
                                if (gamepadConnected()) {
                                  GamepadKeyboardController.instance.show();
                                }
                              },
                              // Не снимать фокус при тапе по «Отправить» снаружи поля.
                              onTapOutside: (event) {
                                final sendCtx = _sendButtonKey.currentContext;
                                if (sendCtx != null) {
                                  final box =
                                      sendCtx.findRenderObject() as RenderBox?;
                                  if (box != null && box.hasSize) {
                                    final local =
                                        box.globalToLocal(event.position);
                                    if (box.paintBounds
                                        .inflate(8)
                                        .contains(local)) {
                                      return;
                                    }
                                  }
                                }
                                _focus.unfocus();
                              },
                              onEditingComplete: () => unawaited(_send()),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                  GamepadFocusBlock(
                    focusable: inComposer,
                    radius: 20,
                    shape: GamepadHighlightShape.circle,
                    onActivate:
                        _sending ? null : () => unawaited(_openEmojiPicker()),
                    child: IconButton(
                      key: const ValueKey('bt-room-emoji'),
                      onPressed:
                          _sending ? null : () => unawaited(_openEmojiPicker()),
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
                  ),
                  GamepadFocusBlock(
                    focusable: inComposer,
                    radius: 20,
                    shape: GamepadHighlightShape.circle,
                    onActivate: (_sending || _pending.any((e) => e.isLoading))
                        ? null
                        : () => unawaited(_send()),
                    child: Focus(
                      canRequestFocus: false,
                      skipTraversal: true,
                      descendantsAreFocusable: false,
                      child: KeyedSubtree(
                        key: const ValueKey('bt-room-send'),
                        child: IconButton(
                          key: _sendButtonKey,
                          // Как онлайн: кнопка остаётся фиолетовой и нажатой при пустом
                          // поле. Пустая отправка — no-op внутри `_send`.
                          onPressed:
                              (_sending || _pending.any((e) => e.isLoading))
                                  ? null
                                  : () => unawaited(_send()),
                          tooltip: _editingMessage != null
                              ? l10n.commonSave
                              : l10n.commonSend,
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
                              : Icon(
                                  _editingMessage != null
                                      ? Icons.check_rounded
                                      : Icons.send_rounded,
                                  color: _btComposerIconPurple,
                                  size: 28,
                                ),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ],
    );

    // Как онлайн: системный/свайп «назад» — сначала reply/edit, потом список.
    final withBack = PopScope(
      canPop: widget.backPath == null || _leaving,
      onPopInvokedWithResult: (didPop, _) {
        if (didPop) return;
        _handleRoomBack();
      },
      child: room,
    );
    final swiped = canSwipeBack
        ? SwipeBackScope(
            onBack: _handleRoomBack,
            bottomInset: 72,
            child: withBack,
          )
        : withBack;
    return GamepadScope(
      onAction: _onGamepad,
      child: swiped,
    );
  }
}

class _BtTimelineEntry {
  const _BtTimelineEntry.header(this.header) : message = null;
  const _BtTimelineEntry.message(this.message) : header = null;

  final String? header;
  final BtChatMessage? message;

  bool get isHeader => header != null;
}

class _BtDateChip extends StatelessWidget {
  const _BtDateChip({required this.label});

  final String label;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(0, 8, 0, 10),
      child: Center(
        child: Container(
          key: ValueKey('bt-date-$label'),
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
          decoration: BoxDecoration(
            color: AppColors.surfaceCard.withValues(alpha: 0.7),
            borderRadius: BorderRadius.circular(999),
            border: Border.all(color: Colors.black.withValues(alpha: 0.08)),
          ),
          child: Text(
            label,
            style: const TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w600,
              color: AppColors.textSecondary,
            ),
          ),
        ),
      ),
    );
  }
}

class _BtReplyQuote extends StatelessWidget {
  const _BtReplyQuote({
    required this.message,
    this.onTap,
  });

  final BtChatMessage message;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    var text = (message.replyToText ?? '').trim();
    if (text == '📷') text = '';
    final label = message.replyToHasImage
        ? (text.isNotEmpty
            ? l10n.photoWithText(formatChatMessagePreview(text))
            : l10n.photo)
        : (text.isNotEmpty
            ? formatChatMessagePreview(text)
            : l10n.chatMessageHint);
    return Material(
      color: Colors.transparent,
      child: InkWell(
        key: ValueKey('bt-reply-quote-${message.id}'),
        onTap: onTap,
        borderRadius: BorderRadius.circular(8),
        child: Container(
          width: double.infinity,
          margin: const EdgeInsets.only(bottom: 6),
          padding: const EdgeInsets.fromLTRB(8, 6, 8, 6),
          decoration: BoxDecoration(
            color: Colors.black.withValues(alpha: 0.05),
            borderRadius: BorderRadius.circular(8),
            border: const Border(
              left: BorderSide(
                color: AppColors.accentStart,
                width: 3,
              ),
            ),
          ),
          child: Text(
            label,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(
              color: AppColors.textSecondary,
              fontSize: 12,
            ),
          ),
        ),
      ),
    );
  }
}

/// Ряд фото в пузыре: те же сторона, зазор и скругление, что в онлайн-чате.
class _BtAlbumRow extends StatelessWidget {
  const _BtAlbumRow({
    required this.messageId,
    required this.images,
  });

  final String messageId;
  final List<BtChatImage> images;

  @override
  Widget build(BuildContext context) {
    final shown = images.length > btChatMaxImages
        ? images.sublist(0, btChatMaxImages)
        : images;
    final side = btChatAlbumSide(shown.length);
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        for (var i = 0; i < shown.length; i++) ...[
          if (i > 0) const SizedBox(width: 4),
          _BtAlbumThumb(
            key: ValueKey('bt-photo-$messageId-$i'),
            base64: shown[i].base64,
            side: side,
          ),
        ],
      ],
    );
  }
}

class _BtAlbumThumb extends StatefulWidget {
  const _BtAlbumThumb({
    super.key,
    required this.base64,
    required this.side,
  });

  final String base64;
  final double side;

  @override
  State<_BtAlbumThumb> createState() => _BtAlbumThumbState();
}

class _BtAlbumThumbState extends State<_BtAlbumThumb> {
  Uint8List? _bytes;
  bool _failed = false;

  @override
  void initState() {
    super.initState();
    _decode();
  }

  @override
  void didUpdateWidget(covariant _BtAlbumThumb oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.base64 != widget.base64) setState(_decode);
  }

  void _decode() {
    try {
      final bytes = base64Decode(widget.base64);
      _bytes = bytes.isEmpty ? null : bytes;
      _failed = _bytes == null;
    } catch (_) {
      _bytes = null;
      _failed = true;
    }
  }

  void _open() {
    final bytes = _bytes;
    if (bytes == null || _failed) return;
    ChatImageFullscreenViewer.open(context, bytes);
  }

  @override
  Widget build(BuildContext context) {
    final side = widget.side;
    return GestureDetector(
      onTap: _bytes == null ? null : _open,
      child: ClipRRect(
        borderRadius: BorderRadius.circular(10),
        child: Container(
          width: side,
          height: side,
          color: AppColors.accentSoft,
          child: _failed || _bytes == null
              ? const Center(
                  child: Icon(
                    Icons.broken_image_outlined,
                    color: AppColors.textSecondary,
                  ),
                )
              : Image.memory(
                  _bytes!,
                  fit: BoxFit.cover,
                  width: side,
                  height: side,
                  errorBuilder: (_, __, ___) => const Center(
                    child: Icon(
                      Icons.broken_image_outlined,
                      color: AppColors.textSecondary,
                    ),
                  ),
                ),
        ),
      ),
    );
  }
}

class _BtBubble extends StatelessWidget {
  const _BtBubble({
    super.key,
    required this.message,
    this.onJumpToReply,
  });

  final BtChatMessage message;
  final VoidCallback? onJumpToReply;

  @override
  Widget build(BuildContext context) {
    final mine = message.mine;
    final stamp = _btBubbleDateTime(message.at);
    final isEmoji = isAnimatedEmojiMessage(message.text) && !message.hasImage;
    final quote = message.hasReply
        ? _BtReplyQuote(message: message, onTap: onJumpToReply)
        : null;

    Widget stampRow({required bool showEdited}) {
      return Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (showEdited) ...[
            Text(
              context.l10n.messageEdited,
              style: const TextStyle(
                color: AppColors.textSecondary,
                fontSize: 10,
                fontStyle: FontStyle.italic,
              ),
            ),
            const SizedBox(width: 4),
          ],
          Text(
            stamp,
            style: const TextStyle(
              fontSize: 11,
              color: AppColors.textSecondary,
            ),
          ),
          if (mine) ...[
            const SizedBox(width: 4),
            _BtTicks(state: message.state),
          ],
        ],
      );
    }

    if (isEmoji) {
      return Padding(
        padding: const EdgeInsets.only(bottom: 12, top: 4),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (quote != null)
              ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 320),
                child: quote,
              ),
            ShopAnimatedEmoji(
              animatedName: parseAnimatedEmojiName(message.text)!,
              size: 168,
              fallback: formatChatMessagePreview(message.text),
              animate: true,
            ),
            const SizedBox(height: 6),
            stampRow(showEdited: message.wasEdited),
          ],
        ),
      );
    }

    final album = message.images;
    final showCaption = message.text.trim().isNotEmpty &&
        message.text.trim() != '📷' &&
        !isAnimatedEmojiMessage(message.text);

    return ConstrainedBox(
      constraints: const BoxConstraints(maxWidth: 320),
      child: Container(
        margin: const EdgeInsets.only(bottom: 8),
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 9),
        decoration: BoxDecoration(
          color: mine ? AppColors.accentSoft : AppColors.surfaceCard,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(
            color: mine
                ? AppColors.accentStart.withValues(alpha: 0.35)
                : Colors.black.withValues(alpha: 0.08),
          ),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            if (quote != null) quote,
            if (album.isNotEmpty) ...[
              _BtAlbumRow(messageId: message.id, images: album),
              if (showCaption) const SizedBox(height: 6),
            ],
            if (showCaption || album.isEmpty)
              isAnimatedEmojiMessage(message.text) ||
                      animatedEmojiTokenAnywhereRe.hasMatch(message.text)
                  ? _BtRichText(body: message.text)
                  : Text(
                      message.text,
                      style: const TextStyle(
                        fontSize: 14,
                        color: AppColors.textPrimary,
                      ),
                    ),
            const SizedBox(height: 4),
            Align(
              alignment: Alignment.centerRight,
              child: stampRow(showEdited: message.wasEdited),
            ),
          ],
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
      return Text(
        body,
        style: const TextStyle(
          fontSize: 14,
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
          fontSize: 14,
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

/// Как `_ChatEmojiPickerSheet` в онлайн-чате: узкая полоса → группы сеткой.
class _BtEmojiPickerSheetState extends State<_BtEmojiPickerSheet> {
  static const _collapsedSize = kChatRoomEmojiSheetCollapsed;
  static const _expandedThreshold = 0.26;

  final DraggableScrollableController _sheet = DraggableScrollableController();
  bool _expanded = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) focusFirstVisibleGamepadTarget();
    });
  }

  @override
  void dispose() {
    _sheet.dispose();
    super.dispose();
  }

  void _closeSheet() {
    if (!mounted) return;
    final nav = Navigator.of(context);
    if (nav.canPop()) nav.pop();
  }

  void _resizeSheet({required bool expand}) {
    if (!_sheet.isAttached) return;
    final next = chatRoomEmojiSheetSizeAfterScroll(
      current: _sheet.size,
      expand: expand,
    );
    _sheet.animateTo(
      next,
      duration: const Duration(milliseconds: 200),
      curve: Curves.easeOut,
    );
  }

  bool _onEmojiGamepad(GamepadAction action) {
    if (action == GamepadAction.cancel) {
      _closeSheet();
      return true;
    }
    if (action == GamepadAction.scrollUp ||
        action == GamepadAction.scrollDown) {
      _resizeSheet(expand: action == GamepadAction.scrollUp);
      return true;
    }
    if (action == GamepadAction.confirm || action.isDirection) {
      return handleGamepadUiAction(context, action);
    }
    return true;
  }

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

  Widget _emojiTile(
    InventoryItem it, {
    required double emojiSize,
    required double qtySize,
    Key? key,
  }) {
    return GamepadFocusBlock(
      radius: 12,
      onActivate: () => widget.onPick(it),
      child: InkWell(
        key: key,
        onTap: () => widget.onPick(it),
        borderRadius: BorderRadius.circular(12),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 2),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            mainAxisSize: MainAxisSize.min,
            children: [
              ShopAnimatedEmoji(
                animatedName: it.animatedName ?? 'smile',
                size: emojiSize,
                fallback: it.emoji,
              ),
              Text(
                '${it.quantity}',
                style: TextStyle(
                  fontSize: qtySize,
                  fontWeight: FontWeight.w700,
                  color: AppColors.textSecondary,
                ),
              ),
            ],
          ),
        ),
      ),
    );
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

    return GamepadScope(
      exclusive: true,
      onAction: _onEmojiGamepad,
      child: GamepadNavGroup(
        name: 'bt-chat-emoji',
        exclusive: true,
        child: NotificationListener<DraggableScrollableNotification>(
          onNotification: (n) {
            final next = n.extent >= _expandedThreshold;
            if (next != _expanded) {
              setState(() => _expanded = next);
              WidgetsBinding.instance.addPostFrameCallback((_) {
                if (mounted) focusFirstVisibleGamepadTarget();
              });
            }
            return false;
          },
          child: DraggableScrollableSheet(
            key: const ValueKey('bt-emoji-sheet'),
            controller: _sheet,
            expand: false,
            snap: true,
            snapSizes: const [
              kChatRoomEmojiSheetCollapsed,
              kChatRoomEmojiSheetMid,
            ],
            initialChildSize: _collapsedSize,
            minChildSize: _collapsedSize,
            maxChildSize: kChatRoomEmojiSheetMax,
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
                              key: const ValueKey('bt-emoji-empty'),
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
                    else if (!_expanded)
                      // Одна горизонтальная полоса, без названий групп — как онлайн.
                      SliverFillRemaining(
                        hasScrollBody: false,
                        child: Align(
                          alignment: Alignment.topCenter,
                          child: SizedBox(
                            key: const ValueKey('bt-emoji-strip'),
                            height: 72,
                            child: ListView.separated(
                              scrollDirection: Axis.horizontal,
                              padding:
                                  const EdgeInsets.symmetric(horizontal: 8),
                              itemCount: emojis.length,
                              separatorBuilder: (_, __) =>
                                  const SizedBox(width: 2),
                              itemBuilder: (context, index) {
                                final it = emojis[index];
                                return SizedBox(
                                  width: 58,
                                  child: _emojiTile(
                                    it,
                                    key: ValueKey('bt-emoji-tile-${it.code}'),
                                    emojiSize: 42,
                                    qtySize: 11,
                                  ),
                                );
                              },
                            ),
                          ),
                        ),
                      )
                    else
                      SliverPadding(
                        key: const ValueKey('bt-emoji-groups'),
                        padding: EdgeInsets.fromLTRB(8, 4, 8, 12 + bottom),
                        sliver: SliverList(
                          delegate: SliverChildBuilderDelegate(
                            (context, index) {
                              final key = groupOrder[index];
                              final items = grouped[key]!;
                              return Padding(
                                padding: const EdgeInsets.only(bottom: 12),
                                child: Column(
                                  crossAxisAlignment:
                                      CrossAxisAlignment.stretch,
                                  children: [
                                    Padding(
                                      padding:
                                          const EdgeInsets.fromLTRB(4, 0, 4, 6),
                                      child: Text(
                                        _groupTitles[key] ??
                                            context.l10n.chatEmoji,
                                        style: const TextStyle(
                                          fontWeight: FontWeight.w600,
                                          fontSize: 13,
                                          color: AppColors.textSecondary,
                                        ),
                                      ),
                                    ),
                                    LayoutBuilder(
                                      builder: (context, constraints) {
                                        final cols = (constraints.maxWidth / 68)
                                            .floor()
                                            .clamp(4, 8);
                                        return GridView.builder(
                                          shrinkWrap: true,
                                          physics:
                                              const NeverScrollableScrollPhysics(),
                                          itemCount: items.length,
                                          gridDelegate:
                                              SliverGridDelegateWithFixedCrossAxisCount(
                                            crossAxisCount: cols,
                                            mainAxisSpacing: 2,
                                            crossAxisSpacing: 2,
                                            childAspectRatio: 0.82,
                                          ),
                                          itemBuilder: (context, i) {
                                            final it = items[i];
                                            return _emojiTile(
                                              it,
                                              key: ValueKey(
                                                'bt-emoji-grid-${it.code}',
                                              ),
                                              emojiSize: 48,
                                              qtySize: 12,
                                            );
                                          },
                                        );
                                      },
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
          ),
        ),
      ),
    );
  }
}
