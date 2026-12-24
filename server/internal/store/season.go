package store

import (
	"context"
	"encoding/json"
	"errors"
	"fmt"
	"strings"
	"time"

	"github.com/google/uuid"
	"github.com/jackc/pgx/v5"
	"github.com/jackc/pgx/v5/pgxpool"
)

const (
	SeasonTargetWins              = 18
	SeasonMinDurationSec          = 25
	SeasonMaxWinsPerOpponentDay   = 2
	SeasonBasePriceBronze         = 50 * 100 * BronzePerSilver // 50 золота
	SeasonPastPriceBronze         = 80 * 100 * BronzePerSilver // 80 золота
	SeasonMilestone5Bronze        = 5 * BronzePerSilver
	SeasonMilestone10Bronze       = 15 * BronzePerSilver
	SeasonMilestone15Bronze       = 30 * BronzePerSilver
	CollectionSeasonalBonusBronze = 3000
	CollectionSeasonBonusBronze   = 800
)

var (
	ErrSeasonMilestoneLocked  = errors.New("season milestone locked")
	ErrSeasonMilestoneClaimed = errors.New("season milestone already claimed")
	ErrSeasonRewardOwned      = errors.New("season reward already owned")
	ErrSeasonRewardLocked     = errors.New("season reward locked")
	ErrSeasonWinsShort        = errors.New("season wins not enough")
	ErrSeasonalShopBuy        = errors.New("seasonal reward uses season shop")
	ErrSeasonalNotTradable    = errors.New("seasonal reward cannot be traded")
)

// SeasonMilestones — промежуточные вехи монет; финал 18 — сезонная награда.
var SeasonMilestones = []int{5, 10, 15}

func SeasonMilestoneBronze(wins int) int {
	switch wins {
	case 5:
		return SeasonMilestone5Bronze
	case 10:
		return SeasonMilestone10Bronze
	case 15:
		return SeasonMilestone15Bronze
	default:
		return 0
	}
}

func SeasonMilestoneBit(wins int) int {
	switch wins {
	case 5:
		return 1
	case 10:
		return 2
	case 15:
		return 4
	default:
		return 0
	}
}

// UtcMonthStart — начало календарного месяца в UTC (как utcDate у ежедневных наград).
func UtcMonthStart(t time.Time) time.Time {
	u := t.UTC()
	return time.Date(u.Year(), u.Month(), 1, 0, 0, 0, 0, time.UTC)
}

func UtcMonthEnd(t time.Time) time.Time {
	return UtcMonthStart(t).AddDate(0, 1, 0)
}

func SeasonMonthKey(year, month int) string {
	return fmt.Sprintf("%04d-%02d", year, month)
}

// SeasonIDForMonth — большой сезон календарного месяца.
func SeasonIDForMonth(month int) string {
	switch month {
	case 12, 1, 2:
		return "winter"
	case 3, 4, 5:
		return "spring"
	case 6, 7, 8:
		return "summer"
	default:
		return "autumn"
	}
}

// SeasonStageForMonth — номер этапа внутри большого сезона (1..3).
func SeasonStageForMonth(month int) int {
	switch month {
	case 12, 3, 6, 9:
		return 1
	case 1, 4, 7, 10:
		return 2
	default:
		return 3
	}
}

func SeasonRewardCode(month int) string {
	return fmt.Sprintf("coll_season_%02d", month)
}

func SeasonMonthOpened(monthStart, launchedAt, now time.Time) bool {
	monthStart = UtcMonthStart(monthStart)
	now = now.UTC()
	if monthStart.After(now) {
		return false
	}
	return UtcMonthEnd(monthStart).After(launchedAt.UTC())
}

// SeasonTopUpPriceBronze — докуп текущего месяца пропорционально недостающим победам.
func SeasonTopUpPriceBronze(wins int) int {
	if wins < 0 {
		wins = 0
	}
	if wins >= SeasonTargetWins {
		return 0
	}
	remain := SeasonTargetWins - wins
	price := (SeasonBasePriceBronze*remain + SeasonTargetWins - 1) / SeasonTargetWins
	if price < BronzePerSilver {
		return BronzePerSilver
	}
	return price
}

