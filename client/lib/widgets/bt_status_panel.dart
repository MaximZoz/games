import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:multigames_client/bluetooth/bt_hub.dart';
import 'package:multigames_client/bluetooth/bt_providers.dart';
import 'package:multigames_client/bluetooth/bt_radio.dart';
import 'package:multigames_client/l10n/l10n.dart';
import 'package:multigames_client/ui/app_theme.dart';
import 'package:multigames_client/ui/widgets/framed_button.dart';

/// Что мешает Bluetooth-режиму и как это исправить: «включить», «дать
/// доступ», «включить Bluetooth в телефоне». Когда режим работает,
/// панель не нужна — экран показывает своё содержимое.
class BtStatusPanel extends ConsumerWidget {
  const BtStatusPanel({super.key, this.compact = false});

  /// Без крупной иконки — когда панель стоит над списком.
  final bool compact;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final hub = ref.watch(btHubProvider);
    final l10n = context.l10n;
    final phase = hub.ready ? hub.phase : BtHubPhase.starting;

    final String text;
    final List<Widget> actions;
    switch (phase) {
      case BtHubPhase.on:
        return const SizedBox.shrink();
      case BtHubPhase.starting:
        text = l10n.btStarting;
        actions = const [];
      case BtHubPhase.off:
        text = l10n.btIntroText;
        actions = [
          FramedButton(
            key: const ValueKey('bt-enable'),
            icon: Icons.bluetooth_rounded,
            label: l10n.btEnable,
            onPressed: () => unawaited(hub.enable()),
          ),
        ];
      case BtHubPhase.blocked:
        final state = hub.radioState;
        text = switch (state) {
          BtRadioState.unauthorized => l10n.btBlockedPermission,
          BtRadioState.unsupported => l10n.btBlockedUnsupported,
          _ => l10n.btBlockedOff,
        };
        actions = [
          if (state == BtRadioState.unauthorized)
            FramedButton(
              key: const ValueKey('bt-open-settings'),
              icon: Icons.settings_rounded,
              label: l10n.btOpenSettings,
              onPressed: () => unawaited(hub.openSettings()),
            ),
          if (state != BtRadioState.unsupported)
            FramedButton(
              key: const ValueKey('bt-retry'),
              icon: Icons.refresh_rounded,
              label: l10n.commonRetry,
              onPressed: () => unawaited(hub.enable()),
            ),
        ];
    }

    final blocked = phase == BtHubPhase.blocked;
    return Padding(
      padding: EdgeInsets.all(compact ? AppSpacing.md : AppSpacing.lg),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (!compact) ...[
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
              child: Icon(
                blocked
                    ? Icons.bluetooth_disabled_rounded
                    : Icons.bluetooth_searching_rounded,
                size: 40,
                color: AppColors.accentStart,
              ),
            ),
            const SizedBox(height: AppSpacing.md),
            Text(
              l10n.btEnableTitle,
              textAlign: TextAlign.center,
              style: const TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.w800,
                color: AppColors.textPrimary,
              ),
            ),
            const SizedBox(height: AppSpacing.sm),
          ],
          ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 420),
            child: Text(
              text,
              key: const ValueKey('bt-status-text'),
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 14,
                height: 1.35,
                color: blocked ? AppColors.danger : AppColors.textSecondary,
              ),
            ),
          ),
          if (phase == BtHubPhase.starting) ...[
            const SizedBox(height: AppSpacing.md),
            const SizedBox(
              width: 22,
              height: 22,
              child: CircularProgressIndicator(
                strokeWidth: 2,
                color: AppColors.accentStart,
              ),
            ),
          ],
          if (actions.isNotEmpty) ...[
            const SizedBox(height: AppSpacing.md),
            Wrap(
              alignment: WrapAlignment.center,
              spacing: AppSpacing.sm,
              runSpacing: AppSpacing.sm,
              children: actions,
            ),
          ],
        ],
      ),
    );
  }
}
