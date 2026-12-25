package store

import (
	"context"
	"crypto/rand"
	"encoding/binary"
	"encoding/json"
	"errors"
	"fmt"
	"time"

	"github.com/google/uuid"
	"github.com/jackc/pgx/v5"
	"github.com/jackc/pgx/v5/pgxpool"
)

// Числа первой версии питомца. Зафиксированы при реализации #722.
const (
	PetMaxHealth          = 100
	PetStartHealth        = 75
	PetStartHunger        = 25
	PetDecayEvery         = 4 * time.Hour
	PetDecayHealth        = 10
	PetDecayHunger        = 10
	PetBronzeCost         = 1
	PetBronzeHealth       = 8
	PetSilverCost         = 100
	PetSilverHealth       = 30
	PetGoldCost           = 10000
	PetGoldHealth         = 40
	PetGoldPause          = 18 * time.Hour
	PetProgressPerGame    = 1
	PetProgressPerGold    = 10
	PetMaxProgress        = 100
	PetStageAdultAt       = 34
	PetStageWiseAt        = 67
	PetClassWindow        = 20
	PetClassMinGames      = 8
	PetClassLeaveBaseAt   = 5
	PetClassLeadMargin    = 2
	PetFindCooldown       = 3 * time.Minute
	PetFindMinMatch       = 40 * time.Second
	PetHealthyFullBonus   = 70
	PetHealthyHalfBonus   = 40
	PetMatchCareHealth    = 3
	PetMatchHungerPause   = 2 * time.Hour
)

const (
	PetClassBase     = "base"
	PetClassSmart    = "smart"
	PetClassCheerful = "cheerful"
	PetClassCunning  = "cunning"
	PetClassBold     = "bold"

	PetStageChick = "chick"
	PetStageAdult = "adult"
	PetStageWise  = "wise"

	PetFoodBronze = "bronze"
	PetFoodSilver = "silver"
	PetFoodGold   = "gold"
)

// PetGameClass — привязка 9 игр к 4 классам питомца.
var PetGameClass = map[string]string{
	"chess":      PetClassSmart,
	"checkers":   PetClassSmart,
	"tictactoe":  PetClassCheerful,
	"uno":        PetClassCheerful,
	"durak":      PetClassCunning,
	"poker":      PetClassCunning,
	"battleship": PetClassBold,
	"nardy":      PetClassBold,
	"domino":     PetClassBold,
}

var (
	ErrInvalidPetFood = errors.New("invalid pet food")
	ErrPetNotFound    = errors.New("pet not found")
)

// Pet — состояние компаньона на сервере.
type Pet struct {
	UserID              uuid.UUID
	Class               string
	Appearance          string
	Stage               string
	Health              int
	Hunger              int
	GamesPlayed         int
	GoldFed             int
	Progress            int
	BonusPercent        int
	RecentGames         []string
	LastFedAt           time.Time
	LastGameAt          *time.Time
	LastDecayAt         time.Time
	HungerPausedUntil   *time.Time
	LastFindAt          *time.Time
	LastWinBonusBronze  int
	LastWinBaseBronze   int
	LastWinAt           *time.Time
}

// PetPublic — поля для чужого профиля: класс, стадия, облик.
type PetPublic struct {
	Class      string `json:"class"`
	Appearance string `json:"appearance"`
	Stage      string `json:"stage"`
	Health     int    `json:"health"`
}

// PetFind — результат фоновой проверки находки.
type PetFind struct {
	Found        bool   `json:"found"`
	Coin         string `json:"coin,omitempty"`
	AmountBronze int    `json:"amount_bronze,omitempty"`
	Balance      int    `json:"balance_bronze,omitempty"`
}

func insertDefaultPetSQL() string {
	return `
		INSERT INTO user_pets (user_id)
		VALUES ($1)
		ON CONFLICT (user_id) DO NOTHING
	`
}

// InsertDefaultPetTx выдаёт бесплатного птенца в той же транзакции, что и пользователь.
func InsertDefaultPetTx(ctx context.Context, tx pgx.Tx, userID uuid.UUID) error {
	_, err := tx.Exec(ctx, insertDefaultPetSQL(), userID)
	return err
}

