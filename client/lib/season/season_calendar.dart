/// Календарь сезонов: 4 больших сезона × 3 месяца, границы по UTC.
class SeasonCalendar {
  SeasonCalendar._();

  static const targetWins = 18;
  static const milestoneWins = [5, 10, 15];
  static const basePriceBronze = 500000;
  static const pastPriceBronze = 800000;

  static DateTime utcNow([DateTime? now]) => (now ?? DateTime.now()).toUtc();

  static DateTime monthStart(DateTime t) {
    final u = t.toUtc();
    return DateTime.utc(u.year, u.month, 1);
  }

  static DateTime monthEnd(DateTime t) {
    final start = monthStart(t);
    return DateTime.utc(start.year, start.month + 1, 1);
  }

  static String seasonIdForMonth(int month) {
    switch (month) {
      case 12:
      case 1:
      case 2:
        return 'winter';
      case 3:
      case 4:
      case 5:
        return 'spring';
      case 6:
      case 7:
      case 8:
        return 'summer';
      default:
        return 'autumn';
    }
  }

  static int stageForMonth(int month) {
    switch (month) {
      case 12:
      case 3:
      case 6:
      case 9:
        return 1;
      case 1:
      case 4:
      case 7:
      case 10:
        return 2;
      default:
        return 3;
    }
  }

  static String rewardCode(int month) =>
      'coll_season_${month.toString().padLeft(2, '0')}';

  static int topUpPriceBronze(int wins) {
    if (wins < 0) wins = 0;
    if (wins >= targetWins) return 0;
    final remain = targetWins - wins;
    final price = ((basePriceBronze * remain) + targetWins - 1) ~/ targetWins;
    return price < 100 ? 100 : price;
  }

  static bool isSeasonalCode(String code) => code.startsWith('coll_season_');
}