func SeasonBaseGameID(gameID string) string {
	gameID = strings.TrimSpace(gameID)
	if i := strings.IndexByte(gameID, ':'); i > 0 {
		return gameID[:i]
	}
	return gameID
}

// SeasonWinEligible проверяет честную онлайн-победу против живого игрока.
func SeasonWinEligible(r GameResult) (winner, opponent uuid.UUID, ok bool) {
	if r.AgainstBot || r.WinnerUserID == nil {
		return uuid.Nil, uuid.Nil, false
	}
	if r.XUserID == uuid.Nil || r.OUserID == uuid.Nil {
		return uuid.Nil, uuid.Nil, false
	}
	reason := r.FinishReason
	if reason == "" {
		reason = "normal"
	}
	if reason != "normal" && reason != "timeout" {
		return uuid.Nil, uuid.Nil, false
	}
	if r.DurationSec < SeasonMinDurationSec {
		return uuid.Nil, uuid.Nil, false
	}
	winner = *r.WinnerUserID
	switch winner {
	case r.XUserID:
		opponent = r.OUserID
	case r.OUserID:
		opponent = r.XUserID
	default:
		return uuid.Nil, uuid.Nil, false
	}
	if opponent == uuid.Nil || opponent == winner {
		return uuid.Nil, uuid.Nil, false
	}
	return winner, opponent, true
}

func shopPayloadSet(payload []byte) string {
	if len(payload) == 0 {
		return ""
	}
	var m map[string]any
	if json.Unmarshal(payload, &m) != nil {
		return ""
	}
	s, _ := m["set"].(string)
	return s
}

func IsSeasonalCollectionPayload(payload []byte) bool {
	return shopPayloadSet(payload) == "seasonal"
}

func IsSeasonalCollectionCode(code string) bool {
	return strings.HasPrefix(code, "coll_season_")
}

// MaybeCreditSeasonWin начисляет +1 к месячной шкале, если партия проходит анти-фарм.
func MaybeCreditSeasonWin(ctx context.Context, pool *pgxpool.Pool, r GameResult, now time.Time) {
	winner, opponent, ok := SeasonWinEligible(r)
	if !ok || pool == nil {
		return
	}
	_ = creditSeasonWin(ctx, pool, winner, opponent, SeasonBaseGameID(r.GameID), now.UTC())
}

func creditSeasonWin(ctx context.Context, pool *pgxpool.Pool, winner, opponent uuid.UUID, gameID string, now time.Time) error {
	if gameID == "" {
		return nil
	}
	tx, err := pool.Begin(ctx)
	if err != nil {
		return err
	}
	defer tx.Rollback(ctx)

	year, month := now.Year(), int(now.Month())
	tag, err := tx.Exec(ctx, `
		INSERT INTO season_win_credits (user_id, game_id, year, month, opponent_id, credited_at)
		VALUES ($1, $2, $3, $4, $5, $6)
		ON CONFLICT (user_id, game_id) DO NOTHING`,
		winner, gameID, year, month, opponent, now)
	if err != nil {
		return err
	}
	if tag.RowsAffected() == 0 {
		return tx.Commit(ctx)
	}

	day := utcDate(now)
	var vsWins int
	err = tx.QueryRow(ctx, `
		INSERT INTO season_opponent_daily (user_id, opponent_id, utc_date, wins)
		VALUES ($1, $2, $3, 1)
		ON CONFLICT (user_id, opponent_id, utc_date)
		DO UPDATE SET wins = season_opponent_daily.wins + 1
		RETURNING wins`, winner, opponent, day).Scan(&vsWins)
	if err != nil {
		return err
	}
	if vsWins > SeasonMaxWinsPerOpponentDay {
		// Лимит исчерпан: откатываем запись кредита этой партии.
		if _, err := tx.Exec(ctx, `
			DELETE FROM season_win_credits WHERE user_id = $1 AND game_id = $2`, winner, gameID); err != nil {
			return err
		}
		if _, err := tx.Exec(ctx, `
			UPDATE season_opponent_daily SET wins = wins - 1
			WHERE user_id = $1 AND opponent_id = $2 AND utc_date = $3`, winner, opponent, day); err != nil {
			return err
		}
		return tx.Commit(ctx)
	}

	if _, err := tx.Exec(ctx, `
		INSERT INTO season_month_progress (user_id, year, month, wins, claimed_mask)
		VALUES ($1, $2, $3, 1, 0)
		ON CONFLICT (user_id, year, month)
		DO UPDATE SET wins = season_month_progress.wins + 1`, winner, year, month); err != nil {
		return err
	}
	return tx.Commit(ctx)
}

