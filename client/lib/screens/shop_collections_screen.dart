import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:multigames_client/auth/auth_provider.dart';
import 'package:multigames_client/core/offline_disk_cache.dart';
import 'package:multigames_client/core/gamepad/gamepad_action.dart';
import 'package:multigames_client/core/gamepad/gamepad_scope.dart';
import 'package:multigames_client/core/offline_mode_provider.dart';
import 'package:multigames_client/core/sfx.dart';
import 'package:multigames_client/season/season_models.dart';
import 'package:multigames_client/season/season_provider.dart';
import 'package:multigames_client/shop/animated_emoji_util.dart';
import 'package:multigames_client/shop/collection_condition.dart';
import 'package:multigames_client/shop/collection_widgets.dart';
import 'package:multigames_client/shop/pending_purchases.dart';
import 'package:multigames_client/shop/shop_buy_slot.dart';
import 'package:multigames_client/shop/shop_provider.dart';
import 'package:multigames_client/shop/shop_section_help.dart';
import 'package:multigames_client/shop/shop_repository.dart';
import 'package:multigames_client/ui/app_theme.dart';
import 'package:multigames_client/ui/responsive.dart';
import 'package:multigames_client/ui/widgets/app_snack_bar.dart';
import 'package:multigames_client/ui/widgets/app_empty_state.dart';
import 'package:multigames_client/ui/widgets/ui_kit.dart';
import 'package:multigames_client/ui/widgets/coin_icon.dart';
import 'package:multigames_client/ui/widgets/desktop_tile_grid.dart';
import 'package:multigames_client/ui/widgets/snug_bottom_list.dart';
import 'package:multigames_client/core/gamepad/gamepad_back_button.dart';
import 'package:multigames_client/core/gamepad/gamepad_confirm_dialog.dart';
import 'package:multigames_client/core/gamepad/gamepad_focus_block.dart';
import 'package:multigames_client/core/gamepad/gamepad_ui.dart';
import 'package:multigames_client/ui/widgets/swipe_back.dart';
import 'package:multigames_client/l10n/l10n.dart';
import 'package:multigames_client/l10n/catalog_l10n.dart';

/// Хаб коллекций — список групп (как «Эмоции» у смайликов).
class ShopCollectionsScreen extends ConsumerStatefulWidget {
  const ShopCollectionsScreen({super.key});

  @override
  ConsumerState<ShopCollectionsScreen> createState() =>
      _ShopCollectionsScreenState();
}

