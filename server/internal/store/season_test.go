package store

import (
	"testing"
	"time"

	"github.com/google/uuid"
)

func TestSeasonCalendarWinterDecember(t *testing.T) {
	if SeasonIDForMonth(12) != "winter" || SeasonStageForMonth(12) != 1 {
		t.Fatal("декабрь — зима, этап 1")
	}
	if SeasonIDForMonth(1) != "winter" || SeasonStageForMonth(1) != 2 {
		t.Fatal("январь — зима, этап 2")
	}
	if SeasonIDForMonth(2) != "winter" || SeasonStageForMonth(2) != 3 {
		t.Fatal("февраль — зима, этап 3")
	}
	if SeasonIDForMonth(7) != "summer" || SeasonStageForMonth(7) != 2 {
		t.Fatal("июль — лето, этап 2")
	}
}

func TestUtcMonthBounds(t *testing.T) {
	now := time.Date(2026, 12, 24, 15, 4, 5, 0, time.UTC)
	start := UtcMonthStart(now)
	end := UtcMonthEnd(now)
	if !start.Equal(time.Date(2026, 12, 1, 0, 0, 0, 0, time.UTC)) {
		t.Fatalf("start=%s", start)
	}
	if !end.Equal(time.Date(2027, 1, 1, 0, 0, 0, 0, time.UTC)) {
		t.Fatalf("end=%s", end)
	}
}

func TestSeasonMonthOpenedLaunchGate(t *testing.T) {
	launched := time.Date(2026, 12, 24, 12, 0, 0, 0, time.UTC)
	now := launched
	dec := time.Date(2026, 12, 1, 0, 0, 0, 0, time.UTC)
	nov := time.Date(2026, 11, 1, 0, 0, 0, 0, time.UTC)
	jan := time.Date(2027, 1, 1, 0, 0, 0, 0, time.UTC)
	if !SeasonMonthOpened(dec, launched, now) {
		t.Fatal("текущий декабрь должен быть открыт")
	}
	if SeasonMonthOpened(nov, launched, now) {
		t.Fatal("ноябрь до запуска не продаётся")
	}
	if SeasonMonthOpened(jan, launched, now) {
		t.Fatal("январь ещё не стартовал")
	}
	afterJan := time.Date(2027, 1, 2, 0, 0, 0, 0, time.UTC)
	if !SeasonMonthOpened(dec, launched, afterJan) {
		t.Fatal("декабрь после окончания остаётся доступен")
	}
	if !SeasonMonthOpened(jan, launched, afterJan) {
		t.Fatal("январь после старта открыт")
	}
}

func TestSeasonTopUpPrice(t *testing.T) {
	if SeasonTopUpPriceBronze(0) != SeasonBasePriceBronze {
		t.Fatalf("без побед цена должна быть базовой")
	}
	if SeasonTopUpPriceBronze(SeasonTargetWins) != 0 {
		t.Fatal("набранная награда бесплатна")
	}
	half := SeasonTopUpPriceBronze(9)
	if half <= 0 || half >= SeasonBasePriceBronze {
		t.Fatalf("половина пути: %d", half)
	}
	if SeasonPastPriceBronze <= SeasonBasePriceBronze {
		t.Fatal("повышенная цена должна быть выше базовой")
	}
}

func TestSeasonWinEligible(t *testing.T) {
	x := uuid.New()
	o := uuid.New()
	winner := x
	okResult := GameResult{
		GameID: "g1", XUserID: x, OUserID: o, WinnerUserID: &winner,
		FinishReason: "normal", DurationSec: 40, AgainstBot: false,
	}
	w, opp, ok := SeasonWinEligible(okResult)
	if !ok || w != x || opp != o {
		t.Fatal("честная победа должна засчитываться")
	}

	bot := okResult
	bot.AgainstBot = true
	if _, _, ok := SeasonWinEligible(bot); ok {
		t.Fatal("бот не идёт в зачёт")
	}

	short := okResult
	short.DurationSec = 10
	if _, _, ok := SeasonWinEligible(short); ok {
		t.Fatal("короткая партия не идёт в зачёт")
	}

	forfeit := okResult
	forfeit.FinishReason = "forfeit"
	if _, _, ok := SeasonWinEligible(forfeit); ok {
		t.Fatal("сдача не идёт в зачёт")
	}

	draw := okResult
	draw.WinnerUserID = nil
	if _, _, ok := SeasonWinEligible(draw); ok {
		t.Fatal("ничья не идёт в зачёт")
	}
}

func TestSeasonBaseGameID(t *testing.T) {
	if SeasonBaseGameID("abc:user") != "abc" {
		t.Fatal(SeasonBaseGameID("abc:user"))
	}
	if SeasonRewardCode(7) != "coll_season_07" {
		t.Fatal(SeasonRewardCode(7))
	}
}

func TestSeasonalCollectionGuards(t *testing.T) {
	if !IsSeasonalCollectionCode("coll_season_03") {
		t.Fatal("code")
	}
	if !IsSeasonalCollectionPayload([]byte(`{"set":"seasonal"}`)) {
		t.Fatal("payload")
	}
	if IsSeasonalCollectionPayload([]byte(`{"set":"legends"}`)) {
		t.Fatal("legends")
	}
}
