import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:multigames_client/auth/auth_provider.dart';
import 'package:multigames_client/core/gamepad/gamepad_action.dart';
import 'package:multigames_client/core/gamepad/gamepad_back_button.dart';
import 'package:multigames_client/core/gamepad/gamepad_confirm_dialog.dart';
import 'package:multigames_client/core/gamepad/gamepad_focus_block.dart';
import 'package:multigames_client/core/gamepad/gamepad_scope.dart';
import 'package:multigames_client/core/gamepad/gamepad_scroll_pager.dart';
import 'package:multigames_client/core/gamepad/gamepad_ui.dart';
import 'package:multigames_client/core/offline_mode_provider.dart';
import 'package:multigames_client/core/sfx.dart';
import 'package:multigames_client/core/ui_feedback.dart';
import 'package:multigames_client/l10n/l10n.dart';
import 'package:multigames_client/season/season_calendar.dart';
import 'package:multigames_client/season/season_models.dart';
import 'package:multigames_client/season/season_provider.dart';
import 'package:multigames_client/shop/shop_provider.dart';
import 'package:multigames_client/ui/app_theme.dart';
import 'package:multigames_client/ui/responsive.dart';
import 'package:multigames_client/ui/widgets/coin_icon.dart';
import 'package:multigames_client/ui/widgets/swipe_back.dart';
import 'package:multigames_client/ui/widgets/ui_kit.dart';

class SeasonScreen extends ConsumerStatefulWidget {
  const SeasonScreen({super.key});

  @override
  ConsumerState<SeasonScreen> createState() => _SeasonScreenState();
}

class _SeasonScreenState extends ConsumerState<SeasonScreen> {
  bool _busy = false;

  /// Последний успешный статус: после invalidate не мигаем нулевыми победами.
  SeasonState? _held;

  String _seasonName(AppLocalizations l10n, String id) {
    switch (id) {
      case 'winter':
        return l10n.seasonWinter;
      case 'spring':
        return l10n.seasonSpring;
      case 'summer':
        return l10n.seasonSummer;
      default:
        return l10n.seasonAutumn;
    }
  }

  String _monthName(AppLocalizations l10n, int month) {
    switch (month) {
      case 1:
        return l10n.seasonMonthJanuary;
      case 2:
        return l10n.seasonMonthFebruary;
      case 3:
        return l10n.seasonMonthMarch;
      case 4:
        return l10n.seasonMonthApril;
      case 5:
        return l10n.seasonMonthMay;
      case 6:
        return l10n.seasonMonthJune;
      case 7:
        return l10n.seasonMonthJuly;
      case 8:
        return l10n.seasonMonthAugust;
      case 9:
        return l10n.seasonMonthSeptember;
      case 10:
        return l10n.seasonMonthOctober;
      case 11:
        return l10n.seasonMonthNovember;
      default:
        return l10n.seasonMonthDecember;
    }
  }

  String _countdown(AppLocalizations l10n, String endsAt) {
    final end = DateTime.tryParse(endsAt)?.toUtc();
    if (end == null) return '';
    var left = end.difference(SeasonCalendar.utcNow());
    if (left.isNegative) left = Duration.zero;
    return l10n.seasonCountdown(left.inDays, left.inHours % 24);
  }

  Future<bool> _ensureOnline() async {
    if (!ref.read(isOfflineProvider)) return true;
    if (!mounted) return false;
    showAppSnackBar(
      context,
      message: context.l10n.seasonNeedOnline,
      kind: AppSnackKind.info,
    );
    return false;
  }

  Future<void> _refreshAfterAction() async {
    ref.invalidate(seasonStateProvider);
    ref.invalidate(shopCatalogProvider);
    ref.invalidate(inventoryListProvider);
    ref.invalidate(collectionIncomeProvider);
    try {
      await ref.read(authStateProvider.notifier).refresh();
    } catch (_) {}
  }

