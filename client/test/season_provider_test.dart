import 'package:flutter_test/flutter_test.dart';
import 'package:multigames_client/season/season_models.dart';
import 'package:multigames_client/season/season_provider.dart';

SeasonState _wins(int wins) {
  final base = SeasonState.localFallback(DateTime.utc(2026, 12, 24));
  return SeasonState(
    year: base.year,
    month: base.month,
    season: base.season,
    stage: base.stage,
    stageCount: base.stageCount,
    startsAt: base.startsAt,
    endsAt: base.endsAt,
    wins: wins,
    targetWins: base.targetWins,
    ownedCount: base.ownedCount,
    ownedTotal: base.ownedTotal,
    rewardOwned: base.rewardOwned,
    canClaimReward: wins >= base.targetWins,
    topUpPriceBronze: base.topUpPriceBronze,
    basePriceBronze: base.basePriceBronze,
    pastPriceBronze: base.pastPriceBronze,
    launchedAt: base.launchedAt,
    milestones: base.milestones,
    slots: base.slots,
    unclaimedPast: base.unclaimedPast,
    unclaimedCount: base.unclaimedCount,
  );
}

void main() {
  test('онлайн-сбой без кеша не отдаёт нулевой прогресс', () async {
    expect(
      () => loadSeasonProgress(
        userId: 'u1',
        offline: false,
        fetch: () async => throw Exception('network'),
        loadCache: (_) async => null,
        saveCache: (_, __) async {},
      ),
      throwsException,
    );
  });

  test('онлайн-сбой берёт прошлый кеш, а не ноль побед', () async {
    final cached = _wins(7);
    final state = await loadSeasonProgress(
      userId: 'u1',
      offline: false,
      fetch: () async => throw Exception('network'),
      loadCache: (_) async => cached,
      saveCache: (_, __) async {},
    );
    expect(state.wins, 7);
  });

  test('офлайн-кеш прошлого месяца показывает текущий сезон и даты', () async {
    final cached = SeasonState.localFallback(DateTime.utc(2026, 11, 20));
    final state = await loadSeasonProgress(
      userId: 'u1',
      offline: true,
      fetch: () async => throw Exception('offline'),
      loadCache: (_) async => cached,
      saveCache: (_, __) async {},
    );
    final now = DateTime.now().toUtc();
    expect(cached.month, 11);
    expect(state.month, now.month);
    expect(state.year, now.year);
    expect(state.wins, 0);
  });

  test('успешный ответ пишется в кеш', () async {
    SeasonState? saved;
    final fresh = _wins(4);
    final state = await loadSeasonProgress(
      userId: 'u1',
      offline: false,
      fetch: () async => fresh,
      loadCache: (_) async => null,
      saveCache: (_, value) async => saved = value,
    );
    expect(state.wins, 4);
    expect(saved?.wins, 4);
  });
}
