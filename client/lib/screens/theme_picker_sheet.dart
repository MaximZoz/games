import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:multigames_client/core/gamepad/gamepad_action.dart';
import 'package:multigames_client/core/gamepad/gamepad_confirm_dialog.dart';
import 'package:multigames_client/core/gamepad/gamepad_focus_block.dart';
import 'package:multigames_client/core/gamepad/gamepad_scope.dart';
import 'package:multigames_client/core/gamepad/gamepad_scroll_pager.dart';
import 'package:multigames_client/core/gamepad/gamepad_ui.dart';
import 'package:multigames_client/core/app_theme_provider.dart';
import 'package:multigames_client/core/offline_mode_provider.dart';
import 'package:multigames_client/core/ui_feedback.dart';
import 'package:multigames_client/l10n/l10n.dart';
import 'package:multigames_client/shop/pending_purchases.dart';
import 'package:multigames_client/shop/shop_provider.dart';
import 'package:multigames_client/shop/theme_unlock.dart';
import 'package:multigames_client/ui/app_theme.dart';
import 'package:multigames_client/ui/responsive.dart';
import 'package:multigames_client/ui/widgets/coin_icon.dart';
import 'package:multigames_client/ui/widgets/ui_kit.dart';

String appThemeTitle(AppLocalizations l10n, AppThemeId id) {
  switch (id) {
    case AppThemeId.light:
      return l10n.settingsThemeLight;
    case AppThemeId.dusk:
      return l10n.settingsThemeDusk;
    case AppThemeId.night:
      return l10n.settingsThemeNight;
    case AppThemeId.neon:
      return l10n.settingsThemeNeon;
  }
}

String appThemeHint(AppLocalizations l10n, AppThemeId id) {
  switch (id) {
    case AppThemeId.light:
      return l10n.settingsThemeLightHint;
    case AppThemeId.dusk:
      return l10n.settingsThemeDuskHint;
    case AppThemeId.night:
      return l10n.settingsThemeNightHint;
    case AppThemeId.neon:
      return l10n.settingsThemeNeonHint;
  }
}

/// Выбор оформления. Карточки — из UI-кита, ширина через isNarrow / isWide.
class ThemePickerSheet extends ConsumerStatefulWidget {
  const ThemePickerSheet({super.key, required this.selected});

  final AppThemeId selected;

  @override
  ConsumerState<ThemePickerSheet> createState() => _ThemePickerSheetState();
}

class _ThemePickerSheetState extends ConsumerState<ThemePickerSheet> {
  var _buying = false;

  void _close([AppThemeId? value]) {
    final nav = Navigator.of(context);
    if (nav.canPop()) nav.pop(value);
  }

  bool _neonUnlocked() {
    return ref.read(neonThemeOwnedProvider) ||
        widget.selected == AppThemeId.neon ||
        ref.read(appThemeIdProvider) == AppThemeId.neon;
  }

  bool _locked(AppThemeId id) {
    if (!id.isPaid) return false;
    return !_neonUnlocked();
  }

  Future<void> _select(AppThemeId id) async {
    UiFeedback.tap();
    if (_locked(id)) {
      showAppSnackBar(
        context,
        message: context.l10n.settingsThemeNeedPurchase,
        kind: AppSnackKind.info,
      );
      return;
    }
    _close(id);
  }