class _ShopCollectionsScreenState extends ConsumerState<ShopCollectionsScreen> {
  List<ShopItem> _items = const [];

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
      scheduleFocusFirstVisibleGamepadTargetIfPending();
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
      scheduleFocusFirstVisibleGamepadTargetIfPending();
    } catch (_) {}
  }

  @override
  Widget build(BuildContext context) {
    void goBack() => context.pop();
    // Слушаем каталог: после покупки в группе хаб остаётся в стеке и должен
    // сразу подхватить owned, а не держать устаревший _items.
    ref.listen<AsyncValue<List<ShopItem>>>(shopCatalogProvider, (prev, next) {
      final data = next.asData?.value;
      if (data != null && data.isNotEmpty && mounted) {
        setState(() => _items = data);
      }
    });
    final cached = ref.watch(shopCatalogProvider).valueOrNull;
    final items = (cached != null && cached.isNotEmpty) ? cached : _items;
    final collections = items
        .where(
            (e) => e.kind == 'collection' && !isRetiredCollectionItem(e.code))
        .toList();

    final bySet = <String, List<ShopItem>>{};
    for (final e in collections) {
      final s = (e.collectionSet ?? 'other').trim();
      bySet.putIfAbsent(s.isEmpty ? 'other' : s, () => []).add(e);
    }
    for (final list in bySet.values) {
      list.sort((a, b) => compareCollectionItemsByDaily(
            a.dailyBronze,
            b.dailyBronze,
            a.sortOrder,
            b.sortOrder,
          ));
    }

    final orderedSets = bySet.keys.toList()
      ..sort((a, b) => compareCollectionSetsByDaily(
            a,
            b,
            collectionSetBonusBronze,
          ));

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
            context.l10n.shopCollections,
            style: Theme.of(context).textTheme.titleLarge?.copyWith(
                  color: AppColors.textPrimary,
                  fontWeight: FontWeight.w600,
                ),
          ),
          actions: [
            ShopSectionHelpButton(
              title: context.l10n.shopCollections,
              body: context.l10n.shopCollectionsHelp,
              showConditionScale: true,
            ),
          ],
        ),
        body: SafeArea(
          bottom: false,
          child: orderedSets.isEmpty
              ? Center(
                  child: AppEmptyState(message: context.l10n.shopEmpty),
                )
              : DesktopTileGrid(
                  itemCount: orderedSets.length,
                  maxCellWidth: isPhoneLandscape(context) ? 240 : 320,
                  maxContentWidth: 1100,
                  maxColumns: 3,
                  padding: EdgeInsets.fromLTRB(
                    isPhoneLandscape(context) ? 12 : 16,
                    8,
                    isPhoneLandscape(context) ? 12 : 16,
                    24,
                  ),
                  itemBuilder: (context, index) => _buildCollectionSetTile(
                    context,
                    orderedSets[index],
                    bySet,
                  ),
                  mobileBuilder: (context) => Align(
                    alignment: Alignment.topCenter,
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(maxWidth: 520),
                      child: SnugBottomList(
                        children: [
                          for (final set in orderedSets)
                            _buildCollectionSetTile(context, set, bySet),
                        ],
                      ),
                    ),
                  ),
                ),
        ),
      ),
    );
  }

  Widget _buildCollectionSetTile(
    BuildContext context,
    String set,
    Map<String, List<ShopItem>> bySet,
  ) {
    final groupItems = bySet[set]!;
    final preview = groupItems.first;
    final setDaily = shopSetDaily(set, groupItems);
    final ownedCount = groupItems.where((e) => e.owned).length;
    Future<void> openSet() async {
      await context.push('/shop/collections/$set');
      if (!mounted) return;
      ref.invalidate(shopCatalogProvider);
      await _reloadSilent();
    }

    return GamepadFocusBlock(
      radius: 16,
      onActivate: () => unawaited(openSet()),
      child: AppMagnifySurface(
        fillColor: AppColors.surfaceCard,
        child: Material(
          color: AppColors.surfaceCard,
          borderRadius: BorderRadius.circular(16),
          child: InkWell(
            canRequestFocus: false,
            borderRadius: BorderRadius.circular(16),
            onTap: () => unawaited(openSet()),
            child: Builder(
            builder: (inner) {
              return Container(
                padding: const EdgeInsets.fromLTRB(14, 14, 12, 14),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(
                    color: GamepadFocusBlock.frameColor(
                      inner,
                      Colors.black.withValues(alpha: 0.06),
                    ),
                  ),
                ),
                child: Row(
                  children: [
                    set == 'seasonal'
                        ? Icon(
                            Icons.ac_unit_rounded,
                            size: 40,
                            color: AppColors.accentStart,
                          )
                        : ShopAnimatedEmoji(
                            animatedName: preview.animatedName ?? 'sparkles',
                            size: 40,
                            fallback: preview.emoji,
                          ),
                    const SizedBox(width: 14),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            collectionSetTitle(set),
                            style: TextStyle(
                              fontWeight: FontWeight.w700,
                              fontSize: 16,
                              color: AppColors.textPrimary,
                            ),
                          ),
                          const SizedBox(height: 2),
                          Wrap(
                            crossAxisAlignment: WrapCrossAlignment.center,
                            spacing: 4,
                            children: [
                              Text(
                                context.l10n.shopSetProgress(
                                  ownedCount,
                                  groupItems.length,
                                ),
                                style: TextStyle(
                                  fontSize: 12,
                                  color: AppColors.textSecondary,
                                ),
                              ),
                              if (setDaily > 0) ...[
                                Text(
                                  '·',
                                  style: TextStyle(
                                    fontSize: 12,
                                    color: AppColors.textSecondary
                                        .withValues(alpha: 0.8),
                                  ),
                                ),
                                BalanceDisplay(
                                  bronze: setDaily,
                                  prefix: ownedCount >= groupItems.length
                                      ? '+'
                                      : null,
                                  perDay: true,
                                  coinSize: 14,
                                  fontSize: 12,
                                  spacing: 4,
                                  fontWeight: FontWeight.w600,
                                  color: AppColors.textSecondary,
                                  opacity: ownedCount >= groupItems.length
                                      ? 1
                                      : 0.35,
                                ),
                              ],
                            ],
                          ),
                        ],
                      ),
                    ),
                    ShopSectionHelpButton(
                      title: collectionSetTitle(set),
                      body: context.l10n.shopCollectionsHelp,
                      showConditionScale: true,
                    ),
                    Icon(
                      Icons.chevron_right_rounded,
                      color: AppColors.textSecondary,
                    ),
                  ],
                ),
              );
            },
          ),
        ),
        ),
      ),
    );
  }
}

