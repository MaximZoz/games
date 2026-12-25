class SeasonMilestone {
  const SeasonMilestone({
    required this.wins,
    required this.rewardBronze,
    required this.reached,
    required this.claimed,
  });

  final int wins;
  final int rewardBronze;
  final bool reached;
  final bool claimed;

  factory SeasonMilestone.fromJson(Map<String, dynamic> json) {
    return SeasonMilestone(
      wins: (json['wins'] as num?)?.toInt() ?? 0,
      rewardBronze: (json['reward_bronze'] as num?)?.toInt() ?? 0,
      reached: json['reached'] == true,
      claimed: json['claimed'] == true,
    );
  }

  Map<String, dynamic> toJson() => {
        'wins': wins,
        'reward_bronze': rewardBronze,
        'reached': reached,
        'claimed': claimed,
      };
}

class SeasonSlot {
  const SeasonSlot({
    required this.year,
    required this.month,
    required this.season,
    required this.stage,
    required this.code,
    required this.owned,
    required this.wins,
    required this.targetWins,
    required this.opened,
    required this.current,
    required this.canClaimWins,
    required this.canBuy,
    required this.priceBronze,
    required this.pastPrice,
  });

  final int year;
  final int month;
  final String season;
  final int stage;
  final String code;
  final bool owned;
  final int wins;
  final int targetWins;
  final bool opened;
  final bool current;
  final bool canClaimWins;
  final bool canBuy;
  final int priceBronze;
  final bool pastPrice;

  factory SeasonSlot.fromJson(Map<String, dynamic> json) {
    return SeasonSlot(
      year: (json['year'] as num?)?.toInt() ?? 0,
      month: (json['month'] as num?)?.toInt() ?? 0,
      season: json['season'] as String? ?? '',
      stage: (json['stage'] as num?)?.toInt() ?? 0,
      code: json['code'] as String? ?? '',
      owned: json['owned'] == true,
      wins: (json['wins'] as num?)?.toInt() ?? 0,
      targetWins: (json['target_wins'] as num?)?.toInt() ?? 18,
      opened: json['opened'] == true,
      current: json['current'] == true,
      canClaimWins: json['can_claim_wins'] == true,
      canBuy: json['can_buy'] == true,
      priceBronze: (json['price_bronze'] as num?)?.toInt() ?? 0,
      pastPrice: json['past_price'] == true,
    );
  }

  Map<String, dynamic> toJson() => {
        'year': year,
        'month': month,
        'season': season,
        'stage': stage,
        'code': code,
        'owned': owned,
        'wins': wins,
        'target_wins': targetWins,
        'opened': opened,
        'current': current,
        'can_claim_wins': canClaimWins,
        'can_buy': canBuy,
        'price_bronze': priceBronze,
        'past_price': pastPrice,
      };
}

class SeasonUnclaimed {
  const SeasonUnclaimed({
    required this.year,
    required this.month,
    required this.wins,
    required this.rewardBronze,
  });

  final int year;
  final int month;
  final int wins;
  final int rewardBronze;

  factory SeasonUnclaimed.fromJson(Map<String, dynamic> json) {
    return SeasonUnclaimed(
      year: (json['year'] as num?)?.toInt() ?? 0,
      month: (json['month'] as num?)?.toInt() ?? 0,
      wins: (json['wins'] as num?)?.toInt() ?? 0,
      rewardBronze: (json['reward_bronze'] as num?)?.toInt() ?? 0,
    );
  }

  Map<String, dynamic> toJson() => {
        'year': year,
        'month': month,
        'wins': wins,
        'reward_bronze': rewardBronze,
      };
}

class SeasonState {
  const SeasonState({
    required this.year,
    required this.month,
    required this.season,
    required this.stage,
    required this.stageCount,
    required this.startsAt,
    required this.endsAt,
    required this.wins,
    required this.targetWins,
    required this.ownedCount,
    required this.ownedTotal,
    required this.rewardOwned,
    required this.canClaimReward,
    required this.topUpPriceBronze,
    required this.basePriceBronze,
    required this.pastPriceBronze,
    required this.launchedAt,
    required this.milestones,
    required this.slots,
    required this.unclaimedPast,
    required this.unclaimedCount,
  });

  final int year;
  final int month;
  final String season;
  final int stage;
  final int stageCount;
  final String startsAt;
  final String endsAt;
  final int wins;
  final int targetWins;
  final int ownedCount;
  final int ownedTotal;
  final bool rewardOwned;
  final bool canClaimReward;
  final int topUpPriceBronze;
  final int basePriceBronze;
  final int pastPriceBronze;
  final String launchedAt;
  final List<SeasonMilestone> milestones;
  final List<SeasonSlot> slots;
  final List<SeasonUnclaimed> unclaimedPast;
  final int unclaimedCount;

