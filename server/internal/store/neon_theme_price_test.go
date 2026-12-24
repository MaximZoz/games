package store

import (
	"os"
	"strings"
	"testing"
)

func TestNeonThemePriceIsOneSilver(t *testing.T) {
	up, err := os.ReadFile("../../migrations/064_neon_theme_silver_price.up.sql")
	if err != nil {
		t.Fatalf("прочитать up: %v", err)
	}
	down, err := os.ReadFile("../../migrations/064_neon_theme_silver_price.down.sql")
	if err != nil {
		t.Fatalf("прочитать down: %v", err)
	}
	upSQL := string(up)
	downSQL := string(down)
	if !strings.Contains(upSQL, "price_bronze = 100") || !strings.Contains(upSQL, "theme_neon") {
		t.Fatalf("миграция должна ставить theme_neon цену 100 бронзы (1 серебро):\n%s", upSQL)
	}
	if strings.Contains(upSQL, "user_inventory") {
		t.Fatal("смена цены не должна трогать уже купленную тему")
	}
	if !strings.Contains(downSQL, "price_bronze = 25000") || !strings.Contains(downSQL, "theme_neon") {
		t.Fatalf("откат должен вернуть 25000 бронзы:\n%s", downSQL)
	}
}