/// Предметы одной группы коллекций.
class ShopCollectionGroupScreen extends ConsumerStatefulWidget {
  const ShopCollectionGroupScreen({super.key, required this.set});

  final String set;

  @override
  ConsumerState<ShopCollectionGroupScreen> createState() =>
      _ShopCollectionGroupScreenState();
}

class _ShopCollectionGroupScreenState
    extends ConsumerState<ShopCollectionGroupScreen> {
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
      scheduleFocusFirstVisibleGamepadTargetIfPending();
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
      scheduleFocusFirstVisibleGamepadTargetIfPending();
    } catch (_) {}
  }

  Future<void> _joinCatalog() async {
    try {
      final fresh = await ref.read(shopCatalogProvider.future);
      if (!mounted) return;
      setState(() => _items = fresh);
    } catch (_) {}
  }

  SeasonSlot? _slotFor(ShopItem item) {
    final season = ref.read(seasonStateProvider).valueOrNull;
    if (season == null) return null;
    for (final slot in season.slots) {
      if (slot.code == item.code) return slot;
    }
    return season.slotForMonth(
      (item.payload['month'] as num?)?.toInt() ?? 0,
    );
  }

  Future<bool> _seasonAction(ShopItem item) async {
    if (_buyInFlight.contains(item.code) || item.owned) return false;
    final l10n = context.l10n;
    if (ref.read(isOfflineProvider)) {
      showAppSnackBar(
        context,
        message: l10n.seasonNeedOnline,
        kind: AppSnackKind.info,
      );
      return false;
    }
    final slot = _slotFor(item);
    if (slot == null || (!slot.canClaimWins && !slot.canBuy)) {
      showAppSnackBar(
        context,
        message: l10n.seasonRewardLocked,
        kind: AppSnackKind.info,
      );
      return false;
    }
    if (slot.canBuy) {
      final ok = await showGamepadConfirmDialog(
        context: context,
        title: l10n.seasonBuyTitle,
        message:
            '${catalogTitle(item.code, fallback: item.title, l10n: l10n)}\n\n'
            '${l10n.seasonBuyConfirm(formatRewardBronze(slot.priceBronze))}',
        confirmLabel: l10n.shopBuy,
      );
      if (!ok || !mounted) return false;
    }
    _buyInFlight.add(item.code);
    setState(() {});
    try {
      if (slot.canClaimWins) {
        await ref.read(seasonRepositoryProvider).claimReward(
              year: slot.year,
              month: slot.month,
            );
      } else {
        final balance = await ref.read(seasonRepositoryProvider).buyReward(
              year: slot.year,
              month: slot.month,
            );
        await ref.read(authStateProvider.notifier).applyBalance(balance);
      }
      playSfx(SfxId.coins);
      if (!mounted) return false;
      setState(() {
        _items = [
          for (final it in _items)
            if (it.code == item.code) it.copyWith(owned: true) else it,
        ];
      });
      ref.invalidate(seasonStateProvider);
      ref.invalidate(collectionIncomeProvider);
      ref.invalidate(shopCatalogProvider);
      unawaited(_joinCatalog());
      return true;
    } catch (e) {
      if (!mounted) return false;
      showAppSnackBar(
        context,
        message: e.toString().replaceFirst(RegExp(r'^[^:]+:\s*'), ''),
        kind: AppSnackKind.error,
      );
      return false;
    } finally {
      _buyInFlight.remove(item.code);
      if (mounted) setState(() {});
    }
  }

  Future<bool> _buy(
    ShopItem item, {
    bool confirm = true,
    bool announceOwned = true,
  }) async {
    if (isSeasonalCollectionItem(item.code) || widget.set == 'seasonal') {
      return _seasonAction(item);
    }
    if (_buyInFlight.contains(item.code) || item.owned) return false;
    final l10n = context.l10n;
    if (confirm) {
      final ok = await showGamepadConfirmDialog(
        context: context,
        title: l10n.shopBuyCollectionTitle,
        message:
            '${catalogTitle(item.code, fallback: item.title, l10n: l10n)}\n\n'
            '${l10n.shopPrice(formatRewardBronze(item.priceBronze))}\n'
            '${l10n.shopDailyIncome('+${formatRewardBronzePerDay(item.dailyBronze)}')}\n'
            '${l10n.shopBuyOnce}',
        confirmLabel: l10n.shopBuy,
      );
      if (!ok || !mounted) return false;
    }

    _buyInFlight.add(item.code);
    setState(() {});
    var bought = false;
    var wasOffline = false;
    try {
      wasOffline = ref.read(isOfflineProvider);
      await ref.read(pendingPurchasesProvider.notifier).buyOrQueue(item.code);
      if (!mounted) return false;
      // «Есть» только после ответа. Раньше галочка ставилась сразу, а монеты
      // ждали запрос — при обрыве коллекция числилась купленной без списания.
      setState(() {
        _items = [
          for (final it in _items)
            if (it.code == item.code) it.copyWith(owned: true) else it,
        ];
      });
      bought = true;
    } catch (e) {
      if (!mounted) return false;
      showAppSnackBar(
        context,
        message: e.toString().replaceFirst(RegExp(r'^[^:]+:\s*'), ''),
        kind: AppSnackKind.error,
      );
      return false;
    } finally {
      // «…» снимается до диалога: иначе кнопка висит, пока окно не закроют.
      _buyInFlight.remove(item.code);
      if (mounted) setState(() {});
    }
    if (!bought || !mounted) return false;
    if (!wasOffline) {
      ref.invalidate(collectionIncomeProvider);
      unawaited(_joinCatalog());
    }
    if (wasOffline) {
      showAppSnackBar(
        context,
        message: context.l10n.shopPurchaseQueued,
        kind: AppSnackKind.success,
      );
    } else if (announceOwned) {
      await showGamepadOwnedDialog(
        context: context,
        message:
            catalogTitle(item.code, fallback: item.title, l10n: context.l10n),
      );
    }
    return true;
  }

  @override
  Widget build(BuildContext context) {
    void goBack() => context.pop();
    final cached = ref.watch(shopCatalogProvider).valueOrNull;
    if (widget.set == 'seasonal') {
      ref.watch(seasonStateProvider);
    }
    final items = _items.isNotEmpty ? _items : (cached ?? const <ShopItem>[]);
    final groupItems = items
        .where((e) =>
            e.kind == 'collection' &&
            (e.collectionSet ?? 'other') == widget.set)
        .toList()
      ..sort((a, b) => compareCollectionItemsByDaily(
            a.dailyBronze,
            b.dailyBronze,
            a.sortOrder,
            b.sortOrder,
          ));

    final setDaily = shopSetDaily(widget.set, groupItems);
    final ownedCount = groupItems.where((e) => e.owned).length;
    final complete = ownedCount == groupItems.length && groupItems.isNotEmpty;

    return SwipeBackScope(
      onBack: goBack,
      child: GamepadScope(
        onAction: (action) {
          if (action.isDirection || action.isScroll) {
            handleGamepadUiAction(context, action);
            return true;
          }
          return false;
        },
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
              collectionSetTitle(widget.set),
              style: Theme.of(context).textTheme.titleLarge?.copyWith(
                    color: AppColors.textPrimary,
                    fontWeight: FontWeight.w600,
                  ),
            ),
            actions: [
              ShopSectionHelpButton(
                title: collectionSetTitle(widget.set),
                body: context.l10n.shopCollectionsHelp,
                showConditionScale: true,
              ),
            ],
          ),
          body: SafeArea(
            bottom: false,
            child: groupItems.isEmpty
                ? Center(
                    child: AppEmptyState(message: context.l10n.shopEmpty),
                  )
                : _buildCollectionGroupBody(
                    groupItems: groupItems,
                    complete: complete,
                    ownedCount: ownedCount,
                    setDaily: setDaily,
                  ),
          ),
        ),
      ),
    );
  }

  Widget _collectionProgressHeader({
    required bool complete,
    required int ownedCount,
    required int total,
    required int setDaily,
  }) {
    final l10n = context.l10n;
    return Row(
      children: [
        Flexible(
          child: Text(
            complete
                ? l10n.shopSetComplete
                : l10n.shopSetProgress(ownedCount, total),
            style: TextStyle(
              fontSize: 12,
              color: AppColors.textSecondary,
            ),
          ),
        ),
        if (setDaily > 0) ...[
          const SizedBox(width: 8),
          BalanceDisplay(
            bronze: setDaily,
            prefix: complete ? '+' : null,
            perDay: true,
            coinSize: 14,
            fontSize: 12,
            spacing: 4,
            fontWeight: FontWeight.w700,
            color: AppColors.textPrimary,
            opacity: complete ? 1 : 0.32,
          ),
        ],
      ],
    );
  }

  Widget _collectionShopCardFor(ShopItem item) {
    final slot = widget.set == 'seasonal' ? _slotFor(item) : null;
    final buyLabel = slot == null
        ? context.l10n.shopBuy
        : (slot.canClaimWins
            ? context.l10n.seasonClaimForWins
            : (slot.canBuy
                ? (slot.pastPrice
                    ? context.l10n.seasonBuyPast
                    : context.l10n.seasonBuyGold)
                : null));
    return _CollectionShopCard(
      item: item,
      busy: _buyInFlight.contains(item.code),
      onBuy: () => _buy(item),
      seasonSlot: slot,
      buyLabel: buyLabel,
      onPreview: () => showCollectionFullscreen(
        context,
        title:
            catalogTitle(item.code, fallback: item.title, l10n: context.l10n),
        animatedName: item.animatedName ?? 'sparkles',
        fallback: item.emoji,
        subtitle: collectionItemSubtitle(
          shopCollectionDaily(item),
          code: item.code,
        ),
        condition: item.owned ? null : CollectionCondition.fresh,
        acquiredAt:
            item.owned ? parseCollectionAcquiredAt(item.acquiredAt) : null,
        conditionShift: item.conditionShift,
        vintageAt: parseCollectionAcquiredAt(item.vintageAt),
        onBuy: item.owned
            ? null
            : () async {
                final bought =
                    await _buy(item, confirm: true, announceOwned: false);
                if (!bought || !mounted) return;
                Navigator.of(context).pop();
                if (!mounted) return;
                await showGamepadOwnedDialog(
                  context: context,
                  message: catalogTitle(item.code,
                      fallback: item.title, l10n: context.l10n),
                );
              },
        buyLabel: buyLabel,
      ),
    );
  }

  Widget _buildCollectionGroupBody({
    required List<ShopItem> groupItems,
    required bool complete,
    required int ownedCount,
    required int setDaily,
  }) {
    final progress = _collectionProgressHeader(
      complete: complete,
      ownedCount: ownedCount,
      total: groupItems.length,
      setDaily: setDaily,
    );

    if (!useDesktopTiles(context)) {
      return SnugBottomList(
        children: [
          progress,
          for (final item in groupItems) _collectionShopCardFor(item),
        ],
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
          child: DesktopContentFrame(
            maxWidth: 1080,
            child: progress,
          ),
        ),
        Expanded(
          child: DesktopTileGrid(
            itemCount: groupItems.length,
            maxCellWidth: 340,
            maxContentWidth: 1080,
            itemBuilder: (context, index) =>
                _collectionShopCardFor(groupItems[index]),
            mobileBuilder: (_) => const SizedBox.shrink(),
          ),
        ),
      ],
    );
  }
}

