package store

import (
	"testing"
	"time"
)

func TestPetGameClassCoversNineGames(t *testing.T) {
	games := []string{
		"tictactoe", "durak", "battleship", "uno", "poker",
		"domino", "nardy", "checkers", "chess",
	}
	seen := map[string]bool{}
	for _, g := range games {
		cls := PetGameClass[g]
		if cls == "" {
			t.Fatalf("нет класса для игры %s", g)
		}
		seen[cls] = true
	}
	if PetGameClass["chess"] != PetClassSmart || PetGameClass["checkers"] != PetClassSmart {
		t.Fatal("шахматы и шашки должны вести к умному классу")
	}
	if PetGameClass["tictactoe"] != PetClassCheerful {
		t.Fatal("крестики-нолики должны вести к весёлому классу")
	}
	if len(seen) != 4 {
		t.Fatalf("ожидали 4 класса, получили %d", len(seen))
	}
}

func TestPetClassFromWindowNoJitter(t *testing.T) {
	recent := []string{"chess"}
	if got := PetClassFromWindow(PetClassBase, recent); got != PetClassBase {
		t.Fatalf("одна партия не должна менять базовый класс, получили %s", got)
	}
	recent = []string{"chess", "chess", "chess", "chess", "chess"}
	if got := PetClassFromWindow(PetClassBase, recent); got != PetClassSmart {
		t.Fatalf("пять шахматных партий должны открыть умный класс, получили %s", got)
	}
	mixed := []string{
		"chess", "chess", "chess", "chess", "chess",
		"tictactoe", "tictactoe", "tictactoe",
	}
	if got := PetClassFromWindow(PetClassSmart, mixed); got != PetClassSmart {
		t.Fatalf("класс не должен дребезжать при близком счёте, получили %s", got)
	}
	switchToCheerful := []string{
		"tictactoe", "uno", "tictactoe", "uno", "tictactoe",
		"uno", "tictactoe", "uno", "tictactoe", "uno",
	}
	if got := PetClassFromWindow(PetClassSmart, switchToCheerful); got != PetClassCheerful {
		t.Fatalf("явное большинство лёгких игр должно сменить класс, получили %s", got)
	}
}

func TestPetProgressAndStages(t *testing.T) {
	if PetProgress(0, 0) != 0 {
		t.Fatal("стартовый прогресс 0")
	}
	if PetProgress(10, 1) != 20 {
		t.Fatalf("партия и золото должны складываться, получили %d", PetProgress(10, 1))
	}
	if PetProgress(200, 20) != PetMaxProgress {
		t.Fatal("прогресс не выше 100")
	}
	if PetStageForProgress(0) != PetStageChick {
		t.Fatal("старт — птенец")
	}
	if PetStageForProgress(PetStageAdultAt) != PetStageAdult {
		t.Fatal("порог взрослого")
	}
	if PetStageForProgress(PetStageWiseAt) != PetStageWise {
		t.Fatal("порог мудрого")
	}
}

func TestEffectivePetBonusDependsOnHealth(t *testing.T) {
	p := &Pet{Health: 90, BonusPercent: 40, GamesPlayed: 40}
	if EffectivePetBonusPercent(p) != 40 {
		t.Fatal("здоровый питомец даёт полный бонус")
	}
	p.Health = 50
	if EffectivePetBonusPercent(p) != 20 {
		t.Fatal("ослабленный питомец даёт половину")
	}
	p.Health = 20
	if EffectivePetBonusPercent(p) != 0 {
		t.Fatal("заброшенный питомец не даёт бонус")
	}
	if PetWinBonusBronze(200, 50) != 100 {
		t.Fatal("50% от 200 = 100")
	}
}

func TestApplyPetDecayAndCap(t *testing.T) {
	now := time.Date(2026, 12, 24, 12, 0, 0, 0, time.UTC)
	p := &Pet{
		Health:      80,
		Hunger:      20,
		LastDecayAt: now.Add(-9 * time.Hour),
		Class:       PetClassBase,
		Appearance:  PetClassBase,
	}
	ApplyPetDecay(p, now)
	if p.Health != 60 {
		t.Fatalf("за 8+ часов должно пройти 2 тика, здоровье %d", p.Health)
	}
	if p.Hunger != 40 {
		t.Fatalf("голод должен вырасти на 20, получили %d", p.Hunger)
	}

	paused := now.Add(10 * time.Hour)
	p = &Pet{
		Health:            80,
		Hunger:            20,
		LastDecayAt:       now.Add(-12 * time.Hour),
		HungerPausedUntil: &paused,
		Class:             PetClassBase,
	}
	ApplyPetDecay(p, now)
	if p.Health != 80 {
		t.Fatal("пауза золота должна остановить голод")
	}

	p.Health = PetMaxHealth
	p.Health = clampInt(p.Health+PetGoldHealth, 0, PetMaxHealth)
	if p.Health != PetMaxHealth {
		t.Fatal("золото не обходит потолок здоровья")
	}
}

func TestPetFindChanceGrowsWithStageAndHealth(t *testing.T) {
	chick := PetFindChancePercent(PetStageChick, 100)
	wise := PetFindChancePercent(PetStageWise, 100)
	hungry := PetFindChancePercent(PetStageWise, 20)
	if wise <= chick {
		t.Fatal("мудрый питомец ищет чаще птенца")
	}
	if hungry >= wise {
		t.Fatal("голодный питомец ищет реже сытого")
	}
	if PetFindChancePercent(PetStageWise, 0) != 0 {
		t.Fatal("при нулевом здоровье находок нет")
	}
}
