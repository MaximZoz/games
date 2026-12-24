import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:multigames_client/auth/auth_provider.dart';
import 'package:multigames_client/core/offline_disk_cache.dart';
import 'package:multigames_client/core/offline_mode_provider.dart';
import 'package:multigames_client/games/games_repository.dart';
import 'package:multigames_client/shop/pending_purchases.dart';
import 'package:multigames_client/shop/shop_buy_slot.dart';
import 'package:multigames_client/shop/shop_provider.dart';
import 'package:multigames_client/shop/shop_repository.dart';
import 'package:multigames_client/ui/app_theme.dart';
import 'package:multigames_client/ui/responsive.dart';
import 'package:multigames_client/ui/widgets/app_empty_state.dart';
import 'package:multigames_client/ui/widgets/app_snack_bar.dart';
import 'package:multigames_client/ui/widgets/desktop_tile_grid.dart';
import 'package:multigames_client/ui/widgets/snug_bottom_list.dart';
import 'package:multigames_client/ui/widgets/coin_icon.dart';
import 'package:multigames_client/ui/widgets/gradient_card.dart';
import 'package:multigames_client/core/gamepad/gamepad_back_button.dart';
import 'package:multigames_client/core/gamepad/gamepad_confirm_dialog.dart';
import 'package:multigames_client/core/gamepad/gamepad_focus_block.dart';
import 'package:multigames_client/ui/widgets/swipe_back.dart';
import 'package:multigames_client/l10n/catalog_l10n.dart';
import 'package:multigames_client/l10n/l10n.dart';

/// Раздел магазина для рамок или ставок (одноразовая покупка).
class ShopSectionScreen extends ConsumerStatefulWidget {
  const ShopSectionScreen({
    super.key,
    this.title,
    required this.kind,
  });

  /// Если null — берётся из l10n по [kind].
  final String? title;
  final String kind;

  @override
  ConsumerState<ShopSectionScreen> createState() => _ShopSectionScreenState();
}