class _CollectionShopCard extends StatelessWidget {
  const _CollectionShopCard({
    required this.item,
    required this.busy,
    required this.onBuy,
    required this.onPreview,
    this.seasonSlot,
    this.buyLabel,
  });

  final ShopItem item;
  final bool busy;
  final VoidCallback onBuy;
  final VoidCallback onPreview;
  final SeasonSlot? seasonSlot;
  final String? buyLabel;

  @override
  Widget build(BuildContext context) {
    return GamepadFocusBlock(
      radius: 18,
      onActivate: onPreview,
      child: AppMagnifySurface(
        fillColor: AppColors.surfaceCard,
        child: Builder(
          builder: (inner) {
            return Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: AppColors.surfaceCard,
                borderRadius: BorderRadius.circular(18),
                border: Border.all(
                  color: GamepadFocusBlock.frameColor(
                    inner,
                    Colors.black.withValues(alpha: 0.06),
                  ),
                ),
              ),
              child: Material(
                color: Colors.transparent,
                child: InkWell(
                canRequestFocus: false,
                onTap: onPreview,
                borderRadius: BorderRadius.circular(18),
                child: Row(
                  children: [
                    ShopAnimatedEmoji(
                      animatedName: item.animatedName ?? 'sparkles',
                      size: 52,
                      fallback: item.emoji,
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            catalogTitle(item.code,
                                fallback: item.title, l10n: context.l10n),
                            style: TextStyle(
                              fontWeight: FontWeight.w700,
                              color: AppColors.textPrimary,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            collectionItemSubtitle(
                              shopCollectionDaily(item),
                              code: item.code,
                            ),
                            style: TextStyle(
                              fontSize: 12,
                              color: AppColors.textSecondary,
                            ),
                          ),
                          if (seasonSlot != null) ...[
                            const SizedBox(height: 4),
                            Text(
                              context.l10n.seasonWinsProgress(
                                seasonSlot!.wins,
                                seasonSlot!.targetWins,
                              ),
                              style: TextStyle(
                                fontSize: 12,
                                color: AppColors.textSecondary,
                              ),
                            ),
                            if (!item.owned &&
                                !seasonSlot!.canBuy &&
                                !seasonSlot!.canClaimWins) ...[
                              const SizedBox(height: 4),
                              Text(
                                context.l10n.seasonRewardLocked,
                                maxLines: 2,
                                overflow: TextOverflow.ellipsis,
                                style: TextStyle(
                                  fontSize: 12,
                                  color: AppColors.textSecondary,
                                ),
                              ),
                            ],
                          ],
                          const SizedBox(height: 8),
                          if (seasonSlot == null ||
                              (!item.owned && seasonSlot!.canBuy))
                            BalanceDisplay(
                              bronze:
                                  seasonSlot?.priceBronze ?? item.priceBronze,
                              coinSize: 14,
                              fontSize: 13,
                              spacing: 6,
                            ),
                        ],
                      ),
                    ),
                    if (item.owned ||
                        seasonSlot == null ||
                        seasonSlot!.canBuy ||
                        seasonSlot!.canClaimWins)
                      ShopBuySlot(
                        once: item.boughtOnce,
                        owned: item.owned,
                        busy: busy,
                        onBuy: onBuy,
                        buyLabel: buyLabel,
                      ),
                  ],
                ),
              ),
            ),
            );
          },
        ),
      ),
    );
  }
}
