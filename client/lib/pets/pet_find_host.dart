import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:multigames_client/auth/auth_provider.dart';
import 'package:multigames_client/core/android_notify_map.dart';
import 'package:multigames_client/core/local_notify.dart';
import 'package:multigames_client/core/offline_mode_provider.dart';
import 'package:multigames_client/core/push_nav_paths.dart';
import 'package:multigames_client/core/sfx.dart';
import 'package:multigames_client/core/web_push_provider.dart';
import 'package:multigames_client/games/games_provider.dart';
import 'package:multigames_client/l10n/l10n.dart';
import 'package:multigames_client/pets/pets_provider.dart';
import 'package:multigames_client/ui/app_theme.dart';
import 'package:multigames_client/ui/widgets/coin_icon.dart';

/// Фоновые находки питомца во время партии: короткий бейдж в углу, без паузы хода.
class PetFindHost extends ConsumerStatefulWidget {
  const PetFindHost({super.key, required this.child});

  final Widget child;

  @override
  ConsumerState<PetFindHost> createState() => _PetFindHostState();
}

class _PetFindHostState extends ConsumerState<PetFindHost>
    with WidgetsBindingObserver {
  Timer? _timer;
  String? _toast;
  bool _busy = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _timer = Timer.periodic(const Duration(seconds: 20), (_) => _tick());
  }

  @override
  void dispose() {
    _timer?.cancel();
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  Future<void> _tick() async {
    if (!mounted || _busy) return;
    if (ref.read(isOfflineProvider)) return;
    if (ref.read(authStateProvider).valueOrNull == null) return;
    _busy = true;
    try {
      final result = await ref.read(petsRepositoryProvider).findTick();
      if (!mounted || !result.found) return;
      playSfx(SfxId.coins);
      unawaited(ref.read(authStateProvider.notifier).refresh());
      ref.invalidate(myPetProvider);
      final l10n = context.l10n;
      final amount = formatRewardBronze(result.amountBronze, l10n);
      final text = switch (result.coin) {
        'gold' => l10n.petFindGold(amount),
        'silver' => l10n.petFindSilver(amount),
        _ => l10n.petFindBronze(amount),
      };
      setState(() => _toast = text);
      unawaited(_notifyFindAway(text));
      Future<void>.delayed(const Duration(seconds: 3), () {
        if (mounted) setState(() => _toast = null);
      });
    } catch (_) {
    } finally {
      _busy = false;
    }
  }

  /// Как ход на игровом экране: локальный баннер, когда приложение в фоне.
  Future<void> _notifyFindAway(String text) async {
    if (!ref.read(webPushEnabledProvider)) return;
    if (!ref.read(webPushCategoriesProvider).games) return;
    final life = WidgetsBinding.instance.lifecycleState;
    if (life == null) return;
    if (!shouldShowPhoneTrayBanner(
      life,
      ios: defaultTargetPlatform == TargetPlatform.iOS,
    )) {
      return;
    }
    final active = ref.read(activeGameProvider).valueOrNull;
    final id = active?.gameId?.trim() ?? '';
    final type = (active?.gameType.trim().isNotEmpty ?? false)
        ? active!.gameType.trim()
        : 'tictactoe';
    final tag = id.isEmpty ? 'pet-find' : 'pet-find-$id';
    final url = id.isEmpty ? '/games' : '/games/$type/game/$id';
    final title = context.l10n.petTitle;
    await showLocalNotification(
      title: title,
      body: text,
      tag: tag,
      id: notificationIdForTag(tag),
      payload: encodeNotificationPayload(url: url, tag: tag),
    );
  }

  @override
  Widget build(BuildContext context) {
    dependOnAppTheme(context);
    return Stack(
      children: [
        widget.child,
        if (_toast != null)
          Positioned(
            right: 10,
            bottom: 10,
            child: IgnorePointer(
              child: DecoratedBox(
                decoration: BoxDecoration(
                  color: AppColors.surfaceCard.withValues(alpha: 0.94),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: AppColors.accentSoft),
                ),
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 6,
                  ),
                  child: Text(
                    _toast!,
                    style: TextStyle(
                      color: AppColors.textPrimary,
                      fontWeight: FontWeight.w600,
                      fontSize: 12,
                    ),
                  ),
                ),
              ),
            ),
          ),
      ],
    );
  }
}
