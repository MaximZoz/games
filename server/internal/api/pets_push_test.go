package api

import (
	"testing"

	"multigames/server/internal/store"
)

func TestPetFindPushPayloadMatchesTurnShape(t *testing.T) {
	got := petFindPushPayload("ru", "game-1", "durak", store.PetFind{
		Found:        true,
		Coin:         store.PetFoodBronze,
		AmountBronze: 5,
	})
	if got.Kind != "pet_find" {
		t.Fatalf("kind = %q", got.Kind)
	}
	if got.Tag != "pet-find-game-1" {
		t.Fatalf("tag = %q", got.Tag)
	}
	if got.URL != "/games/durak/game/game-1" {
		t.Fatalf("url = %q", got.URL)
	}
	if got.Title != "Питомец" {
		t.Fatalf("title = %q", got.Title)
	}
	if got.Body != "Питомец нашёл 5" {
		t.Fatalf("body = %q", got.Body)
	}
	if got.GameType != "durak" {
		t.Fatalf("game_type = %q", got.GameType)
	}
}

func TestPetFindPushAmountUsesCoinUnits(t *testing.T) {
	if got := petFindPushAmount(store.PetFind{Coin: store.PetFoodSilver, AmountBronze: 100}); got != "1" {
		t.Fatalf("silver = %q", got)
	}
	if got := petFindPushAmount(store.PetFind{Coin: store.PetFoodGold, AmountBronze: 10000}); got != "1" {
		t.Fatalf("gold = %q", got)
	}
}
