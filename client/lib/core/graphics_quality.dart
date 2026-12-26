import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:multigames_client/core/settings_provider.dart';
import 'package:multigames_ui/theme/app_theme.dart';

import 'graphics_quality_ram_stub.dart'
    if (dart.library.io) 'graphics_quality_ram_io.dart';

/// Порог «мало RAM»: меньше 3 ГиБ считаем слабым устройством.
const int kLowRamMegabytes = 3 * 1024;

/// Автоупрощение: мало памяти. Веб сам по себе сезон не глушит —
/// иначе включение эффектов в настройках в браузере ничего не рисует.
bool autoSimplifiedGraphics({
  bool? isWeb,
  int? ramMegabytes,
}) {
  if (debugAutoSimplifiedGraphics != null &&
      isWeb == null &&
      ramMegabytes == null) {
    return debugAutoSimplifiedGraphics!;
  }
  final ram = ramMegabytes ?? physicalRamMegabytes();
  if (ram != null && ram < kLowRamMegabytes) return true;
  return false;
}

/// Подмена автоэвристики в тестах.
@visibleForTesting
bool? debugAutoSimplifiedGraphics;

/// Итог: ручной пункт, автоэвристика или системное «уменьшить движение».
bool effectiveSimplifiedGraphics({
  required bool preference,
  required BuildContext context,
  bool? auto,
}) {
  if (preference) return true;
  if (auto ?? autoSimplifiedGraphics()) return true;
  final media = MediaQuery.maybeOf(context);
  if (media != null &&
      (media.disableAnimations || media.accessibleNavigation)) {
    return true;
  }
  return false;
}

/// Сезонные частицы и лупа рисуются только при полной графике.
/// [seasonalEnabled] оставлен для старых вызовов: сезон теперь = не упрощено.
bool seasonalEffectsActive({
  required bool seasonalEnabled,
  required bool simplified,
  required BuildContext context,
}) {
  if (!seasonalEnabled || simplified) return false;
  final media = MediaQuery.maybeOf(context);
  if (media != null &&
      (media.disableAnimations || media.accessibleNavigation)) {
    return false;
  }
  return true;
}

/// Слой сезона: из провайдеров, а без [ProviderScope] — из [AppGraphicsBinding].
bool watchSeasonalLayersEnabled(WidgetRef ref, BuildContext context) {
  try {
    return seasonalEffectsActive(
      seasonalEnabled: ref.watch(seasonalBackgroundEffectsProvider),
      simplified: ref.watch(simplifiedGraphicsEnabledProvider),
      context: context,
    );
  } on StateError {
    return AppGraphicsBinding.seasonalGlass &&
        seasonalEffectsActive(
          seasonalEnabled: true,
          simplified: false,
          context: context,
        );
  }
}

/// Синхронизирует статический биндинг UI-кита с настройками и экраном.
void syncAppGraphicsBinding({
  required bool seasonalEnabled,
  required bool simplified,
}) {
  AppGraphicsBinding.simplified = simplified;
  AppGraphicsBinding.seasonalEffects = seasonalEnabled && !simplified;
}

/// Упрощённая графика с учётом ручного пункта.
final simplifiedGraphicsEnabledProvider = Provider<bool>((ref) {
  return ref.watch(simplifiedGraphicsPreferenceProvider) ||
      autoSimplifiedGraphics();
});
