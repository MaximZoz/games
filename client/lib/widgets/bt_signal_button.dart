import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:multigames_client/bluetooth/bt_hub.dart';
import 'package:multigames_client/bluetooth/bt_providers.dart';
import 'package:multigames_client/core/sfx.dart';
import 'package:multigames_client/l10n/l10n.dart';
import 'package:multigames_client/ui/app_theme.dart';
import 'package:multigames_client/ui/widgets/app_snack_bar.dart';
import 'package:multigames_client/ui/widgets/framed_icon_button.dart';

/// Значок Bluetooth в «Сообщениях». Показывается только в офлайне и не мигает.
///
/// Если адаптер телефона выключен — иконка в красной рамке, нажатие просит
/// включить Bluetooth. Если адаптер включён — обычный значок без анимации.
class BtSignalButton extends ConsumerWidget {
  const BtSignalButton({super.key, this.enabled = true});

  final bool enabled;

  bool _live(BtHub hub) => hub.phase == BtHubPhase.on;

  void _onPressed(BuildContext context, BtHub hub) {
    if (_live(hub)) return;
    if (!hub.wanted || hub.phase == BtHubPhase.off) {
      unawaited(hub.enable());
      return;
    }
    AlertSfx.playNotify();
    showAppSnackBar(
      context,
      message: context.l10n.btBlockedOff,
      kind: AppSnackKind.error,
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final hub = ref.watch(btHubProvider);
    final live = _live(hub);
    final l10n = context.l10n;
    return SizedBox(
      width: 40,
      height: 40,
      child: FramedIconButton(
        key: const ValueKey('bt-switch'),
        icon: live
            ? Icons.bluetooth_connected_rounded
            : Icons.bluetooth_rounded,
        tooltip: live ? l10n.btSearching : l10n.btBlockedOff,
        iconSize: 20,
        iconColor: live ? AppColors.accentStart : AppColors.textSecondary,
        borderColor: live ? null : AppColors.danger,
        onPressed: enabled ? () => _onPressed(context, hub) : null,
      ),
    );
  }
}
