import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:multigames_client/auth/auth_provider.dart';
import 'package:multigames_client/core/offline_mode_provider.dart';
import 'package:multigames_client/shop/pending_purchases.dart';
import 'package:multigames_client/ui/widgets/go_online_dialog.dart';

/// Пока пользователь в офлайне и связь вернулась, предлагает онлайн.
/// Короткое появление сети диалог не открывает: ждём [OfflineModeNotifier.onlineOfferHold].
class OnlineReturnGate extends ConsumerStatefulWidget {
  const OnlineReturnGate({super.key, required this.child});

  final Widget child;

  @override
  ConsumerState<OnlineReturnGate> createState() => _OnlineReturnGateState();
}

class _OnlineReturnGateState extends ConsumerState<OnlineReturnGate> {
  bool _busy = false;

  Future<void> _maybePrompt() async {
    if (_busy || !mounted) return;
    if (ref.read(authStateProvider).valueOrNull == null) return;
    final notifier = ref.read(offlineModeProvider.notifier);
    if (!notifier.consumeOnlineOffer()) return;
    _busy = true;
    try {
      if (!mounted) return;
      final choice = await showGoOnlineDialog(context);
      if (!mounted) return;
      if (choice == GoOnlineChoice.goOnline) {
        await ref.read(pendingPurchasesProvider.notifier).flush();
      }
    } finally {
      _busy = false;
    }
  }

  @override
  Widget build(BuildContext context) {
    ref.listen<OfflineModeState>(offlineModeProvider, (_, next) {
      if (!next.shouldOfferOnline) return;
      scheduleMicrotask(() => unawaited(_maybePrompt()));
    });
    return widget.child;
  }
}
