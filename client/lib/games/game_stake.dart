// Общий расчёт банка ставки (крестики-нолики / дурак / будущие игры).
// Банк = stake × playerCount. Ничья — возврат ставки.
// Один победитель забирает банк проигравших (stake×N).
// Дурак: если кто-то вышел mid-game, его ставка делится между оставшимися.
//
// Баланс единый: balance_bronze, 1 серебро = 100 бронзы, 1 золото = 100 серебра.

/// Хватает ли кошелька на ставку (весь balance_bronze, не «остаток бронзы»).
bool canAffordStake({
  required int balanceBronze,
  required int stakeBronze,
}) {
  if (stakeBronze <= 0) return true;
  return balanceBronze >= stakeBronze;
}

/// Разблокированные ставки, которые можно оплатить сейчас.
List<int> affordableStakeOptions(int balanceBronze, List<int> options) {
  return [
    for (final s in options)
      if (s > 0 && s <= balanceBronze) s,
  ];
}

/// Если текущая ставка не по карману — ближайшая меньшая из [options].
int clampStakeToAffordable(
  int stakeBronze,
  int balanceBronze,
  List<int> options,
) {
  if (canAffordStake(
    balanceBronze: balanceBronze,
    stakeBronze: stakeBronze,
  )) {
    return stakeBronze;
  }
  final affordable = affordableStakeOptions(balanceBronze, options);
  if (affordable.isEmpty) return stakeBronze;
  return affordable.last;
}

/// Выплата одному победителю из банка (кредит на баланс).
int stakeWinnerCredit({
  required int stake,
  required int playerCount,
  required int winnerCount,
}) {
  if (stake <= 0 || playerCount < 2 || winnerCount < 1) return 0;
  final pot = stake * playerCount;
  return pot ~/ winnerCount;
}

/// Чистый плюс к доматчевому балансу (без возврата своей ставки).
int stakeWinnerNetProfit({
  required int stake,
  required int playerCount,
  required int winnerCount,
}) {
  final credit = stakeWinnerCredit(
    stake: stake,
    playerCount: playerCount,
    winnerCount: winnerCount,
  );
  return (credit - stake).clamp(0, credit);
}

/// Списание ставки в UI: только поражение. Ничья — возврат, не проигрыш.
int stakeLostOnFinish({
  required int stakeBronze,
  required bool isDraw,
  required bool iWon,
}) {
  if (stakeBronze <= 0 || isDraw || iWon) return 0;
  return stakeBronze;
}

/// Чип «+N» / «−N» после партии. Ничья — без чипа (ставка возвращается).
int stakeFinishRewardChip({
  required int stakeBronze,
  required bool isDraw,
  required bool iWon,
  int netProfit = 0,
}) {
  if (stakeBronze <= 0 || isDraw) return 0;
  if (iWon) return netProfit > 0 ? netProfit : stakeBronze;
  return -stakeBronze;
}

/// Показывать чип награды только если партия кончилась не ничьей.
bool stakeShowFinishReward({
  required int stakeBronze,
  required bool isOver,
  required bool isDraw,
  int rewardChip = 0,
}) {
  if (!isOver || stakeBronze <= 0 || isDraw) return false;
  return rewardChip != 0;
}

/// Числители долей банка дурака: один победитель забирает весь банк.
List<int> durakPlaceShareNumerators(int playerCount) {
  if (playerCount < 2) return const [];
  return [playerCount];
}

/// Кредит с банка за место. Победитель — весь банк оставшихся, остальные 0.
int durakPlaceCredit({
  required int stake,
  required int playerCount,
  required int place,
  required int placesFilled,
}) {
  if (stake <= 0 || playerCount < 2 || place != 1) return 0;
  return stake * playerCount;
}

/// Доли ставки вышедшего между оставшимися местами.
/// Остаток от деления — первому оставшемуся.
Map<int, int> durakLeaveShareCredits(int stake, List<int> remainingSeats) {
  final out = <int, int>{};
  if (stake <= 0 || remainingSeats.isEmpty) return out;
  final share = stake ~/ remainingSeats.length;
  var rem = stake % remainingSeats.length;
  for (var i = 0; i < remainingSeats.length; i++) {
    var credit = share;
    if (i == 0) {
      credit += rem;
      rem = 0;
    }
    if (credit > 0) out[remainingSeats[i]] = credit;
  }
  return out;
}

/// Сколько место уже получило за вышедших игроков.
int durakLeaveCreditsReceived({
  required int stake,
  required int playerCount,
  required int mySeat,
  required List<int> eliminated,
}) {
  if (stake <= 0 || playerCount < 2 || mySeat < 0 || mySeat >= playerCount) {
    return 0;
  }
  var credit = 0;
  final gone = <int>{};
  for (final leaver in eliminated) {
    if (leaver < 0 || leaver >= playerCount) continue;
    gone.add(leaver);
    final remaining = [
      for (var i = 0; i < playerCount; i++)
        if (!gone.contains(i)) i,
    ];
    credit += durakLeaveShareCredits(stake, remaining)[mySeat] ?? 0;
  }
  return credit;
}

/// Банк, который забирает победитель после выплат за выход.
int durakWinnerPot({
  required int stake,
  required int playerCount,
  required List<int> eliminated,
}) {
  if (stake <= 0 || playerCount < 2) return 0;
  var leavePaid = 0;
  final gone = <int>{};
  for (final leaver in eliminated) {
    if (leaver < 0 || leaver >= playerCount) continue;
    gone.add(leaver);
    final remaining = [
      for (var i = 0; i < playerCount; i++)
        if (!gone.contains(i)) i,
    ];
    for (final share in durakLeaveShareCredits(stake, remaining).values) {
      leavePaid += share;
    }
  }
  final pot = stake * playerCount - leavePaid;
  return pot < 0 ? 0 : pot;
}

int durakPlaceNetProfit({
  required int stake,
  required int playerCount,
  required int place,
  required int placesFilled,
}) {
  final credit = durakPlaceCredit(
    stake: stake,
    playerCount: playerCount,
    place: place,
    placesFilled: placesFilled,
  );
  return (credit - stake).clamp(0, credit);
}

/// Кредит с банка покера за место: победитель забирает весь банк.
int pokerPlaceCredit({
  required int stake,
  required int playerCount,
  required int place,
}) {
  if (stake <= 0 || playerCount < 2 || place < 1 || place > playerCount) {
    return 0;
  }
  return place == 1 ? stake * playerCount : 0;
}

int pokerPlaceNetProfit({
  required int stake,
  required int playerCount,
  required int place,
}) {
  final credit = pokerPlaceCredit(
    stake: stake,
    playerCount: playerCount,
    place: place,
  );
  return (credit - stake).clamp(0, credit);
}