  Future<void> _claimMilestone(SeasonState state, int wins) async {
    if (_busy) return;
    if (!await _ensureOnline()) return;
    setState(() => _busy = true);
    try {
      await ref.read(seasonRepositoryProvider).claimMilestone(
            year: state.year,
            month: state.month,
            wins: wins,
          );
      playSfx(SfxId.coins);
      await _refreshAfterAction();
    } catch (e) {
      if (!mounted) return;
      showAppSnackBar(
        context,
        message: e.toString(),
        kind: AppSnackKind.error,
      );
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _claimPast(SeasonUnclaimed item) async {
    if (_busy) return;
    if (!await _ensureOnline()) return;
    setState(() => _busy = true);
    try {
      await ref.read(seasonRepositoryProvider).claimMilestone(
            year: item.year,
            month: item.month,
            wins: item.wins,
          );
      playSfx(SfxId.coins);
      await _refreshAfterAction();
    } catch (e) {
      if (!mounted) return;
      showAppSnackBar(
        context,
        message: e.toString(),
        kind: AppSnackKind.error,
      );
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _claimReward(SeasonState state) async {
    if (_busy) return;
    if (!await _ensureOnline()) return;
    setState(() => _busy = true);
    try {
      await ref.read(seasonRepositoryProvider).claimReward(
            year: state.year,
            month: state.month,
          );
      UiFeedback.win();
      await _refreshAfterAction();
    } catch (e) {
      if (!mounted) return;
      showAppSnackBar(
        context,
        message: e.toString(),
        kind: AppSnackKind.error,
      );
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _buyReward(SeasonState state) async {
    if (_busy) return;
    if (!await _ensureOnline()) return;
    if (!mounted) return;
    final l10n = context.l10n;
    final ok = await showGamepadConfirmDialog(
      context: context,
      title: l10n.seasonBuyTitle,
      message:
          l10n.seasonBuyConfirm(formatRewardBronze(state.topUpPriceBronze)),
      confirmLabel: l10n.shopBuy,
    );
    if (!ok || !mounted) return;
    setState(() => _busy = true);
    try {
      final balance = await ref.read(seasonRepositoryProvider).buyReward(
            year: state.year,
            month: state.month,
          );
      await ref.read(authStateProvider.notifier).applyBalance(balance);
      playSfx(SfxId.coins);
      await _refreshAfterAction();
    } catch (e) {
      if (!mounted) return;
      showAppSnackBar(
        context,
        message: e.toString(),
        kind: AppSnackKind.error,
      );
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final async = ref.watch(seasonStateProvider);
    final fresh = async.valueOrNull;
    if (fresh != null) _held = fresh;
    final state = fresh ?? _held;
    final narrow = isNarrow(context);
    void goBack() => context.pop();

    return SwipeBackScope(
      onBack: goBack,
      child: GamepadScope(
        onAction: (action) {
          if (action == GamepadAction.cancel) {
            goBack();
            return true;
          }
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
              tooltip: l10n.commonBack,
            ),
            title: Text(l10n.seasonScreenTitle),
          ),
          body: SafeArea(
            child: state == null
                ? (async.hasError
                    ? Center(
                        child: Padding(
                          padding: const EdgeInsets.all(16),
                          child: Text(
                            l10n.seasonLoadFailed,
                            style: TextStyle(color: AppColors.textSecondary),
                            textAlign: TextAlign.center,
                          ),
                        ),
                      )
                    : const Center(child: CircularProgressIndicator()))
                : GamepadScrollPager(
                    builder: (context, controller) {
                      return ListView(
                        controller: controller,
                        padding: EdgeInsets.fromLTRB(
                          narrow ? 16 : 24,
                          8,
                          narrow ? 16 : 24,
                          24,
                        ),
                        children: [
                          Align(
                            alignment: Alignment.topCenter,
                            child: ConstrainedBox(
                              constraints: BoxConstraints(
                                maxWidth: isWide(context) ? 640 : 520,
                              ),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.stretch,
                                children: [
                                  ContentCard(
                                    title: l10n.seasonStageLabel(
                                      _seasonName(l10n, state.season),
                                      state.stage,
                                      _monthName(l10n, state.month),
                                    ),
                                    subtitle: l10n.seasonDates(
                                      _shortDate(state.startsAt),
                                      _shortDate(state.endsAt, end: true),
                                    ),
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          _countdown(l10n, state.endsAt),
                                          style: TextStyle(
                                            color: AppColors.textSecondary,
                                          ),
                                        ),
                                        const SizedBox(height: 12),
                                        Text(
                                          l10n.seasonWinsProgress(
                                            state.wins,
                                            state.targetWins,
                                          ),
                                          style: TextStyle(
                                            fontWeight: FontWeight.w700,
                                            color: AppColors.textPrimary,
                                          ),
                                        ),
                                        const SizedBox(height: 8),
                                        LinearProgressIndicator(
                                          value: state.targetWins == 0
                                              ? 0
                                              : (state.wins / state.targetWins)
                                                  .clamp(0, 1),
                                        ),
                                      ],
                                    ),
                                  ),
                                  const SizedBox(height: 12),
                                  for (final m in state.milestones) ...[
                                    ContentCard(
                                      title: l10n.seasonMilestoneTitle(m.wins),
                                      subtitle:
                                          formatRewardBronze(m.rewardBronze),
                                      trailing: [
                                        if (m.claimed)
                                          Text(l10n.seasonClaimed)
                                        else
                                          FramedButton(
                                            label: l10n.seasonClaimMilestone,
                                            onPressed: (!_busy && m.reached)
                                                ? () => unawaited(
                                                      _claimMilestone(
                                                          state, m.wins),
                                                    )
                                                : null,
                                          ),
                                      ],
                                      child: const SizedBox.shrink(),
                                    ),
                                    const SizedBox(height: 8),
                                  ],
                                  ContentCard(
                                    title: l10n.seasonMainReward,
                                    subtitle: state.rewardOwned
                                        ? l10n.seasonOwned
                                        : l10n.seasonWinsProgress(
                                            state.wins,
                                            state.targetWins,
                                          ),
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.stretch,
                                      children: [
                                        if (state.canClaimReward)
                                          FramedButton(
                                            label: l10n.seasonClaimForWins,
                                            expanded: true,
                                            onPressed: _busy
                                                ? null
                                                : () => unawaited(
                                                    _claimReward(state)),
                                          )
                                        else if (!state.rewardOwned)
                                          FramedButton(
                                            label: state.wins > 0
                                                ? l10n.seasonTopUpGold
                                                : l10n.seasonBuyGold,
                                            expanded: true,
                                            onPressed: _busy
                                                ? null
                                                : () => unawaited(
                                                    _buyReward(state)),
                                          ),
                                        if (!state.rewardOwned &&
                                            !state.canClaimReward) ...[
                                          const SizedBox(height: 8),
                                          BalanceDisplay(
                                            bronze: state.topUpPriceBronze,
                                            coinSize: 16,
                                            fontSize: 14,
                                          ),
                                        ],
                                      ],
                                    ),
                                  ),
                                  if (state.unclaimedPast.isNotEmpty) ...[
                                    const SizedBox(height: 16),
                                    Text(
                                      l10n.seasonUnclaimedPast,
                                      style: TextStyle(
                                        fontWeight: FontWeight.w700,
                                        color: AppColors.textPrimary,
                                      ),
                                    ),
                                    const SizedBox(height: 8),
                                    for (final item in state.unclaimedPast) ...[
                                      GamepadFocusBlock(
                                        radius: 16,
                                        onActivate: () =>
                                            unawaited(_claimPast(item)),
                                        child: ContentCard(
                                          title: l10n.seasonStageLabel(
                                            _seasonName(
                                              l10n,
                                              SeasonCalendar.seasonIdForMonth(
                                                item.month,
                                              ),
                                            ),
                                            SeasonCalendar.stageForMonth(
                                                item.month),
                                            _monthName(l10n, item.month),
                                          ),
                                          subtitle: formatRewardBronze(
                                              item.rewardBronze),
                                          onTap: () =>
                                              unawaited(_claimPast(item)),
                                          child: FramedButton(
                                            label: l10n.seasonClaimMilestone,
                                            onPressed: _busy
                                                ? null
                                                : () =>
                                                    unawaited(_claimPast(item)),
                                          ),
                                        ),
                                      ),
                                      const SizedBox(height: 8),
                                    ],
                                  ],
                                  const SizedBox(height: 12),
                                  FramedButton(
                                    label: l10n.collectionSetSeasonal,
                                    expanded: true,
                                    onPressed: () => context.push(
                                      '/shop/collections/seasonal',
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ],
                      );
                    },
                  ),
          ),
        ),
      ),
    );
  }

  String _shortDate(String raw, {bool end = false}) {
    final dt = DateTime.tryParse(raw)?.toUtc();
    if (dt == null) return raw;
    // ends_at — 1-е число следующего месяца UTC; на экране последний день этапа.
    final show = end ? dt.subtract(const Duration(days: 1)) : dt;
    return '${show.day.toString().padLeft(2, '0')}.${show.month.toString().padLeft(2, '0')}.${show.year}';
  }
}
