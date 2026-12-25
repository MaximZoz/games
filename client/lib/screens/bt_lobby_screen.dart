import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:multigames_client/bluetooth/bt_game_list.dart';
import 'package:multigames_client/bluetooth/bt_group_chat.dart';
import 'package:multigames_client/bluetooth/bt_hub.dart';
import 'package:multigames_client/bluetooth/bt_lobby.dart';
import 'package:multigames_client/bluetooth/bt_lobby_settings.dart';
import 'package:multigames_client/bluetooth/bt_nav.dart';
import 'package:multigames_client/bluetooth/bt_providers.dart';
import 'package:multigames_client/bluetooth/bt_table.dart';
import 'package:multigames_client/chats/bt_peer_info.dart';
import 'package:multigames_client/core/gamepad/gamepad_action.dart';
import 'package:multigames_client/core/gamepad/gamepad_scope.dart';
import 'package:multigames_client/core/sfx.dart';
import 'package:multigames_client/games/framework/game_gamepad.dart';
import 'package:multigames_client/games/framework/game_registry.dart';
import 'package:multigames_client/games/games_repository.dart';
import 'package:multigames_client/games/match_rules.dart';
import 'package:multigames_client/games/offline_session_hold.dart';
import 'package:multigames_client/l10n/l10n.dart';
import 'package:multigames_client/ui/app_theme.dart';
import 'package:multigames_client/ui/responsive.dart';
import 'package:multigames_client/ui/widgets/game_card_widgets.dart';
import 'package:multigames_client/ui/widgets/game_lobby_widgets.dart';
import 'package:multigames_client/ui/widgets/game_type_icon.dart';
import 'package:multigames_client/ui/widgets/ui_kit.dart';
import 'package:multigames_client/widgets/bt_status_panel.dart';

/// Лобби по Bluetooth: ждём соседей с той же игрой. Партия начинается сама,
/// когда собрались все места.
class BtLobbyScreen extends ConsumerStatefulWidget {
  const BtLobbyScreen({super.key, required this.game, required this.settings});

  /// Id игры из реестра.
  final String game;

  /// Настройки партии — параметры адреса офлайн-экрана этой игры.
  final Map<String, String> settings;

  @override
  ConsumerState<BtLobbyScreen> createState() => _BtLobbyScreenState();
}

class _BtLobbyScreenState extends ConsumerState<BtLobbyScreen> {
  BtHub? _hub;
  StreamSubscription<BtLobbyStart>? _startSub;
  StreamSubscription<BtLobbyInvite>? _inviteSub;
  bool _opening = false;
  bool _joinTried = false;
  bool _heldLobby = false;

  Map<String, String> get _settings =>
      btLobbySettingsFromQuery(widget.settings);