type SeasonMilestoneView struct {
	Wins         int  `json:"wins"`
	RewardBronze int  `json:"reward_bronze"`
	Reached      bool `json:"reached"`
	Claimed      bool `json:"claimed"`
}

type SeasonSlotView struct {
	Year         int    `json:"year"`
	Month        int    `json:"month"`
	Season       string `json:"season"`
	Stage        int    `json:"stage"`
	Code         string `json:"code"`
	Owned        bool   `json:"owned"`
	Wins         int    `json:"wins"`
	TargetWins   int    `json:"target_wins"`
	Opened       bool   `json:"opened"`
	Current      bool   `json:"current"`
	CanClaimWins bool   `json:"can_claim_wins"`
	CanBuy       bool   `json:"can_buy"`
	PriceBronze  int    `json:"price_bronze"`
	PastPrice    bool   `json:"past_price"`
}

type SeasonUnclaimedView struct {
	Year         int `json:"year"`
	Month        int `json:"month"`
	Wins         int `json:"wins"`
	RewardBronze int `json:"reward_bronze"`
}

type SeasonState struct {
	Year            int                   `json:"year"`
	Month           int                   `json:"month"`
	Season          string                `json:"season"`
	Stage           int                   `json:"stage"`
	StageCount      int                   `json:"stage_count"`
	StartsAt        string                `json:"starts_at"`
	EndsAt          string                `json:"ends_at"`
	Wins            int                   `json:"wins"`
	TargetWins      int                   `json:"target_wins"`
	OwnedCount      int                   `json:"owned_count"`
	OwnedTotal      int                   `json:"owned_total"`
	RewardOwned     bool                  `json:"reward_owned"`
	CanClaimReward  bool                  `json:"can_claim_reward"`
	TopUpPrice      int                   `json:"top_up_price_bronze"`
	BasePrice       int                   `json:"base_price_bronze"`
	PastPrice       int                   `json:"past_price_bronze"`
	LaunchedAt      string                `json:"launched_at"`
	Milestones      []SeasonMilestoneView `json:"milestones"`
	Slots           []SeasonSlotView      `json:"slots"`
	UnclaimedPast   []SeasonUnclaimedView `json:"unclaimed_past"`
	UnclaimedCount  int                   `json:"unclaimed_count"`
}

func seasonLaunchedAt(ctx context.Context, q interface {
	QueryRow(context.Context, string, ...any) pgx.Row
}) (time.Time, error) {
	var launched time.Time
	err := q.QueryRow(ctx, `SELECT launched_at FROM season_meta WHERE id = 1`).Scan(&launched)
	if err != nil {
		if errors.Is(err, pgx.ErrNoRows) {
			return time.Now().UTC(), nil
		}
		return time.Time{}, err
	}
	return launched.UTC(), nil
}

func loadSeasonProgress(ctx context.Context, q interface {
	Query(context.Context, string, ...any) (pgx.Rows, error)
}, userID uuid.UUID) (map[string]struct {
	Wins        int
	ClaimedMask int
}, error) {
	rows, err := q.Query(ctx, `
		SELECT year, month, wins, claimed_mask
		FROM season_month_progress WHERE user_id = $1`, userID)
	if err != nil {
		return nil, err
	}
	defer rows.Close()
	out := map[string]struct {
		Wins        int
		ClaimedMask int
	}{}
	for rows.Next() {
		var year, month, wins, mask int
		if err := rows.Scan(&year, &month, &wins, &mask); err != nil {
			return nil, err
		}
		out[SeasonMonthKey(year, month)] = struct {
			Wins        int
			ClaimedMask int
		}{Wins: wins, ClaimedMask: mask}
	}
	return out, rows.Err()
}

