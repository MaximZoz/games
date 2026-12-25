import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:multigames_client/screens/pet_screen.dart';
import 'package:multigames_client/core/gamepad/gamepad_focus_block.dart';
import 'package:multigames_client/core/sfx.dart';
import 'package:multigames_client/l10n/l10n.dart';
import 'package:multigames_client/pets/pet_scene.dart';
import 'package:multigames_client/pets/pets_provider.dart';
import 'package:multigames_client/pets/pets_repository.dart';
import 'package:multigames_client/ui/app_theme.dart';
import 'package:multigames_client/ui/widgets/ui_kit.dart';

void openPetScreen(BuildContext context, {String? userId}) {
  final id = userId?.trim() ?? '';
  final path = id.isEmpty ? '/pet' : '/pet/$id';
  final router = GoRouter.maybeOf(context);
  if (router != null) {
    router.push(path);
    return;
  }
  Navigator.of(context).push(
    MaterialPageRoute<void>(
      builder: (_) => PetScreen(userId: id.isEmpty ? null : id),
    ),
  );
}

String petClassLabel(BuildContext context, String petClass) {
  final l10n = context.l10n;
  switch (petClass) {
    case 'smart':
      return l10n.petClassSmart;
    case 'cheerful':
      return l10n.petClassCheerful;
    case 'cunning':
      return l10n.petClassCunning;
    case 'bold':
      return l10n.petClassBold;
    default:
      return l10n.petClassBase;
  }
}

String petStageLabel(BuildContext context, String stage) {
  final l10n = context.l10n;
  switch (stage) {
    case 'adult':
      return l10n.petStageAdult;
    case 'wise':
      return l10n.petStageWise;
    default:
      return l10n.petStageChick;
  }
}

/// Блок «Питомец» в своём профиле — сразу после коллекций.
class OwnPetProfileBlock extends ConsumerWidget {
  const OwnPetProfileBlock({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final pet = ref.watch(myPetProvider).valueOrNull ?? PetSnapshot.starter();
    return _PetBlockCard(
      petClass: pet.petClass,
      appearance: pet.appearance,
      stage: pet.stage,
      health: pet.health,
      onOpen: () {
        playSfx(SfxId.uiTap);
        openPetScreen(context);
      },
    );
  }
}

/// Блок питомца в карточке другого игрока.
class PeerPetSection extends ConsumerWidget {
  const PeerPetSection({
    super.key,
    required this.userId,
    this.topPadding = 12,
  });

  final String userId;
  final double topPadding;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    if (userId.trim().isEmpty) return const SizedBox.shrink();
    final pet = ref.watch(peerPetProvider(userId)).valueOrNull ??
        PetPublicSnapshot.fromOwn(PetSnapshot.starter());
    return Padding(
      padding: EdgeInsets.only(top: topPadding),
      child: _PetBlockCard(
        petClass: pet.petClass,
        appearance: pet.appearance,
        stage: pet.stage,
        health: pet.health,
        onOpen: () {
          playSfx(SfxId.uiTap);
          Navigator.of(context).maybePop();
          openPetScreen(context, userId: userId);
        },
      ),
    );
  }
}

class _PetBlockCard extends StatelessWidget {
  const _PetBlockCard({
    required this.petClass,
    required this.appearance,
    required this.stage,
    required this.health,
    required this.onOpen,
  });

  final String petClass;
  final String appearance;
  final String stage;
  final int health;
  final VoidCallback onOpen;

  @override
  Widget build(BuildContext context) {
    dependOnAppTheme(context);
    final l10n = context.l10n;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const SizedBox(height: 14),
        Align(
          alignment: Alignment.centerLeft,
          child: Text(
            l10n.petTitle,
            style: TextStyle(
              fontWeight: FontWeight.w700,
              fontSize: 16,
              color: AppColors.textPrimary,
            ),
          ),
        ),
        const SizedBox(height: 8),
        GamepadFocusBlock(
          radius: 18,
          onActivate: onOpen,
          child: ContentCard(
            onTap: onOpen,
            leading: PetScene(
              appearance: appearance,
              stage: stage,
              health: health,
              size: 64,
              interactive: false,
            ),
            title: petClassLabel(context, petClass),
            subtitle:
                '${petStageLabel(context, stage)} · ${l10n.petHealthValue(health)}',
            child: const SizedBox.shrink(),
          ),
        ),
      ],
    );
  }
}
