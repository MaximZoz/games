import 'package:flutter_test/flutter_test.dart';
import 'package:multigames_client/season/season_calendar.dart';
import 'package:multigames_client/season/season_models.dart';

void main() {
  test('календарь сезонов: зима и этапы', () {
    expect(SeasonCalendar.seasonIdForMonth(12), 'winter');
    expect(SeasonCalendar.stageForMonth(12), 1);
    expect(SeasonCalendar.seasonIdForMonth(1), 'winter');
    expect(SeasonCalendar.stageForMonth(1), 2);
    expect(SeasonCalendar.seasonIdForMonth(7), 'summer');
    expect(SeasonCalendar.stageForMonth(7), 2);
    expect(SeasonCalendar.rewardCode(7), 'coll_season_07');
  });

  test('докуп золотом дешевеет с победами', () {
    expect(SeasonCalendar.topUpPriceBronze(0), SeasonCalendar.basePriceBronze);
    expect(
      SeasonCalendar.topUpPriceBronze(9) < SeasonCalendar.basePriceBronze,
      isTrue,
    );
    expect(SeasonCalendar.topUpPriceBronze(18), 0);
    expect(
      SeasonCalendar.pastPriceBronze > SeasonCalendar.basePriceBronze,
      isTrue,
    );
  });

  test('кеш ноября в декабре показывает текущий этап', () {
    final november = SeasonState.localFallback(DateTime.utc(2026, 11, 2));
    final december = november.alignToNow(DateTime.utc(2026, 12, 24));
    expect(december.month, 12);
    expect(december.season, 'winter');
    expect(december.stage, 1);
    expect(december.startsAt.startsWith('2026-12-01'), isTrue);
    expect(december.endsAt.startsWith('2027-01-01'), isTrue);
  });

  test('локальный запасной сезон берётся из даты UTC', () {
    final state = SeasonState.localFallback(DateTime.utc(2026, 12, 24));
    expect(state.season, 'winter');
    expect(state.stage, 1);
    expect(state.month, 12);
  });
}
