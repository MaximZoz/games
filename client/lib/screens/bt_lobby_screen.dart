import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:multigames_client/bluetooth/bt_game_list.dart';
import 'package:multigames_client/bluetooth/bt_hub.dart';
import 'package:multigames_client/bluetooth/bt_lobby.dart';
import 'package:multigames_client/bluetooth/bt_lobby_settings.dart';
import 'package:multigames_client/bluetooth/bt_nav.dart';
import 'package:multigames_client/bluetooth/bt_providers.dart';
import 'package:multigames_client/bluetooth/bt_table.dart';
import 'package:multigames_client/core/api_config.dart';
import 'package:multigames_client/core/gamepad/gamepad_action.dart';
import 'package:multigames_client/core/gamepad/gamepad_scope.dart';
import 'package:multigames_client/games/framework/game_gamepad.dart';
import 'package:multigames_client/games/framework/game_registry.dart';
import 'package:multigames_client/games/games_repository.dart';
import 'package:multigames_client/games/offline_session_hold.dart';
import 'package:multigames_client/l10n/l10n.dart';
import 'package:multigames_client/ui/app_theme.dart';
import 'package:multigames_client/ui/responsive.dart';
import 'package:multigames_client/ui/widgets/game_lobby_widgets.dart';
import 'package:multigames_client/ui/widgets/game_screen_widgets.dart';
import 'package:multigames_client/ui/widgets/game_type_icon.dart';
import 'package:multigames_client/ui/widgets/ui_kit.dart';
import 'package:multigames_client/widgets/bt_status_panel.dart';