  factory SeasonState.fromJson(Map<String, dynamic> json) {
    List<T> parseList<T>(
      Object? raw,
      T Function(Map<String, dynamic>) map,
    ) {
      if (raw is! List) return const [];
      return raw
          .whereType<Map>()
          .map((e) => map(Map<String, dynamic>.from(e)))
          .toList();
    }

    return SeasonState(
      year: (json['year'] as num?)?.toInt() ?? 0,
      month: (json['month'] as num?)?.toInt() ?? 0,
      season: json['season'] as String? ?? '',
      stage: (json['stage'] as num?)?.toInt() ?? 0,
      stageCount: (json['stage_count'] as num?)?.toInt() ?? 3,
      startsAt: json['starts_at'] as String? ?? '',
      endsAt: json['ends_at'] as String? ?? '',
      wins: (json['wins'] as num?)?.toInt() ?? 0,
      targetWins: (json['target_wins'] as num?)?.toInt() ?? 18,
      ownedCount: (json['owned_count'] as num?)?.toInt() ?? 0,
      ownedTotal: (json['owned_total'] as num?)?.toInt() ?? 12,
      rewardOwned: json['reward_owned'] == true,
      canClaimReward: json['can_claim_reward'] == true,
      topUpPriceBronze: (json['top_up_price_bronze'] as num?)?.toInt() ?? 0,
      basePriceBronze: (json['base_price_bronze'] as num?)?.toInt() ?? 0,
      pastPriceBronze: (json['past_price_bronze'] as num?)?.toInt() ?? 0,
      launchedAt: json['launched_at'] as String? ?? '',
      milestones: parseList(json['milestones'], SeasonMilestone.fromJson),
      slots: parseList(json['slots'], SeasonSlot.fromJson),
      unclaimedPast:
          parseList(json['unclaimed_past'], SeasonUnclaimed.fromJson),
      unclaimedCount: (json['unclaimed_count'] as num?)?.toInt() ?? 0,
    );
  }

  Map<String, dynamic> toJson() => {
        'year': year,
        'month': month,
        'season': season,
        'stage': stage,
        'stage_count': stageCount,
        'starts_at': startsAt,
        'ends_at': endsAt,
        'wins': wins,
        'target_wins': targetWins,
        'owned_count': ownedCount,
        'owned_total': ownedTotal,
        'reward_owned': rewardOwned,
        'can_claim_reward': canClaimReward,
        'top_up_price_bronze': topUpPriceBronze,
        'base_price_bronze': basePriceBronze,
        'past_price_bronze': pastPriceBronze,
        'launched_at': launchedAt,
        'milestones': milestones.map((e) => e.toJson()).toList(),
        'slots': slots.map((e) => e.toJson()).toList(),
        'unclaimed_past': unclaimedPast.map((e) => e.toJson()).toList(),
        'unclaimed_count': unclaimedCount,
      };

  SeasonSlot? slotForMonth(int month) {
    for (final slot in slots) {
      if (slot.month == month) return slot;
    }
    return null;
  }

  /// Офлайн-кеш прошлого месяца: календарь и даты берём с текущей даты UTC,
  /// собранные награды и незабранные вехи прошлого месяца сохраняем.
  SeasonState alignToNow([DateTime? now]) {
    final current = SeasonState.localFallback(now);
    if (year == current.year && month == current.month) return this;

    final past = <SeasonUnclaimed>[
      ...unclaimedPast,
      for (final milestone in milestones)
        if (milestone.reached && !milestone.claimed)
          SeasonUnclaimed(
            year: year,
            month: month,
            wins: milestone.wins,
            rewardBronze: milestone.rewardBronze,
          ),
    ];
    final currentSlot = slotForMonth(current.month);
    final ownedNow = currentSlot?.owned ?? false;
    return SeasonState(
      year: current.year,
      month: current.month,
      season: current.season,
      stage: current.stage,
      stageCount: current.stageCount,
      startsAt: current.startsAt,
      endsAt: current.endsAt,
      wins: 0,
      targetWins: targetWins,
      ownedCount: ownedCount,
      ownedTotal: ownedTotal,
      rewardOwned: ownedNow,
      canClaimReward: false,
      topUpPriceBronze: basePriceBronze,
      basePriceBronze: basePriceBronze,
      pastPriceBronze: pastPriceBronze,
      launchedAt: launchedAt,
      milestones: current.milestones,
      slots: [
        for (final slot in slots)
          SeasonSlot(
            year: slot.month == current.month ? current.year : slot.year,
            month: slot.month,
            season: slot.season,
            stage: slot.stage,
            code: slot.code,
            owned: slot.owned,
            wins: slot.month == current.month ? 0 : slot.wins,
            targetWins: slot.targetWins,
            opened: slot.opened || slot.month == current.month,
            current: slot.month == current.month,
            canClaimWins: false,
            canBuy: false,
            priceBronze: 0,
            pastPrice: false,
          ),
      ],
      unclaimedPast: past,
      unclaimedCount: past.length,
    );
  }

  static SeasonState localFallback([DateTime? now]) {
    final u = (now ?? DateTime.now()).toUtc();
    final start = DateTime.utc(u.year, u.month, 1);
    final end = DateTime.utc(u.year, u.month + 1, 1);
    String season;
    switch (u.month) {
      case 12:
      case 1:
      case 2:
        season = 'winter';
        break;
      case 3:
      case 4:
      case 5:
        season = 'spring';
        break;
      case 6:
      case 7:
      case 8:
        season = 'summer';
        break;
      default:
        season = 'autumn';
    }
    final stage =
        (u.month == 12 || u.month == 3 || u.month == 6 || u.month == 9)
            ? 1
            : (u.month == 1 || u.month == 4 || u.month == 7 || u.month == 10)
                ? 2
                : 3;
    return SeasonState(
      year: u.year,
      month: u.month,
      season: season,
      stage: stage,
      stageCount: 3,
      startsAt: start.toIso8601String(),
      endsAt: end.toIso8601String(),
      wins: 0,
      targetWins: 18,
      ownedCount: 0,
      ownedTotal: 12,
      rewardOwned: false,
      canClaimReward: false,
      topUpPriceBronze: 500000,
      basePriceBronze: 500000,
      pastPriceBronze: 800000,
      launchedAt: '',
      milestones: const [
        SeasonMilestone(
            wins: 5, rewardBronze: 500, reached: false, claimed: false),
        SeasonMilestone(
            wins: 10, rewardBronze: 1500, reached: false, claimed: false),
        SeasonMilestone(
            wins: 15, rewardBronze: 3000, reached: false, claimed: false),
      ],
      slots: const [],
      unclaimedPast: const [],
      unclaimedCount: 0,
    );
  }
}
