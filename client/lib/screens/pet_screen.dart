import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:multigames_client/auth/auth_provider.dart';
import 'package:multigames_client/core/gamepad/gamepad_action.dart';
import 'package:multigames_client/core/gamepad/gamepad_confirm_dialog.dart';
import 'package:multigames_client/core/gamepad/gamepad_focus_block.dart';
import 'package:multigames_client/core/gamepad/gamepad_scope.dart';
import 'package:multigames_client/core/gamepad/gamepad_ui.dart';
import 'package:multigames_client/core/offline_disk_cache.dart';
import 'package:multigames_client/core/offline_mode_provider.dart';
import 'package:multigames_client/core/sfx.dart';
import 'package:multigames_client/l10n/l10n.dart';
import 'package:multigames_client/pets/pet_profile_block.dart';
import 'package:multigames_client/pets/pet_scene.dart';
import 'package:multigames_client/pets/pets_provider.dart';
import 'package:multigames_client/pets/pets_repository.dart';
import 'package:multigames_client/ui/app_theme.dart';
import 'package:multigames_client/ui/responsive.dart';
import 'package:multigames_client/ui/widgets/ui_kit.dart';
import 'package:multigames_client/utils/user_error.dart';

/// Экран питомца: свой — уход и прогресс, чужой — класс, стадия и облик.
class PetScreen extends ConsumerStatefulWidget {
  const PetScreen({super.key, this.userId});

  final String? userId;

  @override
  ConsumerState<PetScreen> createState() => _PetScreenState();
}

class _PetScreenState extends ConsumerState<PetScreen> {
  bool _feeding = false;

  bool get _isOwn {
    final me = ref.read(authStateProvider).valueOrNull?.id;
    final id = widget.userId?.trim() ?? '';
    return id.isEmpty || id == me;
  }

