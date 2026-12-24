import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:multigames_client/core/gamepad/gamepad_action.dart';
import 'package:multigames_client/core/gamepad/gamepad_scope.dart';
import 'package:multigames_client/core/offline_mode_provider.dart';
import 'package:multigames_client/l10n/l10n.dart';
import 'package:multigames_client/ui/app_theme.dart';
import 'package:multigames_client/ui/responsive.dart';
import 'package:multigames_client/ui/widgets/ui_kit.dart';

const goOnlineStayKey = ValueKey<String>('go-online-stay');
const goOnlineAcceptKey = ValueKey<String>('go-online-accept');
const goOnlineReasonKey = ValueKey<String>('go-online-reason');

/// Чем закончился диалог возврата в онлайн.
enum GoOnlineChoice {
  /// Пользователь включил онлайн.
  goOnline,

  /// Пользователь остался в офлайне.
  stayOffline,
}

/// Предложение вернуться в онлайн. Само приложение режим не переключает.
Future<GoOnlineChoice?> showGoOnlineDialog(BuildContext context) {
  return showDialog<GoOnlineChoice>(
    context: context,
    useRootNavigator: true,
    barrierDismissible: false,
    builder: (_) => const GoOnlineDialog(),
  );
}

class GoOnlineDialog extends ConsumerStatefulWidget {
  const GoOnlineDialog({super.key});

  @override
  ConsumerState<GoOnlineDialog> createState() => _GoOnlineDialogState();
}

class _GoOnlineDialogState extends ConsumerState<GoOnlineDialog> {
  bool _busy = false;
  bool _closed = false;
  String? _reason;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      final state = ref.read(offlineModeProvider);
      if (state.hasNetwork) return;
      final l10n = context.l10n;
      setState(() {
        _reason = state.onlineUnavailableReason ==
                OnlineUnavailableReason.noInternet
            ? l10n.onlineStayOfflineNoInternet
            : l10n.onlineStayOfflineServer;
      });
    });
  }

  void _close([GoOnlineChoice? choice]) {
    if (_closed || !mounted) return;
    _closed = true;
    Navigator.of(context).pop(choice);
  }

  Future<void> _goOnline() async {
    if (_busy) return;
    setState(() {
      _busy = true;
      _reason = null;
    });
    final reason = await ref.read(offlineModeProvider.notifier).tryGoOnline();
    if (!mounted || _closed) return;
    if (reason == null) {
      _close(GoOnlineChoice.goOnline);
      return;
    }
    final l10n = context.l10n;
    setState(() {
      _busy = false;
      _reason = reason == OnlineUnavailableReason.noInternet
          ? l10n.onlineStayOfflineNoInternet
          : l10n.onlineStayOfflineServer;
    });
  }

  @override
  Widget build(BuildContext context) {
    ref.listen<OfflineModeState>(offlineModeProvider, (prev, next) {
      if (!next.isOffline) _close(GoOnlineChoice.goOnline);
    });

    final l10n = context.l10n;
    final size = MediaQuery.sizeOf(context);
    final compact = isNarrow(context) && size.width < 380;
    final maxHeight = size.height * 0.85;

    Widget button({
      required Key key,
      required String label,
      required IconData icon,
      required VoidCallback onPressed,
      required GamepadAction gamepadAction,
    }) {
      return FramedButton(
        key: key,
        label: label,
        icon: icon,
        gamepadAction: gamepadAction,
        expanded: true,
        minHeight: compact ? 40 : 44,
        fontSize: compact ? 13 : 14,
        iconSize: compact ? 18 : 20,
        padding: EdgeInsets.symmetric(
          horizontal: compact ? 8 : 12,
          vertical: compact ? 8 : 10,
        ),
        onPressed: _busy ? null : onPressed,
      );
    }

    return GamepadScope(
      exclusive: true,
      onAction: (action) {
        if (action == GamepadAction.confirm) {
          _goOnline();
          return true;
        }
        if (action == GamepadAction.actionX || action == GamepadAction.cancel) {
          _close(GoOnlineChoice.stayOffline);
          return true;
        }
        return true;
      },
      child: PopScope(
        canPop: false,
        child: Dialog(
          backgroundColor: AppColors.surfaceCard,
          insetPadding: EdgeInsets.symmetric(
            horizontal: compact ? 16 : 24,
            vertical: compact ? 16 : 24,
          ),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
          child: ConstrainedBox(
            constraints: BoxConstraints(maxWidth: 420, maxHeight: maxHeight),
            child: Padding(
              padding: EdgeInsets.fromLTRB(
                compact ? 16 : 20,
                compact ? 16 : 20,
                compact ? 16 : 20,
                compact ? 12 : 16,
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Row(
                    children: [
                      Icon(
                        Icons.cloud_done_rounded,
                        color: AppColors.accentStart,
                        size: compact ? 24 : 28,
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Text(
                          l10n.onlineOfferTitle,
                          style: TextStyle(
                            color: AppColors.textPrimary,
                            fontWeight: FontWeight.w800,
                            fontSize: compact ? 18 : 20,
                          ),
                        ),
                      ),
                    ],
                  ),
                  SizedBox(height: compact ? 10 : 12),
                  Flexible(
                    fit: FlexFit.loose,
                    child: ListView(
                      shrinkWrap: true,
                      padding: EdgeInsets.zero,
                      children: [
                        Text(
                          l10n.onlineOfferBody,
                          style: TextStyle(
                            color: AppColors.textPrimary,
                            fontSize: compact ? 13 : 14,
                            height: 1.35,
                          ),
                        ),
                        if (_reason != null) ...[
                          const SizedBox(height: 8),
                          Text(
                            _reason!,
                            key: goOnlineReasonKey,
                            style: TextStyle(
                              color: AppColors.textSecondary,
                              fontWeight: FontWeight.w700,
                              fontSize: compact ? 12.5 : 13.5,
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),
                  SizedBox(height: compact ? 12 : 16),
                  button(
                    key: goOnlineAcceptKey,
                    label: l10n.onlineOfferGoOnline,
                    icon: Icons.cloud_done_rounded,
                    onPressed: _goOnline,
                    gamepadAction: GamepadAction.confirm,
                  ),
                  const SizedBox(height: 8),
                  button(
                    key: goOnlineStayKey,
                    label: l10n.onlineOfferStayOffline,
                    icon: Icons.cloud_off_rounded,
                    onPressed: () => _close(GoOnlineChoice.stayOffline),
                    gamepadAction: GamepadAction.cancel,
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
