import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:multigames_client/l10n/l10n.dart';
import 'package:multigames_client/pets/pets_provider.dart';
import 'package:multigames_client/ui/app_theme.dart';
import 'package:multigames_client/ui/widgets/coin_icon.dart';

/// Отдельная строка бонуса питомца в итоге победы.
class PetWinBonusLine extends ConsumerWidget {
  const PetWinBonusLine({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final pet = ref.watch(myPetProvider).valueOrNull;
    if (pet == null || !pet.lastWinIsFresh) {
      return const SizedBox.shrink();
    }
    dependOnAppTheme(context);
    return Padding(
      padding: const EdgeInsets.only(top: 6),
      child: Text(
        context.l10n.petWinBonusLine(
          formatRewardBronze(pet.lastWinBonusBronze, context.l10n),
        ),
        textAlign: TextAlign.center,
        style: TextStyle(
          color: AppColors.textPrimary,
          fontWeight: FontWeight.w600,
          fontSize: 13,
        ),
      ),
    );
  }
}
