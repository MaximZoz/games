package api

import (
	"encoding/json"
	"net/http"
	"time"

	"multigames/server/internal/store"

	"github.com/jackc/pgx/v5/pgxpool"
)

type SeasonHandler struct {
	Pool *pgxpool.Pool
	Hub  *RealtimeHub
}

func (h *SeasonHandler) Get(w http.ResponseWriter, r *http.Request) {
	if r.Method != http.MethodGet {
		WriteErr(w, r, http.StatusMethodNotAllowed, "Method not allowed")
		return
	}
	userID, ok := GetUserID(r.Context())
	if !ok {
		WriteErr(w, r, http.StatusUnauthorized, "unauthorized")
		return
	}
	state, err := store.GetSeasonState(r.Context(), h.Pool, userID, time.Now().UTC())
	if err != nil {
		WriteErr(w, r, http.StatusInternalServerError, "server error")
		return
	}
	w.Header().Set("Content-Type", "application/json")
	w.Header().Set("Cache-Control", "no-store, no-cache")
	_ = json.NewEncoder(w).Encode(state)
}

type seasonClaimMilestoneBody struct {
	Year  int `json:"year"`
	Month int `json:"month"`
	Wins  int `json:"wins"`
}

func (h *SeasonHandler) ClaimMilestone(w http.ResponseWriter, r *http.Request) {
	if r.Method != http.MethodPost {
		WriteErr(w, r, http.StatusMethodNotAllowed, "Method not allowed")
		return
	}
	userID, ok := GetUserID(r.Context())
	if !ok {
		WriteErr(w, r, http.StatusUnauthorized, "unauthorized")
		return
	}
	var body seasonClaimMilestoneBody
	if err := json.NewDecoder(r.Body).Decode(&body); err != nil {
		WriteErr(w, r, http.StatusBadRequest, "invalid JSON")
		return
	}
	balance, reward, err := store.ClaimSeasonMilestone(r.Context(), h.Pool, userID, body.Year, body.Month, body.Wins, time.Now().UTC())
	if err != nil {
		switch err {
		case store.ErrSeasonMilestoneLocked, store.ErrSeasonMilestoneClaimed:
			WriteErr(w, r, http.StatusConflict, err.Error())
		default:
			WriteErr(w, r, http.StatusInternalServerError, "server error")
		}
		return
	}
	w.Header().Set("Content-Type", "application/json")
	_ = json.NewEncoder(w).Encode(map[string]int{
		"balance_bronze": balance,
		"reward_bronze":  reward,
	})
}

type seasonRewardBody struct {
	Year  int `json:"year"`
	Month int `json:"month"`
}

func (h *SeasonHandler) ClaimReward(w http.ResponseWriter, r *http.Request) {
	if r.Method != http.MethodPost {
		WriteErr(w, r, http.StatusMethodNotAllowed, "Method not allowed")
		return
	}
	userID, ok := GetUserID(r.Context())
	if !ok {
		WriteErr(w, r, http.StatusUnauthorized, "unauthorized")
		return
	}
	var body seasonRewardBody
	if err := json.NewDecoder(r.Body).Decode(&body); err != nil {
		WriteErr(w, r, http.StatusBadRequest, "invalid JSON")
		return
	}
	if err := store.ClaimSeasonReward(r.Context(), h.Pool, userID, body.Year, body.Month, time.Now().UTC()); err != nil {
		switch err {
		case store.ErrSeasonRewardOwned, store.ErrSeasonWinsShort, store.ErrSeasonRewardLocked:
			WriteErr(w, r, http.StatusConflict, err.Error())
		default:
			WriteErr(w, r, http.StatusInternalServerError, "server error")
		}
		return
	}
	w.Header().Set("Content-Type", "application/json")
	_ = json.NewEncoder(w).Encode(map[string]any{"ok": true, "code": store.SeasonRewardCode(body.Month)})
}

func (h *SeasonHandler) BuyReward(w http.ResponseWriter, r *http.Request) {
	if r.Method != http.MethodPost {
		WriteErr(w, r, http.StatusMethodNotAllowed, "Method not allowed")
		return
	}
	userID, ok := GetUserID(r.Context())
	if !ok {
		WriteErr(w, r, http.StatusUnauthorized, "unauthorized")
		return
	}
	var body seasonRewardBody
	if err := json.NewDecoder(r.Body).Decode(&body); err != nil {
		WriteErr(w, r, http.StatusBadRequest, "invalid JSON")
		return
	}
	balance, price, err := store.BuySeasonReward(r.Context(), h.Pool, userID, body.Year, body.Month, time.Now().UTC())
	if err != nil {
		switch err {
		case store.ErrSeasonRewardOwned, store.ErrSeasonRewardLocked, store.ErrSeasonWinsShort:
			WriteErr(w, r, http.StatusConflict, err.Error())
		case store.ErrInsufficientFunds:
			WriteErr(w, r, http.StatusPaymentRequired, "insufficient balance")
		default:
			WriteErr(w, r, http.StatusInternalServerError, "server error")
		}
		return
	}
	w.Header().Set("Content-Type", "application/json")
	_ = json.NewEncoder(w).Encode(map[string]int{
		"balance_bronze": balance,
		"price_bronze":   price,
	})
}
