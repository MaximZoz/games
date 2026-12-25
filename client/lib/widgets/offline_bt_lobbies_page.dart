import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:multigames_client/bluetooth/bt_hub.dart';
import 'package:multigames_client/bluetooth/bt_lobby.dart';
import 'package:multigames_client/bluetooth/bt_visible_lobbies.dart';
import 'package:multigames_client/bluetooth/bt_nav.dart';
import 'package:multigames_client/bluetooth/bt_providers.dart';
import 'package:multigames_client/games/match_rules.dart';
import 'package:multigames_client/ui/widgets/game_card_widgets.dart';
import 'package:multigames_client/core/gamepad/gamepad_focus_block.dart';
import 'package:multigames_client/core/gamepad/gamepad_scroll_pager.dart';
import 'package:multigames_client/l10n/display_names.dart';
import 'package:multigames_client/l10n/l10n.dart';
import 'package:multigames_client/ui/responsive.dart';
import 'package:multigames_client/ui/widgets/open_lobby_card.dart';
import 'package:multigames_client/ui/widgets/ui_kit.dart';
import 'package:multigames_client/widgets/bt_status_panel.dart';

/// Вкладка «Лобби» в офлайне: Bluetooth-столы рядом в той же карточке, что онлайн.
class OfflineBtLobbiesPage extends ConsumerWidget {
  const OfflineBtLobbiesPage({
    super.key,
    required this.isDesktop,
    required this.contentPadding,
  });

  final bool isDesktop;
  final double contentPadding;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final supported = ref.watch(btSupportedProvider);
    final hub = ref.watch(btHubProvider);
    if (!supported || !hub.ready || hub.phase != BtHubPhase.on) {
      return const Padding(
        padding: EdgeInsets.all(24),
        child: BtStatusPanel(),
      );
    }
    final lobbies = btVisibleLobbies(hub);
    return GamepadScrollPager(
      builder: (context, controller) {
        return ListView(
          controller: controller,
          primary: false,
          physics: const ClampingScrollPhysics(),
          padding: EdgeInsets.fromLTRB(
            contentPadding,
            8,
            contentPadding,
            isDesktop || isPhoneLandscape(context) ? 24 : 16,
          ),
          children: [
            if (lobbies.isEmpty)
              const Padding(
                padding: EdgeInsets.all(48),
                child: Center(child: ThemeGradientLoader()),
              )
            else
              _lobbyGrid(context, ref, lobbies),
          ],
        );
      },
    );
  }

  Widget _lobbyGrid(
    BuildContext context,
    WidgetRef ref,
    List<BtNearbyLobby> lobbies,
  ) {
    final cards = [
      for (final lobby in lobbies)
        Padding(
          padding: EdgeInsets.symmetric(vertical: isDesktop ? 8 : 6),
          child: GamepadFocusBlock(
            onActivate: () => _join(context, ref, lobby),
            child: OpenLobbyCard(
              gameType: lobby.game,
              creatorName: lobby.hostName,
              turnTimeSec: _turnTime(lobby.settings),
              maxPlayers: lobby.maxPlayers,
              modeText: _modeText(context, lobby),
              isDesktop: isDesktop,
              joinKey: ValueKey('bt-lobby-section-join-${lobby.hostId}'),
              onJoin: () => _join(context, ref, lobby),
              onShowRules: () => _showRules(context, lobby),
            ),
          ),
        ),
    ];
    if (isDesktop || isPhoneLandscape(context)) {
      return LayoutBuilder(
        builder: (context, constraints) {
          final width = constraints.maxWidth;
          const minCardWidth = 360.0;
          const gap = 16.0;
          final crossAxisCount =
              (width / (minCardWidth + gap)).floor().clamp(1, 4);
          final itemWidth =
              (width - gap * (crossAxisCount - 1)) / crossAxisCount;
          return Wrap(
            spacing: gap,
            runSpacing: gap,
            alignment: WrapAlignment.center,
            children: [
              for (final card in cards) SizedBox(width: itemWidth, child: card),
            ],
          );
        },
      );
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: cards,
    );
  }

  void _showRules(BuildContext context, BtNearbyLobby lobby) {
    final settings = {
      for (final entry in lobby.settings.entries)
        entry.key.toString(): entry.value.toString(),
    };
    showGameRulesDialog(
      context: context,
      content: buildMatchRulesBody(
        l10n: context.l10n,
        isDurak: lobby.game == 'durak',
        isBattleship: lobby.game == 'battleship',
        isPoker: lobby.game == 'poker',
        isUno: lobby.game == 'uno',
        isDomino: lobby.game == 'domino',
        isNardy: lobby.game == 'nardy',
        isCheckers: lobby.game == 'checkers',
        isChess: lobby.game == 'chess',
        gameMode: settings['mode'] ?? settings['gameMode'] ?? '',
        variant: settings['variant'] ?? '',
        maxPlayers: lobby.maxPlayers,
        deckSize: int.tryParse(settings['deck'] ?? '') ?? 36,
        turnTimeSec: _turnTime(lobby.settings),
        stakeBronze: 0,
        gridSize: int.tryParse(settings['size'] ?? '') ?? 3,
        swapRule: settings['swap'] == '1',
        firstMoveRestriction: settings['first'] == '1',
      ),
    );
  }

  void _join(BuildContext context, WidgetRef ref, BtNearbyLobby lobby) {
    final hub = ref.read(btHubProvider);
    final self =
        hub.ready ? hub.mesh.identity.deviceId : '';
    final settings = {
      for (final entry in lobby.settings.entries)
        entry.key.toString(): entry.value.toString(),
    };
    context.go(btLobbyPath(
      lobby.game,
      settings,
      joinHostId: self.isNotEmpty && lobby.hostId == self ? null : lobby.hostId,
    ));
  }

  int _turnTime(Map<String, dynamic> settings) {
    final raw = settings['turn'] ?? settings['turnTime'] ?? settings['turn_time'];
    if (raw is int) return raw;
    return int.tryParse('$raw') ?? 0;
  }

  String _modeText(BuildContext context, BtNearbyLobby lobby) {
    final settings = lobby.settings;
    final variant = '${settings['variant'] ?? ''}';
    final mode = '${settings['mode'] ?? settings['gameMode'] ?? ''}';
    final deck = int.tryParse('${settings['deck'] ?? settings['deckSize'] ?? 36}') ?? 36;
    return localizedGameModeLabel(
      gameType: lobby.game,
      variant: variant,
      gameMode: mode,
      deckSize: deck,
      l10n: context.l10n,
    );
  }
}