  Future<void> _buyNeon() async {
    if (_buying) return;
    UiFeedback.tap();
    if (ref.read(isOfflineProvider)) {
      showAppSnackBar(
        context,
        message: context.l10n.settingsThemeBuyOffline,
        kind: AppSnackKind.error,
      );
      return;
    }
    final l10n = context.l10n;
    final catalog = ref.read(shopCatalogProvider).valueOrNull;
    final shopItem = neonThemeShopItem(catalog);
    final price = shopItem?.priceBronze ?? neonThemePriceBronze;
    final ok = await showGamepadConfirmDialog(
      context: context,
      title: l10n.shopBuyTitle,
      message:
          '${l10n.settingsThemeNeon}\n\n${l10n.shopPrice(formatRewardBronze(price, l10n))}',
      confirmLabel: l10n.shopBuy,
    );
    if (!ok || !mounted) return;
    setState(() => _buying = true);
    try {
      await ref.read(pendingPurchasesProvider.notifier).buyOrQueue(
            neonThemeItemCode,
          );
      if (!mounted) return;
      ref.invalidate(inventoryListProvider);
      ref.invalidate(shopCatalogProvider);
      showAppSnackBar(
        context,
        message: context.l10n.shopPurchased(context.l10n.settingsThemeNeon),
        kind: AppSnackKind.success,
      );
    } catch (e) {
      if (!mounted) return;
      showAppSnackBar(
        context,
        message: e.toString().replaceFirst(RegExp(r'^[^:]+:\s*'), ''),
        kind: AppSnackKind.error,
      );
    } finally {
      if (mounted) setState(() => _buying = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final narrow = isNarrow(context);
    final wide = isWide(context);
    final screen = MediaQuery.sizeOf(context);
    final compact = screen.width < 380;
    final padding = compact ? 12.0 : (narrow ? 16.0 : 24.0);
    final height = wide ? screen.height * 0.62 : screen.height * 0.85;
    final owned = ref.watch(neonThemeOwnedProvider) ||
        widget.selected == AppThemeId.neon ||
        ref.watch(appThemeIdProvider) == AppThemeId.neon;
    final catalog = ref.watch(shopCatalogProvider).valueOrNull;
    final shopItem = neonThemeShopItem(catalog);
    final price = shopItem?.priceBronze ?? neonThemePriceBronze;

    Widget tile(AppThemeId id) {
      final palette = AppPalettes.byId(id);
      final checked = id == widget.selected;
      final locked = id.isPaid && !owned;
      return GamepadFocusBlock(
        key: ValueKey('theme-${id.name}'),
        radius: AppRadius.card,
        onActivate: () => _select(id),
        child: ContentCard(
          title: appThemeTitle(l10n, id),
          subtitle: locked ? l10n.settingsThemeLocked : appThemeHint(l10n, id),
          onTap: () => _select(id),
          trailing: checked
              ? [
                  Icon(Icons.check_rounded, color: palette.accentStart),
                ]
              : (locked
                  ? [
                      Icon(Icons.lock_rounded, color: AppColors.textSecondary),
                    ]
                  : null),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              _ThemeSwatch(palette: palette),
              if (locked) ...[
                const SizedBox(height: 10),
                Text(
                  l10n.shopPrice(formatRewardBronze(price, l10n)),
                  style: TextStyle(
                    color: AppColors.textSecondary,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 8),
                GamepadFocusBlock(
                  key: const ValueKey('theme-neon-buy'),
                  radius: AppRadius.button,
                  onActivate: _buying ? null : _buyNeon,
                  child: FramedButton(
                    label: l10n.shopBuy,
                    expanded: true,
                    loading: _buying,
                    onPressed: _buying ? null : _buyNeon,
                  ),
                ),
              ],
            ],
          ),
        ),
      );
    }

    const themes = AppThemeId.values;
    final choices = wide
        ? Column(
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(child: tile(themes[0])),
                  const SizedBox(width: 12),
                  Expanded(child: tile(themes[1])),
                ],
              ),
              const SizedBox(height: 12),
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(child: tile(themes[2])),
                  const SizedBox(width: 12),
                  Expanded(child: tile(themes[3])),
                ],
              ),
            ],
          )
        : Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              for (var i = 0; i < themes.length; i++) ...[
                if (i > 0) const SizedBox(height: 12),
                tile(themes[i]),
              ],
            ],
          );

    return GamepadScope(
      exclusive: true,
      onAction: (action) {
        if (action == GamepadAction.cancel) {
          _close();
          return true;
        }
        if (action == GamepadAction.confirm || action.isDirection) {
          return handleGamepadUiAction(context, action);
        }
        if (action.isScroll) {
          return scrollGamepadByPage(
            action == GamepadAction.scrollUp ||
                    action == GamepadAction.scrollLeft
                ? -1
                : 1,
            context: context,
          );
        }
        return true;
      },
      child: GamepadNavGroup(
        name: 'settings-theme-picker',
        exclusive: true,
        child: SafeArea(
          child: SizedBox(
            height: height,
            width: double.infinity,
            child: Align(
              alignment: Alignment.topCenter,
              child: ConstrainedBox(
                constraints: BoxConstraints(maxWidth: wide ? 920 : 520),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    ColoredBox(
                      color: AppColors.surfaceCard,
                      child: Padding(
                        padding: EdgeInsets.fromLTRB(padding, 16, padding, 12),
                        child: Text(
                          l10n.settingsThemeTitle,
                          style:
                              Theme.of(context).textTheme.titleLarge?.copyWith(
                                    fontWeight: FontWeight.bold,
                                    color: AppColors.textPrimary,
                                  ),
                        ),
                      ),
                    ),
                    Divider(height: 1, color: AppColors.accentSoft),
                    Expanded(
                      child: GamepadScrollPager(
                        builder: (context, controller) {
                          return ListView(
                            key: const ValueKey('settings-theme-list'),
                            controller: controller,
                            clipBehavior: Clip.hardEdge,
                            physics: const AlwaysScrollableScrollPhysics(),
                            padding: EdgeInsets.fromLTRB(
                              padding,
                              12,
                              padding,
                              padding,
                            ),
                            children: [
                              choices,
                              const SizedBox(height: 16),
                              GamepadFocusBlock(
                                key: const ValueKey('settings-theme-close'),
                                radius: AppRadius.button,
                                onActivate: _close,
                                child: FramedButton(
                                  label: l10n.commonClose,
                                  expanded: true,
                                  onPressed: _close,
                                ),
                              ),
                            ],
                          );
                        },
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _ThemeSwatch extends StatelessWidget {
  const _ThemeSwatch({required this.palette});

  final AppPalette palette;

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: palette.buttonBorder.withValues(alpha: 0.7)),
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(7),
        child: SizedBox(
          height: 28,
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Expanded(
                child: ColoredBox(
                  color: palette.surfaceUnified,
                  child: const SizedBox.expand(),
                ),
              ),
              Expanded(
                child: ColoredBox(
                  color: palette.surfaceCard,
                  child: const SizedBox.expand(),
                ),
              ),
              Expanded(
                child: ColoredBox(
                  color: palette.accentStart,
                  child: const SizedBox.expand(),
                ),
              ),
              if (palette.id == AppThemeId.neon)
                Expanded(
                  child: ColoredBox(
                    color: palette.accentEnd,
                    child: const SizedBox.expand(),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}