class _ShopSectionScreenState extends ConsumerState<ShopSectionScreen> {
  List<ShopItem> _items = const [];
  final Set<String> _buyInFlight = {};

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      final cached = ref.read(shopCatalogProvider).valueOrNull;
      if (cached != null && cached.isNotEmpty) {
        setState(() => _items = cached);
      }
      unawaited(_reloadSilent());
    });
  }

  Future<void> _reloadSilent() async {
    try {
      final List<ShopItem> items;
      if (ref.read(isOfflineProvider)) {
        items = await ref.read(shopCatalogProvider.future);
      } else {
        items = await ref.read(shopRepositoryProvider).listShop();
        final user = ref.read(authStateProvider).valueOrNull;
        if (user != null && items.isNotEmpty) {
          await OfflineDiskCache.saveShop(user.id, items);
        }
      }
      if (!mounted) return;
      setState(() => _items = items);
    } catch (_) {}
  }

  List<ShopItem> _section(List<ShopItem> all) {
    final section = all.where((e) => e.kind == widget.kind).toList();
    section.sort((a, b) {
      if (a.owned != b.owned) return a.owned ? 1 : -1;
      return a.sortOrder.compareTo(b.sortOrder);
    });
    return section;
  }

  Future<bool> _confirmBuy(ShopItem item) async {
    final isStake = item.kind == 'stake_unlock';
    final l10n = context.l10n;
    return showGamepadConfirmDialog(
      context: context,
      title: isStake ? l10n.shopBuyStakeTitle : l10n.shopBuyTitle,
      message:
          '${catalogTitle(item.code, fallback: item.title, l10n: l10n)}\n\n'
          '${l10n.shopPrice(formatRewardBronze(item.priceBronze))}',
      confirmLabel: l10n.shopBuy,
    );
  }

  Future<void> _buy(ShopItem item) async {
    if (_buyInFlight.contains(item.code) || item.owned) return;
    final ok = await _confirmBuy(item);
    if (!ok || !mounted) return;

    _buyInFlight.add(item.code);
    setState(() {});
    try {
      final wasOffline = ref.read(isOfflineProvider);
      await ref.read(pendingPurchasesProvider.notifier).buyOrQueue(item.code);
      if (!mounted) return;
      setState(() {
        _items = [
          for (final it in _items)
            if (it.code == item.code) it.copyWith(owned: true) else it,
        ];
      });
      if (!wasOffline) {
        ref.invalidate(inventoryListProvider);
        ref.invalidate(inventoryCapabilitiesProvider);
        ref.invalidate(shopCatalogProvider);
      }
      if (!mounted) return;
      showAppSnackBar(
        context,
        message: wasOffline
            ? context.l10n.shopPurchaseQueued
            : context.l10n.shopPurchased(
                catalogTitle(item.code,
                    fallback: item.title, l10n: context.l10n),
              ),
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
      _buyInFlight.remove(item.code);
      if (mounted) setState(() {});
    }
  }

  @override
  Widget build(BuildContext context) {
    void goBack() => context.pop();
    final cached = ref.watch(shopCatalogProvider).valueOrNull;
    final items = _items.isNotEmpty ? _items : (cached ?? const <ShopItem>[]);
    final section = _section(items);

    return SwipeBackScope(
      onBack: goBack,
      child: Scaffold(
        backgroundColor: Colors.transparent,
        appBar: AppBar(
          backgroundColor: Colors.transparent,
          elevation: 0,
          leading: GamepadBackButton(
            onPressed: goBack,
            tooltip: context.l10n.commonBack,
          ),
          title: Text(
            widget.title ??
                (widget.kind == 'stake_unlock'
                    ? context.l10n.shopStakes
                    : widget.kind == 'theme'
                        ? context.l10n.shopThemes
                        : context.l10n.shopTitle),
            style: Theme.of(context).textTheme.titleLarge?.copyWith(
                  color: AppColors.textPrimary,
                  fontWeight: FontWeight.w600,
                ),
          ),
        ),
        body: SafeArea(
          bottom: false,
          child: section.isEmpty
              ? Center(
                  child: AppEmptyState(message: context.l10n.shopEmpty),
                )
              : DesktopTileGrid(
                  itemCount: section.length,
                  maxCellWidth: isPhoneLandscape(context) ? 240 : 320,
                  maxContentWidth: 1100,
                  maxColumns: 3,
                  padding: EdgeInsets.fromLTRB(
                    isPhoneLandscape(context) ? 12 : 16,
                    8,
                    isPhoneLandscape(context) ? 12 : 16,
                    24,
                  ),
                  itemBuilder: (context, index) {
                    final item = section[index];
                    return _ShopItemCard(
                      item: item,
                      busy: _buyInFlight.contains(item.code),
                      onBuy: () => _buy(item),
                    );
                  },
                  mobileBuilder: (context) => Align(
                    alignment: Alignment.topCenter,
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(maxWidth: 520),
                      child: SnugBottomList(
                        children: [
                          for (final item in section)
                            _ShopItemCard(
                              item: item,
                              busy: _buyInFlight.contains(item.code),
                              onBuy: () => _buy(item),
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

class _ShopItemCard extends StatelessWidget {
  const _ShopItemCard({
    required this.item,
    required this.busy,
    required this.onBuy,
  });

  final ShopItem item;
  final bool busy;
  final VoidCallback onBuy;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return GamepadFocusBlock(
      radius: 16,
      onActivate: item.owned || busy ? null : onBuy,
      child: Builder(
        builder: (inner) {
          final hideFrame =
              GamepadFocusBlock.watchOf(inner)?.highlighted ?? false;
          return GradientCard(
            animate: false,
            borderOpacity: hideFrame ? 0 : 1,
            padding: const EdgeInsets.all(14),
            child: Row(
              children: [
                _preview(item),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        catalogTitle(item.code,
                            fallback: item.title, l10n: l10n),
                        style: TextStyle(
                          fontWeight: FontWeight.w700,
                          color: AppColors.textPrimary,
                        ),
                      ),
                      Builder(
                        builder: (context) {
                          final desc = catalogDescription(
                            item.code,
                            fallback: item.description,
                            l10n: l10n,
                          );
                          if (desc.isEmpty) return const SizedBox.shrink();
                          return Padding(
                            padding: const EdgeInsets.only(top: 4),
                            child: Text(
                              desc,
                              style: TextStyle(
                                fontSize: 12,
                                color: AppColors.textSecondary
                                    .withValues(alpha: 0.95),
                              ),
                            ),
                          );
                        },
                      ),
                      const SizedBox(height: 8),
                      BalanceDisplay(
                        bronze: item.priceBronze,
                        coinSize: 14,
                        fontSize: 13,
                        spacing: 6,
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 8),
                ShopBuySlot(
                  once: item.boughtOnce,
                  owned: item.owned,
                  busy: busy,
                  onBuy: onBuy,
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _preview(ShopItem item) {
    if (item.kind == 'frame') {
      final hex = (item.frameColor ?? '#B87333').replaceFirst('#', '');
      final color = Color(int.parse('FF$hex', radix: 16));
      return Container(
        width: 48,
        height: 48,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          border: Border.all(color: color, width: 3),
          color: AppColors.surfaceCard,
        ),
        child:
            Icon(Icons.person, color: color.withValues(alpha: 0.85), size: 22),
      );
    }
    if (item.kind == 'theme') {
      const palette = AppPalettes.neon;
      return Container(
        width: 48,
        height: 48,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: palette.buttonBorder, width: 1.6),
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [
              palette.surfaceUnified,
              palette.accentStart,
              palette.accentEnd,
            ],
          ),
        ),
      );
    }
    if (item.kind == 'stake_unlock') {
      final bronze = item.stakeBronze ?? 0;
      final coin = stakeCoinType(bronze);
      final amount =
          item.stakeGold ?? item.stakeSilver ?? formatStakeAmount(bronze);
      final frameColor = switch (coin) {
        CoinType.gold => CoinColors.gold,
        CoinType.silver => CoinColors.silver,
        CoinType.diamond => CoinColors.diamondBlue,
        CoinType.bronze => CoinColors.bronze,
      };
      final fillColor = switch (coin) {
        CoinType.gold => CoinColors.goldLight.withValues(alpha: 0.22),
        CoinType.silver => CoinColors.silverLight.withValues(alpha: 0.45),
        CoinType.diamond => CoinColors.diamondLight.withValues(alpha: 0.2),
        CoinType.bronze => CoinColors.bronzeLight.withValues(alpha: 0.22),
      };
      return Container(
        width: 48,
        height: 48,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: fillColor,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: frameColor, width: 1.6),
        ),
        child: Text(
          '$amount',
          maxLines: 1,
          softWrap: false,
          overflow: TextOverflow.ellipsis,
          style: TextStyle(
            fontWeight: FontWeight.w800,
            fontSize: amount.toString().length > 2 ? 14 : 16,
            color: AppColors.textPrimary,
          ),
        ),
      );
    }
    return const SizedBox(width: 48, height: 48);
  }
}
