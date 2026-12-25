package store

import (
	"testing"
	"time"
)

func TestEncodeGiftCollectionMessage(t *testing.T) {
	got := EncodeGiftCollectionMessage("c1", "Title", "🎁", "sparkles")
	want := "[gift_coll:c1|Title|🎁|sparkles]"
	if got != want {
		t.Fatalf("got %q want %q", got, want)
	}
}

func TestEncodeGiftCollectionMessageSanitizes(t *testing.T) {
	got := EncodeGiftCollectionMessage("a|b", "Hi|there]", "x|y]", "name|z]")
	if got != "[gift_coll:a/b|Hi/there|x/y|name/z]" {
		t.Fatalf("got %q", got)
	}
}

func TestEncodeGiftCollectionMessageTrims(t *testing.T) {
	got := EncodeGiftCollectionMessage("  code  ", "  t  ", " e ", " n ")
	if got != "[gift_coll:code|t|e|n]" {
		t.Fatalf("got %q", got)
	}
}

func TestCalcCollectionWeeklyIncomeEmpty(t *testing.T) {
	items, bonus, owned, sets := calcCollectionWeeklyIncome(nil, nil, time.Time{})
	if items != 0 || bonus != 0 || owned != 0 || sets != 0 {
		t.Fatalf("%d %d %d %d", items, bonus, owned, sets)
	}
}

func TestCollectionSetBonusBronze(t *testing.T) {
	if CollectionSetBonusBronze("celebration") != 500 ||
		CollectionSetBonusBronze("nature") != 500 ||
		CollectionSetBonusBronze("cosmic") != 1000 ||
		CollectionSetBonusBronze("adventure") != 2000 ||
		CollectionSetBonusBronze("legends") != 5000 ||
		CollectionSetBonusBronze("jewels") != 50000 ||
		CollectionSetBonusBronze("seasonal") != 3000 ||
		CollectionSeasonGroupBonusBronze("winter") != 800 ||
		CollectionSetBonusBronze("other") != 0 {
		t.Fatal("set bonuses")
	}
}

func TestCalcCollectionWeeklyIncomePartialAndCompleteSet(t *testing.T) {
	catalog := []collectionCatalogRow{
		{Code: "a1", Set: "legends", WeeklyBronze: 10},
		{Code: "a2", Set: "legends", WeeklyBronze: 20},
		{Code: "b1", Set: "nature", WeeklyBronze: 5},
	}
	now := time.Date(2024, 6, 1, 0, 0, 0, 0, time.UTC)
	owned := map[string]ownedCollectionState{
		"a1": {Acquired: now},
		"b1": {Acquired: now},
	}
	items, bonus, ownedCount, sets := calcCollectionWeeklyIncome(catalog, owned, now)
	if items != 15 {
		t.Fatalf("items=%d want 15", items)
	}
	// nature из одного предмета — сет полный, бонус 500 бронзы/день.
	if sets != 1 || bonus != 500 {
		t.Fatalf("nature set complete: bonus=%d sets=%d", bonus, sets)
	}
	if ownedCount != 2 {
		t.Fatalf("owned=%d", ownedCount)
	}

	owned["a2"] = ownedCollectionState{Acquired: now}
	items, bonus, ownedCount, sets = calcCollectionWeeklyIncome(catalog, owned, now)
	if items != 35 {
		t.Fatalf("items=%d want 35", items)
	}
	if sets != 2 {
		t.Fatalf("sets=%d want 2", sets)
	}
	if bonus != 5500 { // legends 5000 + nature 500
		t.Fatalf("bonus=%d want 5500", bonus)
	}
	if ownedCount != 3 {
		t.Fatalf("owned=%d", ownedCount)
	}
}

func TestCalcCollectionWeeklyIncomeAllSetsComplete(t *testing.T) {
	catalog := []collectionCatalogRow{
		{Code: "a1", Set: "celebration", WeeklyBronze: 1},
		{Code: "b1", Set: "cosmic", WeeklyBronze: 2},
	}
	now := time.Date(2024, 6, 1, 0, 0, 0, 0, time.UTC)
	owned := map[string]ownedCollectionState{
		"a1": {Acquired: now},
		"b1": {Acquired: now},
	}
	items, bonus, _, sets := calcCollectionWeeklyIncome(catalog, owned, now)
	if items != 3 || bonus != 1500 || sets != 2 {
		t.Fatalf("items=%d bonus=%d sets=%d", items, bonus, sets)
	}
}