// EnsurePet создаёт питомца, если строки ещё нет.
func EnsurePet(ctx context.Context, pool *pgxpool.Pool, userID uuid.UUID) error {
	if pool == nil {
		return fmt.Errorf("no pool")
	}
	_, err := pool.Exec(ctx, insertDefaultPetSQL(), userID)
	return err
}

func scanPet(row pgx.Row) (*Pet, error) {
	var p Pet
	var recent []byte
	err := row.Scan(
		&p.UserID, &p.Class, &p.Appearance, &p.Stage,
		&p.Health, &p.Hunger, &p.GamesPlayed, &p.GoldFed, &p.Progress, &p.BonusPercent,
		&recent, &p.LastFedAt, &p.LastGameAt, &p.LastDecayAt, &p.HungerPausedUntil,
		&p.LastFindAt, &p.LastWinBonusBronze, &p.LastWinBaseBronze, &p.LastWinAt,
	)
	if err != nil {
		return nil, err
	}
	if len(recent) > 0 {
		_ = json.Unmarshal(recent, &p.RecentGames)
	}
	if p.RecentGames == nil {
		p.RecentGames = []string{}
	}
	return &p, nil
}

const petSelectCols = `
	user_id, pet_class, appearance, stage,
	health, hunger, games_played, gold_fed, progress, bonus_percent,
	recent_games, last_fed_at, last_game_at, last_decay_at, hunger_paused_until,
	last_find_at, last_win_bonus_bronze, last_win_base_bronze, last_win_at
`

func loadPetRow(ctx context.Context, pool *pgxpool.Pool, userID uuid.UUID) (*Pet, error) {
	row := pool.QueryRow(ctx, `SELECT `+petSelectCols+` FROM user_pets WHERE user_id = $1`, userID)
	p, err := scanPet(row)
	if err == pgx.ErrNoRows {
		return nil, ErrPetNotFound
	}
	return p, err
}

func savePet(ctx context.Context, pool *pgxpool.Pool, p *Pet) error {
	recent, err := json.Marshal(p.RecentGames)
	if err != nil {
		return err
	}
	_, err = pool.Exec(ctx, `
		UPDATE user_pets SET
			pet_class = $2, appearance = $3, stage = $4,
			health = $5, hunger = $6, games_played = $7, gold_fed = $8,
			progress = $9, bonus_percent = $10, recent_games = $11,
			last_fed_at = $12, last_game_at = $13, last_decay_at = $14,
			hunger_paused_until = $15, last_find_at = $16,
			last_win_bonus_bronze = $17, last_win_base_bronze = $18, last_win_at = $19,
			updated_at = now()
		WHERE user_id = $1
	`, p.UserID, p.Class, p.Appearance, p.Stage,
		p.Health, p.Hunger, p.GamesPlayed, p.GoldFed,
		p.Progress, p.BonusPercent, recent,
		p.LastFedAt, p.LastGameAt, p.LastDecayAt,
		p.HungerPausedUntil, p.LastFindAt,
		p.LastWinBonusBronze, p.LastWinBaseBronze, p.LastWinAt,
	)
	return err
}

// ApplyPetDecay снижает здоровье и поднимает голод раз в несколько часов.
func ApplyPetDecay(p *Pet, now time.Time) {
	if p == nil {
		return
	}
	start := p.LastDecayAt
	if p.HungerPausedUntil != nil && p.HungerPausedUntil.After(start) {
		if now.Before(*p.HungerPausedUntil) {
			p.LastDecayAt = now
			refreshPetDerived(p)
			return
		}
		start = *p.HungerPausedUntil
	}
	if start.After(now) {
		refreshPetDerived(p)
		return
	}
	ticks := int(now.Sub(start) / PetDecayEvery)
	if ticks <= 0 {
		refreshPetDerived(p)
		return
	}
	p.Health = clampInt(p.Health-ticks*PetDecayHealth, 0, PetMaxHealth)
	p.Hunger = clampInt(p.Hunger+ticks*PetDecayHunger, 0, 100)
	p.LastDecayAt = start.Add(time.Duration(ticks) * PetDecayEvery)
	refreshPetDerived(p)
}

func refreshPetDerived(p *Pet) {
	p.Progress = PetProgress(p.GamesPlayed, p.GoldFed)
	p.BonusPercent = p.Progress
	p.Stage = PetStageForProgress(p.Progress)
	if p.Class == "" {
		p.Class = PetClassBase
	}
	if p.Appearance == "" {
		p.Appearance = p.Class
	}
}