  Future<void> _feed(String food) async {
    final l10n = context.l10n;
    if (ref.read(isOfflineProvider)) {
      showAppSnackBar(
        context,
        message: l10n.petFeedOffline,
        kind: AppSnackKind.info,
      );
      return;
    }
    playSfx(SfxId.uiTap);
    final confirm = switch (food) {
      'silver' => l10n.petFeedConfirmSilver,
      'gold' => l10n.petFeedConfirmGold,
      _ => l10n.petFeedConfirmBronze,
    };
    final ok = await showGamepadConfirmDialog(
      context: context,
      title: l10n.petFeedConfirmTitle,
      message: confirm,
      confirmLabel: l10n.petFeedAction,
    );
    if (ok != true || !mounted) return;
    setState(() => _feeding = true);
    try {
      final pet = await ref.read(petsRepositoryProvider).feed(food);
      ref.invalidate(myPetProvider);
      await ref.read(authStateProvider.notifier).refresh();
      if (!mounted) return;
      playSfx(SfxId.coins);
      showAppSnackBar(
        context,
        message: l10n.petFeedSuccess,
        kind: AppSnackKind.success,
      );
      await OfflineDiskCache.savePet(
        ref.read(authStateProvider).valueOrNull?.id ?? '',
        pet,
      );
    } catch (e) {
      if (!mounted) return;
      showAppSnackBar(
        context,
        message: formatUserError(e),
        kind: AppSnackKind.error,
      );
    } finally {
      if (mounted) setState(() => _feeding = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    dependOnAppTheme(context);
    final l10n = context.l10n;
    final narrow = isNarrow(context);
    final own = _isOwn;
    final offline = ref.watch(isOfflineProvider);

    final body = own
        ? ref.watch(myPetProvider).when(
              data: (pet) => _OwnPetBody(
                pet: pet,
                narrow: narrow,
                offline: offline,
                feeding: _feeding,
                onFeed: _feed,
              ),
              loading: () => const Center(child: CircularProgressIndicator()),
              error: (e, _) => Center(child: Text(formatUserError(e))),
            )
        : ref.watch(peerPetProvider(widget.userId!)).when(
              data: (pet) => _PeerPetBody(pet: pet, narrow: narrow),
              loading: () => const Center(child: CircularProgressIndicator()),
              error: (e, _) => Center(child: Text(formatUserError(e))),
            );

    return GamepadScope(
      onAction: (action) {
        if (action == GamepadAction.cancel) {
          if (context.canPop()) {
            context.pop();
          } else {
            context.go('/profile');
          }
          return true;
        }
        return handleGamepadUiAction(context, action);
      },
      child: Scaffold(
        backgroundColor: Colors.transparent,
        appBar: AppBar(
          backgroundColor: Colors.transparent,
          title: Text(l10n.petTitle),
          leading: GamepadFocusBlock(
            autofocus: true,
            radius: 22,
            onActivate: () {
              if (context.canPop()) {
                context.pop();
              } else {
                context.go('/profile');
              }
            },
            child: IconButton(
              tooltip: l10n.commonBack,
              icon: const Icon(Icons.arrow_back),
              onPressed: () {
                if (context.canPop()) {
                  context.pop();
                } else {
                  context.go('/profile');
                }
              },
            ),
          ),
        ),
        body: body,
      ),
    );
  }
}

class _OwnPetBody extends StatelessWidget {
  const _OwnPetBody({
    required this.pet,
    required this.narrow,
    required this.offline,
    required this.feeding,
    required this.onFeed,
  });

  final PetSnapshot pet;
  final bool narrow;
  final bool offline;
  final bool feeding;
  final Future<void> Function(String food) onFeed;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final scene = PetScene(
      appearance: pet.appearance,
      stage: pet.stage,
      health: pet.health,
      size: narrow ? 148 : 196,
    );
    final details = Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        ContentCard(
          title: petClassLabel(context, pet.petClass),
          subtitle: petStageLabel(context, pet.stage),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                l10n.petHealthValue(pet.health),
                style: TextStyle(
                  color: AppColors.textPrimary,
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(height: 6),
              LinearProgressIndicator(
                value: pet.maxHealth == 0 ? 0 : pet.health / pet.maxHealth,
                color: AppColors.accentStart,
                backgroundColor: AppColors.accentSoft,
              ),
              const SizedBox(height: 10),
              Text(
                pet.health >= 70
                    ? l10n.petMoodHealthy
                    : (pet.health >= 40 ? l10n.petMoodTired : l10n.petMoodWeak),
                style: TextStyle(color: AppColors.textPrimary),
              ),
            ],
          ),
        ),
        const SizedBox(height: 12),
        ContentCard(
          title: l10n.petBonusTitle,
          subtitle: l10n.petBonusValue(pet.effectiveBonus),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                l10n.petProgressGames(pet.gamesProgress, pet.gamesPlayed),
                style: TextStyle(color: AppColors.textPrimary),
              ),
              const SizedBox(height: 4),
              Text(
                l10n.petProgressGold(pet.goldProgress, pet.goldFed),
                style: TextStyle(color: AppColors.textPrimary),
              ),
              const SizedBox(height: 8),
              Text(
                l10n.petClassHint,
                style: TextStyle(color: AppColors.textPrimary, height: 1.35),
              ),
            ],
          ),
        ),
        const SizedBox(height: 12),
        if (offline)
          ContentCard(
            child: Text(
              l10n.petFeedOffline,
              style: TextStyle(color: AppColors.textPrimary),
            ),
          )
        else
          ContentCard(
            title: l10n.petFeedTitle,
            child: narrow
                ? Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: _feedButtons(context),
                  )
                : Row(
                    children: [
                      for (final child in _feedButtons(context)) ...[
                        Expanded(child: child),
                        const SizedBox(width: 8),
                      ],
                    ],
                  ),
          ),
      ],
    );

    final content = narrow
        ? Column(
            children: [
              scene,
              const SizedBox(height: 12),
              details,
            ],
          )
        : Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              scene,
              const SizedBox(width: 20),
              Expanded(child: details),
            ],
          );

    return ListView(
      padding: EdgeInsets.fromLTRB(narrow ? 12 : 24, 8, narrow ? 12 : 24, 24),
      children: [content],
    );
  }

  List<Widget> _feedButtons(BuildContext context) {
    final l10n = context.l10n;
    Widget btn(String food, String label) {
      return GamepadFocusBlock(
        radius: 14,
        onActivate: feeding ? null : () => onFeed(food),
        child: AppButton(
          onPressed: feeding ? null : () => onFeed(food),
          label: label,
          expanded: true,
        ),
      );
    }

    final bronze = btn('bronze', l10n.petFeedBronze);
    final silver = btn('silver', l10n.petFeedSilver);
    final gold = btn('gold', l10n.petFeedGold);
    if (narrow) {
      return [
        bronze,
        const SizedBox(height: 8),
        silver,
        const SizedBox(height: 8),
        gold,
      ];
    }
    return [bronze, silver, gold];
  }
}

class _PeerPetBody extends StatelessWidget {
  const _PeerPetBody({required this.pet, required this.narrow});

  final PetPublicSnapshot pet;
  final bool narrow;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return ListView(
      padding: EdgeInsets.fromLTRB(narrow ? 12 : 24, 8, narrow ? 12 : 24, 24),
      children: [
        Center(
          child: PetScene(
            appearance: pet.appearance,
            stage: pet.stage,
            health: pet.health,
            size: narrow ? 148 : 196,
          ),
        ),
        const SizedBox(height: 16),
        ContentCard(
          title: petClassLabel(context, pet.petClass),
          subtitle: petStageLabel(context, pet.stage),
          child: Text(
            l10n.petPeerHint,
            style: TextStyle(color: AppColors.textPrimary),
          ),
        ),
      ],
    );
  }
}