func TestCalcCollectionWeeklyIncomeByCondition(t *testing.T) {
	acquired := time.Date(2024, 1, 15, 12, 0, 0, 0, time.UTC)
	catalog := []collectionCatalogRow{
		{Code: "n1", Set: "nature", WeeklyBronze: 10},
		{Code: "n2", Set: "nature", WeeklyBronze: 20},
	}
	// Потрепанное: 60% от 10 и 20.
	worn := acquired.AddDate(0, 0, 20)
	owned := map[string]ownedCollectionState{
		"n1": {Acquired: acquired},
		"n2": {Acquired: acquired},
	}
	items, bonus, _, sets := calcCollectionWeeklyIncome(catalog, owned, worn)
	if items != 18 || bonus != 500 || sets != 1 {
		t.Fatalf("worn items=%d bonus=%d sets=%d", items, bonus, sets)
	}
	// Винтаж предмета — 200%, винтажный набор — 300% бонуса.
	vintage := acquired.AddDate(2, 0, 0)
	items, bonus, _, sets = calcCollectionWeeklyIncome(catalog, owned, vintage)
	if items != 60 || bonus != 1500 || sets != 1 {
		t.Fatalf("vintage items=%d bonus=%d sets=%d", items, bonus, sets)
	}
	// Один предмет только что куплен: бонус набора без утроения.
	owned["n2"] = ownedCollectionState{Acquired: vintage.AddDate(0, 0, -1)}
	items, bonus, _, sets = calcCollectionWeeklyIncome(catalog, owned, vintage)
	if items != 40 || bonus != 500 || sets != 1 {
		t.Fatalf("mixed items=%d bonus=%d sets=%d", items, bonus, sets)
	}
}

func TestCalcCollectionWeeklyIncomeSeasonalBonuses(t *testing.T) {
	now := time.Date(2026, 12, 24, 0, 0, 0, 0, time.UTC)
	catalog := []collectionCatalogRow{
		{Code: "coll_season_12", Set: "seasonal", Season: "winter", WeeklyBronze: 100},
		{Code: "coll_season_01", Set: "seasonal", Season: "winter", WeeklyBronze: 100},
		{Code: "coll_season_02", Set: "seasonal", Season: "winter", WeeklyBronze: 100},
	}
	owned := map[string]ownedCollectionState{
		"coll_season_12": {Acquired: now},
		"coll_season_01": {Acquired: now},
	}
	_, bonus, _, sets := calcCollectionWeeklyIncome(catalog, owned, now)
	if bonus != 0 || sets != 0 {
		t.Fatalf("partial winter: bonus=%d sets=%d", bonus, sets)
	}
	owned["coll_season_02"] = ownedCollectionState{Acquired: now}
	_, bonus, _, sets = calcCollectionWeeklyIncome(catalog, owned, now)
	// 3/3 зимы: бонус сезона 800, полный набор seasonal из 3 предметов каталога тоже закрыт (+3000).
	if bonus != 3800 || sets != 2 {
		t.Fatalf("winter complete: bonus=%d sets=%d", bonus, sets)
	}
}

func TestFrameRankEdges(t *testing.T) {
	if frameRank("") != 0 || frameRank("frame_neon") != 0 {
		t.Fatal("unknown should be 0")
	}
	if frameRank(FrameBronzeCode) != 1 || frameRank(FrameSilverCode) != 2 || frameRank(FrameGoldCode) != 3 {
		t.Fatal("rank order")
	}
}

func TestAchievementMet(t *testing.T) {
	wins := userWinStats{WinsBronze: 10, WinsSilver: 9, WinsGold: 10}
	def, _ := AchievementByCode(AchievementWinsBronze10)
	if !achievementMet(def, false, 0, 0, wins) {
		t.Fatal("bronze wins met")
	}
	defS, _ := AchievementByCode(AchievementWinsSilver10)
	if achievementMet(defS, false, 0, 0, wins) {
		t.Fatal("silver wins not met at 9")
	}
	defG, _ := AchievementByCode(AchievementWinsGold10)
	if !achievementMet(defG, false, 0, 0, wins) {
		t.Fatal("gold wins met")
	}
	defP, _ := AchievementByCode(AchievementProfileComplete)
	if !achievementMet(defP, true, 0, 0, wins) {
		t.Fatal("profile")
	}
	defGames, _ := AchievementByCode(AchievementGames10)
	if !achievementMet(defGames, false, 10, 0, wins) {
		t.Fatal("games 10")
	}
	defFriends, _ := AchievementByCode(AchievementFriends5)
	if achievementMet(defFriends, false, 0, 4, wins) {
		t.Fatal("friends not met")
	}
}
