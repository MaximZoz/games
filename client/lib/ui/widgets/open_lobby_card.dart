import 'package:flutter/material.dart';
import 'package:multigames_client/games/games_repository.dart';
import 'package:multigames_client/l10n/display_names.dart';
import 'package:multigames_client/l10n/l10n.dart';
import 'package:multigames_client/ui/app_theme.dart';
import 'package:multigames_client/ui/widgets/coin_icon.dart';
import 'package:multigames_client/ui/widgets/game_type_icon.dart';
import 'package:multigames_client/ui/widgets/gradient_card.dart';
import 'package:multigames_client/ui/widgets/ui_kit.dart';

/// Карточка открытого лобби: онлайн и Bluetooth выглядят одинаково.
class OpenLobbyCard extends StatelessWidget {
  const OpenLobbyCard({
    super.key,
    required this.gameType,
    required this.creatorName,
    required this.turnTimeSec,
    required this.maxPlayers,
    required this.onJoin,
    required this.onShowRules,
    this.stakeBronze = 0,
    this.modeText = '',
    this.isDesktop = false,
    this.joinKey,
  });

  final String gameType;
  final String creatorName;
  final int turnTimeSec;
  final int maxPlayers;
  final int stakeBronze;
  final String modeText;
  final bool isDesktop;
  final VoidCallback onJoin;
  final VoidCallback onShowRules;
  final Key? joinKey;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return GradientCard(
      animate: false,
      padding: EdgeInsets.all(isDesktop ? 20 : 16),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          GameTypeIcon(
            gameType: gameType,
            size: isDesktop ? 36 : 32,
            color: AppColors.accentStart,
          ),
          SizedBox(width: isDesktop ? 16 : 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  localizedGameTypeName(gameType, l10n),
                  style: TextStyle(
                    fontWeight: FontWeight.w700,
                    color: AppColors.textPrimary,
                    fontSize: isDesktop ? 16 : 14,
                  ),
                ),
                Text(
                  creatorName.trim().isNotEmpty
                      ? creatorName
                      : l10n.commonPlayer,
                  style: TextStyle(
                    fontWeight: FontWeight.w500,
                    color: AppColors.textSecondary,
                    fontSize: isDesktop ? 13 : 12,
                  ),
                ),
                const SizedBox(height: 2),
                Wrap(
                  spacing: 12,
                  runSpacing: 4,
                  children: [
                    if (stakeBronze > 0)
                      Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            formatStakeAmount(stakeBronze),
                            style: TextStyle(
                              fontSize: isDesktop ? 14 : 13,
                              color: AppColors.textSecondary,
                            ),
                          ),
                          const SizedBox(width: 4),
                          CoinIcon(
                            coinType: stakeCoinType(stakeBronze),
                            size: 14,
                            showBorder: true,
                          ),
                        ],
                      ),
                    Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          Icons.timer_outlined,
                          size: 14,
                          color: AppColors.textSecondary,
                        ),
                        const SizedBox(width: 4),
                        Text(
                          formatTurnTime(turnTimeSec),
                          style: TextStyle(
                            fontSize: isDesktop ? 14 : 13,
                            color: AppColors.textSecondary,
                          ),
                        ),
                      ],
                    ),
                    if (modeText.isNotEmpty)
                      Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            Icons.extension_rounded,
                            size: 14,
                            color: AppColors.textSecondary,
                          ),
                          const SizedBox(width: 4),
                          Text(
                            modeText,
                            style: TextStyle(
                              fontSize: isDesktop ? 14 : 13,
                              color: AppColors.textSecondary,
                            ),
                          ),
                        ],
                      ),
                    Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          Icons.person_outline_rounded,
                          size: 14,
                          color: AppColors.textSecondary,
                        ),
                        const SizedBox(width: 4),
                        Text(
                          '$maxPlayers',
                          style: TextStyle(
                            fontSize: isDesktop ? 14 : 13,
                            color: AppColors.textSecondary,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ],
            ),
          ),
          AppIconButton(
            onPressed: onShowRules,
            icon: const Icon(Icons.rule_rounded, size: 20),
            tooltip: l10n.gamesRulesTitle,
            style: IconButton.styleFrom(
              visualDensity: VisualDensity.compact,
              minimumSize: const Size(32, 32),
              padding: const EdgeInsets.all(4),
            ),
          ),
          AppIconButton.filled(
            key: joinKey,
            onPressed: onJoin,
            icon: const Icon(Icons.login_rounded),
            tooltip: l10n.gamesJoin,
            style: IconButton.styleFrom(
              backgroundColor: AppColors.accentStart,
              foregroundColor: AppColors.surfaceCard,
            ),
          ),
        ],
      ),
    );
  }
}
