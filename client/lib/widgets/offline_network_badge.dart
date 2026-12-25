import 'package:flutter/material.dart';
import 'package:multigames_client/core/gamepad/gamepad_focus_block.dart';
import 'package:multigames_client/l10n/l10n.dart';
import 'package:multigames_client/ui/app_theme.dart';
import 'package:multigames_client/ui/widgets/ui_kit.dart';

const offlineNetworkBadgeKey = ValueKey<String>('offline-network-badge');

/// Значок «не в сети» в шапке: красный без связи, зелёный когда можно вернуться.
class OfflineNetworkBadge extends StatelessWidget {
  const OfflineNetworkBadge({
    super.key,
    required this.hasNetwork,
    required this.onPressed,
  });

  final bool hasNetwork;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final color = hasNetwork ? AppColors.success : AppColors.danger;
    final tooltip =
        hasNetwork ? l10n.offlineBadgeCanGoOnline : l10n.offlineBadgeNoLink;
    return GamepadFocusBlock(
      key: offlineNetworkBadgeKey,
      shape: GamepadHighlightShape.circle,
      radius: 20,
      borderWidth: 2,
      onActivate: onPressed,
      child: AppIconButton(
        icon: Icon(
          Icons.cloud_off_rounded,
          size: 20,
          color: color,
        ),
        tooltip: tooltip,
        visualDensity: VisualDensity.compact,
        onPressed: onPressed,
      ),
    );
  }
}