func ownedSeasonCodes(ctx context.Context, q interface {
	Query(context.Context, string, ...any) (pgx.Rows, error)
}, userID uuid.UUID) (map[string]bool, error) {
	rows, err := q.Query(ctx, `
		SELECT item_code FROM user_inventory
		WHERE user_id = $1 AND item_code LIKE 'coll_season_%'`, userID)
	if err != nil {
		return nil, err
	}
	defer rows.Close()
	out := map[string]bool{}
	for rows.Next() {
		var code string
		if err := rows.Scan(&code); err != nil {
			return nil, err
		}
		out[code] = true
	}
	return out, rows.Err()
}

func GetSeasonState(ctx context.Context, pool *pgxpool.Pool, userID uuid.UUID, now time.Time) (*SeasonState, error) {
	now = now.UTC()
	launched, err := seasonLaunchedAt(ctx, pool)
	if err != nil {
		return nil, err
	}
	progress, err := loadSeasonProgress(ctx, pool, userID)
	if err != nil {
		return nil, err
	}
	owned, err := ownedSeasonCodes(ctx, pool, userID)
	if err != nil {
		return nil, err
	}

	year, month := now.Year(), int(now.Month())
	start := UtcMonthStart(now)
	end := UtcMonthEnd(now)
	cur := progress[SeasonMonthKey(year, month)]
	rewardCode := SeasonRewardCode(month)
	rewardOwned := owned[rewardCode]

	milestones := make([]SeasonMilestoneView, 0, len(SeasonMilestones))
	unclaimed := 0
	for _, w := range SeasonMilestones {
		reached := cur.Wins >= w
		claimed := cur.ClaimedMask&SeasonMilestoneBit(w) != 0
		milestones = append(milestones, SeasonMilestoneView{
			Wins: w, RewardBronze: SeasonMilestoneBronze(w), Reached: reached, Claimed: claimed,
		})
		if reached && !claimed {
			unclaimed++
		}
	}

	slots := make([]SeasonSlotView, 0, 12)
	ownedCount := 0
	for m := 1; m <= 12; m++ {
		code := SeasonRewardCode(m)
		isOwned := owned[code]
		if isOwned {
			ownedCount++
		}
		slotYear := year
		slotStart := time.Date(slotYear, time.Month(m), 1, 0, 0, 0, 0, time.UTC)
		// Если месяц ещё не наступил в этом году — смотрим прошлый год только
		// когда этап уже хотя бы раз пересекался с запуском системы.
		opened := SeasonMonthOpened(slotStart, launched, now)
		if !opened {
			prevStart := slotStart.AddDate(-1, 0, 0)
			if SeasonMonthOpened(prevStart, launched, now) {
				opened = true
				slotYear = prevStart.Year()
				slotStart = prevStart
			}
		}
		current := slotStart.Year() == year && m == month && UtcMonthStart(now).Equal(slotStart)
		wins := 0
		if p, ok := progress[SeasonMonthKey(slotStart.Year(), m)]; ok {
			wins = p.Wins
		} else if current {
			wins = cur.Wins
		}
		canClaim := !isOwned && wins >= SeasonTargetWins && opened
		canBuy := false
		price := 0
		past := false
		if !isOwned && opened && !canClaim {
			if current {
				canBuy = true
				price = SeasonTopUpPriceBronze(wins)
			} else if UtcMonthEnd(slotStart).Before(now) || UtcMonthEnd(slotStart).Equal(now) {
				canBuy = true
				price = SeasonPastPriceBronze
				past = true
			}
		}
		slots = append(slots, SeasonSlotView{
			Year: slotStart.Year(), Month: m, Season: SeasonIDForMonth(m), Stage: SeasonStageForMonth(m),
			Code: code, Owned: isOwned, Wins: wins, TargetWins: SeasonTargetWins,
			Opened: opened, Current: current, CanClaimWins: canClaim, CanBuy: canBuy,
			PriceBronze: price, PastPrice: past,
		})
	}

	var unclaimedPast []SeasonUnclaimedView
	for key, p := range progress {
		var y, m int
		if _, err := fmt.Sscanf(key, "%d-%d", &y, &m); err != nil {
			continue
		}
		if y == year && m == month {
			continue
		}
		for _, w := range SeasonMilestones {
			if p.Wins >= w && p.ClaimedMask&SeasonMilestoneBit(w) == 0 {
				unclaimedPast = append(unclaimedPast, SeasonUnclaimedView{
					Year: y, Month: m, Wins: w, RewardBronze: SeasonMilestoneBronze(w),
				})
				unclaimed++
			}
		}
	}

	canClaimReward := !rewardOwned && cur.Wins >= SeasonTargetWins
	if canClaimReward {
		unclaimed++
	}

	return &SeasonState{
		Year: year, Month: month, Season: SeasonIDForMonth(month), Stage: SeasonStageForMonth(month),
		StageCount: 3, StartsAt: start.Format(time.RFC3339), EndsAt: end.Format(time.RFC3339),
		Wins: cur.Wins, TargetWins: SeasonTargetWins, OwnedCount: ownedCount, OwnedTotal: 12,
		RewardOwned: rewardOwned, CanClaimReward: canClaimReward,
		TopUpPrice: SeasonTopUpPriceBronze(cur.Wins), BasePrice: SeasonBasePriceBronze,
		PastPrice: SeasonPastPriceBronze, LaunchedAt: launched.Format(time.RFC3339),
		Milestones: milestones, Slots: slots, UnclaimedPast: unclaimedPast, UnclaimedCount: unclaimed,
	}, nil
}