// PetProgress — общий прогресс: партии + золото, потолок 100.
func PetProgress(gamesPlayed, goldFed int) int {
	n := gamesPlayed*PetProgressPerGame + goldFed*PetProgressPerGold
	return clampInt(n, 0, PetMaxProgress)
}

// PetStageForProgress — птенец → взрослый → мудрый.
func PetStageForProgress(progress int) string {
	if progress >= PetStageWiseAt {
		return PetStageWise
	}
	if progress >= PetStageAdultAt {
		return PetStageAdult
	}
	return PetStageChick
}

// PetClassFromWindow выбирает класс по скользящему окну и не даёт дребезга.
func PetClassFromWindow(current string, recent []string) string {
	if current == "" {
		current = PetClassBase
	}
	if len(recent) == 0 {
		return current
	}
	window := recent
	if len(window) > PetClassWindow {
		window = window[len(window)-PetClassWindow:]
	}
	counts := map[string]int{}
	for _, g := range window {
		cls := PetGameClass[g]
		if cls == "" {
			continue
		}
		counts[cls]++
	}
	lead, leadN := "", 0
	second := 0
	for cls, n := range counts {
		if n > leadN {
			second = leadN
			lead, leadN = cls, n
		} else if n > second {
			second = n
		}
	}
	if lead == "" {
		return current
	}
	if current == PetClassBase {
		if leadN >= PetClassLeaveBaseAt && leadN > second {
			return lead
		}
		return current
	}
	if len(window) < PetClassMinGames {
		return current
	}
	if lead == current {
		return current
	}
	if leadN >= counts[current]+PetClassLeadMargin && leadN > second {
		return lead
	}
	return current
}

// EffectivePetBonusPercent — бонус к победе с учётом здоровья.
func EffectivePetBonusPercent(p *Pet) int {
	if p == nil {
		return 0
	}
	base := p.BonusPercent
	if base <= 0 {
		base = PetProgress(p.GamesPlayed, p.GoldFed)
	}
	if p.Health >= PetHealthyFullBonus {
		return base
	}
	if p.Health >= PetHealthyHalfBonus {
		return base / 2
	}
	return 0
}

// PetWinBonusBronze считает надбавку к уже начисленной награде за победу.
func PetWinBonusBronze(winAmount, bonusPercent int) int {
	if winAmount <= 0 || bonusPercent <= 0 {
		return 0
	}
	return winAmount * bonusPercent / 100
}

// PetFindChancePercent — шанс находки за одну серверную проверку.
func PetFindChancePercent(stage string, health int) int {
	base := 6
	switch stage {
	case PetStageAdult:
		base = 12
	case PetStageWise:
		base = 20
	}
	if health < 0 {
		health = 0
	}
	if health > 100 {
		health = 100
	}
	chance := base * health / 100
	if health < PetHealthyHalfBonus {
		chance = chance * 40 / 100
	}
	if chance < 1 && health > 0 && base > 0 {
		chance = 1
	}
	if health == 0 {
		return 0
	}
	return chance
}

func petFoodCost(food string) (cost, healthGain int, gold bool, err error) {
	switch food {
	case PetFoodBronze:
		return PetBronzeCost, PetBronzeHealth, false, nil
	case PetFoodSilver:
		return PetSilverCost, PetSilverHealth, false, nil
	case PetFoodGold:
		return PetGoldCost, PetGoldHealth, true, nil
	default:
		return 0, 0, false, ErrInvalidPetFood
	}
}

func clampInt(v, lo, hi int) int {
	if v < lo {
		return lo
	}
	if v > hi {
		return hi
	}
	return v
}

func randIntn(n int) int {
	if n <= 1 {
		return 0
	}
	var buf [8]byte
	if _, err := rand.Read(buf[:]); err != nil {
		return int(time.Now().UnixNano() % int64(n))
	}
	return int(binary.BigEndian.Uint64(buf[:]) % uint64(n))
}

