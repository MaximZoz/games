import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:multigames_client/bluetooth/bt_hub.dart';
import 'package:multigames_client/bluetooth/bt_lobby.dart';
import 'package:multigames_client/bluetooth/bt_visible_lobbies.dart';
import 'package:multigames_client/bluetooth/bt_nav.dart';
import 'package:multigames_client/bluetooth/bt_providers.dart';
import 'package:multigames_client/games/framework/game_registry.dart';
import 'package:multigames_client/l10n/l10n.dart';
import 'package:multigames_client/ui/app_theme.dart';
import 'package:multigames_client/ui/responsive.dart';
import 'package:multigames_client/ui/widgets/game_type_icon.dart';
import 'package:multigames_client/ui/widgets/ui_kit.dart';

/// Короткий раздел Bluetooth-лобби на экране «Игры».
class BtGamesLobbySection extends ConsumerWidget {
  const BtGamesLobbySection({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    if (!ref.watch(btSupportedProvider)) return const SizedBox.shrink();
    final hub = ref.watch(btHubProvider);
    if (!hub.ready || hub.phase != BtHubPhase.on) {
      return const SizedBox.shrink();
    }
    final lobbies = btVisibleLobbies(hub);
    if (lobbies.isEmpty) return const SizedBox.shrink();
    final l10n = context.l10n;
    final narrow = isNarrow(context);

    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            l10n.btLobbySectionTitle,
            key: const ValueKey('bt-lobby-section-title'),
            style: TextStyle(
              fontSize: narrow ? 15 : 16,
              fontWeight: FontWeight.w800,
              color: AppColors.textPrimary,
            ),
          ),
          const SizedBox(height: 8),
          for (final lobby in lobbies)
            Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: ContentCard(
                leading: GameTypeIcon(
                  gameType: lobby.game,
                  size: 22,
                  color: AppColors.accentStart,
                ),
                title: gameRegistry.find(lobby.game)?.localizedName(l10n) ??
                    lobby.game,
                subtitle: l10n.btLobbyCreatedBy(lobby.hostName),
                trailing: [
                  FramedButton(
                    key: ValueKey('bt-lobby-section-join-${lobby.hostId}'),
                    label: l10n.btLobbyJoin,
                    onPressed: () {
                      final self = hub.mesh.identity.deviceId;
                      final settings = {
                        for (final entry in lobby.settings.entries)
                          entry.key.toString(): entry.value.toString(),
                      };
                      context.go(btLobbyPath(
                        lobby.game,
                        settings,
                        joinHostId:
                            lobby.hostId == self ? null : lobby.hostId,
                      ));
                    },
                  ),
                ],
                child: Text(
                  '${l10n.btLobbyPlayers(lobby.seats, lobby.maxPlayers)}'
                  '${_settingsLabel(lobby.settings)}',
                  style: TextStyle(
                    fontSize: 13,
                    color: AppColors.textSecondary,
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }

  String _settingsLabel(Map<String, dynamic> settings) {
    if (settings.isEmpty) return '';
    final parts = [
      for (final entry in settings.entries) '${entry.key}: ${entry.value}',
    ];
    return ' · ${parts.join(', ')}';
  }
}