  String? get _joinHostId {
    final raw = widget.settings['join']?.trim() ?? '';
    return raw.isEmpty ? null : raw;
  }

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      leaveGamesSession(ref);
      _sync();
    });
  }

  /// Открываем лобби, как только Bluetooth-режим заработал.
  void _sync() {
    if (!mounted || _opening) return;
    final hub = ref.read(btHubProvider);
    if (hub.ready && hub.inTable) return;
    if (_heldLobby && hub.ready && !hub.lobby.active) return;
    final adapter = btGameAdapter(widget.game);
    if (!hub.ready || adapter == null) return;
    _hub = hub;
    _startSub ??= hub.lobby.starts.listen(_onStart);
    _inviteSub ??= hub.lobby.invites.listen(_onInvite);
    if (hub.phase != BtHubPhase.on) return;
    final settings = _settings;
    if (!(hub.lobby.active && hub.lobby.game == widget.game)) {
      hub.lobby.open(
        game: widget.game,
        settings: settings,
        minPlayers: adapter.minPlayers,
        maxPlayers: adapter.maxPlayers(settings),
      );
    }
    if (hub.lobby.active) _heldLobby = true;
    final join = _joinHostId;
    if (join != null && !_joinTried) {
      _joinTried = true;
      hub.lobby.joinHost(join);
    }
  }

  void _onInvite(BtLobbyInvite invite) {
    if (!mounted) return;
    final l10n = context.l10n;
    showAppSnackBar(
      context,
      message: l10n.btLobbyInviteReceived(invite.fromName),
      actionLabel: l10n.btLobbyJoin,
      onAction: () {
        context.go(btLobbyPath(
          invite.game,
          {
            for (final entry in invite.settings.entries)
              entry.key.toString(): entry.value.toString(),
          },
          joinHostId: invite.from,
        ));
      },
    );
  }

  Future<void> _onStart(BtLobbyStart start) async {
    final hub = _hub;
    if (hub == null || !mounted || start.game != widget.game) return;
    setState(() => _opening = true);
    final route = await hub.openTable(start);
    if (!mounted) return;
    if (route == null) {
      setState(() => _opening = false);
      showAppSnackBar(
        context,
        message: context.l10n.btLobbyFailed,
        kind: AppSnackKind.error,
      );
      _sync();
      return;
    }
    context.go(route);
  }

  void _leaveToGames() {
    playSfx(SfxId.uiTap);
    final hub = _hub;
    if (hub != null && hub.ready && hub.lobby.game == widget.game) {
      hub.lobby.leave();
      hub.endLiveGroupChat();
    }
    leaveGamesSession(ref);
    context.go('/games');
  }

  @override
  void dispose() {
    unawaited(_startSub?.cancel());
    unawaited(_inviteSub?.cancel());
    // Смена вкладки не снимает лобби: место держит хаб, как онлайн.
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final hub = ref.watch(btHubProvider);
    ref.listen(btHubProvider, (_, __) => _sync());
    final l10n = context.l10n;
    final descriptor = gameRegistry.find(widget.game);
    final gameName = descriptor?.localizedName(l10n) ?? widget.game;
    final on = hub.ready && hub.phase == BtHubPhase.on;

    return GamepadScope(
      onAction: (action) {
        if (action == GamepadAction.cancel) {
          _leaveToGames();
          return true;
        }
        return false;
      },
      child: Scaffold(
        backgroundColor: Colors.transparent,
        body: SafeArea(
          child: Column(
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(
                  AppSpacing.md,
                  AppSpacing.md,
                  AppSpacing.md,
                  0,
                ),
                child: Row(
                  children: [
                    FramedIconButton(
                      key: const ValueKey('bt-lobby-back'),
                      icon: Icons.arrow_back_rounded,
                      tooltip: l10n.commonBack,
                      onPressed: _leaveToGames,
                    ),
                    const SizedBox(width: AppSpacing.sm),
                    GameTypeIcon(
                      gameType: widget.game,
                      size: 26,
                      color: AppColors.accentStart,
                    ),
                    const SizedBox(width: AppSpacing.sm),
                    Expanded(
                      child: Text(
                        gameName,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.w800,
                          color: AppColors.textPrimary,
                        ),
                      ),
                    ),
                    gamepadFocusTarget(
                      onActivate: () => _showRules(context),
                      child: IconButton(
                        key: const ValueKey('bt-lobby-rules'),
                        tooltip: l10n.gamesRulesTitle,
                        onPressed: () => _showRules(context),
                        icon: Icon(
                          Icons.rule_rounded,
                          color: AppColors.accentStart,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              Expanded(
                child: !on
                    ? const Padding(
                        padding: EdgeInsets.all(AppSpacing.md),
                        child: BtStatusPanel(),
                      )
                    : _LobbyBody(
                        hub: hub,
                        opening: _opening,
                        game: widget.game,
                      ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _showRules(BuildContext context) {
    playSfx(SfxId.uiTap);
    final settings = _settings;
    final adapter = btGameAdapter(widget.game);
    final maxPlayers = adapter?.maxPlayers(settings) ?? 2;
    showGameRulesDialog(
      context: context,
      content: buildMatchRulesBody(
        l10n: context.l10n,
        isDurak: widget.game == 'durak',
        isBattleship: widget.game == 'battleship',
        isPoker: widget.game == 'poker',
        isUno: widget.game == 'uno',
        isDomino: widget.game == 'domino',
        isNardy: widget.game == 'nardy',
        isCheckers: widget.game == 'checkers',
        isChess: widget.game == 'chess',
        gameMode: settings['mode'] ?? settings['gameMode'] ?? '',
        variant: settings['variant'] ?? '',
        maxPlayers: maxPlayers,
        deckSize: int.tryParse(settings['deck'] ?? settings['deckSize'] ?? '') ??
            36,
        turnTimeSec:
            int.tryParse(settings['turn'] ?? settings['turnTime'] ?? '') ?? 0,
        stakeBronze: 0,
        gridSize: int.tryParse(settings['size'] ?? settings['grid'] ?? '') ?? 3,
        swapRule: settings['swap'] == '1' || settings['swap'] == 'true',
        firstMoveRestriction: settings['first'] == '1',
      ),
    );
  }
}

class _LobbyBody extends ConsumerWidget {
  const _LobbyBody({
    required this.hub,
    required this.opening,
    required this.game,
  });

  final BtHub hub;
  final bool opening;
  final String game;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final lobby = hub.lobby;
    final members = lobby.members;
    if (members.length <= 1 && !opening) {
      return const Center(
        child: _ThemeLoadingIcon(key: ValueKey('bt-lobby-loading')),
      );
    }

    final me = hub.mesh.identity.deviceId;
    final players = [
      for (final member in members)
        LobbyPlayer(
          id: member.publicId,
          displayName: member.name,
          avatarKind: member.avatarKind,
          avatarValue: member.avatarValue,
        ),
    ];
    final groupKey = btGroupChatKey(hub.groupChatId);
    final unread =
        groupKey == null ? 0 : (hub.groupChat.chat(groupKey)?.unread ?? 0);
    final narrow = isNarrow(context);

    return ListView(
      padding: EdgeInsets.all(narrow ? AppSpacing.md : AppSpacing.lg),
      children: [
        LobbyMultiPlayersCard(
          players: players,
          maxPlayers: lobby.maxPlayers < 2 ? 2 : lobby.maxPlayers,
          playersCount: members.length,
          currentUserId: members
              .where((m) => m.deviceId == me)
              .map((m) => m.publicId)
              .firstOrNull,
          chatUnread: unread,
          canOpenChat: lobby.maxPlayers > 2,
          onOpenChat: () {
            final id = hub.groupChatId;
            if (id == null || id.isEmpty) {
              showAppSnackBar(
                context,
                message: context.l10n.lobbyChatNotReady,
                kind: AppSnackKind.info,
              );
              return;
            }
            context.push('/chats/$id');
          },
          onPlayerTap: (player) => _openProfile(context, ref, members, player),
          profileReturnPath: '/games/$game/bluetooth',
        ),
        if (opening) ...[
          const SizedBox(height: AppSpacing.lg),
          const Center(child: _ThemeLoadingIcon()),
        ],
      ],
    );
  }

  void _openProfile(
    BuildContext context,
    WidgetRef ref,
    List<BtSeat> members,
    LobbyPlayer player,
  ) {
    BtSeat? seat;
    for (final member in members) {
      if (member.publicId == player.id) {
        seat = member;
        break;
      }
    }
    if (seat == null) return;
    unawaited(showBtPeerInfoDialog(
      context: context,
      ref: ref,
      entry: hub.chat.entry(seat.deviceId),
      messageFrom: 'games',
      messageReturnPath: '/games/$game/bluetooth',
    ));
  }
}

class _ThemeLoadingIcon extends StatefulWidget {
  const _ThemeLoadingIcon({super.key});

  @override
  State<_ThemeLoadingIcon> createState() => _ThemeLoadingIconState();
}

class _ThemeLoadingIconState extends State<_ThemeLoadingIcon>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 3),
    )..repeat();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final colors = AppColors.shimmerColors;
    return AnimatedBuilder(
      animation: _controller,
      builder: (context, _) {
        final t = _controller.value;
        final shifted = [
          for (var i = 0; i < colors.length; i++)
            Color.lerp(
              colors[i],
              colors[(i + 1) % colors.length],
              t,
            )!,
        ];
        return ShaderMask(
          blendMode: BlendMode.srcIn,
          shaderCallback: (bounds) {
            return SweepGradient(
              colors: [...shifted, shifted.first],
              transform: GradientRotation(t * 6.283185307179586),
            ).createShader(bounds);
          },
          child: SizedBox(
            width: 42,
            height: 42,
            child: CircularProgressIndicator(
              strokeWidth: 3,
              color: AppColors.textPrimary,
            ),
          ),
        );
      },
    );
  }
}