// GetPet возвращает питомца, применяя накопившийся голод.
func GetPet(ctx context.Context, pool *pgxpool.Pool, userID uuid.UUID) (*Pet, error) {
	if err := EnsurePet(ctx, pool, userID); err != nil {
		return nil, err
	}
	p, err := loadPetRow(ctx, pool, userID)
	if err != nil {
		return nil, err
	}
	beforeHealth, beforeHunger, beforeDecay := p.Health, p.Hunger, p.LastDecayAt
	ApplyPetDecay(p, time.Now().UTC())
	if p.Health != beforeHealth || p.Hunger != beforeHunger || !p.LastDecayAt.Equal(beforeDecay) {
		_ = savePet(ctx, pool, p)
	}
	return p, nil
}

// GetPetPublic — класс, стадия и облик для карточки другого игрока.
func GetPetPublic(ctx context.Context, pool *pgxpool.Pool, userID uuid.UUID) (*PetPublic, error) {
	p, err := GetPet(ctx, pool, userID)
	if err != nil {
		return nil, err
	}
	return &PetPublic{
		Class:      p.Class,
		Appearance: p.Appearance,
		Stage:      p.Stage,
		Health:     p.Health,
	}, nil
}

// FeedPet списывает монеты и кормит питомца. Золото не поднимает здоровье выше потолка.
func FeedPet(ctx context.Context, pool *pgxpool.Pool, userID uuid.UUID, food string) (*Pet, int, error) {
	cost, gain, isGold, err := petFoodCost(food)
	if err != nil {
		return nil, 0, err
	}
	p, err := GetPet(ctx, pool, userID)
	if err != nil {
		return nil, 0, err
	}
	if err := DeductCoins(ctx, pool, userID, cost); err != nil {
		return nil, 0, err
	}
	now := time.Now().UTC()
	p.Health = clampInt(p.Health+gain, 0, PetMaxHealth)
	p.Hunger = clampInt(p.Hunger-gain, 0, 100)
	p.LastFedAt = now
	p.LastDecayAt = now
	if isGold {
		p.GoldFed++
		until := now.Add(PetGoldPause)
		p.HungerPausedUntil = &until
	}
	refreshPetDerived(p)
	if err := savePet(ctx, pool, p); err != nil {
		_ = AddCoins(ctx, pool, userID, cost)
		return nil, 0, err
	}
	bal, _ := GetBalance(ctx, pool, userID)
	return p, bal, nil
}

// NotePetMatch учитывает сыгранную партию: окно класса, прогресс и лёгкий уход.
func NotePetMatch(ctx context.Context, pool *pgxpool.Pool, userID uuid.UUID, gameType string) error {
	if pool == nil || userID == uuid.Nil {
		return nil
	}
	p, err := GetPet(ctx, pool, userID)
	if err != nil {
		return err
	}
	now := time.Now().UTC()
	if gameType == "" {
		gameType = "tictactoe"
	}
	p.RecentGames = append(p.RecentGames, gameType)
	if len(p.RecentGames) > PetClassWindow {
		p.RecentGames = p.RecentGames[len(p.RecentGames)-PetClassWindow:]
	}
	p.GamesPlayed++
	p.Class = PetClassFromWindow(p.Class, p.RecentGames)
	p.Appearance = p.Class
	p.LastGameAt = &now
	p.Health = clampInt(p.Health+PetMatchCareHealth, 0, PetMaxHealth)
	p.Hunger = clampInt(p.Hunger-PetMatchCareHealth, 0, 100)
	until := now.Add(PetMatchHungerPause)
	if p.HungerPausedUntil == nil || until.After(*p.HungerPausedUntil) {
		// Короткая пауза от партии не перекрывает более длинную паузу золота.
		if p.HungerPausedUntil == nil || p.HungerPausedUntil.Before(now) {
			p.HungerPausedUntil = &until
		}
	}
	p.LastDecayAt = now
	refreshPetDerived(p)
	return savePet(ctx, pool, p)
}

