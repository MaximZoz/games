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

/// Значок Bluetooth в «Сообщениях».
///
/// Режим всегда включён. Если адаптер телефона выключен — чёрная иконка
/// в красной рамке, нажатие только просит включить Bluetooth. Если адаптер
/// включён — фиолетовая рамка, а три синие точки слева и справа от иконки
/// мигают внутри кнопки, как поиск сигнала.
class BtSignalButton extends ConsumerStatefulWidget {
  const BtSignalButton({super.key, this.enabled = true});

  final bool enabled;

  @override
  ConsumerState<BtSignalButton> createState() => _BtSignalButtonState();
}

class _BtSignalButtonState extends ConsumerState<BtSignalButton>
    with SingleTickerProviderStateMixin {
  late final AnimationController _pulse;

  @override
  void initState() {
    super.initState();
    _pulse = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1200),
    )..repeat();
  }

  @override
  void dispose() {
    _pulse.dispose();
    super.dispose();
  }

  bool _live(BtHub hub) => hub.phase == BtHubPhase.on;

  void _onPressed(BtHub hub) {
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
  Widget build(BuildContext context) {
    final hub = ref.watch(btHubProvider);
    final live = _live(hub);
    final l10n = context.l10n;
    return SizedBox(
      width: 40,
      height: 40,
      child: Stack(
        alignment: Alignment.center,
        children: [
          FramedIconButton(
            key: const ValueKey('bt-switch'),
            icon: live
                ? Icons.bluetooth_connected_rounded
                : Icons.bluetooth_rounded,
            tooltip: live ? l10n.btSearching : l10n.btBlockedOff,
            iconSize: live ? 16 : 20,
            iconColor: live ? AppColors.accentStart : AppColors.textSecondary,
            borderColor: live ? null : AppColors.danger,
            onPressed: widget.enabled ? () => _onPressed(hub) : null,
          ),
          if (live)
            Positioned.fill(
              child: IgnorePointer(
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 5),
                  child: Row(
                    children: [
                      _SignalDots(animation: _pulse, leading: true),
                      const Spacer(),
                      _SignalDots(animation: _pulse, leading: false),
                    ],
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

class _SignalDots extends StatelessWidget {
  const _SignalDots({required this.animation, required this.leading});

  final Animation<double> animation;
  final bool leading;

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: animation,
      builder: (context, _) {
        final step = (animation.value * 6).floor() % 6;
        return Padding(
          padding: EdgeInsets.only(
            left: leading ? 0 : 2,
            right: leading ? 2 : 0,
          ),
          child: Row(
            key: leading ? const ValueKey('bt-signal-dots') : null,
            mainAxisSize: MainAxisSize.min,
            children: [
              for (var i = 0; i < 3; i++)
                _dot(_lit(step, i), trailing: !leading && i == 2),
            ],
          ),
        );
      },
    );
  }

  bool _lit(int step, int index) {
    // Слева снаружи к иконке, потом справа от иконки наружу.
    final slot = leading ? 2 - index : 3 + index;
    return step == slot;
  }

  Widget _dot(bool lit, {required bool trailing}) {
    return Container(
      key: trailing ? const ValueKey('bt-signal-dots-end') : null,
      width: 2.5,
      height: 2.5,
      margin: EdgeInsets.only(right: trailing ? 0 : 1.5),
      decoration: BoxDecoration(
        color: const Color(0xFF1E88E5).withValues(alpha: lit ? 1 : 0.22),
        shape: BoxShape.circle,
      ),
    );
  }
}