func ClaimSeasonMilestone(ctx context.Context, pool *pgxpool.Pool, userID uuid.UUID, year, month, wins int, now time.Time) (balance, reward int, err error) {
	bit := SeasonMilestoneBit(wins)
	reward = SeasonMilestoneBronze(wins)
	if bit == 0 || reward <= 0 {
		return 0, 0, ErrSeasonMilestoneLocked
	}
	tx, err := pool.Begin(ctx)
	if err != nil {
		return 0, 0, err
	}
	defer tx.Rollback(ctx)

	var gotWins, mask int
	err = tx.QueryRow(ctx, `
		SELECT wins, claimed_mask FROM season_month_progress
		WHERE user_id = $1 AND year = $2 AND month = $3
		FOR UPDATE`, userID, year, month).Scan(&gotWins, &mask)
	if err != nil {
		if errors.Is(err, pgx.ErrNoRows) {
			return 0, 0, ErrSeasonMilestoneLocked
		}
		return 0, 0, err
	}
	if gotWins < wins {
		return 0, 0, ErrSeasonMilestoneLocked
	}
	if mask&bit != 0 {
		return 0, 0, ErrSeasonMilestoneClaimed
	}
	if _, err := tx.Exec(ctx, `
		UPDATE season_month_progress SET claimed_mask = claimed_mask | $4
		WHERE user_id = $1 AND year = $2 AND month = $3`, userID, year, month, bit); err != nil {
		return 0, 0, err
	}
	if _, err := tx.Exec(ctx, `
		UPDATE users SET balance_bronze = balance_bronze + $2, updated_at = now()
		WHERE id = $1`, userID, reward); err != nil {
		return 0, 0, err
	}
	if err := tx.QueryRow(ctx, `SELECT balance_bronze FROM users WHERE id = $1`, userID).Scan(&balance); err != nil {
		return 0, 0, err
	}
	if err := tx.Commit(ctx); err != nil {
		return 0, 0, err
	}
	_ = now
	return balance, reward, nil
}