// GrantPetWinBonus начисляет процентный бонус к уже выданной награде за победу.
func GrantPetWinBonus(ctx context.Context, pool *pgxpool.Pool, userID uuid.UUID, winAmount int) (int, error) {
	if pool == nil || userID == uuid.Nil || winAmount <= 0 {
		return 0, nil
	}
	p, err := GetPet(ctx, pool, userID)
	if err != nil {
		return 0, err
	}
	bonus := PetWinBonusBronze(winAmount, EffectivePetBonusPercent(p))
	now := time.Now().UTC()
	p.LastWinBaseBronze = winAmount
	p.LastWinBonusBronze = bonus
	p.LastWinAt = &now
	if err := savePet(ctx, pool, p); err != nil {
		return 0, err
	}
	if bonus > 0 {
		if err := AddCoins(ctx, pool, userID, bonus); err != nil {
			return 0, err
		}
	}
	return bonus, nil
}

// CreditWinReward выдаёт награду за победу и бонус питомца.
func CreditWinReward(ctx context.Context, pool *pgxpool.Pool, userID uuid.UUID, amountBronze int) error {
	if amountBronze <= 0 {
		return nil
	}
	if err := AddCoins(ctx, pool, userID, amountBronze); err != nil {
		return err
	}
	_, err := GrantPetWinBonus(ctx, pool, userID, amountBronze)
	return err
}

// TryPetFind проверяет фоновую находку во время партии.
func TryPetFind(ctx context.Context, pool *pgxpool.Pool, userID uuid.UUID, matchStartedAt time.Time, now time.Time) (*PetFind, error) {
	out := &PetFind{}
	if pool == nil {
		return out, nil
	}
	if !matchStartedAt.IsZero() && now.Sub(matchStartedAt) < PetFindMinMatch {
		return out, nil
	}
	p, err := GetPet(ctx, pool, userID)
	if err != nil {
		return nil, err
	}
	if p.LastFindAt != nil && now.Sub(*p.LastFindAt) < PetFindCooldown {
		return out, nil
	}
	chance := PetFindChancePercent(p.Stage, p.Health)
	if chance <= 0 || randIntn(100) >= chance {
		return out, nil
	}
	coin, amount := rollPetFindLoot()
	if err := AddCoins(ctx, pool, userID, amount); err != nil {
		return nil, err
	}
	p.LastFindAt = &now
	if err := savePet(ctx, pool, p); err != nil {
		return nil, err
	}
	bal, _ := GetBalance(ctx, pool, userID)
	out.Found = true
	out.Coin = coin
	out.AmountBronze = amount
	out.Balance = bal
	return out, nil
}

func rollPetFindLoot() (string, int) {
	n := randIntn(100)
	switch {
	case n < 2:
		return PetFoodGold, PetGoldCost
	case n < 18:
		return PetFoodSilver, PetSilverCost
	default:
		bronze := 8 + randIntn(18) // 8..25
		return PetFoodBronze, bronze
	}
}

// PetToJSON — полный снимок своего питомца.
func PetToJSON(p *Pet) map[string]any {
	if p == nil {
		return map[string]any{}
	}
	gamesShare := 0
	goldShare := 0
	if p.Progress > 0 {
		gamesShare = p.GamesPlayed * PetProgressPerGame
		if gamesShare > p.Progress {
			gamesShare = p.Progress
		}
		goldShare = p.GoldFed * PetProgressPerGold
		if goldShare > p.Progress {
			goldShare = p.Progress
		}
	}
	return map[string]any{
		"class":                 p.Class,
		"appearance":            p.Appearance,
		"stage":                 p.Stage,
		"health":                p.Health,
		"hunger":                p.Hunger,
		"max_health":            PetMaxHealth,
		"games_played":          p.GamesPlayed,
		"gold_fed":              p.GoldFed,
		"progress":              p.Progress,
		"bonus_percent":         p.BonusPercent,
		"effective_bonus":       EffectivePetBonusPercent(p),
		"games_progress":        gamesShare,
		"gold_progress":         goldShare,
		"last_fed_at":           p.LastFedAt.UTC().Format(time.RFC3339),
		"last_game_at":          formatTimePtr(p.LastGameAt),
		"hunger_paused_until":   formatTimePtr(p.HungerPausedUntil),
		"last_win_bonus_bronze": p.LastWinBonusBronze,
		"last_win_base_bronze":  p.LastWinBaseBronze,
		"last_win_at":           formatTimePtr(p.LastWinAt),
		"recent_games":          p.RecentGames,
		"class_map":             PetGameClass,
	}
}

func formatTimePtr(t *time.Time) any {
	if t == nil {
		return nil
	}
	return t.UTC().Format(time.RFC3339)
}
