package poker

// PlaceCredit — кредит с банка stake×N за итоговое место (1 = победитель).
// Один победитель забирает весь банк, остальные места — 0.
func PlaceCredit(stake, playerCount, place int) int {
	if stake <= 0 || playerCount < 2 || place < 1 || place > playerCount {
		return 0
	}
	if place == 1 {
		return stake * playerCount
	}
	return 0
}

// PlaceNetProfit — чистый плюс относительно доматчевого баланса (credit − stake).
func PlaceNetProfit(stake, playerCount, place int) int {
	credit := PlaceCredit(stake, playerCount, place)
	if credit <= stake {
		return 0
	}
	return credit - stake
}