func grantSeasonReward(ctx context.Context, tx pgx.Tx, userID uuid.UUID, code string) error {
	_, err := tx.Exec(ctx, `
		INSERT INTO user_inventory (user_id, item_code, quantity)
		VALUES ($1, $2, 1)
		ON CONFLICT (user_id, item_code) DO NOTHING`, userID, code)
	return err
}

func ClaimSeasonReward(ctx context.Context, pool *pgxpool.Pool, userID uuid.UUID, year, month int, now time.Time) error {
	if month < 1 || month > 12 {
		return ErrSeasonRewardLocked
	}
	tx, err := pool.Begin(ctx)
	if err != nil {
		return err
	}
	defer tx.Rollback(ctx)

	code := SeasonRewardCode(month)
	var owned bool
	if err := tx.QueryRow(ctx, `
		SELECT EXISTS (SELECT 1 FROM user_inventory WHERE user_id = $1 AND item_code = $2)`,
		userID, code).Scan(&owned); err != nil {
		return err
	}
	if owned {
		return ErrSeasonRewardOwned
	}
	var wins int
	err = tx.QueryRow(ctx, `
		SELECT wins FROM season_month_progress
		WHERE user_id = $1 AND year = $2 AND month = $3`, userID, year, month).Scan(&wins)
	if err != nil && !errors.Is(err, pgx.ErrNoRows) {
		return err
	}
	if wins < SeasonTargetWins {
		return ErrSeasonWinsShort
	}
	if err := grantSeasonReward(ctx, tx, userID, code); err != nil {
		return err
	}
	_ = now
	return tx.Commit(ctx)
}

func BuySeasonReward(ctx context.Context, pool *pgxpool.Pool, userID uuid.UUID, year, month int, now time.Time) (balance, price int, err error) {
	if month < 1 || month > 12 || year < 1 {
		return 0, 0, ErrSeasonRewardLocked
	}
	now = now.UTC()
	tx, err := pool.Begin(ctx)
	if err != nil {
		return 0, 0, err
	}
	defer tx.Rollback(ctx)

	launched, err := seasonLaunchedAt(ctx, tx)
	if err != nil {
		return 0, 0, err
	}
	monthStart := time.Date(year, time.Month(month), 1, 0, 0, 0, 0, time.UTC)
	if !SeasonMonthOpened(monthStart, launched, now) {
		return 0, 0, ErrSeasonRewardLocked
	}
	code := SeasonRewardCode(month)
	var owned bool
	if err := tx.QueryRow(ctx, `
		SELECT EXISTS (SELECT 1 FROM user_inventory WHERE user_id = $1 AND item_code = $2)`,
		userID, code).Scan(&owned); err != nil {
		return 0, 0, err
	}
	if owned {
		return 0, 0, ErrSeasonRewardOwned
	}

	var wins int
	_ = tx.QueryRow(ctx, `
		SELECT wins FROM season_month_progress
		WHERE user_id = $1 AND year = $2 AND month = $3`, userID, year, month).Scan(&wins)

	current := UtcMonthStart(now).Equal(monthStart)
	ended := !UtcMonthEnd(monthStart).After(now)
	switch {
	case current:
		if wins >= SeasonTargetWins {
			return 0, 0, ErrSeasonWinsShort
		}
		price = SeasonTopUpPriceBronze(wins)
	case ended:
		price = SeasonPastPriceBronze
	default:
		return 0, 0, ErrSeasonRewardLocked
	}

	r, err := tx.Exec(ctx, `
		UPDATE users SET balance_bronze = balance_bronze - $2, updated_at = now()
		WHERE id = $1 AND balance_bronze >= $2`, userID, price)
	if err != nil {
		return 0, 0, err
	}
	if r.RowsAffected() == 0 {
		return 0, 0, ErrInsufficientFunds
	}
	if err := grantSeasonReward(ctx, tx, userID, code); err != nil {
		return 0, 0, err
	}
	if err := tx.QueryRow(ctx, `SELECT balance_bronze FROM users WHERE id = $1`, userID).Scan(&balance); err != nil {
		return 0, 0, err
	}
	if err := tx.Commit(ctx); err != nil {
		return 0, 0, err
	}
	return balance, price, nil
}
