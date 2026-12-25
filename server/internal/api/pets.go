package api

import (
	"encoding/json"
	"net/http"
	"strings"
	"time"

	"multigames/server/internal/store"

	"github.com/google/uuid"
	"github.com/jackc/pgx/v5/pgxpool"
	"github.com/redis/go-redis/v9"
)

// PetsHandler — свой питомец, кормление, чужой просмотр и фоновые находки.
type PetsHandler struct {
	Pool *pgxpool.Pool
	Rdb  *redis.Client
}

func (h *PetsHandler) ServeHTTP(w http.ResponseWriter, r *http.Request) {
	path := strings.TrimPrefix(r.URL.Path, "/api/pets")
	path = strings.Trim(path, "/")
	switch {
	case path == "" || path == "me":
		h.Me(w, r)
	case path == "feed":
		h.Feed(w, r)
	case path == "find-tick":
		h.FindTick(w, r)
	case strings.HasPrefix(path, "user/"):
		h.Public(w, r, strings.TrimPrefix(path, "user/"))
	default:
		WriteErr(w, r, http.StatusNotFound, "not found")
	}
}

// GET /api/pets/me
func (h *PetsHandler) Me(w http.ResponseWriter, r *http.Request) {
	if r.Method != http.MethodGet {
		WriteErr(w, r, http.StatusMethodNotAllowed, "Method not allowed")
		return
	}
	userID, ok := GetUserID(r.Context())
	if !ok {
		WriteErr(w, r, http.StatusUnauthorized, "unauthorized")
		return
	}
	pet, err := store.GetPet(r.Context(), h.Pool, userID)
	if err != nil {
		WriteErr(w, r, http.StatusInternalServerError, "server error")
		return
	}
	w.Header().Set("Content-Type", "application/json")
	w.Header().Set("Cache-Control", "no-store, no-cache")
	_ = json.NewEncoder(w).Encode(store.PetToJSON(pet))
}

// GET /api/pets/user/{id}
func (h *PetsHandler) Public(w http.ResponseWriter, r *http.Request, rawID string) {
	if r.Method != http.MethodGet {
		WriteErr(w, r, http.StatusMethodNotAllowed, "Method not allowed")
		return
	}
	if _, ok := GetUserID(r.Context()); !ok {
		WriteErr(w, r, http.StatusUnauthorized, "unauthorized")
		return
	}
	id, err := uuid.Parse(strings.TrimSpace(rawID))
	if err != nil {
		WriteErr(w, r, http.StatusBadRequest, "invalid user_id")
		return
	}
	pet, err := store.GetPetPublic(r.Context(), h.Pool, id)
	if err != nil {
		WriteErr(w, r, http.StatusInternalServerError, "server error")
		return
	}
	w.Header().Set("Content-Type", "application/json")
	_ = json.NewEncoder(w).Encode(pet)
}

type petFeedRequest struct {
	Food string `json:"food"`
}

// POST /api/pets/feed
func (h *PetsHandler) Feed(w http.ResponseWriter, r *http.Request) {
	if r.Method != http.MethodPost {
		WriteErr(w, r, http.StatusMethodNotAllowed, "Method not allowed")
		return
	}
	userID, ok := GetUserID(r.Context())
	if !ok {
		WriteErr(w, r, http.StatusUnauthorized, "unauthorized")
		return
	}
	var req petFeedRequest
	if err := json.NewDecoder(r.Body).Decode(&req); err != nil {
		WriteErr(w, r, http.StatusBadRequest, "invalid pet food")
		return
	}
	pet, balance, err := store.FeedPet(r.Context(), h.Pool, userID, strings.TrimSpace(req.Food))
	if err != nil {
		if err == store.ErrInsufficientFunds {
			WriteErr(w, r, http.StatusPaymentRequired, "insufficient funds")
			return
		}
		if err == store.ErrInvalidPetFood {
			WriteErr(w, r, http.StatusBadRequest, "invalid pet food")
			return
		}
		WriteErr(w, r, http.StatusInternalServerError, "server error")
		return
	}
	out := store.PetToJSON(pet)
	out["balance_bronze"] = balance
	w.Header().Set("Content-Type", "application/json")
	_ = json.NewEncoder(w).Encode(out)
}

type petFindTickRequest struct {
	GameID string `json:"game_id"`
}

// POST /api/pets/find-tick — фоновая проверка находки во время партии.
func (h *PetsHandler) FindTick(w http.ResponseWriter, r *http.Request) {
	if r.Method != http.MethodPost {
		WriteErr(w, r, http.StatusMethodNotAllowed, "Method not allowed")
		return
	}
	userID, ok := GetUserID(r.Context())
	if !ok {
		WriteErr(w, r, http.StatusUnauthorized, "unauthorized")
		return
	}
	var req petFindTickRequest
	_ = json.NewDecoder(r.Body).Decode(&req)
	gameID := strings.TrimSpace(req.GameID)
	startedAt := time.Time{}
	if h.Rdb != nil {
		active, err := h.Rdb.Get(r.Context(), userActiveGameKey(userID)).Result()
		if err != nil || strings.TrimSpace(active) == "" {
			w.Header().Set("Content-Type", "application/json")
			_ = json.NewEncoder(w).Encode(store.PetFind{})
			return
		}
		if gameID == "" {
			gameID = active
		}
		if gameID != active {
			w.Header().Set("Content-Type", "application/json")
			_ = json.NewEncoder(w).Encode(store.PetFind{})
			return
		}
		if raw, err := h.Rdb.HGet(r.Context(), "game:"+gameID, "started_at").Result(); err == nil {
			if t, ok := parseGameStartedAt(raw); ok {
				startedAt = t
			}
		}
	}
	find, err := store.TryPetFind(r.Context(), h.Pool, userID, startedAt, time.Now().UTC())
	if err != nil {
		WriteErr(w, r, http.StatusInternalServerError, "server error")
		return
	}
	w.Header().Set("Content-Type", "application/json")
	_ = json.NewEncoder(w).Encode(find)
}