/// Лобби по Bluetooth: ждём соседей, которые открыли ту же игру. Партия на
/// двоих начинается сама, стол на 3+ хост может начать раньше, чем он
/// заполнится.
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
  bool _linkCopied = false;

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
      // Новый стол вместо прежнего: старую партию (с ботом или по
      // Bluetooth) закрываем, иначе соседей не будет видно.
      leaveGamesSession(ref);
      _sync();
    });
  }

  /// Открываем лобби, как только Bluetooth-режим заработал.
  void _sync() {
    if (!mounted || _opening) return;
    final hub = ref.read(btHubProvider);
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

  Future<void> _copyLink() async {
    final hub = _hub;
    final host = hub?.mesh.identity.deviceId;
    final link = Uri(
      scheme: shareLinkBaseUri.scheme,
      host: shareLinkBaseUri.host,
      port: shareLinkBaseUri.hasPort ? shareLinkBaseUri.port : null,
      path: '/games/${widget.game}/bluetooth',
      queryParameters: {
        ..._settings,
        if (host != null && host.isNotEmpty) 'join': host,
      },
    ).toString();
    await Clipboard.setData(ClipboardData(text: link));
    if (!mounted) return;
    setState(() => _linkCopied = true);
    showAppSnackBar(
      context,
      message: context.l10n.lobbyLinkCopied,
      kind: AppSnackKind.success,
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

  @override
  void dispose() {
    unawaited(_startSub?.cancel());
    unawaited(_inviteSub?.cancel());
    // Ушли с экрана — место в лобби освобождаем. Если партия уже
    // открывается, лобби закрылось само.
    final hub = _hub;
    if (hub != null && hub.ready && hub.lobby.game == widget.game) {
      final lobby = hub.lobby;
      // Слушатели лобби перестраивают экраны — во время разбора дерева
      // этого делать нельзя.
      scheduleMicrotask(lobby.leave);
    }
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
          context.go('/games?tab=lobbies');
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
                      onPressed: () => context.go('/games?tab=lobbies'),
                    ),
                    const SizedBox(width: AppSpacing.sm),
                    GameTypeIcon(
                      gameType: widget.game,
                      size: 26,
                      color: AppColors.accentStart,
                    ),
                    const SizedBox(width: AppSpacing.sm),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            gameName,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.w800,
                              color: AppColors.textPrimary,
                            ),
                          ),
                          Text(
                            l10n.btLobbyTitle,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              fontSize: 13,
                              color: AppColors.textSecondary,
                            ),
                          ),
                        ],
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
                        linkCopied: _linkCopied,
                        onCopyLink: _copyLink,
                        gameNameOf: (game) =>
                            gameRegistry.find(game)?.localizedName(l10n) ??
                            game,
                      ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _LobbyBody extends StatelessWidget {
  const _LobbyBody({
    required this.hub,
    required this.opening,
    required this.gameNameOf,
    required this.onCopyLink,
    required this.linkCopied,
  });

  final BtHub hub;
  final bool opening;
  final String Function(String game) gameNameOf;
  final VoidCallback onCopyLink;
  final bool linkCopied;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final lobby = hub.lobby;
    final members = lobby.members;
    final me = hub.mesh.identity.deviceId;
    final multi = lobby.maxPlayers > 2;
    final waitingHost = !lobby.isHost && members.isNotEmpty;
    final others = lobby.otherGames;
    final mismatched = lobby.mismatchedLobbies;
    final nearby = [
      for (final peer in hub.peers)
        if (lobby.members.every((m) => m.deviceId != peer.deviceId)) peer,
    ];
    final narrow = isNarrow(context);

    final players = [
      for (final member in members)
        LobbyPlayer(
          id: member.publicId,
          displayName: member.name,
          avatarKind: member.avatarKind,
          avatarValue: member.avatarValue,
        ),
    ];
    return GameLobbyWaitingLayout(
      maxPlayers: lobby.maxPlayers,
      stakeBronze: 0,
      stakeLabel: '',
      searchBanner: Row(
        children: [
          SizedBox(
            width: 20,
            height: 20,
            child: CircularProgressIndicator(
              strokeWidth: 2,
              color: AppColors.accentStart,
            ),
          ),
          const SizedBox(width: AppSpacing.sm),
          Expanded(
            child: Text(
              l10n.btLobbySearching,
              key: const ValueKey('bt-lobby-status'),
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w700,
                color: AppColors.textPrimary,
              ),
            ),
          ),
        ],
      ),
      multiPlayersCard: LobbyMultiPlayersCard(
        players: players,
        maxPlayers: lobby.maxPlayers,
        playersCount: members.length,
        currentUserId: members
            .where((m) => m.deviceId == me)
            .map((m) => m.publicId)
            .firstOrNull,
      ),
      shareLinkCard: LobbyShareLinkCard(
        key: const ValueKey('bt-lobby-copy-link'),
        title: linkCopied ? l10n.lobbyLinkCopied : l10n.lobbyCopyLink,
        hint: l10n.btLobbyHint,
        copied: linkCopied,
        onTap: onCopyLink,
      ),
      friendsCount: nearby.length,
      friendsCardBuilder: (expand) {
        return ListView(
          shrinkWrap: !expand,
          children: [
            Text(
              l10n.btLobbyPlayers(members.length, lobby.maxPlayers),
              key: const ValueKey('bt-lobby-count'),
              style: TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w700,
                color: AppColors.textPrimary,
              ),
            ),
            const SizedBox(height: AppSpacing.sm),
            for (final member in members)
              _MemberRow(seat: member, isMe: member.deviceId == me),
            if (multi && lobby.isHost) ...[
              const SizedBox(height: AppSpacing.md),
              gamepadFocusTarget(
                autofocus: true,
                onActivate: lobby.canStart && !opening
                    ? () => unawaited(lobby.start())
                    : null,
                child: FramedButton(
                  key: const ValueKey('bt-lobby-start'),
                  icon: Icons.play_arrow_rounded,
                  label: l10n.btLobbyStart,
                  expanded: true,
                  loading: opening,
                  onPressed: lobby.canStart && !opening
                      ? () => unawaited(lobby.start())
                      : null,
                ),
              ),
            ],
            if (waitingHost) ...[
              const SizedBox(height: AppSpacing.md),
              Text(
                l10n.btLobbyWaitHost(members.first.name),
                key: const ValueKey('bt-lobby-wait-host'),
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 13,
                  color: AppColors.textSecondary,
                ),
              ),
            ],
            if (lobby.isHost && nearby.isNotEmpty) ...[
              const SizedBox(height: AppSpacing.md),
              Text(
                l10n.btLobbyInviteNearby,
                style: TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w700,
                  color: AppColors.textPrimary,
                ),
              ),
              const SizedBox(height: AppSpacing.sm),
              for (final peer in nearby)
                Padding(
                  padding: const EdgeInsets.only(bottom: 8),
                  child: gamepadFocusTarget(
                    onActivate: () => unawaited(lobby.invite(peer.deviceId)),
                    child: FramedButton(
                      key: ValueKey('bt-lobby-invite-${peer.deviceId}'),
                      icon: Icons.person_add_alt_1_rounded,
                      label: narrow
                          ? l10n.btLobbyInviteShort
                          : l10n.btLobbyInvite(peer.name),
                      expanded: true,
                      onPressed: () => unawaited(lobby.invite(peer.deviceId)),
                    ),
                  ),
                ),
            ],
            for (final lobbyInfo in mismatched.values)
              Padding(
                padding: const EdgeInsets.only(top: AppSpacing.sm),
                child: ContentCard(
                  title: l10n.btLobbySettingsDiffer(lobbyInfo.hostName),
                  subtitle: gameNameOf(lobbyInfo.game),
                  trailing: [
                    gamepadFocusTarget(
                      onActivate: () => lobby.joinHost(lobbyInfo.hostId),
                      child: FramedButton(
                        key: ValueKey('bt-lobby-join-${lobbyInfo.hostId}'),
                        label: l10n.btLobbyJoin,
                        onPressed: () => lobby.joinHost(lobbyInfo.hostId),
                      ),
                    ),
                  ],
                  child: Text(
                    l10n.btLobbySettingsDifferHint,
                    style: TextStyle(
                      fontSize: 13,
                      color: AppColors.textSecondary,
                    ),
                  ),
                ),
              ),
            for (final entry in others.entries)
              Padding(
                padding: const EdgeInsets.only(top: AppSpacing.sm),
                child: Row(
                  children: [
                    GameTypeIcon(
                      gameType: entry.value,
                      size: 18,
                      color: AppColors.textSecondary,
                    ),
                    const SizedBox(width: AppSpacing.sm),
                    Expanded(
                      child: Text(
                        '${l10n.btLobbyOtherGame(hub.mesh.peer(entry.key)?.name ?? '')}'
                        ' · ${gameNameOf(entry.value)}',
                        style: TextStyle(
                          fontSize: 13,
                          color: AppColors.textSecondary,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
          ],
        );
      },
    );
  }
}

class _MemberRow extends StatelessWidget {
  const _MemberRow({required this.seat, required this.isMe});

  final BtSeat seat;
  final bool isMe;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        key: ValueKey('bt-lobby-member-${seat.deviceId}'),
        children: [
          GamePlayerAvatar(
            displayName: seat.name,
            avatarKind: seat.avatarKind,
            avatarValue: seat.avatarValue,
            compact: true,
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              isMe ? '${seat.name} · ${context.l10n.btYou}' : seat.name,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                fontSize: 15,
                fontWeight: FontWeight.w700,
                color: AppColors.textPrimary,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
