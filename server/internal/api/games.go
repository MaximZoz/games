package api

import (
	"context"
	"encoding/json"
	"fmt"
	"math/rand"
	"net/http"
	"sort"
	"strconv"
	"strings"
	"time"

	"multigames/server/internal/chess"
	"multigames/server/internal/domino"
	"multigames/server/internal/durak"
	"multigames/server/internal/gameengine"
	"multigames/server/internal/gameregistry"
	"multigames/server/internal/i18n"
	"multigames/server/internal/nardy"
	"multigames/server/internal/poker"
	"multigames/server/internal/store"
	"multigames/server/internal/uno"

	"github.com/google/uuid"
	"github.com/jackc/pgx/v5/pgxpool"
	"github.com/redis/go-redis/v9"
)

const (
	lobbyStatusWaitingInvite    = "waiting_invite"
	lobbyStatusWaitingMatchmake = "waiting_matchmake"
	lobbyStatusInGame           = "in_game"
	gameStatusActive            = "active"
	gameStatusXWon              = "x_won"
	gameStatusOWon              = "o_won"
	gameStatusTWon              = "t_won"
	gameStatusSWon              = "s_won"
	gameStatusDraw              = "draw"
	lobbyTTL                    = 10 * time.Minute
	botUserID                   = "bot:ttt"
)

// turn_time_sec: 0=unlimited, 20, 60, 600
var validTurnTimeSec = map[int]bool{0: true, 20: true, 60: true, 600: true}

// legacy grid sizes (старые клиенты); новые режимы задаются variant.
var validGridSize = map[int]bool{3: true, 4: true, 5: true, 6: true, 7: true, 8: true, 9: true, 10: true, 15: true}

func matchmakeKey(turnTimeSec, gridSize int, swapRule, firstMoveRestriction bool, stakeBronze int) string {
	// Устарело: оставляем для LeaveLobby cleanup старых ключей.
	_ = swapRule
	_ = firstMoveRestriction
	return "tictactoe:matchmake:" + strconv.Itoa(turnTimeSec) + ":" + strconv.Itoa(gridSize) + ":0:0:" + strconv.Itoa(stakeBronze)
}

type GamesHandler struct {
	Pool        *pgxpool.Pool
	Rdb         *redis.Client
	Hub         *RealtimeHub
	Broadcaster *GamesBroadcaster
	Push        *WebPushSender
	// Registry — каталог игр (метаданные/политики). Lifecycle пока в этом handler.
	Registry *gameregistry.Registry
}

func (h *GamesHandler) games() *gameregistry.Registry {
	if h.Registry != nil {
		return h.Registry
	}
	return gameregistry.Default()
}

type CreateLobbyBody struct {
	Mode                 string `json:"mode"`                   // "invite" | "matchmake"
	TurnTimeSec          int    `json:"turn_time_sec"`          // 0=unlimited, 10, 30, 60, 600
	Variant              string `json:"variant"`                // classic|gomoku|ultimate|multi3|multi4
	GridSize             int    `json:"grid_size"`              // legacy; перекрывается variant
	SwapRule             bool   `json:"swap_rule"`              // deprecated, игнорируется
	FirstMoveRestriction bool   `json:"first_move_restriction"` // deprecated, игнорируется
	StakeBronze          int    `json:"stake_bronze"`           // ставка в бронзовых (мин 2)
}

type InviteBody struct {
	FriendUserID string `json:"friend_user_id"`
}

type MoveBody struct {
	Cell int `json:"cell"` // 0 to N*N-1
}

type LobbyPlayerItem struct {
	ID          string  `json:"id"`
	DisplayName string  `json:"display_name,omitempty"`
	AvatarKind  string  `json:"avatar_kind,omitempty"`
	AvatarValue *string `json:"avatar_value,omitempty"`
}

type LobbyItem struct {
	ID           string            `json:"id"`
	CreatorID    string            `json:"creator_id"`
	CreatorName  string            `json:"creator_name,omitempty"`
	OpponentID   *string           `json:"opponent_id,omitempty"`
	Status       string            `json:"status"`
	Mode         string            `json:"mode,omitempty"`
	GameID       *string           `json:"game_id,omitempty"`
	CreatedAt    string            `json:"created_at"`
	TurnTimeSec  int               `json:"turn_time_sec,omitempty"`
	Variant      string            `json:"variant,omitempty"`
	GridSize     int               `json:"grid_size,omitempty"`
	MaxPlayers   int               `json:"max_players,omitempty"`
	PlayersCount int               `json:"players_count,omitempty"`
	PlayerIDs    []string          `json:"player_ids,omitempty"`
	Players      []LobbyPlayerItem `json:"players,omitempty"`
	// Invited — кому уже ушло приглашение. Нужен, чтобы в своей игре был
	// виден приглашённый соперник, даже если его нет в друзьях (реванш).
	Invited              []LobbyPlayerItem `json:"invited,omitempty"`
	ChatID               string            `json:"chat_id,omitempty"`
	SwapRule             bool              `json:"swap_rule,omitempty"`              // deprecated
	FirstMoveRestriction bool              `json:"first_move_restriction,omitempty"` // deprecated
	StakeBronze          int               `json:"stake_bronze,omitempty"`

	// Общие поля по типу игры: клиент роутит и рисует правила по ним.
	GameType string `json:"game_type,omitempty"`
	// Durak-специфика.
	DeckSize int    `json:"deck_size,omitempty"`
	GameMode string `json:"game_mode,omitempty"`
}

type GameStateItem struct {
	ID                   string   `json:"id"`
	Board                []string `json:"board"` // клетки: "", "x", "o", "t", "s"
	Variant              string   `json:"variant,omitempty"`
	GridSize             int      `json:"grid_size,omitempty"`
	Turn                 string   `json:"turn"` // mark
	Winner               *string  `json:"winner,omitempty"`
	Status               string   `json:"status"`
	Forfeit              bool     `json:"forfeit,omitempty"`
	Timeout              bool     `json:"timeout,omitempty"`
	TurnTimeSec          int      `json:"turn_time_sec,omitempty"`
	TurnDeadline         *int64   `json:"turn_deadline,omitempty"`
	WinningCells         []int    `json:"winning_cells,omitempty"`
	XUserID              string   `json:"x_user_id"`
	OUserID              string   `json:"o_user_id"`
	TUserID              string   `json:"t_user_id,omitempty"`
	SUserID              string   `json:"s_user_id,omitempty"`
	NextBoard            *int     `json:"next_board,omitempty"` // ultimate: -1|0..8
	MetaBoard            []string `json:"meta_board,omitempty"`
	MaxPlayers           int      `json:"max_players,omitempty"`
	SwapRule             bool     `json:"swap_rule,omitempty"`
	FirstMoveRestriction bool     `json:"first_move_restriction,omitempty"`
	CanSwap              bool     `json:"can_swap,omitempty"` // всегда false
	StakeBronze          int      `json:"stake_bronze,omitempty"`
	// Кто предложил ничью (user id); пусто — предложения нет.
	DrawOfferBy     string   `json:"draw_offer_by,omitempty"`
	ChatID          string   `json:"chat_id,omitempty"`
	EliminatedMarks []string `json:"eliminated_marks,omitempty"`
	XDisplayName    *string  `json:"x_display_name,omitempty"`
	ODisplayName    *string  `json:"o_display_name,omitempty"`
	TDisplayName    *string  `json:"t_display_name,omitempty"`
	SDisplayName    *string  `json:"s_display_name,omitempty"`
	XAvatarKind     string   `json:"x_avatar_kind,omitempty"`
	XAvatarValue    *string  `json:"x_avatar_value,omitempty"`
	XFrameColor     string   `json:"x_frame_color,omitempty"`
	XFrameCode      string   `json:"x_frame_code,omitempty"`
	OAvatarKind     string   `json:"o_avatar_kind,omitempty"`
	OAvatarValue    *string  `json:"o_avatar_value,omitempty"`
	OFrameColor     string   `json:"o_frame_color,omitempty"`
	OFrameCode      string   `json:"o_frame_code,omitempty"`
	TAvatarKind     string   `json:"t_avatar_kind,omitempty"`
	TAvatarValue    *string  `json:"t_avatar_value,omitempty"`
	TFrameColor     string   `json:"t_frame_color,omitempty"`
	TFrameCode      string   `json:"t_frame_code,omitempty"`
	SAvatarKind     string   `json:"s_avatar_kind,omitempty"`
	SAvatarValue    *string  `json:"s_avatar_value,omitempty"`
	SFrameColor     string   `json:"s_frame_color,omitempty"`
	SFrameCode      string   `json:"s_frame_code,omitempty"`
}

type gameUserLookup func(context.Context, uuid.UUID) (*store.User, error)

func addGamePlayerMetadata(ctx context.Context, payload map[string]any, xUserID, oUserID string, lookup gameUserLookup) {
	addGamePlayerMetadataSides(ctx, payload, map[string]string{"x": xUserID, "o": oUserID}, lookup)
}

func addGamePlayerMetadataSides(ctx context.Context, payload map[string]any, sides map[string]string, lookup gameUserLookup) {
	for side, userID := range sides {
		userID = strings.TrimSpace(userID)
		if userID == "" {
			continue
		}
		if isBot(userID) {
			payload[side+"_display_name"] = "Бот"
			continue
		}
		userUUID, err := uuid.Parse(userID)
		if err != nil {
			continue
		}
		user, err := lookup(ctx, userUUID)
		if err != nil || user == nil {
			continue
		}
		if user.DisplayName != nil && *user.DisplayName != "" {
			payload[side+"_display_name"] = *user.DisplayName
		}
		if user.AvatarKind != "" {
			payload[side+"_avatar_kind"] = user.AvatarKind
		}
		if user.AvatarValue != nil {
			payload[side+"_avatar_value"] = *user.AvatarValue
		}
	}
}

func (h *GamesHandler) addGamePlayerMetadata(ctx context.Context, payload map[string]any, xUserID, oUserID string) {
	h.addGamePlayerMetadataFromMap(ctx, payload, map[string]string{
		"x": xUserID,
		"o": oUserID,
	})
}

func (h *GamesHandler) addGamePlayerMetadataFromMap(ctx context.Context, payload map[string]any, sides map[string]string) {
	addGamePlayerMetadataSides(ctx, payload, sides, func(ctx context.Context, userID uuid.UUID) (*store.User, error) {
		return store.GetUserByID(ctx, h.Pool, userID)
	})
	ids := make([]uuid.UUID, 0, len(sides))
	for _, uid := range sides {
		if isBot(uid) {
			continue
		}
		if u, e := uuid.Parse(uid); e == nil {
			ids = append(ids, u)
		}
	}
	frames, err := store.EquippedFramesMap(ctx, h.Pool, ids)
	if err != nil {
		return
	}
	for side, uid := range sides {
		if isBot(uid) {
			continue
		}
		u, e := uuid.Parse(uid)
		if e != nil {
			continue
		}
		if f, ok := frames[u]; ok {
			payload[side+"_frame_color"] = f.Color
			payload[side+"_frame_code"] = f.Code
		}
	}
}

func (h *GamesHandler) addGamePlayerFrames(ctx context.Context, payload map[string]any, xUserID, oUserID string) {
	ids := make([]uuid.UUID, 0, 2)
	var xID, oID uuid.UUID
	var xOK, oOK bool
	if !isBot(xUserID) {
		if id, err := uuid.Parse(xUserID); err == nil {
			xID, xOK = id, true
			ids = append(ids, id)
		}
	}
	if !isBot(oUserID) {
		if id, err := uuid.Parse(oUserID); err == nil {
			oID, oOK = id, true
			ids = append(ids, id)
		}
	}
	if len(ids) == 0 {
		return
	}
	frames, err := store.EquippedFramesMap(ctx, h.Pool, ids)
	if err != nil {
		return
	}
	if xOK {
		if f, ok := frames[xID]; ok {
			payload["x_frame_color"] = f.Color
			payload["x_frame_code"] = f.Code
		}
	}
	if oOK {
		if f, ok := frames[oID]; ok {
			payload["o_frame_color"] = f.Color
			payload["o_frame_code"] = f.Code
		}
	}
}

func (h *GamesHandler) requireRedis(w http.ResponseWriter, r *http.Request) bool {
	if h.Rdb == nil {
		WriteErr(w, r, http.StatusServiceUnavailable, "games service unavailable (Redis required)")
		return false
	}
	return true
}

func (h *GamesHandler) ServeHTTP(w http.ResponseWriter, r *http.Request) {
	// Настройки создания игры живут в Postgres и не зависят от Redis.
	if r.URL.Path == "/api/games/settings" {
		h.GameSettings(w, r)
		return
	}
	// Статистика и head-to-head тоже в Postgres — работают без Redis.
	if r.URL.Path == "/api/games/stats" && r.Method == http.MethodGet {
		h.GetStats(w, r)
		return
	}
	if r.URL.Path == "/api/games/head-to-head" && r.Method == http.MethodGet {
		h.GetHeadToHead(w, r)
		return
	}
	if !h.requireRedis(w, r) {
		return
	}
	// Активные приглашения текущего пользователя (после reconnect).
	if r.URL.Path == "/api/games/invites" && r.Method == http.MethodGet {
		h.ListPendingInvites(w, r)
		return
	}
	if strings.HasPrefix(r.URL.Path, "/api/games/battleship/") {
		h.serveBattleship(w, r)
		return
	}
	if strings.HasPrefix(r.URL.Path, "/api/games/durak/") {
		h.serveDurak(w, r)
		return
	}
	if strings.HasPrefix(r.URL.Path, "/api/games/poker/") {
		h.servePoker(w, r)
		return
	}
	if strings.HasPrefix(r.URL.Path, "/api/games/uno/") {
		h.serveUno(w, r)
		return
	}
	if strings.HasPrefix(r.URL.Path, "/api/games/nardy/") {
		h.serveNardy(w, r)
		return
	}
	if strings.HasPrefix(r.URL.Path, "/api/games/checkers/") {
		h.serveCheckers(w, r)
		return
	}
	if strings.HasPrefix(r.URL.Path, "/api/games/chess/") {
		h.serveChess(w, r)
		return
	}
	if strings.HasPrefix(r.URL.Path, "/api/games/domino/") {
		h.serveDomino(w, r)
		return
	}
	path := strings.TrimPrefix(r.URL.Path, "/api/games/tictactoe/")
	parts := strings.Split(path, "/")

	switch {
	case path == "active" && r.Method == http.MethodGet:
		h.GetActive(w, r)
		return
	case path == "lobby" && r.Method == http.MethodPost:
		h.CreateLobby(w, r)
		return
	case path == "rematch" && r.Method == http.MethodPost:
		h.Rematch(w, r)
		return
	case path == "lobbies" && r.Method == http.MethodGet:
		h.ListLobbies(w, r)
		return
	case len(parts) >= 2 && parts[0] == "lobby":
		lobbyID := parts[1]
		if lobbyID == "" {
			WriteErr(w, r, http.StatusBadRequest, "lobby id required")
			return
		}
		switch {
		case len(parts) == 2 && r.Method == http.MethodGet:
			h.GetLobby(w, r, lobbyID)
		case len(parts) == 3 && parts[2] == "invite" && r.Method == http.MethodPost:
			h.InviteToLobby(w, r, lobbyID)
		case len(parts) == 3 && parts[2] == "join" && r.Method == http.MethodPost:
			h.JoinLobby(w, r, lobbyID)
		case len(parts) == 3 && parts[2] == "leave" && r.Method == http.MethodPost:
			h.LeaveLobby(w, r, lobbyID)
		case len(parts) == 3 && parts[2] == "decline" && r.Method == http.MethodPost:
			h.DeclineInvite(w, r, lobbyID)
		case len(parts) == 3 && parts[2] == "matchmake" && r.Method == http.MethodPost:
			h.StartLobbyMatchmake(w, r, lobbyID)
		case len(parts) == 3 && parts[2] == "cancel-invite" && r.Method == http.MethodPost:
			h.CancelInvite(w, r, lobbyID)
		default:
			WriteErr(w, r, http.StatusNotFound, "not found")
		}
		return
	case len(parts) >= 2 && parts[0] == "game":
		gameID := parts[1]
		if gameID == "" {
			WriteErr(w, r, http.StatusBadRequest, "game id required")
			return
		}
		h.callGame(w, r, gameID, func(w http.ResponseWriter, r *http.Request) {
			switch {
			case len(parts) == 2 && r.Method == http.MethodGet:
				h.GetGame(w, r, gameID)
			case len(parts) == 3 && parts[2] == "move" && r.Method == http.MethodPost:
				h.MakeMove(w, r, gameID)
			case len(parts) == 3 && parts[2] == "swap" && r.Method == http.MethodPost:
				h.SwapSides(w, r, gameID)
			case len(parts) == 3 && parts[2] == "forfeit" && r.Method == http.MethodPost:
				h.ForfeitGame(w, r, gameID)
			case len(parts) == 3 && parts[2] == "draw-offer" && r.Method == http.MethodPost:
				h.OfferDraw(w, r, gameID)
			case len(parts) == 3 && parts[2] == "draw-accept" && r.Method == http.MethodPost:
				h.AcceptDraw(w, r, gameID)
			default:
				WriteErr(w, r, http.StatusNotFound, "not found")
			}
		})
		return
	}

	WriteErr(w, r, http.StatusNotFound, "not found")
}

func currentUserIDFromGames(r *http.Request) (uuid.UUID, bool) {
	return GetUserID(r.Context())
}

func (h *GamesHandler) CreateLobby(w http.ResponseWriter, r *http.Request) {
	userID, ok := currentUserIDFromGames(r)
	if !ok {
		WriteErr(w, r, http.StatusUnauthorized, "unauthorized")
		return
	}

	var body CreateLobbyBody
	if err := json.NewDecoder(r.Body).Decode(&body); err != nil {
		WriteErr(w, r, http.StatusBadRequest, "invalid JSON")
		return
	}
	mode := strings.TrimSpace(strings.ToLower(body.Mode))
	if mode != "invite" && mode != "matchmake" {
		WriteErr(w, r, http.StatusBadRequest, "mode must be invite or matchmake")
		return
	}
	stakeBronze := body.StakeBronze
	if stakeBronze < 2 {
		stakeBronze = 2
	}
	ctx := r.Context()
	mayStake, err := store.UserMayStake(ctx, h.Pool, userID, stakeBronze)
	if err != nil {
		WriteErr(w, r, http.StatusInternalServerError, "server error")
		return
	}
	if !mayStake {
		WriteErr(w, r, http.StatusForbidden, "stake not unlocked")
		return
	}
	balance, err := store.GetBalance(ctx, h.Pool, userID)
	if err != nil {
		WriteErr(w, r, http.StatusInternalServerError, "server error")
		return
	}
	if balance < stakeBronze {
		WriteErr(w, r, http.StatusPaymentRequired, "insufficient balance")
		return
	}
	turnTimeSec := body.TurnTimeSec
	if !validTurnTimeSec[turnTimeSec] {
		WriteErr(w, r, http.StatusBadRequest, "turn_time_sec must be 0, 20, 60 or 600")
		return
	}
	cfg, variant := resolveVariantConfig(body.Variant, body.GridSize)
	gridSize := cfg.GridSize
	// Смена сторон / запрет центра удалены.
	swapRule := false
	firstMoveRestriction := false
	// multi «Найти игру»: mode остаётся matchmake (публичное лобби),
	// статус waiting_invite — чтобы добирать игроков до N через JoinLobby.
	openMultiFind := cfg.MaxPlayers > 2 && mode == "matchmake"

	// Уже в живой партии — нельзя создавать/матчмейкать новую.
	if h.blockingActiveGameID(ctx, userID) != "" {
		WriteErr(w, r, http.StatusConflict, "finish your current game first")
		return
	}

	// Multi find: схлопнуть с уже открытым лобби тех же правил (2/3, 3/4…).
	if openMultiFind {
		lockKey := fmt.Sprintf("open_multi_lock:%d:%s:%d", turnTimeSec, variant, stakeBronze)
		locked, _ := h.Rdb.SetNX(ctx, lockKey, "1", 5*time.Second).Result()
		if locked {
			defer h.Rdb.Del(ctx, lockKey)
		}
		if existingID := h.findOpenMultiLobbyID(ctx, userID, turnTimeSec, string(variant), stakeBronze, cfg.MaxPlayers); existingID != "" {
			if h.mergeIntoOpenMultiLobby(w, r, ctx, userID, existingID, turnTimeSec, variant, gridSize, stakeBronze, cfg) {
				return
			}
			// Лобби успели закрыть — создаём новое ниже.
		}
	}

	if mode == "matchmake" && !openMultiFind {
		otherEntry, err := h.Rdb.RPop(ctx, matchmakeKeyVariant(turnTimeSec, variant, stakeBronze)).Result()
		if err == nil && otherEntry != "" {
			parts := strings.SplitN(otherEntry, ":", 2)
			otherUserID := parts[0]
			otherLobbyID := ""
			if len(parts) > 1 {
				otherLobbyID = parts[1]
			}
			otherUUID, err := uuid.Parse(otherUserID)
			if err == nil && otherUUID != userID {
				// Переиспользуем лобби ожидающего: он сидит на /lobby/{id},
				// и клиент принимает game_started только с тем же lobby_id.
				reuseLobbyID := ""
				if otherLobbyID != "" {
					lm, lerr := h.Rdb.HGetAll(ctx, "lobby:"+otherLobbyID).Result()
					if lerr == nil && len(lm) > 0 && lm["status"] == lobbyStatusWaitingMatchmake {
						reuseLobbyID = otherLobbyID
					} else {
						h.Rdb.Del(ctx, "lobby:"+otherLobbyID)
						h.forgetLobby(otherLobbyID)
					}
				}
				gameID, lobbyID, err := h.createGameFromMatch(ctx, userID, otherUUID, reuseLobbyID, turnTimeSec, gridSize, swapRule, firstMoveRestriction, stakeBronze, string(variant))
				if err != nil {
					if err == store.ErrStakeNotAllowed {
						WriteErr(w, r, http.StatusForbidden, "stake not unlocked")
						return
					}
					WriteErr(w, r, http.StatusInternalServerError, "server error")
					return
				}
				clearUserActiveLobby(ctx, h.Rdb, userID)
				clearUserActiveLobby(ctx, h.Rdb, otherUUID)
				setUserActiveGame(ctx, h.Rdb, userID, gameID)
				setUserActiveGame(ctx, h.Rdb, otherUUID, gameID)
				h.publishGameStarted([]uuid.UUID{userID, otherUUID}, gameID, lobbyID)
				writeJSON(w, http.StatusOK, map[string]any{
					"lobby_id": lobbyID,
					"game_id":  gameID,
					"matched":  true,
				})
				return
			}
		}
	}

	lobbyID := uuid.New().String()
	h.rememberLobby(lobbyID)
	status := lobbyStatusWaitingInvite
	if mode == "matchmake" && !openMultiFind {
		status = lobbyStatusWaitingMatchmake
	}

	key := "lobby:" + lobbyID
	now := time.Now().UTC().Format(time.RFC3339Nano)
	pipe := h.Rdb.Pipeline()
	pipe.HSet(ctx, key,
		"game_type", "tictactoe",
		"creator_id", userID.String(),
		"status", status,
		"created_at", now,
		"mode", mode,
		"turn_time_sec", strconv.Itoa(turnTimeSec),
		"variant", string(variant),
		"grid_size", strconv.Itoa(gridSize),
		"max_players", strconv.Itoa(cfg.MaxPlayers),
		"player_ids", userID.String(),
		"swap_rule", "false",
		"first_move_restriction", "false",
		"stake_bronze", strconv.Itoa(stakeBronze),
	)
	pipe.Expire(ctx, key, lobbyTTL)
	if mode == "matchmake" && !openMultiFind {
		mmKey := matchmakeKeyVariant(turnTimeSec, variant, stakeBronze)
		pipe.LPush(ctx, mmKey, userID.String()+":"+lobbyID)
		pipe.Expire(ctx, mmKey, 5*time.Minute)
	}
	if _, err := pipe.Exec(ctx); err != nil {
		WriteErr(w, r, http.StatusInternalServerError, "server error")
		return
	}

	setUserActiveLobby(ctx, h.Rdb, userID, lobbyID)

	chatIDStr := ""
	if cfg.MaxPlayers > 2 {
		title := "Крестики-нолики"
		switch variant {
		case gameengine.VariantMulti3:
			title = "На троих"
		case gameengine.VariantMulti4:
			title = "На четверых"
		}
		if cid, cerr := store.EnsureGameGroupChat(ctx, h.Pool, lobbyID, []uuid.UUID{userID}, title, "tictactoe"); cerr == nil {
			chatIDStr = cid.String()
			h.Rdb.HSet(ctx, key, "chat_id", chatIDStr)
			h.broadcast([]uuid.UUID{userID}, map[string]any{
				"type": "chat_list_changed",
			})
		}
	}

	// Публичный поиск появляется во вкладке «Лобби».
	if mode == "matchmake" || openMultiFind {
		h.notifyPublicLobbiesChanged()
	}

	w.Header().Set("Content-Type", "application/json")
	resp := map[string]any{
		"lobby_id":   lobbyID,
		"status":     status,
		"created_at": now,
		"creator_id": userID.String(),
	}
	if chatIDStr != "" {
		resp["chat_id"] = chatIDStr
	}
	_ = json.NewEncoder(w).Encode(resp)
}

// findOpenMultiLobbyID — открытое multi-лобби «Найти игру» с теми же правилами и свободным слотом.
func (h *GamesHandler) findOpenMultiLobbyID(
	ctx context.Context,
	excludeUser uuid.UUID,
	turnTimeSec int,
	variantStr string,
	stakeBronze, maxPlayers int,
) string {
	keys, err := h.lobbyHashKeys(ctx)
	if err != nil {
		return ""
	}
	for _, key := range keys {
		if strings.HasSuffix(key, ":invited") {
			continue
		}
		m, err := h.Rdb.HGetAll(ctx, key).Result()
		if err != nil || len(m) == 0 {
			continue
		}
		if m["mode"] != "matchmake" {
			continue
		}
		st := m["status"]
		if st != lobbyStatusWaitingInvite && st != lobbyStatusWaitingMatchmake {
			continue
		}
		if strings.TrimSpace(m["invite_target_id"]) != "" {
			continue
		}
		if m["creator_id"] == excludeUser.String() {
			continue
		}
		tt, _ := strconv.Atoi(m["turn_time_sec"])
		if tt != turnTimeSec {
			continue
		}
		stakes, _ := strconv.Atoi(m["stake_bronze"])
		if stakes < 2 {
			stakes = 2
		}
		if stakes != stakeBronze {
			continue
		}
		_, v := resolveVariantConfig(m["variant"], func() int {
			gs, _ := strconv.Atoi(m["grid_size"])
			return gs
		}())
		if string(v) != variantStr {
			continue
		}
		mp, _ := strconv.Atoi(m["max_players"])
		if mp < 1 {
			mp = maxPlayers
		}
		players := parsePlayerIDsCSV(m["player_ids"])
		if len(players) == 0 {
			players = []string{m["creator_id"]}
		}
		already := false
		for _, p := range players {
			if p == excludeUser.String() {
				already = true
				break
			}
		}
		if already || len(players) >= mp {
			continue
		}
		return strings.TrimPrefix(key, "lobby:")
	}
	return ""
}

// mergeIntoOpenMultiLobby добавляет игрока в существующее open multi-лобби.
// true — ответ уже записан в w.
func (h *GamesHandler) mergeIntoOpenMultiLobby(
	w http.ResponseWriter,
	r *http.Request,
	ctx context.Context,
	userID uuid.UUID,
	lobbyID string,
	turnTimeSec int,
	variant gameengine.Variant,
	gridSize, stakeBronze int,
	cfg gameengine.Config,
) bool {
	key := "lobby:" + lobbyID
	m, err := h.Rdb.HGetAll(ctx, key).Result()
	if err != nil || len(m) == 0 {
		return false
	}
	st := m["status"]
	if st != lobbyStatusWaitingInvite && st != lobbyStatusWaitingMatchmake {
		return false
	}
	if m["mode"] != "matchmake" || strings.TrimSpace(m["invite_target_id"]) != "" {
		return false
	}
	players := parsePlayerIDsCSV(m["player_ids"])
	if len(players) == 0 {
		players = []string{m["creator_id"]}
	}
	for _, p := range players {
		if p == userID.String() {
			setUserActiveLobby(ctx, h.Rdb, userID, lobbyID)
			writeJSON(w, http.StatusOK, map[string]any{
				"lobby_id":   lobbyID,
				"status":     st,
				"created_at": m["created_at"],
				"creator_id": m["creator_id"],
				"chat_id":    m["chat_id"],
			})
			return true
		}
	}
	if len(players) >= cfg.MaxPlayers {
		return false
	}

	players = append(players, userID.String())
	notify := make([]uuid.UUID, 0, len(players))
	for _, p := range players {
		if u, e := uuid.Parse(p); e == nil {
			notify = append(notify, u)
		}
	}
	chatIDStr := m["chat_id"]
	if cfg.MaxPlayers > 2 {
		title := "На троих"
		if variant == gameengine.VariantMulti4 {
			title = "На четверых"
		}
		if cid, cerr := store.EnsureGameGroupChat(ctx, h.Pool, lobbyID, notify, title, "tictactoe"); cerr == nil {
			chatIDStr = cid.String()
		}
	}

	// Ещё не полный состав — только дописываем игрока.
	if len(players) < cfg.MaxPlayers {
		pipe := h.Rdb.Pipeline()
		pipe.HSet(ctx, key,
			"player_ids", formatPlayerIDsCSV(players),
			"opponent_id", userID.String(),
			"variant", string(variant),
			"max_players", strconv.Itoa(cfg.MaxPlayers),
		)
		if chatIDStr != "" {
			pipe.HSet(ctx, key, "chat_id", chatIDStr)
		}
		pipe.Expire(ctx, key, lobbyTTL)
		if _, err := pipe.Exec(ctx); err != nil {
			WriteErr(w, r, http.StatusInternalServerError, "server error")
			return true
		}
		payload := map[string]any{
			"type":          "lobby_updated",
			"lobby_id":      lobbyID,
			"player_ids":    players,
			"players_count": len(players),
			"max_players":   cfg.MaxPlayers,
			"players":       h.loadLobbyPlayers(ctx, players),
		}
		if chatIDStr != "" {
			payload["chat_id"] = chatIDStr
		}
		h.broadcast(notify, payload)
		h.broadcast(notify, map[string]any{"type": "chat_list_changed"})
		setUserActiveLobby(ctx, h.Rdb, userID, lobbyID)
		resp := map[string]any{
			"lobby_id":   lobbyID,
			"status":     st,
			"created_at": m["created_at"],
			"creator_id": m["creator_id"],
		}
		if chatIDStr != "" {
			resp["chat_id"] = chatIDStr
		}
		writeJSON(w, http.StatusOK, resp)
		return true
	}

	// Полный состав — стартуем через обычный JoinLobby (идемпотентно допишет/запустит).
	// Откатываем append: JoinLobby сам добавит игрока.
	// Здесь players уже с новым — запускаем игру напрямую.
	uuids := notify
	for _, u := range uuids {
		pb, e := store.GetBalance(ctx, h.Pool, u)
		if e != nil {
			WriteErr(w, r, http.StatusInternalServerError, "server error")
			return true
		}
		if pb < stakeBronze {
			WriteErr(w, r, http.StatusConflict, "a player has insufficient balance")
			return true
		}
	}
	if err := store.DeductCoinsMany(ctx, h.Pool, uuids, stakeBronze); err != nil {
		WriteErr(w, r, http.StatusPaymentRequired, "insufficient balance")
		return true
	}
	gameID := uuid.New().String()
	gameKey := "game:" + gameID
	assignment := assignMarksRandom(cfg.Marks, players, rand.Shuffle)
	board := emptyBoardJSON(gridSize)
	pipe := h.Rdb.Pipeline()
	pipe.HSet(ctx, key,
		"opponent_id", userID.String(),
		"status", lobbyStatusInGame,
		"game_id", gameID,
		"variant", string(variant),
		"player_ids", formatPlayerIDsCSV(players),
		"max_players", strconv.Itoa(cfg.MaxPlayers),
	)
	if chatIDStr != "" {
		pipe.HSet(ctx, key, "chat_id", chatIDStr)
	}
	pipe.Expire(ctx, key, 24*time.Hour)
	gameFields := []any{
		"board", board,
		"turn", cfg.Marks[0],
		"status", gameStatusActive,
		"lobby_id", lobbyID,
		"turn_time_sec", strconv.Itoa(turnTimeSec),
		"variant", string(variant),
		"grid_size", strconv.Itoa(gridSize),
		"max_players", strconv.Itoa(cfg.MaxPlayers),
		"swap_rule", "false",
		"first_move_restriction", "false",
		"swapped", "false",
		"stake_bronze", strconv.Itoa(stakeBronze),
		"started_at", time.Now().UTC().Format(time.RFC3339Nano),
	}
	if chatIDStr != "" {
		gameFields = append(gameFields, "chat_id", chatIDStr)
	}
	gameFields = append(gameFields, markFieldsForRedis(assignment)...)
	if turnTimeSec > 0 {
		deadline := time.Now().UTC().Unix() + int64(turnTimeSec)
		gameFields = append(gameFields, "turn_deadline", strconv.FormatInt(deadline, 10))
	}
	pipe.HSet(ctx, gameKey, gameFields...)
	pipe.Expire(ctx, gameKey, 24*time.Hour)
	if _, err := pipe.Exec(ctx); err != nil {
		WriteErr(w, r, http.StatusInternalServerError, "server error")
		return true
	}
	for _, u := range uuids {
		clearUserActiveLobby(ctx, h.Rdb, u)
		setUserActiveGame(ctx, h.Rdb, u, gameID)
	}
	startPayload := map[string]any{
		"type":        "lobby_updated",
		"lobby_id":    lobbyID,
		"game_id":     gameID,
		"opponent_id": userID.String(),
	}
	if chatIDStr != "" {
		startPayload["chat_id"] = chatIDStr
	}
	h.broadcast(uuids, startPayload)
	h.publishGameStarted(uuids, gameID, lobbyID)
	writeJSON(w, http.StatusOK, map[string]any{
		"lobby_id": lobbyID,
		"game_id":  gameID,
		"matched":  true,
	})
	return true
}

type RematchBody struct {
	GameID string `json:"game_id"`
}

func (h *GamesHandler) Rematch(w http.ResponseWriter, r *http.Request) {
	userID, ok := currentUserIDFromGames(r)
	if !ok {
		WriteErr(w, r, http.StatusUnauthorized, "unauthorized")
		return
	}

	var body RematchBody
	if err := json.NewDecoder(r.Body).Decode(&body); err != nil {
		WriteErr(w, r, http.StatusBadRequest, "invalid JSON")
		return
	}
	gameID := strings.TrimSpace(body.GameID)
	if gameID == "" {
		WriteErr(w, r, http.StatusBadRequest, "game_id required")
		return
	}

	ctx := r.Context()
	gameKey := "game:" + gameID
	m, err := h.Rdb.HGetAll(ctx, gameKey).Result()
	if err != nil || len(m) == 0 {
		WriteErr(w, r, http.StatusNotFound, "game not found")
		return
	}

	me := userID.String()
	if markForUserID(m, me) == "" {
		WriteErr(w, r, http.StatusForbidden, "forbidden")
		return
	}

	status := m["status"]
	if status == gameStatusActive {
		WriteErr(w, r, http.StatusBadRequest, "game is not over")
		return
	}

	// Multi: приглашаем всех участников прошлой партии (включая вышедших с экрана).
	// 1v1: одного соперника — как раньше.
	inviteeIDs := rematchInviteeIDs(m, me)
	if len(inviteeIDs) == 0 {
		WriteErr(w, r, http.StatusBadRequest, "no opponents to rematch")
		return
	}
	invitees := make([]uuid.UUID, 0, len(inviteeIDs))
	for _, id := range inviteeIDs {
		u, e := uuid.Parse(id)
		if e != nil {
			continue
		}
		invitees = append(invitees, u)
	}
	if len(invitees) == 0 {
		WriteErr(w, r, http.StatusInternalServerError, "invalid opponent")
		return
	}

	// Всегда создаём лобби и отправляем приглашение. Игра начнётся только после
	// явного принятия (JoinLobby) всеми нужными игроками.
	lobbyID := uuid.New().String()
	h.rememberLobby(lobbyID)
	key := "lobby:" + lobbyID
	invitedKey := key + ":invited"
	now := time.Now().UTC().Format(time.RFC3339Nano)
	turnTimeSec := 0
	cfg, variant := resolveVariantConfig(m["variant"], func() int {
		if gs := m["grid_size"]; gs != "" {
			if n, e := strconv.Atoi(gs); e == nil {
				return n
			}
		}
		return 3
	}())
	gridSize := cfg.GridSize
	if tt := m["turn_time_sec"]; tt != "" {
		if n, e := strconv.Atoi(tt); e == nil && validTurnTimeSec[n] {
			turnTimeSec = n
		}
	}
	stakeBronze, _ := strconv.Atoi(m["stake_bronze"])
	if stakeBronze < 2 {
		stakeBronze = 2
	}
	// Для совместимости DeclineInvite/старых клиентов: первый invitee в invite_target_id.
	pipe := h.Rdb.Pipeline()
	pipe.HSet(ctx, key,
		"game_type", "tictactoe",
		"creator_id", me,
		"status", lobbyStatusWaitingInvite,
		"invite_target_id", inviteeIDs[0],
		"created_at", now,
		"mode", "invite",
		"turn_time_sec", strconv.Itoa(turnTimeSec),
		"variant", string(variant),
		"grid_size", strconv.Itoa(gridSize),
		"max_players", strconv.Itoa(cfg.MaxPlayers),
		"player_ids", me,
		"swap_rule", "false",
		"first_move_restriction", "false",
		"stake_bronze", strconv.Itoa(stakeBronze),
	)
	pipe.Expire(ctx, key, lobbyTTL)
	for _, id := range inviteeIDs {
		pipe.SAdd(ctx, invitedKey, id)
	}
	pipe.Expire(ctx, invitedKey, lobbyTTL)
	if _, err := pipe.Exec(ctx); err != nil {
		WriteErr(w, r, http.StatusInternalServerError, "server error")
		return
	}
	h.trackUserInvites(ctx, lobbyID, inviteeIDs)

	setUserActiveLobby(ctx, h.Rdb, userID, lobbyID)

	chatIDStr := ""
	if cfg.MaxPlayers > 2 {
		title := "Крестики-нолики"
		switch variant {
		case gameengine.VariantMulti3:
			title = "На троих"
		case gameengine.VariantMulti4:
			title = "На четверых"
		}
		if cid, cerr := store.EnsureGameGroupChat(ctx, h.Pool, lobbyID, []uuid.UUID{userID}, title, "tictactoe"); cerr == nil {
			chatIDStr = cid.String()
			h.Rdb.HSet(ctx, key, "chat_id", chatIDStr)
			h.broadcast([]uuid.UUID{userID}, map[string]any{
				"type": "chat_list_changed",
			})
		}
	}

	creator, _ := store.GetUserByID(ctx, h.Pool, userID)
	creatorName := "Игрок"
	creatorAvatarKind := ""
	creatorAvatarValue := ""
	if creator != nil {
		if creator.DisplayName != nil && *creator.DisplayName != "" {
			creatorName = *creator.DisplayName
		}
		if creator.AvatarKind != "" {
			creatorAvatarKind = creator.AvatarKind
		}
		if creator.AvatarValue != nil && *creator.AvatarValue != "" {
			creatorAvatarValue = *creator.AvatarValue
		}
	}
	broadcastData := map[string]any{
		"type":          "game_invite",
		"lobby_id":      lobbyID,
		"creator_id":    me,
		"creator_name":  creatorName,
		"game_type":     "tictactoe",
		"turn_time_sec": turnTimeSec,
		"variant":       string(variant),
		"grid_size":     gridSize,
		"max_players":   cfg.MaxPlayers,
		"stake_bronze":  stakeBronze,
	}
	if creatorAvatarKind != "" {
		broadcastData["creator_avatar_kind"] = creatorAvatarKind
	}
	if creatorAvatarValue != "" {
		broadcastData["creator_avatar_value"] = creatorAvatarValue
	}
	// WS + push всем соперникам (в т.ч. кто уже ушёл с экрана игры).
	h.broadcast(invitees, broadcastData)

	w.Header().Set("Content-Type", "application/json")
	resp := map[string]any{
		"lobby_id":      lobbyID,
		"status":        lobbyStatusWaitingInvite,
		"matched":       false,
		"invited_count": len(invitees),
		"max_players":   cfg.MaxPlayers,
	}
	if chatIDStr != "" {
		resp["chat_id"] = chatIDStr
	}
	_ = json.NewEncoder(w).Encode(resp)
}

func (h *GamesHandler) rdbRPOPMatchmake(ctx context.Context, turnTimeSec, gridSize int, swapRule, firstMoveRestriction bool, stakeBronze int) (string, error) {
	return h.Rdb.RPop(ctx, matchmakeKey(turnTimeSec, gridSize, swapRule, firstMoveRestriction, stakeBronze)).Result()
}

func emptyBoardJSON(gridSize int) string {
	n := gridSize * gridSize
	// ultimate: grid_size=9 → 81 клетка; gomoku 15 → 225.
	if gridSize == 9 {
		n = 81
	}
	if n <= 0 || n > 225 {
		n = 9
	}
	b := make([]string, n)
	for i := range b {
		b[i] = ""
	}
	raw, _ := json.Marshal(b)
	return string(raw)
}

// createGameFromMatch создаёт игру после матчмейкинга.
// Если existingLobbyID не пуст — обновляет лобби ожидающего (чтобы WS
// game_started совпал с URL /lobby/{id} и сразу увёл его в игру).
func (h *GamesHandler) createGameFromMatch(ctx context.Context, user1, user2 uuid.UUID, existingLobbyID string, turnTimeSec, gridSize int, swapRule, firstMoveRestriction bool, stakeBronze int, variantStr string) (gameID, lobbyID string, err error) {
	_ = swapRule
	_ = firstMoveRestriction
	cfg, variant := resolveVariantConfig(variantStr, gridSize)
	gridSize = cfg.GridSize
	for _, uid := range []uuid.UUID{user1, user2} {
		ok, e := store.UserMayStake(ctx, h.Pool, uid, stakeBronze)
		if e != nil {
			return "", "", e
		}
		if !ok {
			return "", "", store.ErrStakeNotAllowed
		}
	}
	if err := store.DeductCoinsTwo(ctx, h.Pool, user1, user2, stakeBronze); err != nil {
		return "", "", err
	}
	gameID = uuid.New().String()
	reuseLobby := strings.TrimSpace(existingLobbyID)
	lobbyID = reuseLobby
	if lobbyID == "" {
		lobbyID = uuid.New().String()
	}

	xUserID := user1.String()
	oUserID := user2.String()
	if rand.Intn(2) == 1 {
		xUserID, oUserID = oUserID, xUserID
	}

	board := emptyBoardJSON(gridSize)
	key := "game:" + gameID
	lobbyKey := "lobby:" + lobbyID

	pipe := h.Rdb.Pipeline()
	gameFields := []any{
		"board", board,
		"turn", "x",
		"status", gameStatusActive,
		"lobby_id", lobbyID,
		"x_user_id", xUserID,
		"o_user_id", oUserID,
		"mark_x", xUserID,
		"mark_o", oUserID,
		"turn_time_sec", strconv.Itoa(turnTimeSec),
		"variant", string(variant),
		"grid_size", strconv.Itoa(gridSize),
		"max_players", strconv.Itoa(cfg.MaxPlayers),
		"swap_rule", "false",
		"first_move_restriction", "false",
		"swapped", "false",
		"stake_bronze", strconv.Itoa(stakeBronze),
		"started_at", time.Now().UTC().Format(time.RFC3339Nano),
	}
	if variant == gameengine.VariantUltimate {
		gameFields = append(gameFields, "next_board", "-1", "meta_board", formatMetaBoard(make([]string, 9)))
	}
	if turnTimeSec > 0 {
		deadline := time.Now().UTC().Unix() + int64(turnTimeSec)
		gameFields = append(gameFields, "turn_deadline", strconv.FormatInt(deadline, 10))
	}
	pipe.HSet(ctx, key, gameFields...)
	pipe.Expire(ctx, key, 24*time.Hour)

	if reuseLobby != "" {
		pipe.HSet(ctx, lobbyKey,
			"opponent_id", user1.String(),
			"status", lobbyStatusInGame,
			"game_id", gameID,
			"variant", string(variant),
		)
	} else {
		pipe.HSet(ctx, lobbyKey,
			"game_type", "tictactoe",
			"creator_id", user1.String(),
			"opponent_id", user2.String(),
			"status", lobbyStatusInGame,
			"game_id", gameID,
			"created_at", time.Now().UTC().Format(time.RFC3339Nano),
			"mode", "matchmake",
			"turn_time_sec", strconv.Itoa(turnTimeSec),
			"variant", string(variant),
			"grid_size", strconv.Itoa(gridSize),
			"max_players", strconv.Itoa(cfg.MaxPlayers),
			"swap_rule", "false",
			"first_move_restriction", "false",
			"stake_bronze", strconv.Itoa(stakeBronze),
		)
	}
	pipe.Expire(ctx, lobbyKey, 24*time.Hour)

	_, err = pipe.Exec(ctx)
	return gameID, lobbyID, err
}

func isBot(userID string) bool { return strings.HasPrefix(userID, "bot:") }

func validMoves(board []string, gridSize int, turn string, firstMoveRestriction bool) []int {
	var out []int
	centerIdxs := centerCellIndices(gridSize)
	for i, c := range board {
		if c != "" {
			continue
		}
		if firstMoveRestriction && turn == "x" {
			moveCount := 0
			for _, b := range board {
				if b != "" {
					moveCount++
				}
			}
			if moveCount == 0 {
				skip := false
				for _, ci := range centerIdxs {
					if i == ci {
						skip = true
						break
					}
				}
				if skip {
					continue
				}
			}
		}
		out = append(out, i)
	}
	return out
}

// cellCompletesWin проверяет, даёт ли ход в cell победную линию.
func cellCompletesWin(board []string, cell int, mark string, gridSize int) bool {
	cp := make([]string, len(board))
	copy(cp, board)
	cp[cell] = mark
	return len(checkWinLine(cp, mark, gridSize)) == winLength(gridSize)
}

// botPickCellSmart — осмысленный ход: победа > блок > минимакс (3x3) > центр > случайный.
func botOpponents(board []string, turn string) []string {
	seen := map[string]bool{"x": true, "o": true}
	for _, c := range board {
		if c != "" && c != turn {
			seen[c] = true
		}
	}
	var out []string
	for _, m := range []string{"x", "o", "t", "s"} {
		if m != turn && seen[m] {
			out = append(out, m)
		}
	}
	return out
}

func botPickCellSmart(board []string, gridSize int, turn string, firstMoveRestriction bool) int {
	return botPickCellSmartAt(board, gridSize, turn, firstMoveRestriction, winLength(gridSize))
}

func botCellWins(board []string, cell int, mark string, gridSize, winLen int) bool {
	cp := append([]string(nil), board...)
	if cell < 0 || cell >= len(cp) {
		return false
	}
	cp[cell] = mark
	return boardHasWin(cp, mark, gridSize, winLen)
}

func boardHasWin(board []string, mark string, gridSize, winLen int) bool {
	if winLen <= 0 || gridSize <= 0 || winLen > gridSize {
		return false
	}
	n := gridSize * gridSize
	if len(board) < n {
		return false
	}
	dirs := [][2]int{{0, 1}, {1, 0}, {1, 1}, {1, -1}}
	for r := 0; r < gridSize; r++ {
		for c := 0; c < gridSize; c++ {
			for _, d := range dirs {
				ok := true
				for k := 0; k < winLen; k++ {
					rr, cc := r+d[0]*k, c+d[1]*k
					if rr < 0 || cc < 0 || rr >= gridSize || cc >= gridSize ||
						board[rr*gridSize+cc] != mark {
						ok = false
						break
					}
				}
				if ok {
					return true
				}
			}
		}
	}
	return false
}

func botPickCellSmartAt(board []string, gridSize int, turn string, firstMoveRestriction bool, winLen int) int {
	moves := validMoves(board, gridSize, turn, firstMoveRestriction)
	if len(moves) == 0 {
		return -1
	}
	opponents := botOpponents(board, turn)
	if winLen <= 0 {
		winLen = winLength(gridSize)
	}
	// 1. Победа в один ход
	for _, cell := range moves {
		if botCellWins(board, cell, turn, gridSize, winLen) {
			return cell
		}
	}
	// 2. Блокировать победу любого соперника
	for _, opponent := range opponents {
		for _, cell := range moves {
			if botCellWins(board, cell, opponent, gridSize, winLen) {
				return cell
			}
		}
	}
	// 3. Вилка: две угрозы сразу, затем блок чужой вилки.
	if fork := botBestFork(board, moves, turn, gridSize, winLen); fork >= 0 {
		return fork
	}
	for _, opponent := range opponents {
		if fork := botBestFork(board, moves, opponent, gridSize, winLen); fork >= 0 {
			return fork
		}
	}
	// 4. Для 3x3 — минимакс
	if gridSize == 3 {
		if cell := botMinimax(board, turn, firstMoveRestriction); cell >= 0 {
			return cell
		}
	}
	// 5. Поиск на больших досках (два игрока).
	if gridSize >= 4 && gridSize <= 8 && len(opponents) == 1 {
		if cell := botSearchBoard(board, moves, turn, opponents[0], gridSize, winLen, firstMoveRestriction); cell >= 0 {
			return cell
		}
	}
	// 6. Своя угроза (winLen-1), затем блок чужой.
	if threat := botBestThreat(board, moves, turn, gridSize, winLen); threat >= 0 {
		return threat
	}
	for _, opponent := range opponents {
		if threat := botBestThreat(board, moves, opponent, gridSize, winLen); threat >= 0 {
			return threat
		}
	}
	// 5. Предпочтение центру (для нечётных сеток)
	centerIdxs := centerCellIndices(gridSize)
	for _, ci := range centerIdxs {
		for _, m := range moves {
			if m == ci {
				return m
			}
		}
	}
	// 6. Клетка с наибольшим числом линий
	bestCell, bestScore := moves[0], -1
	for _, cell := range moves {
		s := botCellLineScore(gridSize, cell)
		if s > bestScore {
			bestScore = s
			bestCell = cell
		}
	}
	return bestCell
}

func botBestThreat(board []string, moves []int, mark string, gridSize, winLen int) int {
	best, bestScore := -1, 0
	for _, cell := range moves {
		cp := make([]string, len(board))
		copy(cp, board)
		cp[cell] = mark
		n := countOpenThreats(cp, mark, gridSize, winLen)
		if n > bestScore {
			bestScore = n
			best = cell
		}
	}
	if bestScore <= 0 {
		return -1
	}
	return best
}

func countOpenThreats(board []string, mark string, gridSize, winLen int) int {
	n := 0
	dirs := [][2]int{{0, 1}, {1, 0}, {1, 1}, {1, -1}}
	for r := 0; r < gridSize; r++ {
		for c := 0; c < gridSize; c++ {
			for _, d := range dirs {
				own, empty := 0, 0
				ok := true
				for k := 0; k < winLen; k++ {
					rr, cc := r+d[0]*k, c+d[1]*k
					if rr < 0 || cc < 0 || rr >= gridSize || cc >= gridSize {
						ok = false
						break
					}
					v := board[rr*gridSize+cc]
					if v == mark {
						own++
					} else if v == "" {
						empty++
					} else {
						ok = false
						break
					}
				}
				if ok && own == winLen-1 && empty == 1 {
					n++
				}
			}
		}
	}
	return n
}

func botBestFork(board []string, moves []int, mark string, gridSize, winLen int) int {
	best, bestScore := -1, 1
	for _, cell := range moves {
		cp := make([]string, len(board))
		copy(cp, board)
		cp[cell] = mark
		n := countOpenThreats(cp, mark, gridSize, winLen)
		if n > bestScore {
			bestScore = n
			best = cell
		}
	}
	return best
}

func botSearchBoard(board []string, moves []int, botMark, opponent string, gridSize, winLen int, firstMoveRestriction bool) int {
	depth := 2
	switch gridSize {
	case 4, 5:
		depth = 4
	case 6:
		depth = 3
	}
	bestCell, bestScore := -1, -1<<30
	for _, cell := range moves {
		cp := make([]string, len(board))
		copy(cp, board)
		cp[cell] = botMark
		score := botNegamax(cp, opponent, botMark, opponent, gridSize, winLen, depth-1, -1<<30, 1<<30, firstMoveRestriction)
		if score > bestScore {
			bestScore = score
			bestCell = cell
		}
	}
	return bestCell
}

func botNegamax(board []string, toMove, botMark, opponent string, gridSize, winLen, depth, alpha, beta int, firstMoveRestriction bool) int {
	if boardHasWin(board, botMark, gridSize, winLen) {
		return 1000 + depth
	}
	if boardHasWin(board, opponent, gridSize, winLen) {
		return -1000 - depth
	}
	if isDraw(board, gridSize) || depth <= 0 {
		return botBoardEval(board, botMark, opponent, gridSize, winLen)
	}
	moves := validMoves(board, gridSize, toMove, firstMoveRestriction)
	if len(moves) == 0 {
		return 0
	}
	next := opponent
	if toMove == opponent {
		next = botMark
	}
	if toMove == botMark {
		best := -1 << 30
		for _, cell := range moves {
			cp := append([]string(nil), board...)
			cp[cell] = toMove
			s := botNegamax(cp, next, botMark, opponent, gridSize, winLen, depth-1, alpha, beta, firstMoveRestriction)
			if s > best {
				best = s
			}
			if s > alpha {
				alpha = s
			}
			if alpha >= beta {
				break
			}
		}
		return best
	}
	best := 1 << 30
	for _, cell := range moves {
		cp := append([]string(nil), board...)
		cp[cell] = toMove
		s := botNegamax(cp, next, botMark, opponent, gridSize, winLen, depth-1, alpha, beta, firstMoveRestriction)
		if s < best {
			best = s
		}
		if s < beta {
			beta = s
		}
		if alpha >= beta {
			break
		}
	}
	return best
}

func botBoardEval(board []string, botMark, opponent string, gridSize, winLen int) int {
	return countOpenThreats(board, botMark, gridSize, winLen)*30 -
		countOpenThreats(board, opponent, gridSize, winLen)*40 +
		countBuild(board, botMark, gridSize, winLen)*8 -
		countBuild(board, opponent, gridSize, winLen)*8
}

// countBuild — окна, где уже две и больше своих клеток и нет чужих.
func countBuild(board []string, mark string, gridSize, winLen int) int {
	if winLen < 2 || gridSize <= 0 {
		return 0
	}
	n := 0
	dirs := [][2]int{{0, 1}, {1, 0}, {1, 1}, {1, -1}}
	for r := 0; r < gridSize; r++ {
		for c := 0; c < gridSize; c++ {
			for _, d := range dirs {
				own, empty := 0, 0
				ok := true
				for k := 0; k < winLen; k++ {
					rr, cc := r+d[0]*k, c+d[1]*k
					if rr < 0 || cc < 0 || rr >= gridSize || cc >= gridSize {
						ok = false
						break
					}
					v := board[rr*gridSize+cc]
					if v == mark {
						own++
					} else if v == "" {
						empty++
					} else {
						ok = false
						break
					}
				}
				if ok && own >= 2 && own+empty == winLen {
					n += own * own
				}
			}
		}
	}
	return n
}

func botPickUltimate(st gameengine.State, legal []int) int {
	if len(legal) == 0 {
		return -1
	}
	meta := st.MetaBoard
	if meta == nil {
		meta = make([]string, 9)
	}
	bot := st.Turn
	opp := "o"
	if bot == "o" {
		opp = "x"
	}
	scoreCell := func(cell int) int {
		board := append([]string(nil), st.Board...)
		board[cell] = bot
		sub := cell / 9
		local := cell % 9
		nextMeta := append([]string(nil), meta...)
		subBoard := make([]string, 9)
		base := sub * 9
		for i := 0; i < 9; i++ {
			subBoard[i] = board[base+i]
		}
		wonSub := len(gameengineWinLine(subBoard, bot)) == 3
		if wonSub {
			nextMeta[sub] = bot
		}
		if len(gameengineWinLine(metaMarks(nextMeta), bot)) == 3 {
			return 10000
		}
		score := 0
		if wonSub {
			score += 400
		}
		if wouldWinSub(st.Board, meta, cell, opp) {
			score += 350
		}
		if local == 4 {
			score += 18
		} else if local%2 == 0 {
			score += 8
		}
		if sub == 4 {
			score += 12
		}
		forced := local
		if forced < 9 && (metaFilled(nextMeta, forced) || subFull(board, forced)) {
			score += 40
		} else if forced == 4 {
			score -= 15
		}
		return score
	}
	best, bestScore := legal[0], -1<<30
	for _, cell := range legal {
		s := scoreCell(cell)
		if s > bestScore {
			bestScore = s
			best = cell
		}
	}
	return best
}

func gameengineWinLine(board []string, mark string) []int {
	return checkWinLine(board, mark, 3)
}

func metaMarks(meta []string) []string {
	out := make([]string, 9)
	for i, m := range meta {
		if m == "x" || m == "o" {
			out[i] = m
		}
	}
	return out
}

func metaFilled(meta []string, sub int) bool {
	return sub >= 0 && sub < len(meta) && meta[sub] != ""
}

func subFull(board []string, sub int) bool {
	base := sub * 9
	for i := 0; i < 9; i++ {
		if board[base+i] == "" {
			return false
		}
	}
	return true
}

func wouldWinSub(board, meta []string, cell int, mark string) bool {
	sub := cell / 9
	if sub < len(meta) && meta[sub] != "" {
		return false
	}
	cp := append([]string(nil), board...)
	cp[cell] = mark
	subBoard := make([]string, 9)
	base := sub * 9
	for i := 0; i < 9; i++ {
		subBoard[i] = cp[base+i]
	}
	return len(checkWinLine(subBoard, mark, 3)) == 3
}

func botCellLineScore(gridSize, cell int) int {
	r, c := cell/gridSize, cell%gridSize
	score := 0
	if r > 0 && r < gridSize-1 {
		score++
	}
	if c > 0 && c < gridSize-1 {
		score++
	}
	score += gridSize - absIntLocal(r-gridSize/2) - absIntLocal(c-gridSize/2)
	return score
}

func absIntLocal(v int) int {
	if v < 0 {
		return -v
	}
	return v
}

func botMinimax(board []string, botMark string, firstMoveRestriction bool) int {
	moves := validMoves(board, 3, botMark, firstMoveRestriction)
	if len(moves) == 0 {
		return -1
	}
	opponent := "o"
	if botMark == "o" {
		opponent = "x"
	}
	bestScore := -20
	var bestCell int = -1
	for _, cell := range moves {
		cp := make([]string, len(board))
		copy(cp, board)
		cp[cell] = botMark
		score := minimaxMin(cp, opponent, botMark, firstMoveRestriction)
		if score > bestScore {
			bestScore = score
			bestCell = cell
		}
	}
	return bestCell
}

func minimaxMax(board []string, botMark string, firstMoveRestriction bool) int {
	if checkWin(board, "o", 3) {
		if botMark == "o" {
			return 10
		}
		return -10
	}
	if checkWin(board, "x", 3) {
		if botMark == "x" {
			return 10
		}
		return -10
	}
	if isDraw(board, 3) {
		return 0
	}
	moves := validMoves(board, 3, botMark, firstMoveRestriction)
	opponent := "o"
	if botMark == "o" {
		opponent = "x"
	}
	best := -20
	for _, cell := range moves {
		cp := make([]string, len(board))
		copy(cp, board)
		cp[cell] = botMark
		s := minimaxMin(cp, opponent, botMark, firstMoveRestriction)
		if s > best {
			best = s
		}
	}
	return best
}

func minimaxMin(board []string, opponent string, botMark string, firstMoveRestriction bool) int {
	if checkWin(board, "o", 3) {
		if botMark == "o" {
			return 10
		}
		return -10
	}
	if checkWin(board, "x", 3) {
		if botMark == "x" {
			return 10
		}
		return -10
	}
	if isDraw(board, 3) {
		return 0
	}
	moves := validMoves(board, 3, opponent, firstMoveRestriction)
	best := 20
	for _, cell := range moves {
		cp := make([]string, len(board))
		copy(cp, board)
		cp[cell] = opponent
		s := minimaxMax(cp, botMark, firstMoveRestriction)
		if s < best {
			best = s
		}
	}
	return best
}

func intInSlice(xs []int, v int) bool {
	for _, x := range xs {
		if x == v {
			return true
		}
	}
	return false
}

func (h *GamesHandler) applyBotMove(ctx context.Context, key string, m map[string]string) bool {
	time.Sleep(1 * time.Second) // Задержка хода бота для естественности
	cfg, variant := resolveVariantConfig(m["variant"], func() int {
		gs, _ := strconv.Atoi(m["grid_size"])
		return gs
	}())
	eng, err := gameengine.New(variant)
	if err != nil {
		return false
	}
	st := engineStateFromRedis(m, cfg)
	legal := eng.LegalCells(st)
	if len(legal) == 0 {
		return false
	}
	cell := -1
	if variant == gameengine.VariantUltimate {
		cell = botPickUltimate(st, legal)
	} else {
		cell = botPickCellSmartAt(st.Board, cfg.GridSize, st.Turn, false, cfg.WinLength)
	}
	if cell < 0 || !intInSlice(legal, cell) {
		cell = legal[rand.Intn(len(legal))]
	}
	res, err := eng.ApplyMove(st, cell)
	if err != nil {
		return false
	}
	status, winner := statusFromEngineResult(res)
	pipe := h.Rdb.Pipeline()
	setFields := []any{
		"board", formatBoard(res.State.Board),
		"turn", res.State.Turn,
		"status", status,
	}
	if winner != "" {
		setFields = append(setFields, "winner", winner)
	}
	if variant == gameengine.VariantUltimate {
		setFields = append(setFields,
			"next_board", strconv.Itoa(res.State.NextBoard),
			"meta_board", formatMetaBoard(res.State.MetaBoard),
		)
	}
	turnTimeSec, _ := strconv.Atoi(m["turn_time_sec"])
	if turnTimeSec > 0 && status == gameStatusActive {
		deadline := time.Now().UTC().Unix() + int64(turnTimeSec)
		setFields = append(setFields, "turn_deadline", strconv.FormatInt(deadline, 10))
	} else if turnTimeSec > 0 && status != gameStatusActive {
		pipe.HDel(ctx, key, "turn_deadline")
	}
	pipe.HSet(ctx, key, setFields...)
	pipe.Expire(ctx, key, 24*time.Hour)
	if _, err := pipe.Exec(ctx); err != nil {
		return false
	}
	humans := humanUserIDsFromGame(m)
	if status != gameStatusActive {
		stakeBronze, _ := strconv.Atoi(m["stake_bronze"])
		finishedID := strings.TrimPrefix(key, "game:")
		h.onGameFinishedWithMap(ctx, finishedID, m, cfg.GridSize, stakeBronze, status, "normal", m["started_at"])
		clearUsersFinishedGame(ctx, h.Rdb, humans, finishedID)
		payload := map[string]any{
			"type": "game_state", "game_id": strings.TrimPrefix(key, "game:"),
			"board": res.State.Board, "turn": res.State.Turn, "winner": winner, "status": status,
			"variant": string(variant),
		}
		if len(res.WinningCells) > 0 {
			payload["winning_cells"] = res.WinningCells
		}
		attachTttIdentity(payload, m)
		h.broadcast(humans, payload)
	} else {
		gameID := strings.TrimPrefix(key, "game:")
		payload := map[string]any{
			"type": "game_state", "game_id": gameID,
			"board": res.State.Board, "turn": res.State.Turn, "status": status,
			"variant": string(variant),
		}
		attachTttIdentity(payload, m)
		if variant == gameengine.VariantUltimate {
			payload["next_board"] = res.State.NextBoard
			payload["meta_board"] = res.State.MetaBoard
		}
		if turnTimeSec > 0 {
			deadline := time.Now().UTC().Unix() + int64(turnTimeSec)
			payload["turn_deadline"] = deadline
			payload["turn_time_sec"] = turnTimeSec
		}
		h.broadcast(humans, payload)
		h.notifyYourTurn(gameID, res.State.Turn, m)
	}
	return true
}

func humanUserIDs(xUserID, oUserID string) []uuid.UUID {
	var out []uuid.UUID
	for _, id := range []string{xUserID, oUserID} {
		if !isBot(id) {
			if u, e := uuid.Parse(id); e == nil {
				out = append(out, u)
			}
		}
	}
	return out
}

func (h *GamesHandler) ListLobbies(w http.ResponseWriter, r *http.Request) {
	userID, ok := currentUserIDFromGames(r)
	if !ok {
		WriteErr(w, r, http.StatusUnauthorized, "unauthorized")
		return
	}

	ctx := r.Context()
	keys, err := h.lobbyHashKeys(ctx)
	if err != nil {
		WriteErr(w, r, http.StatusInternalServerError, "server error")
		return
	}

	var lobbies []LobbyItem
	for _, key := range keys {
		if strings.HasSuffix(key, ":invited") {
			continue
		}
		m, err := h.Rdb.HGetAll(ctx, key).Result()
		if err != nil {
			continue
		}
		status := m["status"]
		// Публичный список: 1v1 matchmake + открытый multi find (mode=matchmake).
		// «Своя игра» (mode=invite) и реванш сюда не попадают.
		switch status {
		case lobbyStatusWaitingMatchmake:
			// ok
		case lobbyStatusWaitingInvite:
			if m["mode"] != "matchmake" {
				continue
			}
			if strings.TrimSpace(m["invite_target_id"]) != "" {
				continue
			}
		default:
			continue
		}
		creatorID := m["creator_id"]
		if creatorID == userID.String() {
			continue
		}
		creatorName := "Игрок"
		if creatorUUID, err := uuid.Parse(creatorID); err == nil {
			if creator, _ := store.GetUserByID(ctx, h.Pool, creatorUUID); creator != nil && creator.DisplayName != nil && *creator.DisplayName != "" {
				creatorName = *creator.DisplayName
			}
		}
		id := strings.TrimPrefix(key, "lobby:")
		turnTimeSec, _ := strconv.Atoi(m["turn_time_sec"])
		gridSize, _ := strconv.Atoi(m["grid_size"])
		if !validGridSize[gridSize] {
			gridSize = 3
		}
		cfg, variant := resolveVariantConfig(m["variant"], gridSize)
		maxPlayers, _ := strconv.Atoi(m["max_players"])
		if maxPlayers < 1 {
			maxPlayers = cfg.MaxPlayers
		}
		players := parsePlayerIDsCSV(m["player_ids"])
		if len(players) == 0 {
			players = []string{creatorID}
		}
		if len(players) >= maxPlayers {
			continue
		}
		swapRule := m["swap_rule"] == "true"
		firstMoveRestriction := m["first_move_restriction"] == "true"
		stakeBronze, _ := strconv.Atoi(m["stake_bronze"])
		gameType := strings.TrimSpace(m["game_type"])
		if gameType == "" {
			gameType = "tictactoe"
		}
		item := LobbyItem{
			ID:                   id,
			CreatorID:            creatorID,
			CreatorName:          creatorName,
			Status:               status,
			Mode:                 m["mode"],
			CreatedAt:            m["created_at"],
			TurnTimeSec:          turnTimeSec,
			Variant:              string(variant),
			GridSize:             cfg.GridSize,
			MaxPlayers:           maxPlayers,
			PlayersCount:         len(players),
			PlayerIDs:            players,
			SwapRule:             swapRule,
			FirstMoveRestriction: firstMoveRestriction,
			StakeBronze:          stakeBronze,
			GameType:             gameType,
		}
		applyLobbyTypeFields(&item, m)
		lobbies = append(lobbies, item)
	}

	w.Header().Set("Content-Type", "application/json")
	_ = json.NewEncoder(w).Encode(map[string]any{"lobbies": lobbies})
}

func (h *GamesHandler) GetLobby(w http.ResponseWriter, r *http.Request, lobbyID string) {
	userID, ok := currentUserIDFromGames(r)
	if !ok {
		WriteErr(w, r, http.StatusUnauthorized, "unauthorized")
		return
	}

	ctx := r.Context()
	key := "lobby:" + lobbyID
	m, err := h.Rdb.HGetAll(ctx, key).Result()
	if err != nil || len(m) == 0 {
		// TTL/уже закрыто — убрать устаревшие ссылки и групповой чат лобби.
		h.cleanupInviteLobbyChatMessages(ctx, lobbyID)
		_ = store.DeleteGameGroupChatByLobby(ctx, h.Pool, lobbyID)
		WriteErr(w, r, http.StatusNotFound, "lobby not found")
		return
	}

	creatorID := m["creator_id"]
	opponentID := m["opponent_id"]
	gameID := m["game_id"]
	status := m["status"]
	// Игра уже началась — chat-карточки «Войти в игру» больше не нужны.
	if status == lobbyStatusInGame {
		h.cleanupInviteLobbyChatMessages(ctx, lobbyID)
	}

	// Участники всегда видят лобби. Для открытого поиска и invite-по-ссылке
	// любой авторизованный пользователь может просмотреть waiting-лобби.
	inLobby := creatorID == userID.String() || opponentID == userID.String()
	if !inLobby {
		for _, p := range parsePlayerIDsCSV(m["player_ids"]) {
			if p == userID.String() {
				inLobby = true
				break
			}
		}
	}
	if !inLobby {
		if status != lobbyStatusWaitingMatchmake && status != lobbyStatusWaitingInvite {
			WriteErr(w, r, http.StatusForbidden, "forbidden")
			return
		}
	}

	creatorName := "Игрок"
	if creatorUUID, err := uuid.Parse(creatorID); err == nil {
		if creator, _ := store.GetUserByID(ctx, h.Pool, creatorUUID); creator != nil && creator.DisplayName != nil && *creator.DisplayName != "" {
			creatorName = *creator.DisplayName
		}
	}

	turnTimeSec, _ := strconv.Atoi(m["turn_time_sec"])
	cfg, variant := resolveVariantConfig(m["variant"], func() int {
		gs, _ := strconv.Atoi(m["grid_size"])
		return gs
	}())
	gridSize := cfg.GridSize
	stakeBronze, _ := strconv.Atoi(m["stake_bronze"])
	playerIDs := parsePlayerIDsCSV(m["player_ids"])
	if len(playerIDs) == 0 {
		playerIDs = []string{creatorID}
	}
	chatIDStr := strings.TrimSpace(m["chat_id"])
	// Multi: синхронизируем групповой чат с текущим составом (реванш/старые лобби
	// могли остаться без chat_id или без записи в chat_members).
	if cfg.MaxPlayers > 2 &&
		(status == lobbyStatusWaitingInvite || status == lobbyStatusWaitingMatchmake || status == lobbyStatusInGame) {
		memberUUIDs := make([]uuid.UUID, 0, len(playerIDs))
		for _, p := range playerIDs {
			if u, e := uuid.Parse(p); e == nil {
				memberUUIDs = append(memberUUIDs, u)
			}
		}
		title := "Крестики-нолики"
		switch variant {
		case gameengine.VariantMulti3:
			title = "На троих"
		case gameengine.VariantMulti4:
			title = "На четверых"
		}
		if cid, cerr := store.EnsureGameGroupChat(ctx, h.Pool, lobbyID, memberUUIDs, title, "tictactoe"); cerr == nil {
			chatIDStr = cid.String()
			if m["chat_id"] != chatIDStr {
				h.Rdb.HSet(ctx, key, "chat_id", chatIDStr)
			}
		}
	}
	gameType := strings.TrimSpace(m["game_type"])
	if gameType == "" {
		gameType = "tictactoe"
	}
	maxPlayers := cfg.MaxPlayers
	if mp, err := strconv.Atoi(m["max_players"]); err == nil && mp >= 2 {
		maxPlayers = mp
	}
	item := LobbyItem{
		ID:           lobbyID,
		CreatorID:    creatorID,
		CreatorName:  creatorName,
		Status:       status,
		Mode:         m["mode"],
		CreatedAt:    m["created_at"],
		TurnTimeSec:  turnTimeSec,
		Variant:      string(variant),
		GridSize:     gridSize,
		MaxPlayers:   maxPlayers,
		PlayersCount: len(playerIDs),
		PlayerIDs:    playerIDs,
		Players:      h.loadLobbyPlayers(ctx, playerIDs),
		Invited:      h.loadLobbyInvited(ctx, lobbyID, playerIDs),
		ChatID:       chatIDStr,
		StakeBronze:  stakeBronze,
		GameType:     gameType,
	}
	applyLobbyTypeFields(&item, m)
	if opponentID != "" {
		item.OpponentID = &opponentID
	}
	if gameID != "" {
		item.GameID = &gameID
	}

	w.Header().Set("Content-Type", "application/json")
	_ = json.NewEncoder(w).Encode(item)
}

// loadLobbyInvited — приглашённые, которые ещё не вошли в лобби.
func (h *GamesHandler) loadLobbyInvited(
	ctx context.Context,
	lobbyID string,
	playerIDs []string,
) []LobbyPlayerItem {
	ids, err := h.Rdb.SMembers(ctx, "lobby:"+lobbyID+":invited").Result()
	if err != nil || len(ids) == 0 {
		return nil
	}
	pending := make([]string, 0, len(ids))
	for _, id := range ids {
		if stringSliceContains(playerIDs, id) {
			continue
		}
		pending = append(pending, id)
	}
	if len(pending) == 0 {
		return nil
	}
	sort.Strings(pending)
	return h.loadLobbyPlayers(ctx, pending)
}

func (h *GamesHandler) loadLobbyPlayers(ctx context.Context, playerIDs []string) []LobbyPlayerItem {
	uids := make([]uuid.UUID, 0, len(playerIDs))
	for _, idStr := range playerIDs {
		if uid, err := uuid.Parse(idStr); err == nil {
			uids = append(uids, uid)
		}
	}
	users, _ := store.GetUsersByIDs(ctx, h.Pool, uids)
	out := make([]LobbyPlayerItem, 0, len(playerIDs))
	for _, idStr := range playerIDs {
		p := LobbyPlayerItem{ID: idStr, DisplayName: "Игрок"}
		uid, err := uuid.Parse(idStr)
		if err != nil {
			out = append(out, p)
			continue
		}
		if u := users[uid]; u != nil {
			if u.DisplayName != nil && *u.DisplayName != "" {
				p.DisplayName = *u.DisplayName
			}
			p.AvatarKind = u.AvatarKind
			p.AvatarValue = u.AvatarValue
		}
		out = append(out, p)
	}
	return out
}

func (h *GamesHandler) InviteToLobby(w http.ResponseWriter, r *http.Request, lobbyID string) {
	userID, ok := currentUserIDFromGames(r)
	if !ok {
		WriteErr(w, r, http.StatusUnauthorized, "unauthorized")
		return
	}

	var body InviteBody
	if err := json.NewDecoder(r.Body).Decode(&body); err != nil {
		WriteErr(w, r, http.StatusBadRequest, "invalid JSON")
		return
	}
	friendID, err := uuid.Parse(strings.TrimSpace(body.FriendUserID))
	if err != nil {
		WriteErr(w, r, http.StatusBadRequest, "invalid friend_user_id")
		return
	}
	if friendID == userID {
		WriteErr(w, r, http.StatusBadRequest, "cannot invite yourself")
		return
	}

	ctx := r.Context()
	key := "lobby:" + lobbyID
	m, err := h.Rdb.HGetAll(ctx, key).Result()
	if err != nil || len(m) == 0 {
		WriteErr(w, r, http.StatusNotFound, "lobby not found")
		return
	}
	// Из открытого поиска тоже можно позвать друга — лобби ждёт игроков
	// (waiting_matchmake), и приглашение просто добавляет ещё одного.
	if m["status"] != lobbyStatusWaitingInvite &&
		m["status"] != lobbyStatusWaitingMatchmake {
		WriteErr(w, r, http.StatusBadRequest, "lobby not in invite mode")
		return
	}
	// Приглашать может любой участник лобби (не только создатель) —
	// иначе после Join в multi «Своя игра» кнопка «Пригласить» даёт 403.
	players := parsePlayerIDsCSV(m["player_ids"])
	if len(players) == 0 {
		players = []string{m["creator_id"]}
	}
	isMember := false
	for _, p := range players {
		if p == userID.String() {
			isMember = true
			break
		}
	}
	if !isMember && m["creator_id"] != userID.String() {
		WriteErr(w, r, http.StatusForbidden, "forbidden")
		return
	}
	// Уже в лобби — повторно не зовём.
	for _, p := range players {
		if p == friendID.String() {
			WriteErr(w, r, http.StatusBadRequest, "user already in lobby")
			return
		}
	}

	friends, err := store.ListFriendships(ctx, h.Pool, userID)
	if err != nil {
		WriteErr(w, r, http.StatusInternalServerError, "server error")
		return
	}
	var isFriend bool
	for _, f := range friends {
		if f.User.ID == friendID {
			isFriend = true
			break
		}
	}
	if !isFriend {
		WriteErr(w, r, http.StatusForbidden, "user is not your friend")
		return
	}

	invitedKey := key + ":invited"
	// Явный повторный зов после отказа снова показывает карточку.
	h.Rdb.SRem(ctx, lobbyDeclinedRedisKey(lobbyID), friendID.String())
	h.Rdb.SAdd(ctx, invitedKey, friendID.String())
	h.Rdb.Expire(ctx, invitedKey, lobbyTTL)
	h.trackUserInvite(ctx, friendID.String(), lobbyID)
	h.Rdb.HSet(ctx, key, "invite_target_id", friendID.String())
	h.Rdb.Expire(ctx, key, lobbyTTL)

	creator, _ := store.GetUserByID(ctx, h.Pool, userID)
	creatorName := "Игрок"
	creatorAvatarKind := ""
	creatorAvatarValue := ""
	if creator != nil {
		if creator.DisplayName != nil && *creator.DisplayName != "" {
			creatorName = *creator.DisplayName
		}
		if creator.AvatarKind != "" {
			creatorAvatarKind = creator.AvatarKind
		}
		if creator.AvatarValue != nil && *creator.AvatarValue != "" {
			creatorAvatarValue = *creator.AvatarValue
		}
	}
	turnTimeSec, _ := strconv.Atoi(m["turn_time_sec"])
	gridSize, _ := strconv.Atoi(m["grid_size"])
	if !validGridSize[gridSize] {
		gridSize = 3
	}
	swapRule := m["swap_rule"] == "true"
	firstMoveRestriction := m["first_move_restriction"] == "true"

	stakeBronze, _ := strconv.Atoi(m["stake_bronze"])
	if stakeBronze < 2 {
		stakeBronze = 2
	}
	cfg, variant := resolveVariantConfig(m["variant"], gridSize)
	maxPlayers, _ := strconv.Atoi(m["max_players"])
	if maxPlayers < 2 {
		maxPlayers = cfg.MaxPlayers
	}
	// game_type берём из лобби — handler общий для всех игр (durak и др.).
	gameType := strings.TrimSpace(m["game_type"])
	if gameType == "" {
		gameType = "tictactoe"
	}
	inviteData := map[string]any{
		"type":          "game_invite",
		"lobby_id":      lobbyID,
		"creator_id":    userID.String(),
		"creator_name":  creatorName,
		"game_type":     gameType,
		"turn_time_sec": turnTimeSec,
		"max_players":   maxPlayers,
		"stake_bronze":  stakeBronze,
	}
	if gameType == durakGameType {
		deckSize, _ := strconv.Atoi(m["deck_size"])
		if deckSize == 0 {
			deckSize = 36
		}
		gm := strings.TrimSpace(m["game_mode"])
		if gm == "" {
			gm = "podkidnoi"
		}
		inviteData["deck_size"] = deckSize
		inviteData["game_mode"] = gm
	} else if gameType == battleshipGameType {
		inviteData["first_move_restriction"] = firstMoveRestriction
	} else if gameType == unoGameType {
		inviteData["variant"] = "classic"
		inviteData["game_mode"] = "classic"
	} else if gameType == dominoGameType {
		mode := domino.NormalizeMode(m["game_mode"])
		inviteData["variant"] = mode
		inviteData["game_mode"] = mode
	} else if gameType == pokerGameType {
		inviteData["game_mode"] = "holdem"
	} else if gameType == nardyGameType {
		mode := nardy.NormalizeMode(m["game_mode"])
		inviteData["variant"] = mode
		inviteData["game_mode"] = mode
	} else if mode, ok := boardGameInviteMode(gameType, m); ok {
		inviteData["variant"] = mode
		inviteData["game_mode"] = mode
	} else {
		inviteData["variant"] = string(variant)
		inviteData["grid_size"] = cfg.GridSize
		inviteData["swap_rule"] = swapRule
		inviteData["first_move_restriction"] = firstMoveRestriction
	}
	if creatorAvatarKind != "" {
		inviteData["creator_avatar_kind"] = creatorAvatarKind
	}
	if creatorAvatarValue != "" {
		inviteData["creator_avatar_value"] = creatorAvatarValue
	}
	h.broadcast([]uuid.UUID{friendID}, inviteData)

	w.Header().Set("Content-Type", "application/json")
	_ = json.NewEncoder(w).Encode(map[string]any{"invited": true})
}

func (h *GamesHandler) JoinLobby(w http.ResponseWriter, r *http.Request, lobbyID string) {
	userID, ok := currentUserIDFromGames(r)
	if !ok {
		WriteErr(w, r, http.StatusUnauthorized, "unauthorized")
		return
	}

	ctx := r.Context()
	key := "lobby:" + lobbyID
	m, err := h.Rdb.HGetAll(ctx, key).Result()
	if err != nil || len(m) == 0 {
		h.cleanupInviteLobbyChatMessages(ctx, lobbyID)
		_ = store.DeleteGameGroupChatByLobby(ctx, h.Pool, lobbyID)
		WriteErr(w, r, http.StatusNotFound, "lobby not found")
		return
	}
	// Дурак и др. — только через свой join endpoint (иначе ставка/старт ломаются).
	if gt := strings.TrimSpace(m["game_type"]); gt != "" && gt != "tictactoe" {
		WriteErr(w, r, http.StatusBadRequest, "wrong game type")
		return
	}

	creatorID := m["creator_id"]
	status := m["status"]

	if status == lobbyStatusInGame {
		h.cleanupInviteLobbyChatMessages(ctx, lobbyID)
		WriteErr(w, r, http.StatusConflict, "game already started with another opponent")
		return
	}

	if creatorID == userID.String() {
		WriteErr(w, r, http.StatusBadRequest, "cannot join own lobby")
		return
	}

	if status != lobbyStatusWaitingInvite && status != lobbyStatusWaitingMatchmake {
		WriteErr(w, r, http.StatusBadRequest, "lobby not joinable")
		return
	}

	creatorUUID, _ := uuid.Parse(creatorID)

	if status == lobbyStatusWaitingInvite {
		lockKey := "rematch_lock:" + minUUID(creatorUUID, userID) + ":" + maxUUID(creatorUUID, userID)
		ok, _ := h.Rdb.SetNX(ctx, lockKey, "1", 15*time.Second).Result()
		if !ok {
			// Без Sleep на воркере — клиент сам обновит лобби/активную игру.
			for _, u := range []uuid.UUID{creatorUUID, userID} {
				if gid, _ := h.Rdb.Get(ctx, userActiveGameKey(u)).Result(); gid != "" {
					if gm, _ := h.Rdb.HGet(ctx, "game:"+gid, "status").Result(); gm == gameStatusActive {
						WriteErr(w, r, http.StatusConflict, "you or opponent already has an active game")
						return
					}
				}
			}
			WriteErr(w, r, http.StatusConflict, "game already created, refresh the page")
			return
		}
		defer h.Rdb.Del(ctx, lockKey)
	}

	turnTimeSec, _ := strconv.Atoi(m["turn_time_sec"])
	cfg, variant := resolveVariantConfig(m["variant"], func() int {
		gs, _ := strconv.Atoi(m["grid_size"])
		return gs
	}())
	gridSize := cfg.GridSize
	stakeBronze, _ := strconv.Atoi(m["stake_bronze"])
	if stakeBronze < 2 {
		stakeBronze = 2
	}

	players := parsePlayerIDsCSV(m["player_ids"])
	if len(players) == 0 {
		players = []string{creatorID}
	}
	alreadyMember := false
	for _, p := range players {
		if p == userID.String() {
			alreadyMember = true
			break
		}
	}
	// Живая партия блокирует. Своё ожидание реванша — закрываем и входим сюда.
	// Проверяем ДО alreadyMember: иначе повторный join в старое лобби реванша
	// обходил блокировку, пока идёт другая партия.
	if h.prepareJoinLobbySession(ctx, userID, lobbyID) {
		WriteErr(w, r, http.StatusConflict, "finish your current game first")
		return
	}

	// Повторный join (двойной тап / перезаход) — не ошибка, а текущее состояние.
	if alreadyMember {
		setUserActiveLobby(ctx, h.Rdb, userID, lobbyID)
		chatIDStr := strings.TrimSpace(m["chat_id"])
		waitingMore := len(players) < cfg.MaxPlayers
		w.Header().Set("Content-Type", "application/json")
		resp := map[string]any{
			"joined":        true,
			"status":        status,
			"players_count": len(players),
			"max_players":   cfg.MaxPlayers,
			"waiting_more":  waitingMore,
			"already":       true,
		}
		if chatIDStr != "" {
			resp["chat_id"] = chatIDStr
		}
		if gid := strings.TrimSpace(m["game_id"]); gid != "" {
			resp["game_id"] = gid
			resp["waiting_more"] = false
		}
		_ = json.NewEncoder(w).Encode(resp)
		return
	}

	if len(players) >= cfg.MaxPlayers {
		WriteErr(w, r, http.StatusConflict, "lobby is full")
		return
	}

	bal, err := store.GetBalance(ctx, h.Pool, userID)
	if err != nil {
		WriteErr(w, r, http.StatusInternalServerError, "server error")
		return
	}
	if bal < stakeBronze {
		WriteErr(w, r, http.StatusPaymentRequired, "insufficient balance")
		return
	}

	players = append(players, userID.String())
	if len(players) < cfg.MaxPlayers {
		// Ещё ждём игроков (multi3/multi4).
		pipe := h.Rdb.Pipeline()
		pipe.HSet(ctx, key,
			"player_ids", formatPlayerIDsCSV(players),
			"opponent_id", userID.String(),
			"variant", string(variant),
			"max_players", strconv.Itoa(cfg.MaxPlayers),
		)
		pipe.Expire(ctx, key, 24*time.Hour)
		if _, err := pipe.Exec(ctx); err != nil {
			WriteErr(w, r, http.StatusInternalServerError, "server error")
			return
		}
		notify := make([]uuid.UUID, 0, len(players))
		memberUUIDs := make([]uuid.UUID, 0, len(players))
		for _, p := range players {
			if u, e := uuid.Parse(p); e == nil {
				notify = append(notify, u)
				memberUUIDs = append(memberUUIDs, u)
			}
		}
		chatIDStr := m["chat_id"]
		if cfg.MaxPlayers > 2 {
			title := "На троих"
			if variant == gameengine.VariantMulti4 {
				title = "На четверых"
			}
			if cid, cerr := store.EnsureGameGroupChat(ctx, h.Pool, lobbyID, memberUUIDs, title, "tictactoe"); cerr == nil {
				chatIDStr = cid.String()
				h.Rdb.HSet(ctx, key, "chat_id", chatIDStr)
			}
		}
		payload := map[string]any{
			"type":          "lobby_updated",
			"lobby_id":      lobbyID,
			"player_ids":    players,
			"players_count": len(players),
			"max_players":   cfg.MaxPlayers,
			"players":       h.loadLobbyPlayers(ctx, players),
		}
		if chatIDStr != "" {
			payload["chat_id"] = chatIDStr
		}
		h.broadcast(notify, payload)
		h.broadcast(notify, map[string]any{"type": "chat_list_changed"})
		setUserActiveLobby(ctx, h.Rdb, userID, lobbyID)
		w.Header().Set("Content-Type", "application/json")
		resp := map[string]any{
			"joined":        true,
			"status":        status,
			"players_count": len(players),
			"max_players":   cfg.MaxPlayers,
			"waiting_more":  true,
		}
		if chatIDStr != "" {
			resp["chat_id"] = chatIDStr
		}
		_ = json.NewEncoder(w).Encode(resp)
		return
	}

	// Полный состав — стартуем игру.
	uuids := make([]uuid.UUID, 0, len(players))
	for _, p := range players {
		u, e := uuid.Parse(p)
		if e != nil {
			WriteErr(w, r, http.StatusInternalServerError, "server error")
			return
		}
		uuids = append(uuids, u)
		pb, e := store.GetBalance(ctx, h.Pool, u)
		if e != nil {
			WriteErr(w, r, http.StatusInternalServerError, "server error")
			return
		}
		if pb < stakeBronze {
			WriteErr(w, r, http.StatusConflict, "a player has insufficient balance")
			return
		}
	}

	chatIDStr := m["chat_id"]
	if cfg.MaxPlayers > 2 {
		title := "На троих"
		if variant == gameengine.VariantMulti4 {
			title = "На четверых"
		}
		if cid, cerr := store.EnsureGameGroupChat(ctx, h.Pool, lobbyID, uuids, title, "tictactoe"); cerr == nil {
			chatIDStr = cid.String()
			h.Rdb.HSet(ctx, key, "chat_id", chatIDStr)
			h.broadcast(uuids, map[string]any{"type": "chat_list_changed"})
		}
	}

	gameID := uuid.New().String()
	gameKey := "game:" + gameID
	assignment := assignMarksRandom(cfg.Marks, players, rand.Shuffle)
	board := emptyBoardJSON(gridSize)

	pipe := h.Rdb.Pipeline()
	pipe.HSet(ctx, key,
		"opponent_id", userID.String(),
		"status", lobbyStatusInGame,
		"game_id", gameID,
		"variant", string(variant),
		"player_ids", formatPlayerIDsCSV(players),
		"max_players", strconv.Itoa(cfg.MaxPlayers),
	)
	pipe.Expire(ctx, key, 24*time.Hour)
	if status == lobbyStatusWaitingMatchmake {
		pipe.LRem(ctx, matchmakeKeyVariant(turnTimeSec, variant, stakeBronze), 0, creatorID+":"+lobbyID)
	}

	if err := store.DeductCoinsMany(ctx, h.Pool, uuids, stakeBronze); err != nil {
		WriteErr(w, r, http.StatusPaymentRequired, "insufficient balance")
		return
	}

	gameFields := []any{
		"board", board,
		"turn", cfg.Marks[0],
		"status", gameStatusActive,
		"lobby_id", lobbyID,
		"turn_time_sec", strconv.Itoa(turnTimeSec),
		"variant", string(variant),
		"grid_size", strconv.Itoa(gridSize),
		"max_players", strconv.Itoa(cfg.MaxPlayers),
		"swap_rule", "false",
		"first_move_restriction", "false",
		"swapped", "false",
		"stake_bronze", strconv.Itoa(stakeBronze),
		"started_at", time.Now().UTC().Format(time.RFC3339Nano),
	}
	if chatIDStr != "" {
		gameFields = append(gameFields, "chat_id", chatIDStr)
	}
	gameFields = append(gameFields, markFieldsForRedis(assignment)...)
	if variant == gameengine.VariantUltimate {
		gameFields = append(gameFields, "next_board", "-1", "meta_board", formatMetaBoard(make([]string, 9)))
	}
	if turnTimeSec > 0 {
		deadline := time.Now().UTC().Unix() + int64(turnTimeSec)
		gameFields = append(gameFields, "turn_deadline", strconv.FormatInt(deadline, 10))
	}
	pipe.HSet(ctx, gameKey, gameFields...)
	pipe.Expire(ctx, gameKey, 24*time.Hour)

	if _, err := pipe.Exec(ctx); err != nil {
		WriteErr(w, r, http.StatusInternalServerError, "server error")
		return
	}

	for _, u := range uuids {
		clearUserActiveLobby(ctx, h.Rdb, u)
		setUserActiveGame(ctx, h.Rdb, u, gameID)
	}

	if status == lobbyStatusWaitingInvite {
		keys, _ := h.lobbyHashKeys(ctx)
		for _, k := range keys {
			if k == key || strings.HasSuffix(k, ":invited") {
				continue
			}
			lm, _ := h.Rdb.HGetAll(ctx, k).Result()
			if lm["status"] != lobbyStatusWaitingInvite {
				continue
			}
			isReverse := lm["creator_id"] == userID.String() && lm["invite_target_id"] == creatorID
			isDupFromCreator := lm["creator_id"] == creatorID && lm["invite_target_id"] == userID.String()
			if !isReverse && !isDupFromCreator {
				continue
			}
			h.Rdb.Del(ctx, k)
			h.Rdb.Del(ctx, k+":invited")
			staleLobbyID := strings.TrimPrefix(k, "lobby:")
			h.forgetLobby(staleLobbyID)
			if staleLobbyID != "" {
				h.cleanupInviteLobbyChatMessages(ctx, staleLobbyID)
				_ = store.DeleteGameGroupChatByLobby(ctx, h.Pool, staleLobbyID)
			}
			if isDupFromCreator && staleLobbyID != "" {
				h.broadcast([]uuid.UUID{userID}, map[string]any{
					"type":     "lobby_updated",
					"lobby_id": staleLobbyID,
					"left":     true,
				})
			}
		}
		// Приглашённые (кто не успел войти) — снять карточку.
		h.notifyAndClearLobbyInvites(ctx, lobbyID)
	}

	h.cleanupInviteLobbyChatMessages(ctx, lobbyID)

	startPayload := map[string]any{
		"type":        "lobby_updated",
		"lobby_id":    lobbyID,
		"game_id":     gameID,
		"opponent_id": userID.String(),
	}
	if chatIDStr != "" {
		startPayload["chat_id"] = chatIDStr
	}
	h.broadcast(uuids, startPayload)
	h.publishGameStarted(uuids, gameID, lobbyID)

	w.Header().Set("Content-Type", "application/json")
	resp := map[string]any{
		"joined":  true,
		"game_id": gameID,
		"status":  lobbyStatusInGame,
	}
	if chatIDStr != "" {
		resp["chat_id"] = chatIDStr
	}
	_ = json.NewEncoder(w).Encode(resp)
}

// cleanupInviteLobbyChatMessages удаляет chat-сообщения со ссылкой на лобби
// (старт игры, закрытие лобби, отклонение инвайта) и шлёт realtime участникам.
func (h *GamesHandler) cleanupInviteLobbyChatMessages(ctx context.Context, lobbyID string) {
	if h == nil || h.Pool == nil {
		return
	}
	deleted, err := store.DeleteInviteLobbyShareMessages(ctx, h.Pool, lobbyID)
	if err != nil || len(deleted) == 0 {
		return
	}
	listChanged := make(map[uuid.UUID]struct{}, len(deleted)*2)
	for _, item := range deleted {
		h.broadcast([]uuid.UUID{item.LowUserID, item.HighUserID}, map[string]any{
			"type":       "chat_message_deleted",
			"chat_id":    item.ChatID.String(),
			"message_id": item.MessageID.String(),
		})
		listChanged[item.LowUserID] = struct{}{}
		listChanged[item.HighUserID] = struct{}{}
	}
	if len(listChanged) == 0 {
		return
	}
	ids := make([]uuid.UUID, 0, len(listChanged))
	for id := range listChanged {
		ids = append(ids, id)
	}
	h.broadcast(ids, map[string]any{"type": "chat_list_changed"})
}

// lobbyAudienceUUIDs — участники лобби + все, кому уже ушло приглашение
// (ещё не вступили в player_ids). Нужно, чтобы при роспуске снять карточки «Вас пригласили».
func (h *GamesHandler) lobbyAudienceUUIDs(ctx context.Context, key string, m map[string]string, playerIDs []string) []uuid.UUID {
	seen := make(map[string]struct{}, len(playerIDs)+4)
	out := make([]uuid.UUID, 0, len(playerIDs)+4)
	add := func(raw string) {
		s := strings.TrimSpace(raw)
		if s == "" {
			return
		}
		if _, ok := seen[s]; ok {
			return
		}
		u, err := uuid.Parse(s)
		if err != nil {
			return
		}
		seen[s] = struct{}{}
		out = append(out, u)
	}
	for _, p := range playerIDs {
		add(p)
	}
	add(m["creator_id"])
	add(m["opponent_id"])
	add(m["invite_target_id"])
	if h.Rdb != nil {
		if members, err := h.Rdb.SMembers(ctx, key+":invited").Result(); err == nil {
			for _, id := range members {
				add(id)
			}
		}
	}
	return out
}

func (h *GamesHandler) LeaveLobby(w http.ResponseWriter, r *http.Request, lobbyID string) {
	userID, ok := currentUserIDFromGames(r)
	if !ok {
		WriteErr(w, r, http.StatusUnauthorized, "unauthorized")
		return
	}

	ctx := r.Context()
	m, err := h.Rdb.HGetAll(ctx, "lobby:"+lobbyID).Result()
	if err != nil || len(m) == 0 {
		h.cleanupInviteLobbyChatMessages(ctx, lobbyID)
		_ = store.DeleteGameGroupChatByLobby(ctx, h.Pool, lobbyID)
		WriteErr(w, r, http.StatusNotFound, "lobby not found")
		return
	}

	status := m["status"]
	players := parsePlayerIDsCSV(m["player_ids"])
	if len(players) == 0 {
		players = []string{m["creator_id"]}
	}

	if status == lobbyStatusInGame {
		WriteErr(w, r, http.StatusBadRequest, "game already started")
		return
	}

	if !userInLobbyMembers(userID.String(), m, players) {
		WriteErr(w, r, http.StatusForbidden, "forbidden")
		return
	}

	res := h.applyLeaveWaitingLobby(ctx, userID, lobbyID, m, players)
	w.Header().Set("Content-Type", "application/json")
	if res.Closed {
		_ = json.NewEncoder(w).Encode(map[string]any{"left": true, "closed": true})
		return
	}
	_ = json.NewEncoder(w).Encode(map[string]any{
		"left":       true,
		"closed":     false,
		"creator_id": res.CreatorID,
	})
}

func userInLobbyMembers(userID string, m map[string]string, players []string) bool {
	if m["creator_id"] == userID || m["opponent_id"] == userID {
		return true
	}
	for _, p := range players {
		if p == userID {
			return true
		}
	}
	return false
}

type leaveLobbyResult struct {
	Closed    bool
	CreatorID string
}

func (h *GamesHandler) applyLeaveWaitingLobby(
	ctx context.Context,
	userID uuid.UUID,
	lobbyID string,
	m map[string]string,
	players []string,
) leaveLobbyResult {
	key := "lobby:" + lobbyID
	creatorID := m["creator_id"]
	opponentID := m["opponent_id"]
	status := m["status"]

	clearUserActiveLobby(ctx, h.Rdb, userID)

	remaining := make([]string, 0, len(players))
	for _, p := range players {
		if p != userID.String() {
			remaining = append(remaining, p)
		}
	}
	// Если ушёл создатель, но в лобби ещё есть игроки — не закрываем:
	// передаём creator следующему (и «Своя игра» invite, и matchmake).
	// Иначе у оставшихся «Лобби не найдено» вместо продолжения приглашений.
	dissolve := creatorID == userID.String()
	if dissolve && len(remaining) > 0 {
		newCreator := remaining[0]
		h.Rdb.HSet(ctx, key, "creator_id", newCreator)
		creatorID = newCreator
		dissolve = false
	}
	if !dissolve && len(remaining) == 0 {
		dissolve = true
	}

	if dissolve {
		// Сначала аудитория (включая :invited), потом invite_cancelled + Del.
		notifyIDs := h.lobbyAudienceUUIDs(ctx, key, m, players)
		h.notifyAndClearLobbyInvites(ctx, lobbyID)
		h.Rdb.Del(ctx, key)
		if status == lobbyStatusWaitingMatchmake {
			turnTimeSec, _ := strconv.Atoi(m["turn_time_sec"])
			stakeBronze, _ := strconv.Atoi(m["stake_bronze"])
			if m["game_type"] == battleshipGameType {
				h.Rdb.LRem(ctx, battleshipMatchmakeKey(turnTimeSec, stakeBronze), 0, creatorID+":"+lobbyID)
			} else {
				_, variant := resolveVariantConfig(m["variant"], func() int {
					gs, _ := strconv.Atoi(m["grid_size"])
					return gs
				}())
				h.Rdb.LRem(ctx, matchmakeKeyVariant(turnTimeSec, variant, stakeBronze), 0, creatorID+":"+lobbyID)
			}
		}
		h.cleanupInviteLobbyChatMessages(ctx, lobbyID)
		_ = store.DeleteGameGroupChatByLobby(ctx, h.Pool, lobbyID)
		h.broadcast(notifyIDs, map[string]any{
			"type":     "lobby_updated",
			"lobby_id": lobbyID,
			"left":     true,
			"closed":   true,
		})
		h.broadcast(notifyIDs, map[string]any{"type": "chat_list_changed"})
		if m["mode"] == "matchmake" && strings.TrimSpace(m["invite_target_id"]) == "" {
			h.notifyPublicLobbiesChanged()
		}
		return leaveLobbyResult{Closed: true, CreatorID: creatorID}
	}

	h.Rdb.HSet(ctx, key, "player_ids", formatPlayerIDsCSV(remaining))
	if opponentID == userID.String() {
		newOpp := ""
		for _, p := range remaining {
			if p != creatorID {
				newOpp = p
				break
			}
		}
		h.Rdb.HSet(ctx, key, "opponent_id", newOpp)
	}
	if chatIDStr := strings.TrimSpace(m["chat_id"]); chatIDStr != "" {
		if cid, e := uuid.Parse(chatIDStr); e == nil {
			_ = store.RemoveChatMember(ctx, h.Pool, cid, userID)
			h.broadcast([]uuid.UUID{userID}, map[string]any{"type": "chat_list_changed"})
		}
	}
	rest := make([]uuid.UUID, 0, len(remaining))
	for _, p := range remaining {
		if u, e := uuid.Parse(p); e == nil {
			rest = append(rest, u)
		}
	}
	h.broadcast(rest, map[string]any{
		"type":          "lobby_updated",
		"lobby_id":      lobbyID,
		"creator_id":    creatorID,
		"player_ids":    remaining,
		"players_count": len(remaining),
		"players":       h.loadLobbyPlayers(ctx, remaining),
		"left_user_id":  userID.String(),
	})
	h.broadcast(rest, map[string]any{"type": "chat_list_changed"})
	if m["mode"] == "matchmake" && strings.TrimSpace(m["invite_target_id"]) == "" {
		h.notifyPublicLobbiesChanged()
	}
	return leaveLobbyResult{Closed: false, CreatorID: creatorID}
}

// prepareJoinLobbySession — true = живая партия, нельзя войти.
// Своё ожидание реванша / протухший указатель не блокируют: закрываем и идём в target.
func (h *GamesHandler) prepareJoinLobbySession(ctx context.Context, userID uuid.UUID, targetLobbyID string) bool {
	if h.blockingActiveGameID(ctx, userID) != "" {
		return true
	}
	return h.reconcileOtherActiveLobby(ctx, userID, targetLobbyID)
}

func (h *GamesHandler) reconcileOtherActiveLobby(ctx context.Context, userID uuid.UUID, targetLobbyID string) bool {
	if h.Rdb == nil {
		return false
	}
	lid, err := h.Rdb.Get(ctx, userActiveLobbyKey(userID)).Result()
	if err != nil || lid == "" || lid == targetLobbyID {
		return false
	}
	m, _ := h.Rdb.HGetAll(ctx, "lobby:"+lid).Result()
	status := ""
	gameStatus := ""
	if len(m) > 0 {
		status = m["status"]
		if gid := strings.TrimSpace(m["game_id"]); gid != "" {
			if gm, _ := h.Rdb.HGetAll(ctx, "game:"+gid).Result(); len(gm) > 0 {
				gameStatus = gm["status"]
			}
		}
	}
	switch classifyOtherLobbyForJoin(lid, targetLobbyID, status, gameStatus) {
	case otherLobbyBlock:
		return true
	case otherLobbyClear:
		clearUserActiveLobbyIfMatch(ctx, h.Rdb, userID, lid)
		return false
	case otherLobbyRelease:
		players := parsePlayerIDsCSV(m["player_ids"])
		if len(players) == 0 {
			players = []string{m["creator_id"]}
		}
		if !userInLobbyMembers(userID.String(), m, players) {
			clearUserActiveLobbyIfMatch(ctx, h.Rdb, userID, lid)
			return false
		}
		h.applyLeaveWaitingLobby(ctx, userID, lid, m, players)
		return false
	default:
		return false
	}
}

func (h *GamesHandler) DeclineInvite(w http.ResponseWriter, r *http.Request, lobbyID string) {
	userID, ok := currentUserIDFromGames(r)
	if !ok {
		WriteErr(w, r, http.StatusUnauthorized, "unauthorized")
		return
	}

	ctx := r.Context()
	key := "lobby:" + lobbyID
	m, err := h.Rdb.HGetAll(ctx, key).Result()
	if err != nil || len(m) == 0 {
		WriteErr(w, r, http.StatusNotFound, "lobby not found")
		return
	}

	if m["status"] != lobbyStatusWaitingInvite &&
		m["status"] != lobbyStatusWaitingMatchmake {
		WriteErr(w, r, http.StatusBadRequest, "lobby invite expired")
		return
	}
	invitedKey := key + ":invited"
	declinedKey := lobbyDeclinedRedisKey(lobbyID)
	// Отказ помним, даже если гость пришёл по ссылке и не был в :invited.
	h.Rdb.SAdd(ctx, declinedKey, userID.String())
	h.Rdb.Expire(ctx, declinedKey, lobbyTTL)
	isInvited, _ := h.Rdb.SIsMember(ctx, invitedKey, userID.String()).Result()
	wasTarget := m["invite_target_id"] == userID.String()
	h.Rdb.SRem(ctx, invitedKey, userID.String())
	h.untrackUserInvite(ctx, userID.String(), lobbyID)
	if wasTarget {
		h.Rdb.HDel(ctx, key, "invite_target_id")
	}
	h.broadcast([]uuid.UUID{userID}, map[string]any{
		"type":     "invite_cancelled",
		"lobby_id": lobbyID,
		"reason":   "declined",
	})
	if !isInvited && !wasTarget {
		w.Header().Set("Content-Type", "application/json")
		_ = json.NewEncoder(w).Encode(map[string]any{
			"declined": true,
			"closed":   false,
		})
		return
	}

	creatorID := m["creator_id"]
	creatorUUID, _ := uuid.Parse(creatorID)
	players := parsePlayerIDsCSV(m["player_ids"])
	if len(players) == 0 {
		players = []string{creatorID}
	}

	// Отказ НЕ закрывает лобби (в т.ч. 1×1): создатель может пригласить
	// другого друга или ждать по той же ссылке. Раньше 1×1 удалял лобби
	// после первого отказа → «Лобби не найдено» при следующем Invite.
	notify := []uuid.UUID{creatorUUID}
	for _, pid := range players {
		if u, err := uuid.Parse(pid); err == nil && u != creatorUUID {
			notify = append(notify, u)
		}
	}
	h.broadcast(notify, map[string]any{
		"type":     "invite_declined",
		"lobby_id": lobbyID,
		"closed":   false,
		"user_id":  userID.String(),
	})
	// Только у отказавшегося сбрасываем active_lobby; создателя не трогаем.
	clearUserActiveLobbyIfMatch(ctx, h.Rdb, userID, lobbyID)
	w.Header().Set("Content-Type", "application/json")
	_ = json.NewEncoder(w).Encode(map[string]any{
		"declined": true,
		"closed":   false,
	})
}

// notifyAndClearLobbyInvites — убрать приглашения: WS invite_cancelled + Del :invited.
// Вызывать при старте партии / роспуске, чтобы карточка не зависала у приглашённых.
func (h *GamesHandler) notifyAndClearLobbyInvites(ctx context.Context, lobbyID string) {
	if h.Rdb == nil || lobbyID == "" {
		return
	}
	key := "lobby:" + lobbyID
	invitedKey := key + ":invited"
	members, _ := h.Rdb.SMembers(ctx, invitedKey).Result()
	m, _ := h.Rdb.HGetAll(ctx, key).Result()
	seen := map[string]struct{}{}
	for _, mid := range members {
		if mid = strings.TrimSpace(mid); mid != "" {
			seen[mid] = struct{}{}
		}
	}
	if t := strings.TrimSpace(m["invite_target_id"]); t != "" {
		seen[t] = struct{}{}
	}
	uuids := make([]uuid.UUID, 0, len(seen))
	for id := range seen {
		h.untrackUserInvite(ctx, id, lobbyID)
		u, err := uuid.Parse(id)
		if err != nil {
			continue
		}
		uuids = append(uuids, u)
		clearUserActiveLobbyIfMatch(ctx, h.Rdb, u, lobbyID)
	}
	if len(uuids) > 0 {
		h.broadcast(uuids, map[string]any{
			"type":     "invite_cancelled",
			"lobby_id": lobbyID,
			"reason":   "lobby_closed",
		})
	}
	h.Rdb.Del(ctx, invitedKey)
}

// ListPendingInvites — GET /api/games/invites — лобби, куда меня пригласили и ещё ждут.
func (h *GamesHandler) ListPendingInvites(w http.ResponseWriter, r *http.Request) {
	userID, ok := currentUserIDFromGames(r)
	if !ok {
		WriteErr(w, r, http.StatusUnauthorized, "unauthorized")
		return
	}
	ctx := r.Context()
	uid := userID.String()
	indexed, err := h.Rdb.SMembers(ctx, userInvitesRedisKey(uid)).Result()
	if err != nil {
		WriteErr(w, r, http.StatusInternalServerError, "server error")
		return
	}
	out := make([]map[string]any, 0)
	for _, lobbyID := range mergePendingInviteLobbyIDs(indexed, nil) {
		invitedKey := "lobby:" + lobbyID + ":invited"
		okMem, _ := h.Rdb.SIsMember(ctx, invitedKey, uid).Result()
		declined, _ := h.Rdb.SIsMember(ctx, lobbyDeclinedRedisKey(lobbyID), uid).Result()
		m, _ := h.Rdb.HGetAll(ctx, "lobby:"+lobbyID).Result()
		if !pendingInviteVisible(okMem, m["invite_target_id"], uid, declined) {
			h.untrackUserInvite(ctx, uid, lobbyID)
			continue
		}
		if len(m) == 0 {
			h.untrackUserInvite(ctx, uid, lobbyID)
			continue
		}
		st := m["status"]
		if st != lobbyStatusWaitingInvite && st != lobbyStatusWaitingMatchmake {
			h.untrackUserInvite(ctx, uid, lobbyID)
			continue
		}
		creatorID := strings.TrimSpace(m["creator_id"])
		if creatorID == "" || creatorID == uid {
			continue
		}
		creatorUUID, err := uuid.Parse(creatorID)
		if err != nil {
			continue
		}
		creator, _ := store.GetUserByID(ctx, h.Pool, creatorUUID)
		creatorName := "Игрок"
		creatorAvatarKind := "letter"
		creatorAvatarValue := ""
		if creator != nil {
			if creator.DisplayName != nil && *creator.DisplayName != "" {
				creatorName = *creator.DisplayName
			}
			if creator.AvatarKind != "" {
				creatorAvatarKind = creator.AvatarKind
			}
			if creator.AvatarValue != nil {
				creatorAvatarValue = *creator.AvatarValue
			}
		}
		gt := strings.TrimSpace(m["game_type"])
		if gt == "" {
			gt = "tictactoe"
		}
		turnT, _ := strconv.Atoi(m["turn_time_sec"])
		stake, _ := strconv.Atoi(m["stake_bronze"])
		maxP, _ := strconv.Atoi(m["max_players"])
		item := map[string]any{
			"lobby_id":            lobbyID,
			"creator_id":          creatorID,
			"creator_name":        creatorName,
			"creator_avatar_kind": creatorAvatarKind,
			"game_type":           gt,
			"turn_time_sec":       turnT,
			"stake_bronze":        stake,
			"max_players":         maxP,
		}
		if creatorAvatarValue != "" {
			item["creator_avatar_value"] = creatorAvatarValue
		}
		if gt == durakGameType {
			deck, _ := strconv.Atoi(m["deck_size"])
			if deck <= 0 {
				deck = 36
			}
			item["deck_size"] = deck
			mode := strings.TrimSpace(m["game_mode"])
			if mode == "" {
				mode = "podkidnoi"
			}
			item["game_mode"] = mode
		} else if gt == unoGameType {
			item["variant"] = "classic"
			item["game_mode"] = "classic"
		} else if gt == dominoGameType {
			mode := domino.NormalizeMode(m["game_mode"])
			item["variant"] = mode
			item["game_mode"] = mode
		} else if gt == pokerGameType {
			item["game_mode"] = "holdem"
		} else if gt == nardyGameType {
			mode := nardy.NormalizeMode(m["game_mode"])
			item["variant"] = mode
			item["game_mode"] = mode
		} else if mode, ok := boardGameInviteMode(gt, m); ok {
			item["variant"] = mode
			item["game_mode"] = mode
		} else {
			item["variant"] = m["variant"]
			gs, _ := strconv.Atoi(m["grid_size"])
			item["grid_size"] = gs
			item["swap_rule"] = m["swap_rule"] == "1" || m["swap_rule"] == "true"
			item["first_move_restriction"] = m["first_move_restriction"] == "1" || m["first_move_restriction"] == "true"
		}
		out = append(out, item)
	}
	w.Header().Set("Content-Type", "application/json")
	_ = json.NewEncoder(w).Encode(map[string]any{"invites": out})
}

// CancelInvite — создатель/участник отзывает своё приглашение другу.
// Лобби остаётся; приглашённый получает invite_cancelled и карточка пропадает.
func (h *GamesHandler) CancelInvite(w http.ResponseWriter, r *http.Request, lobbyID string) {
	userID, ok := currentUserIDFromGames(r)
	if !ok {
		WriteErr(w, r, http.StatusUnauthorized, "unauthorized")
		return
	}
	var body InviteBody
	if err := json.NewDecoder(r.Body).Decode(&body); err != nil {
		WriteErr(w, r, http.StatusBadRequest, "invalid JSON")
		return
	}
	friendID, err := uuid.Parse(strings.TrimSpace(body.FriendUserID))
	if err != nil {
		WriteErr(w, r, http.StatusBadRequest, "invalid friend_user_id")
		return
	}

	ctx := r.Context()
	key := "lobby:" + lobbyID
	m, err := h.Rdb.HGetAll(ctx, key).Result()
	if err != nil || len(m) == 0 {
		WriteErr(w, r, http.StatusNotFound, "lobby not found")
		return
	}
	if m["status"] != lobbyStatusWaitingInvite &&
		m["status"] != lobbyStatusWaitingMatchmake {
		WriteErr(w, r, http.StatusBadRequest, "lobby not in invite mode")
		return
	}
	players := parsePlayerIDsCSV(m["player_ids"])
	if len(players) == 0 {
		players = []string{m["creator_id"]}
	}
	isMember := false
	for _, p := range players {
		if p == userID.String() {
			isMember = true
			break
		}
	}
	if !isMember && m["creator_id"] != userID.String() {
		WriteErr(w, r, http.StatusForbidden, "forbidden")
		return
	}

	invitedKey := key + ":invited"
	h.Rdb.SRem(ctx, invitedKey, friendID.String())
	h.untrackUserInvite(ctx, friendID.String(), lobbyID)
	if m["invite_target_id"] == friendID.String() {
		h.Rdb.HDel(ctx, key, "invite_target_id")
	}
	clearUserActiveLobbyIfMatch(ctx, h.Rdb, friendID, lobbyID)

	h.broadcast([]uuid.UUID{friendID}, map[string]any{
		"type":     "invite_cancelled",
		"lobby_id": lobbyID,
		"user_id":  userID.String(),
	})
	// Участникам лобби — чтобы UI мог вернуть кнопку «Пригласить».
	notify := []uuid.UUID{userID}
	for _, pid := range players {
		if u, e := uuid.Parse(pid); e == nil {
			notify = append(notify, u)
		}
	}
	h.broadcast(notify, map[string]any{
		"type":      "lobby_updated",
		"lobby_id":  lobbyID,
		"cancelled": true,
		"user_id":   friendID.String(),
	})

	w.Header().Set("Content-Type", "application/json")
	_ = json.NewEncoder(w).Encode(map[string]any{"cancelled": true})
}

// applyGameTimeout — таймаут только крестиков-ноликов.
// Чужой game_type (шашки и любая новая игра) иначе получал o_won
// и уводил вкладку «Игры» на чужой экран.
func (h *GamesHandler) applyGameTimeout(ctx context.Context, key string, m map[string]string) bool {
	if m["status"] != gameStatusActive {
		return false
	}
	if !tictactoeTimeoutApplies(m["game_type"]) {
		return false
	}
	dl := m["turn_deadline"]
	if dl == "" {
		return false
	}
	deadline, err := strconv.ParseInt(dl, 10, 64)
	// 0 / отрицательный — «нет лимита» (напр. пауза bito_reveal в других играх).
	// При now == deadline время уже вышло (клиент показывает 0 с).
	if err != nil || deadline <= 0 || time.Now().UTC().Unix() < deadline {
		return false
	}
	turn := m["turn"]
	cfg, variant := resolveVariantConfig(m["variant"], func() int {
		gs, _ := strconv.Atoi(m["grid_size"])
		return gs
	}())
	gridSize := cfg.GridSize
	gameID := strings.TrimPrefix(key, "game:")
	board := parseBoard(m["board"], gridSize)
	stakeBronze, _ := strconv.Atoi(m["stake_bronze"])
	humans := humanUserIDsFromGame(m)

	// Multi: таймаут = выбывание, как сдача.
	// Выбывший → observation (не active), пока партия не закроется.
	if cfg.MaxPlayers > 2 {
		eliminated := parseEliminatedMarks(m["eliminated_marks"])
		if !eliminated[turn] {
			eliminated[turn] = true
		}
		alive := aliveMarks(cfg.Marks, eliminated)
		elimCSV := formatEliminatedMarks(eliminated)
		if len(alive) <= 1 {
			winnerMark := ""
			if len(alive) == 1 {
				winnerMark = alive[0]
			}
			status := wonStatusForMark(winnerMark)
			h.Rdb.HSet(ctx, key,
				"status", status, "winner", winnerMark, "timeout", "1",
				"eliminated_marks", elimCSV,
			)
			h.Rdb.Expire(ctx, key, 24*time.Hour)
			h.onGameFinishedWithMap(ctx, gameID, m, gridSize, stakeBronze, status, "timeout", m["started_at"])
			clearUsersFinishedGame(ctx, h.Rdb, humans, gameID)
			h.broadcast(humans, map[string]any{
				"type": "game_state", "game_id": gameID,
				"board": board, "turn": winnerMark, "winner": winnerMark,
				"status": status, "timeout": true,
				"eliminated_marks": strings.Split(elimCSV, ","),
				"variant":          string(variant),
			})
			return true
		}
		next := nextAliveMark(cfg.Marks, turn, eliminated)
		fields := []any{"eliminated_marks", elimCSV, "turn", next, "timeout", "1"}
		turnTimeSec, _ := strconv.Atoi(m["turn_time_sec"])
		var newDeadline int64
		if turnTimeSec > 0 {
			newDeadline = time.Now().UTC().Unix() + int64(turnTimeSec)
			fields = append(fields, "turn_deadline", strconv.FormatInt(newDeadline, 10))
		}
		h.Rdb.HSet(ctx, key, fields...)
		h.Rdb.Expire(ctx, key, 24*time.Hour)
		// Выбывший: active снимаем, observation — пока партия не закончится.
		if timedOutID := markOwnerUserID(m, turn); timedOutID != "" {
			if u, e := uuid.Parse(timedOutID); e == nil {
				moveActiveToObserving(ctx, h.Rdb, u, gameID)
			}
		}
		payload := map[string]any{
			"type": "game_state", "game_id": gameID,
			"board": board, "turn": next, "status": gameStatusActive,
			"timeout": true, "eliminated_marks": strings.Split(elimCSV, ","),
			"variant": string(variant), "max_players": cfg.MaxPlayers,
		}
		if chatID := strings.TrimSpace(m["chat_id"]); chatID != "" {
			payload["chat_id"] = chatID
		}
		if turnTimeSec > 0 {
			payload["turn_time_sec"] = turnTimeSec
			payload["turn_deadline"] = newDeadline
		}
		h.broadcast(humans, payload)
		m2 := map[string]string{}
		for k, v := range m {
			m2[k] = v
		}
		m2["turn"] = next
		m2["eliminated_marks"] = elimCSV
		h.notifyYourTurn(gameID, next, m2)
		return true
	}

	winner := "o"
	if turn == "o" {
		winner = "x"
	}
	status := gameStatusOWon
	if winner == "x" {
		status = gameStatusXWon
	}
	h.Rdb.HSet(ctx, key, "status", status, "winner", winner, "timeout", "1")
	h.Rdb.Expire(ctx, key, 24*time.Hour)
	h.onGameFinishedWithMap(ctx, gameID, m, gridSize, stakeBronze, status, "timeout", m["started_at"])
	clearUsersFinishedGame(ctx, h.Rdb, humans, gameID)
	h.broadcast(humans, map[string]any{
		"type": "game_state", "game_id": gameID,
		"board": board, "turn": turn, "winner": winner, "status": status, "timeout": true,
	})
	return true
}

func (h *GamesHandler) GetGame(w http.ResponseWriter, r *http.Request, gameID string) {
	userID, ok := currentUserIDFromGames(r)
	if !ok {
		WriteErr(w, r, http.StatusUnauthorized, "unauthorized")
		return
	}

	ctx := r.Context()
	key := "game:" + gameID
	m, err := h.Rdb.HGetAll(ctx, key).Result()
	if err != nil || len(m) == 0 {
		WriteErr(w, r, http.StatusNotFound, "game not found")
		return
	}
	// Не отдаём дурак (и др.) через endpoint крестиков — иначе observation
	// с дефолтным game_type уводит в чужой экран.
	if gt := strings.TrimSpace(m["game_type"]); gt != "" && gt != "tictactoe" {
		WriteErr(w, r, http.StatusBadRequest, "wrong game type")
		return
	}
	if h.applyGameTimeout(ctx, key, m) {
		m, _ = h.Rdb.HGetAll(ctx, key).Result()
	}

	allowed := false
	for _, id := range gamePlayerUserIDs(m) {
		if id == userID.String() {
			allowed = true
			break
		}
	}
	if !allowed {
		WriteErr(w, r, http.StatusForbidden, "forbidden")
		return
	}

	cfg, variant := resolveVariantConfig(m["variant"], func() int {
		gs, _ := strconv.Atoi(m["grid_size"])
		return gs
	}())
	turn := m["turn"]
	botTurn := isBot(markOwnerUserID(m, turn))
	if botTurn && m["status"] == gameStatusActive {
		if h.applyBotMove(ctx, key, m) {
			m, _ = h.Rdb.HGetAll(ctx, key).Result()
		}
	}

	gridSize := cfg.GridSize
	board := parseBoard(m["board"], gridSize)
	stakeBronze, _ := strconv.Atoi(m["stake_bronze"])
	if stakeBronze < 2 {
		stakeBronze = 2
	}
	maxPlayers, _ := strconv.Atoi(m["max_players"])
	if maxPlayers < 1 {
		maxPlayers = cfg.MaxPlayers
	}
	elimMarks := parsePlayerIDsCSV(m["eliminated_marks"])
	item := GameStateItem{
		ID:              gameID,
		Board:           board,
		Turn:            m["turn"],
		Status:          m["status"],
		Variant:         string(variant),
		GridSize:        gridSize,
		MaxPlayers:      maxPlayers,
		XUserID:         m["x_user_id"],
		OUserID:         m["o_user_id"],
		TUserID:         m["t_user_id"],
		SUserID:         m["s_user_id"],
		CanSwap:         false,
		StakeBronze:     stakeBronze,
		Forfeit:         m["forfeit"] == "1",
		Timeout:         m["timeout"] == "1",
		DrawOfferBy:     m["draw_offer_by"],
		ChatID:          m["chat_id"],
		EliminatedMarks: elimMarks,
	}
	if variant == gameengine.VariantUltimate {
		nb := -1
		if v, e := strconv.Atoi(m["next_board"]); e == nil {
			nb = v
		}
		item.NextBoard = &nb
		item.MetaBoard = parseMetaBoard(m["meta_board"])
	}
	if w := m["winner"]; w != "" {
		item.Winner = &w
		eng, e := gameengine.New(variant)
		if e == nil {
			st := engineStateFromRedis(m, cfg)
			st.Status = "won"
			st.Winner = w
			// Подсветка: пересчёт по доске.
			if line := checkWinLine(board, w, gridSize); len(line) > 0 {
				item.WinningCells = line
			}
			_ = eng
		} else if line := checkWinLine(board, w, gridSize); len(line) > 0 {
			item.WinningCells = line
		}
	}
	if tt, _ := strconv.Atoi(m["turn_time_sec"]); tt > 0 {
		item.TurnTimeSec = tt
	}
	if dl := m["turn_deadline"]; dl != "" {
		if d, e := strconv.ParseInt(dl, 10, 64); e == nil {
			item.TurnDeadline = &d
		}
	}

	botName := "Бот"
	type sideMeta struct {
		uid      string
		setDN    func(*string)
		setAK    func(string)
		setAV    func(*string)
		setFC    func(string)
		setFCode func(string)
	}
	sides := []sideMeta{
		{
			uid:      m["x_user_id"],
			setDN:    func(v *string) { item.XDisplayName = v },
			setAK:    func(v string) { item.XAvatarKind = v },
			setAV:    func(v *string) { item.XAvatarValue = v },
			setFC:    func(v string) { item.XFrameColor = v },
			setFCode: func(v string) { item.XFrameCode = v },
		},
		{
			uid:      m["o_user_id"],
			setDN:    func(v *string) { item.ODisplayName = v },
			setAK:    func(v string) { item.OAvatarKind = v },
			setAV:    func(v *string) { item.OAvatarValue = v },
			setFC:    func(v string) { item.OFrameColor = v },
			setFCode: func(v string) { item.OFrameCode = v },
		},
		{
			uid:      m["t_user_id"],
			setDN:    func(v *string) { item.TDisplayName = v },
			setAK:    func(v string) { item.TAvatarKind = v },
			setAV:    func(v *string) { item.TAvatarValue = v },
			setFC:    func(v string) { item.TFrameColor = v },
			setFCode: func(v string) { item.TFrameCode = v },
		},
		{
			uid:      m["s_user_id"],
			setDN:    func(v *string) { item.SDisplayName = v },
			setAK:    func(v string) { item.SAvatarKind = v },
			setAV:    func(v *string) { item.SAvatarValue = v },
			setFC:    func(v string) { item.SFrameColor = v },
			setFCode: func(v string) { item.SFrameCode = v },
		},
	}
	frameIDs := make([]uuid.UUID, 0, 4)
	parsed := make(map[uuid.UUID]sideMeta, 4)
	for _, s := range sides {
		if strings.TrimSpace(s.uid) == "" {
			continue
		}
		if isBot(s.uid) {
			s.setDN(&botName)
			continue
		}
		id, err := uuid.Parse(s.uid)
		if err != nil {
			continue
		}
		frameIDs = append(frameIDs, id)
		parsed[id] = s
	}
	if users, err := store.GetUsersByIDs(ctx, h.Pool, frameIDs); err == nil {
		for id, s := range parsed {
			u := users[id]
			if u == nil {
				continue
			}
			if u.DisplayName != nil && *u.DisplayName != "" {
				s.setDN(u.DisplayName)
			}
			s.setAK(u.AvatarKind)
			s.setAV(u.AvatarValue)
		}
	}
	if frames, err := store.EquippedFramesMap(ctx, h.Pool, frameIDs); err == nil {
		for id, s := range parsed {
			if f, ok := frames[id]; ok {
				s.setFC(f.Color)
				s.setFCode(f.Code)
			}
		}
	}

	w.Header().Set("Content-Type", "application/json")
	_ = json.NewEncoder(w).Encode(item)
}

func (h *GamesHandler) MakeMove(w http.ResponseWriter, r *http.Request, gameID string) {
	userID, ok := currentUserIDFromGames(r)
	if !ok {
		WriteErr(w, r, http.StatusUnauthorized, "unauthorized")
		return
	}

	var body MoveBody
	if err := json.NewDecoder(r.Body).Decode(&body); err != nil {
		WriteErr(w, r, http.StatusBadRequest, "invalid JSON")
		return
	}
	ctx := r.Context()
	key := "game:" + gameID
	m, err := h.Rdb.HGetAll(ctx, key).Result()
	if err != nil || len(m) == 0 {
		WriteErr(w, r, http.StatusNotFound, "game not found")
		return
	}
	cfg, variant := resolveVariantConfig(m["variant"], func() int {
		gs, _ := strconv.Atoi(m["grid_size"])
		return gs
	}())
	gridSize := cfg.GridSize
	maxCell := cfg.CellCount - 1
	if body.Cell < 0 || body.Cell > maxCell {
		WriteErr(w, r, http.StatusBadRequest, "cell must be 0-"+strconv.Itoa(maxCell))
		return
	}
	if h.applyGameTimeout(ctx, key, m) {
		m, _ = h.Rdb.HGetAll(ctx, key).Result()
		board := parseBoard(m["board"], gridSize)
		w.Header().Set("Content-Type", "application/json")
		resp := map[string]any{
			"game_id": gameID, "board": board,
			"turn": m["turn"], "winner": m["winner"], "status": m["status"],
			"timeout": true, "grid_size": gridSize, "variant": string(variant),
			"max_players": cfg.MaxPlayers,
			"x_user_id":   m["x_user_id"], "o_user_id": m["o_user_id"],
		}
		if chatID := strings.TrimSpace(m["chat_id"]); chatID != "" {
			resp["chat_id"] = chatID
		}
		if m["t_user_id"] != "" {
			resp["t_user_id"] = m["t_user_id"]
		}
		if m["s_user_id"] != "" {
			resp["s_user_id"] = m["s_user_id"]
		}
		if elimCSV := strings.TrimSpace(m["eliminated_marks"]); elimCSV != "" {
			resp["eliminated_marks"] = strings.Split(elimCSV, ",")
		}
		h.addGamePlayerMetadataFromMap(ctx, resp, map[string]string{
			"x": m["x_user_id"], "o": m["o_user_id"],
			"t": m["t_user_id"], "s": m["s_user_id"],
		})
		_ = json.NewEncoder(w).Encode(resp)
		return
	}

	if m["status"] != gameStatusActive {
		WriteErr(w, r, http.StatusBadRequest, "game is over")
		return
	}

	turn := m["turn"]
	myMark := markForUserID(m, userID.String())
	if myMark == "" {
		WriteErr(w, r, http.StatusForbidden, "forbidden")
		return
	}
	if parseEliminatedMarks(m["eliminated_marks"])[myMark] {
		WriteErr(w, r, http.StatusBadRequest, "you have forfeited")
		return
	}
	if markOwnerUserID(m, turn) != userID.String() {
		WriteErr(w, r, http.StatusBadRequest, "not your turn")
		return
	}

	eng, err := gameengine.New(variant)
	if err != nil {
		WriteErr(w, r, http.StatusInternalServerError, "server error")
		return
	}
	st := engineStateFromRedis(m, cfg)
	res, err := eng.ApplyMove(st, body.Cell)
	if err != nil {
		WriteErr(w, r, http.StatusBadRequest, "illegal move")
		return
	}
	status, winner := statusFromEngineResult(res)
	xUserID := m["x_user_id"]
	oUserID := m["o_user_id"]
	nextTurn := res.State.Turn
	if status == gameStatusActive {
		elim := parseEliminatedMarks(m["eliminated_marks"])
		nextTurn = skipToAliveTurn(cfg.Marks, nextTurn, elim)
		if elim[nextTurn] {
			// Все выбыли — не должно случиться; оставляем как есть.
		} else if nextTurn != res.State.Turn {
			res.State.Turn = nextTurn
		}
	}

	pipe := h.Rdb.Pipeline()
	setFields := []any{
		"board", formatBoard(res.State.Board),
		"turn", nextTurn,
		"status", status,
	}
	if winner != "" {
		setFields = append(setFields, "winner", winner)
	}
	if variant == gameengine.VariantUltimate {
		setFields = append(setFields,
			"next_board", strconv.Itoa(res.State.NextBoard),
			"meta_board", formatMetaBoard(res.State.MetaBoard),
		)
	}
	turnTimeSec, _ := strconv.Atoi(m["turn_time_sec"])
	if turnTimeSec > 0 && status == gameStatusActive {
		deadline := time.Now().UTC().Unix() + int64(turnTimeSec)
		setFields = append(setFields, "turn_deadline", strconv.FormatInt(deadline, 10))
	} else if turnTimeSec > 0 && status != gameStatusActive {
		pipe.HDel(ctx, key, "turn_deadline")
	}
	pipe.HSet(ctx, key, setFields...)
	pipe.Expire(ctx, key, 24*time.Hour)
	hadDrawOffer := strings.TrimSpace(m["draw_offer_by"]) != ""
	if hadDrawOffer {
		pipe.HDel(ctx, key, "draw_offer_by")
	}

	if _, err := pipe.Exec(ctx); err != nil {
		WriteErr(w, r, http.StatusInternalServerError, "server error")
		return
	}

	humans := humanUserIDsFromGame(m)
	if status != gameStatusActive {
		stakeBronze, _ := strconv.Atoi(m["stake_bronze"])
		h.onGameFinishedWithMap(ctx, gameID, m, gridSize, stakeBronze, status, "normal", m["started_at"])
		clearUsersFinishedGame(ctx, h.Rdb, humans, gameID)
	}

	broadcastPayload := map[string]any{
		"type": "game_state", "game_id": gameID,
		"board": res.State.Board, "turn": nextTurn, "winner": winner, "status": status,
		"variant": string(variant), "grid_size": gridSize, "can_swap": false,
	}
	attachTttIdentity(broadcastPayload, m)
	if chatID := strings.TrimSpace(m["chat_id"]); chatID != "" {
		broadcastPayload["chat_id"] = chatID
	}
	if elimCSV := strings.TrimSpace(m["eliminated_marks"]); elimCSV != "" {
		broadcastPayload["eliminated_marks"] = strings.Split(elimCSV, ",")
	}
	if len(res.WinningCells) > 0 {
		broadcastPayload["winning_cells"] = res.WinningCells
	}
	if variant == gameengine.VariantUltimate {
		broadcastPayload["next_board"] = res.State.NextBoard
		broadcastPayload["meta_board"] = res.State.MetaBoard
	}
	if hadDrawOffer {
		broadcastPayload["draw_offer_by"] = ""
	}
	if turnTimeSec > 0 && status == gameStatusActive {
		deadline := time.Now().UTC().Unix() + int64(turnTimeSec)
		broadcastPayload["turn_deadline"] = deadline
		broadcastPayload["turn_time_sec"] = turnTimeSec
	}
	h.broadcast(humans, broadcastPayload)
	if status == gameStatusActive {
		// Обновляем turn в копии m для push.
		m2 := map[string]string{}
		for k, v := range m {
			m2[k] = v
		}
		m2["turn"] = nextTurn
		h.notifyYourTurn(gameID, nextTurn, m2)
	}

	w.Header().Set("Content-Type", "application/json")
	resp := map[string]any{
		"game_id":     gameID,
		"board":       res.State.Board,
		"turn":        nextTurn,
		"winner":      winner,
		"status":      status,
		"grid_size":   gridSize,
		"variant":     string(variant),
		"max_players": cfg.MaxPlayers,
		"x_user_id":   xUserID,
		"o_user_id":   oUserID,
		"can_swap":    false,
	}
	if chatID := strings.TrimSpace(m["chat_id"]); chatID != "" {
		resp["chat_id"] = chatID
	}
	if m["t_user_id"] != "" {
		resp["t_user_id"] = m["t_user_id"]
	}
	if m["s_user_id"] != "" {
		resp["s_user_id"] = m["s_user_id"]
	}
	if elimCSV := strings.TrimSpace(m["eliminated_marks"]); elimCSV != "" {
		resp["eliminated_marks"] = strings.Split(elimCSV, ",")
	}
	if len(res.WinningCells) > 0 {
		resp["winning_cells"] = res.WinningCells
	}
	if variant == gameengine.VariantUltimate {
		resp["next_board"] = res.State.NextBoard
		resp["meta_board"] = res.State.MetaBoard
	}
	if turnTimeSec > 0 && status == gameStatusActive {
		resp["turn_time_sec"] = turnTimeSec
		resp["turn_deadline"] = time.Now().UTC().Unix() + int64(turnTimeSec)
	}
	h.addGamePlayerMetadataFromMap(ctx, resp, map[string]string{
		"x": xUserID, "o": oUserID,
		"t": m["t_user_id"], "s": m["s_user_id"],
	})
	_ = json.NewEncoder(w).Encode(resp)
}

func (h *GamesHandler) SwapSides(w http.ResponseWriter, r *http.Request, gameID string) {
	WriteErr(w, r, http.StatusGone, "swap sides removed")
}

func (h *GamesHandler) ForfeitGame(w http.ResponseWriter, r *http.Request, gameID string) {
	userID, ok := currentUserIDFromGames(r)
	if !ok {
		WriteErr(w, r, http.StatusUnauthorized, "unauthorized")
		return
	}
	ctx := r.Context()
	key := "game:" + gameID
	m, err := h.Rdb.HGetAll(ctx, key).Result()
	if err != nil || len(m) == 0 {
		WriteErr(w, r, http.StatusNotFound, "game not found")
		return
	}
	if m["status"] != gameStatusActive {
		WriteErr(w, r, http.StatusBadRequest, "game is over")
		return
	}
	mark := markForUserID(m, userID.String())
	if mark == "" {
		WriteErr(w, r, http.StatusForbidden, "forbidden")
		return
	}
	cfg, variant := resolveVariantConfig(m["variant"], func() int {
		gs, _ := strconv.Atoi(m["grid_size"])
		return gs
	}())
	gridSize := cfg.GridSize
	board := parseBoard(m["board"], gridSize)
	eliminated := parseEliminatedMarks(m["eliminated_marks"])
	if eliminated[mark] {
		WriteErr(w, r, http.StatusBadRequest, "already forfeited")
		return
	}

	// 2 игрока: сдача сразу завершает партию.
	if cfg.MaxPlayers <= 2 {
		status := gameStatusOWon
		winnerVal := "o"
		if mark == "o" {
			status = gameStatusXWon
			winnerVal = "x"
		}
		pipe := h.Rdb.Pipeline()
		pipe.HSet(ctx, key, "status", status, "forfeit", "1", "winner", winnerVal)
		pipe.Expire(ctx, key, 24*time.Hour)
		if _, err := pipe.Exec(ctx); err != nil {
			WriteErr(w, r, http.StatusInternalServerError, "server error")
			return
		}
		stakeBronze, _ := strconv.Atoi(m["stake_bronze"])
		h.onGameFinishedWithMap(ctx, gameID, m, gridSize, stakeBronze, status, "forfeit", m["started_at"])
		humansDone := humanUserIDsFromGame(m)
		clearUsersFinishedGame(ctx, h.Rdb, humansDone, gameID)
		h.broadcast(humansDone, map[string]any{
			"type": "game_state", "game_id": gameID,
			"board": board, "turn": m["turn"], "winner": winnerVal,
			"status": status, "forfeit": true, "variant": string(variant),
		})
		w.Header().Set("Content-Type", "application/json")
		_ = json.NewEncoder(w).Encode(map[string]any{"status": status, "forfeit": true})
		return
	}

	// Multi: выбывание; играют оставшиеся, пока не останется один.
	// active_game держим до конца партии (см. applyGameTimeout).
	eliminated[mark] = true
	alive := aliveMarks(cfg.Marks, eliminated)
	elimCSV := formatEliminatedMarks(eliminated)
	humans := humanUserIDsFromGame(m)

	if len(alive) <= 1 {
		winnerMark := ""
		if len(alive) == 1 {
			winnerMark = alive[0]
		}
		status := wonStatusForMark(winnerMark)
		pipe := h.Rdb.Pipeline()
		pipe.HSet(ctx, key,
			"status", status,
			"winner", winnerMark,
			"forfeit", "1",
			"eliminated_marks", elimCSV,
		)
		pipe.Expire(ctx, key, 24*time.Hour)
		if _, err := pipe.Exec(ctx); err != nil {
			WriteErr(w, r, http.StatusInternalServerError, "server error")
			return
		}
		stakeBronze, _ := strconv.Atoi(m["stake_bronze"])
		h.onGameFinishedWithMap(ctx, gameID, m, gridSize, stakeBronze, status, "forfeit", m["started_at"])
		clearUsersFinishedGame(ctx, h.Rdb, humans, gameID)
		h.broadcast(humans, map[string]any{
			"type": "game_state", "game_id": gameID,
			"board": board, "turn": winnerMark, "winner": winnerMark,
			"status": status, "forfeit": true,
			"eliminated_marks": strings.Split(elimCSV, ","),
			"variant":          string(variant),
			"max_players":      cfg.MaxPlayers,
		})
		w.Header().Set("Content-Type", "application/json")
		_ = json.NewEncoder(w).Encode(map[string]any{
			"status": status, "forfeit": true, "winner": winnerMark,
			"eliminated_marks": strings.Split(elimCSV, ","),
		})
		return
	}

	turn := m["turn"]
	if turn == mark || eliminated[turn] {
		turn = nextAliveMark(cfg.Marks, mark, eliminated)
	}
	pipe := h.Rdb.Pipeline()
	fields := []any{"eliminated_marks", elimCSV, "turn", turn, "forfeit", "1"}
	turnTimeSec, _ := strconv.Atoi(m["turn_time_sec"])
	if turnTimeSec > 0 {
		deadline := time.Now().UTC().Unix() + int64(turnTimeSec)
		fields = append(fields, "turn_deadline", strconv.FormatInt(deadline, 10))
	}
	pipe.HSet(ctx, key, fields...)
	pipe.Expire(ctx, key, 24*time.Hour)
	if _, err := pipe.Exec(ctx); err != nil {
		WriteErr(w, r, http.StatusInternalServerError, "server error")
		return
	}
	// Выбывший больше не в active_game — observation до конца партии.
	moveActiveToObserving(ctx, h.Rdb, userID, gameID)
	payload := map[string]any{
		"type": "game_state", "game_id": gameID,
		"board": board, "turn": turn, "status": gameStatusActive,
		"forfeit": true, "eliminated_marks": strings.Split(elimCSV, ","),
		"variant": string(variant), "max_players": cfg.MaxPlayers,
		"left_user_id": userID.String(),
	}
	if chatID := strings.TrimSpace(m["chat_id"]); chatID != "" {
		payload["chat_id"] = chatID
	}
	if turnTimeSec > 0 {
		payload["turn_time_sec"] = turnTimeSec
		payload["turn_deadline"] = time.Now().UTC().Unix() + int64(turnTimeSec)
	}
	h.broadcast(humans, payload)
	m2 := map[string]string{}
	for k, v := range m {
		m2[k] = v
	}
	m2["turn"] = turn
	m2["eliminated_marks"] = elimCSV
	h.notifyYourTurn(gameID, turn, m2)

	w.Header().Set("Content-Type", "application/json")
	_ = json.NewEncoder(w).Encode(map[string]any{
		"status":           gameStatusActive,
		"forfeit":          true,
		"eliminated":       true,
		"turn":             turn,
		"eliminated_marks": strings.Split(elimCSV, ","),
	})
}

// OfferDraw предлагает ничью сопернику (только PvP 1v1).
func (h *GamesHandler) OfferDraw(w http.ResponseWriter, r *http.Request, gameID string) {
	userID, ok := currentUserIDFromGames(r)
	if !ok {
		WriteErr(w, r, http.StatusUnauthorized, "unauthorized")
		return
	}
	ctx := r.Context()
	key := "game:" + gameID
	m, err := h.Rdb.HGetAll(ctx, key).Result()
	if err != nil || len(m) == 0 {
		WriteErr(w, r, http.StatusNotFound, "game not found")
		return
	}
	cfg, _ := resolveVariantConfig(m["variant"], func() int {
		gs, _ := strconv.Atoi(m["grid_size"])
		return gs
	}())
	mod, _ := h.games().Get(h.games().Normalize(m["game_type"]))
	if mod != nil && !mod.SupportsDrawOffer(cfg.MaxPlayers) {
		WriteErr(w, r, http.StatusBadRequest, "draw not available in multiplayer")
		return
	}
	if mod == nil && cfg.MaxPlayers > 2 {
		WriteErr(w, r, http.StatusBadRequest, "draw not available in multiplayer")
		return
	}
	xUserID := m["x_user_id"]
	oUserID := m["o_user_id"]
	if xUserID != userID.String() && oUserID != userID.String() {
		WriteErr(w, r, http.StatusForbidden, "forbidden")
		return
	}
	if m["status"] != gameStatusActive {
		WriteErr(w, r, http.StatusBadRequest, "game is over")
		return
	}
	if isBot(xUserID) || isBot(oUserID) {
		WriteErr(w, r, http.StatusBadRequest, "draw not available vs bot")
		return
	}
	existing := strings.TrimSpace(m["draw_offer_by"])
	if existing == userID.String() {
		writeJSON(w, http.StatusOK, map[string]any{
			"offered":       true,
			"draw_offer_by": existing,
		})
		return
	}
	if existing != "" {
		WriteErr(w, r, http.StatusConflict, "opponent already offered draw")
		return
	}
	if err := h.Rdb.HSet(ctx, key, "draw_offer_by", userID.String()).Err(); err != nil {
		WriteErr(w, r, http.StatusInternalServerError, "server error")
		return
	}
	// Предложение ничьи держится, пока кто-то не сделает ход или не примет её.
	// Сброс происходит в MakeMove (любой ход снимает draw_offer_by у обоих).
	h.broadcast(humanUserIDs(xUserID, oUserID), map[string]any{
		"type":          "game_state",
		"game_id":       gameID,
		"status":        gameStatusActive,
		"draw_offer_by": userID.String(),
	})
	writeJSON(w, http.StatusOK, map[string]any{
		"offered":       true,
		"draw_offer_by": userID.String(),
	})
}

// AcceptDraw принимает предложение ничьей от соперника.
func (h *GamesHandler) AcceptDraw(w http.ResponseWriter, r *http.Request, gameID string) {
	userID, ok := currentUserIDFromGames(r)
	if !ok {
		WriteErr(w, r, http.StatusUnauthorized, "unauthorized")
		return
	}
	ctx := r.Context()
	key := "game:" + gameID
	m, err := h.Rdb.HGetAll(ctx, key).Result()
	if err != nil || len(m) == 0 {
		WriteErr(w, r, http.StatusNotFound, "game not found")
		return
	}
	cfg, _ := resolveVariantConfig(m["variant"], func() int {
		gs, _ := strconv.Atoi(m["grid_size"])
		return gs
	}())
	if cfg.MaxPlayers > 2 {
		WriteErr(w, r, http.StatusBadRequest, "draw not available in multiplayer")
		return
	}
	xUserID := m["x_user_id"]
	oUserID := m["o_user_id"]
	if xUserID != userID.String() && oUserID != userID.String() {
		WriteErr(w, r, http.StatusForbidden, "forbidden")
		return
	}
	if m["status"] != gameStatusActive {
		WriteErr(w, r, http.StatusBadRequest, "game is over")
		return
	}
	offerBy := strings.TrimSpace(m["draw_offer_by"])
	if offerBy == "" {
		WriteErr(w, r, http.StatusBadRequest, "no draw offer")
		return
	}
	if offerBy == userID.String() {
		WriteErr(w, r, http.StatusBadRequest, "cannot accept own draw offer")
		return
	}
	gridSize := 3
	if gs := m["grid_size"]; gs != "" {
		if n, e := strconv.Atoi(gs); e == nil && validGridSize[n] {
			gridSize = n
		}
	}
	board := parseBoard(m["board"], gridSize)
	pipe := h.Rdb.Pipeline()
	pipe.HSet(ctx, key, "status", gameStatusDraw)
	pipe.HDel(ctx, key, "draw_offer_by")
	pipe.Expire(ctx, key, 24*time.Hour)
	if _, err := pipe.Exec(ctx); err != nil {
		WriteErr(w, r, http.StatusInternalServerError, "server error")
		return
	}
	stakeBronze, _ := strconv.Atoi(m["stake_bronze"])
	m["status"] = gameStatusDraw
	h.onGameFinishedWithMap(ctx, gameID, m, gridSize, stakeBronze, gameStatusDraw, "draw_agreement", m["started_at"])
	drawHumans := humanUserIDs(xUserID, oUserID)
	clearUsersFinishedGame(ctx, h.Rdb, drawHumans, gameID)
	h.broadcast(drawHumans, map[string]any{
		"type":    "game_state",
		"game_id": gameID,
		"board":   board,
		"turn":    m["turn"],
		"status":  gameStatusDraw,
	})
	writeJSON(w, http.StatusOK, map[string]any{"status": gameStatusDraw, "draw": true})
}

// publishGameStartedTyped — как publishGameStarted, но включает game_type в payload,
// чтобы клиент понял, в какой экран роутить `/games/<gameType>/game/...`.
func (h *GamesHandler) publishGameStartedTyped(userIDs []uuid.UUID, gameID, lobbyID, gameType string) {
	if gameType == "" {
		gameType = "tictactoe"
	}
	h.broadcast(userIDs, map[string]any{
		"type":      "game_started",
		"game_id":   gameID,
		"lobby_id":  lobbyID,
		"game_type": gameType,
	})
	// Зрители вкладки «Лобби» не в составе партии — обновить список у всех.
	h.notifyPublicLobbiesChanged()
}

// notifyPublicLobbiesChanged — сигнал всем онлайн обновить открытые лобби
// (создание / отмена / старт публичного поиска).
// StartLobbyMatchmake открывает свою игру для поиска соперника.
//
// Лобби остаётся тем же (ссылка и приглашения живы), но становится публичным:
// его видно в списке лобби и подхватывает «Найти игру» у других игроков.
func (h *GamesHandler) StartLobbyMatchmake(w http.ResponseWriter, r *http.Request, lobbyID string) {
	userID, ok := currentUserIDFromGames(r)
	if !ok {
		WriteErr(w, r, http.StatusUnauthorized, "unauthorized")
		return
	}
	ctx := r.Context()
	key := "lobby:" + lobbyID
	m, err := h.Rdb.HGetAll(ctx, key).Result()
	if err != nil || len(m) == 0 {
		WriteErr(w, r, http.StatusNotFound, "lobby not found")
		return
	}
	if m["status"] != lobbyStatusWaitingInvite &&
		m["status"] != lobbyStatusWaitingMatchmake {
		WriteErr(w, r, http.StatusBadRequest, "lobby is not waiting")
		return
	}
	players := parsePlayerIDsCSV(m["player_ids"])
	if len(players) == 0 {
		players = []string{m["creator_id"]}
	}
	isMember := m["creator_id"] == userID.String()
	for _, p := range players {
		if p == userID.String() {
			isMember = true
			break
		}
	}
	if !isMember {
		WriteErr(w, r, http.StatusForbidden, "forbidden")
		return
	}
	if m["mode"] == "matchmake" && strings.TrimSpace(m["invite_target_id"]) == "" {
		writeJSON(w, http.StatusOK, map[string]any{
			"lobby_id": lobbyID,
			"mode":     "matchmake",
		})
		return
	}

	pipe := h.Rdb.Pipeline()
	pipe.HSet(ctx, key, "mode", "matchmake")
	// Пока стоит адресат приглашения, лобби не публичное — снимаем метку.
	pipe.HDel(ctx, key, "invite_target_id")
	pipe.Expire(ctx, key, lobbyTTL)
	if _, err := pipe.Exec(ctx); err != nil {
		WriteErr(w, r, http.StatusInternalServerError, "server error")
		return
	}

	notify := make([]uuid.UUID, 0, len(players))
	for _, p := range players {
		if u, e := uuid.Parse(p); e == nil {
			notify = append(notify, u)
		}
	}
	h.broadcast(notify, map[string]any{
		"type":     "lobby_updated",
		"lobby_id": lobbyID,
		"mode":     "matchmake",
	})
	h.notifyPublicLobbiesChanged()

	writeJSON(w, http.StatusOK, map[string]any{
		"lobby_id": lobbyID,
		"mode":     "matchmake",
	})
}

func (h *GamesHandler) notifyPublicLobbiesChanged() {
	payload := map[string]any{"type": "lobbies_changed"}
	if h.Broadcaster != nil && h.Broadcaster.Rdb != nil {
		h.Broadcaster.PublishAll(payload)
		return
	}
	if h.Hub != nil {
		h.Hub.PublishToAll(payload)
	}
}

func (h *GamesHandler) publishGameStarted(userIDs []uuid.UUID, gameID, lobbyID string) {
	h.publishGameStartedTyped(userIDs, gameID, lobbyID, "tictactoe")
}

// notifyYourTurn шлёт Web Push игроку, чей сейчас ход (крестики: mark → user).
// Показ на клиенте подавляется SW, если пользователь уже смотрит этот матч.
func (h *GamesHandler) notifyYourTurn(gameID, nextTurn string, m map[string]string) {
	nextID := markOwnerUserID(m, nextTurn)
	gameType := strings.TrimSpace(m["game_type"])
	if gameType == "" {
		gameType = "tictactoe"
	}
	h.notifyYourTurnUser(gameID, nextID, gameType)
}

// notifyYourTurnUser — общий пуш «ваш ход» для любой игры (ttt/durak/poker/battleship).
func (h *GamesHandler) notifyYourTurnUser(gameID, userID, gameType string) {
	if h.Push == nil || strings.TrimSpace(gameID) == "" {
		return
	}
	if userID == "" || isBot(userID) {
		return
	}
	uid, err := uuid.Parse(userID)
	if err != nil {
		return
	}
	gt := strings.TrimSpace(gameType)
	if gt == "" {
		gt = "tictactoe"
	}
	lang := i18n.LangRU
	h.Push.NotifyUsers([]uuid.UUID{uid}, store.WebPushCategoryGames, PushPayload{
		Title: i18n.Content(lang, "push.your_turn_title"),
		Body:  i18n.Content(lang, "push.your_turn_body"),
		URL:   "/games/" + gt + "/game/" + gameID,
		Tag:   "game_turn_" + gameID,
		Kind:  "game_turn",
	})
}

func attachTttIdentity(payload map[string]any, m map[string]string) {
	if payload == nil || m == nil {
		return
	}
	for _, k := range []string{"x_user_id", "o_user_id", "t_user_id", "s_user_id", "chat_id"} {
		if _, exists := payload[k]; exists {
			continue
		}
		if v := strings.TrimSpace(m[k]); v != "" {
			payload[k] = v
		}
	}
	if _, exists := payload["stake_bronze"]; !exists {
		if v, err := strconv.Atoi(strings.TrimSpace(m["stake_bronze"])); err == nil {
			payload["stake_bronze"] = v
		}
	}
}

func (h *GamesHandler) broadcast(userIDs []uuid.UUID, payload map[string]any) {
	if h.Broadcaster != nil && h.Broadcaster.Rdb != nil {
		h.Broadcaster.Publish(userIDs, payload)
	} else if h.Hub != nil {
		h.Hub.PublishToUsers(userIDs, payload)
	}
	if h.Push == nil || len(userIDs) == 0 {
		return
	}
	typ, _ := payload["type"].(string)
	if typ != "game_invite" {
		return
	}
	lang := i18n.LangRU
	name, _ := payload["creator_name"].(string)
	if strings.TrimSpace(name) == "" {
		name = i18n.Content(lang, "common.player")
	}
	lobbyID, _ := payload["lobby_id"].(string)
	gameType, _ := payload["game_type"].(string)
	if strings.TrimSpace(gameType) == "" {
		gameType = "tictactoe"
	}
	url, tag := gameInvitePushTarget(gameType, lobbyID)
	h.Push.NotifyUsers(userIDs, store.WebPushCategoryGames, PushPayload{
		Title:    i18n.Content(lang, "push.game_invite_title"),
		Body:     i18n.Contentf(lang, "push.game_invite_body", map[string]string{"name": name}),
		URL:      url,
		Tag:      tag,
		Kind:     "game_invite",
		GameType: gameType,
		LobbyID:  lobbyID,
	})
}

// gameInvitePushTarget — путь лобби в пуше. Клиент не входит сам:
// открывает «Игры» → вкладку «Лобби» и карточку «Вас пригласили».
func gameInvitePushTarget(gameType, lobbyID string) (url, tag string) {
	gameType = strings.TrimSpace(gameType)
	lobbyID = strings.TrimSpace(lobbyID)
	if gameType == "" || strings.ContainsAny(gameType, "/?#:&") {
		gameType = "tictactoe"
	}
	if lobbyID == "" {
		return "/games", "game_invite"
	}
	return "/games/" + gameType + "/lobby/" + lobbyID + "?mode=invite",
		"game_invite_" + gameType + ":" + lobbyID
}

func userActiveGameKey(userID uuid.UUID) string  { return "user:" + userID.String() + ":active_game" }
func userActiveLobbyKey(userID uuid.UUID) string { return "user:" + userID.String() + ":active_lobby" }
func userObservingGameKey(userID uuid.UUID) string {
	return "user:" + userID.String() + ":observing_game"
}

// blockingActiveGameID — id живой партии, где пользователь ещё играет (не наблюдает).
// Пустая строка = можно создавать/входить в другую игру.
func (h *GamesHandler) blockingActiveGameID(ctx context.Context, userID uuid.UUID) string {
	gid, err := h.Rdb.Get(ctx, userActiveGameKey(userID)).Result()
	if err != nil || gid == "" {
		return ""
	}
	gm, _ := h.Rdb.HGetAll(ctx, "game:"+gid).Result()
	if len(gm) == 0 || gm["status"] != gameStatusActive {
		// Протухший указатель после конца партии — не блокируем create/find.
		clearUserActiveGame(ctx, h.Rdb, userID)
		return ""
	}
	if gm["game_type"] == unoGameType {
		players := parsePlayerIDsCSV(gm["player_ids"])
		if !stringSliceContains(players, userID.String()) {
			clearUserActiveGame(ctx, h.Rdb, userID)
			return ""
		}
		if state, err := uno.Decode(gm["state"]); err == nil {
			index := unoPlayerIndex(state, userID.String())
			if index >= 0 && state.Players[index].Forfeited && !state.IsOver() {
				moveActiveToObserving(ctx, h.Rdb, userID, gid)
				return ""
			}
		}
		return gid
	}
	if gm["game_type"] == dominoGameType {
		players := parsePlayerIDsCSV(gm["player_ids"])
		if !stringSliceContains(players, userID.String()) {
			clearUserActiveGame(ctx, h.Rdb, userID)
			return ""
		}
		if state, err := domino.Decode(gm["state"]); err == nil {
			index := state.PlayerIndex(userID.String())
			if index >= 0 && state.Players[index].Forfeited && !state.IsOver() {
				moveActiveToObserving(ctx, h.Rdb, userID, gid)
				return ""
			}
		}
		return gid
	}
	// Durak / Poker / Nardy: участие определяется по player_ids CSV.
	if gm["game_type"] == durakGameType || gm["game_type"] == pokerGameType ||
		gm["game_type"] == nardyGameType {
		players := parsePlayerIDsCSV(gm["player_ids"])
		for _, p := range players {
			if p == userID.String() {
				return gid
			}
		}
		clearUserActiveGame(ctx, h.Rdb, userID)
		return ""
	}
	if gm["game_type"] == battleshipGameType {
		if battleshipSide(gm, userID.String()) == "" {
			clearUserActiveGame(ctx, h.Rdb, userID)
			return ""
		}
		return gid
	}
	if res, ok := classifyNonTictactoeActive(gm, userID.String()); ok {
		switch res.Class {
		case activeClassObserve:
			moveActiveToObserving(ctx, h.Rdb, userID, gid)
			return ""
		case activeClassPlay:
			return gid
		default:
			clearUserActiveGame(ctx, h.Rdb, userID)
			return ""
		}
	}
	mark := markForUserID(gm, userID.String())
	if mark == "" {
		clearUserActiveGame(ctx, h.Rdb, userID)
		return ""
	}
	// Выбывший не должен оставаться в active_game — переносим в observation.
	if parseEliminatedMarks(gm["eliminated_marks"])[mark] {
		clearUserActiveGame(ctx, h.Rdb, userID)
		setUserObservingGame(ctx, h.Rdb, userID, gid, gm["game_type"])
		return ""
	}
	return gid
}

// onGameFinished — монеты + счётчик партий/достижения для людей (не ботов) +
// запись результата в историю game_results (для статистики и head-to-head).
func (h *GamesHandler) onGameFinished(
	ctx context.Context,
	gameID string,
	xUserID, oUserID string,
	gridSize, stakeBronze int,
	status, finishReason string,
	startedAtRaw string,
) {
	h.onGameFinishedWithMap(ctx, gameID, map[string]string{
		"x_user_id": xUserID,
		"o_user_id": oUserID,
	}, gridSize, stakeBronze, status, finishReason, startedAtRaw)
}

func (h *GamesHandler) onGameFinishedWithMap(
	ctx context.Context,
	gameID string,
	m map[string]string,
	gridSize, stakeBronze int,
	status, finishReason string,
	startedAtRaw string,
) {
	h.settleGameCoinsMulti(ctx, m, stakeBronze, status)
	for _, uid := range gamePlayerUserIDs(m) {
		if uid == "" || isBot(uid) {
			continue
		}
		if u, err := uuid.Parse(uid); err == nil {
			_ = store.IncrementGamesFinished(ctx, h.Pool, u)
			_ = store.NotePetMatch(ctx, h.Pool, u, "tictactoe")
			unlocked, _ := store.EvaluateAndUnlock(ctx, h.Pool, u)
			notifyAchievementUnlocks(h.Hub, h.Push, u, unlocked)
		}
	}
	// Multi: лобби завершается вместе с партией → удаляем групповой чат.
	if lobbyID := strings.TrimSpace(m["lobby_id"]); lobbyID != "" {
		maxPlayers, _ := strconv.Atoi(m["max_players"])
		if maxPlayers > 2 || m["t_user_id"] != "" || m["s_user_id"] != "" {
			if h.Rdb != nil {
				h.Rdb.Del(ctx, "lobby:"+lobbyID)
				h.forgetLobby(lobbyID)
				h.Rdb.Del(ctx, "lobby:"+lobbyID+":invited")
				if gameID != "" {
					h.Rdb.HDel(ctx, "game:"+gameID, "chat_id")
				}
			}
			_ = store.DeleteGameGroupChatByLobby(ctx, h.Pool, lobbyID)
			h.broadcast(humanUserIDsFromGame(m), map[string]any{
				"type":     "lobby_updated",
				"lobby_id": lobbyID,
				"left":     true,
				"closed":   true,
			})
			h.broadcast(humanUserIDsFromGame(m), map[string]any{"type": "chat_list_changed"})
		}
	}
	winnerMark := ""
	switch status {
	case gameStatusXWon:
		winnerMark = "x"
	case gameStatusOWon:
		winnerMark = "o"
	case gameStatusTWon:
		winnerMark = "t"
	case gameStatusSWon:
		winnerMark = "s"
	}
	if winnerMark != "" {
		if wid := markOwnerUserID(m, winnerMark); wid != "" && !isBot(wid) {
			if u, err := uuid.Parse(wid); err == nil {
				_ = store.IncrementWinsByStake(ctx, h.Pool, u, stakeBronze)
				unlocked, _ := store.EvaluateAndUnlock(ctx, h.Pool, u)
				notifyAchievementUnlocks(h.Hub, h.Push, u, unlocked)
			}
		}
	}
	h.recordGameResult(ctx, gameID, m, gridSize, stakeBronze, status, finishReason, startedAtRaw)
}

func (h *GamesHandler) settleGameCoinsMulti(ctx context.Context, m map[string]string, stakeBronze int, status string) {
	if stakeBronze <= 0 {
		return
	}
	players := gamePlayerUserIDs(m)
	if len(players) == 0 {
		return
	}
	winnerMark := ""
	switch status {
	case gameStatusXWon:
		winnerMark = "x"
	case gameStatusOWon:
		winnerMark = "o"
	case gameStatusTWon:
		winnerMark = "t"
	case gameStatusSWon:
		winnerMark = "s"
	}
	if len(players) == 2 {
		h.settleGameCoins(ctx, m["x_user_id"], m["o_user_id"], stakeBronze, status)
		return
	}
	// N игроков: банк stake*N победителю; при ничьей — возврат ставки каждому.
	if winnerMark == "" {
		_ = store.SettleStakePot(ctx, h.Pool, stakeBronze, players, nil, true, isBot)
		return
	}
	winnerID := markOwnerUserID(m, winnerMark)
	if winnerID == "" || isBot(winnerID) {
		return
	}
	_ = store.SettleStakePot(ctx, h.Pool, stakeBronze, players, []string{winnerID}, false, isBot)
}

// recordGameResult сохраняет результат партии в game_results (для статистики).
func (h *GamesHandler) recordGameResult(
	ctx context.Context,
	gameID string,
	m map[string]string,
	gridSize, stakeBronze int,
	status, finishReason, startedAtRaw string,
) {
	if m == nil {
		m = map[string]string{}
	}
	players := gamePlayerUserIDs(m)
	if len(players) < 2 {
		return
	}
	mode := statsGameMode("tictactoe", m)
	var winnerID string
	switch status {
	case gameStatusXWon:
		winnerID = m["x_user_id"]
	case gameStatusOWon:
		winnerID = m["o_user_id"]
	case gameStatusTWon:
		winnerID = m["t_user_id"]
	case gameStatusSWon:
		winnerID = m["s_user_id"]
	}
	duration := 0
	if t, ok := parseGameStartedAt(startedAtRaw); ok {
		duration = clampNonNegative(int(time.Since(t).Seconds()))
	}
	write := func(rowID, xID, oID, winID string) {
		if rowID == "" || (xID == "" && oID == "") {
			return
		}
		result := "draw"
		switch {
		case winID != "" && winID == xID:
			result = "x_won"
		case winID != "" && winID == oID:
			result = "o_won"
		}
		gr := store.GameResult{
			GameID:       rowID,
			GameType:     "tictactoe",
			Result:       result,
			FinishReason: finishReason,
			GridSize:     gridSize,
			StakeBronze:  stakeBronze,
			DurationSec:  duration,
			AgainstBot:   isBot(xID) || isBot(oID),
			GameMode:     mode,
		}
		if id, err := uuid.Parse(xID); err == nil {
			gr.XUserID = id
		}
		if id, err := uuid.Parse(oID); err == nil {
			gr.OUserID = id
		}
		if winID != "" && !isBot(winID) {
			if id, err := uuid.Parse(winID); err == nil {
				gr.WinnerUserID = &id
			}
		}
		_ = store.RecordGameResult(ctx, h.Pool, gr)
	}
	if len(players) == 2 {
		write(gameID, players[0], players[1], winnerID)
		return
	}
	if winnerID == "" {
		for i := 1; i < len(players); i++ {
			write(gameID+":"+players[i], players[0], players[i], "")
		}
		return
	}
	for _, id := range players {
		if id != winnerID {
			write(gameID+":"+id, winnerID, id, winnerID)
		}
	}
}

// parseGameStartedAt разбирает RFC3339Nano-время старта партии из Redis.
func parseGameStartedAt(raw string) (time.Time, bool) {
	raw = strings.TrimSpace(raw)
	if raw == "" {
		return time.Time{}, false
	}
	t, err := time.Parse(time.RFC3339Nano, raw)
	if err != nil {
		return time.Time{}, false
	}
	return t, true
}

func clampNonNegative(v int) int {
	if v < 0 {
		return 0
	}
	return v
}

func (h *GamesHandler) recordGameWin(ctx context.Context, xUserID, oUserID string, stakeBronze int, status string) {
	winnerID := ""
	switch status {
	case gameStatusXWon:
		winnerID = xUserID
	case gameStatusOWon:
		winnerID = oUserID
	case gameStatusTWon, gameStatusSWon:
		return
	default:
		return
	}
	if winnerID == "" || isBot(winnerID) {
		return
	}
	uid, err := uuid.Parse(winnerID)
	if err != nil {
		return
	}
	if err := store.IncrementWinsByStake(ctx, h.Pool, uid, stakeBronze); err != nil {
		return
	}
	unlocked, _ := store.EvaluateAndUnlock(ctx, h.Pool, uid)
	notifyAchievementUnlocks(h.Hub, h.Push, uid, unlocked)
}

func (h *GamesHandler) recordGameFinished(ctx context.Context, xUserID, oUserID string) {
	for _, raw := range []string{xUserID, oUserID} {
		if raw == "" || isBot(raw) {
			continue
		}
		uid, err := uuid.Parse(raw)
		if err != nil {
			continue
		}
		if err := store.IncrementGamesFinished(ctx, h.Pool, uid); err != nil {
			continue
		}
		_ = store.NotePetMatch(ctx, h.Pool, uid, "tictactoe")
		unlocked, _ := store.EvaluateAndUnlock(ctx, h.Pool, uid)
		notifyAchievementUnlocks(h.Hub, h.Push, uid, unlocked)
	}
}

func (h *GamesHandler) settleGameCoins(ctx context.Context, xUserID, oUserID string, stakeBronze int, status string) {
	if stakeBronze <= 0 || xUserID == "" || oUserID == "" {
		return
	}
	if isBot(xUserID) || isBot(oUserID) {
		// Один из игроков — бот. Возвращаем монеты человеку при ничьей/проигрыше, даём 2*stake при победе.
		humanID := xUserID
		if isBot(xUserID) {
			humanID = oUserID
		}
		humanUUID, err := uuid.Parse(humanID)
		if err != nil {
			return
		}
		winner := ""
		if status == gameStatusXWon {
			winner = "x"
		} else if status == gameStatusOWon {
			winner = "o"
		}
		if winner == "" {
			_ = store.AddCoins(ctx, h.Pool, humanUUID, stakeBronze)
		} else if (winner == "x" && xUserID == humanID) || (winner == "o" && oUserID == humanID) {
			_ = store.CreditWinReward(ctx, h.Pool, humanUUID, stakeBronze*2)
		}
		return
	}
	xUUID, _ := uuid.Parse(xUserID)
	oUUID, _ := uuid.Parse(oUserID)
	winner := ""
	if status == gameStatusXWon {
		winner = "x"
	} else if status == gameStatusOWon {
		winner = "o"
	}
	_ = store.SettleGameCoins(ctx, h.Pool, xUUID, oUUID, stakeBronze, winner)
}

func setUserActiveGame(ctx context.Context, rdb *redis.Client, userID uuid.UUID, gameID string) {
	if rdb == nil {
		return
	}
	rdb.Set(ctx, userActiveGameKey(userID), gameID, 24*time.Hour)
}
func clearUserActiveGame(ctx context.Context, rdb *redis.Client, userID uuid.UUID) {
	if rdb == nil {
		return
	}
	rdb.Del(ctx, userActiveGameKey(userID))
}
func setUserActiveLobby(ctx context.Context, rdb *redis.Client, userID uuid.UUID, lobbyID string) {
	if rdb == nil {
		return
	}
	rdb.Set(ctx, userActiveLobbyKey(userID), lobbyID, lobbyTTL)
}
func clearUserActiveLobby(ctx context.Context, rdb *redis.Client, userID uuid.UUID) {
	if rdb == nil {
		return
	}
	rdb.Del(ctx, userActiveLobbyKey(userID))
}

// clearUserActiveLobbyIfMatch сбрасывает active_lobby только если он указывает
// на lobbyID — иначе отказ/закрытие чужого инвайта затирало текущую сессию.
func clearUserActiveLobbyIfMatch(ctx context.Context, rdb *redis.Client, userID uuid.UUID, lobbyID string) {
	if rdb == nil || lobbyID == "" {
		return
	}
	cur, err := rdb.Get(ctx, userActiveLobbyKey(userID)).Result()
	if err != nil || cur != lobbyID {
		return
	}
	rdb.Del(ctx, userActiveLobbyKey(userID))
}

func userObservingGameTypeKey(userID uuid.UUID) string {
	return "user:" + userID.String() + ":observing_game_type"
}

func setUserObservingGame(ctx context.Context, rdb *redis.Client, userID uuid.UUID, gameID string, gameType string) {
	if rdb == nil || gameID == "" {
		return
	}
	rdb.Set(ctx, userObservingGameKey(userID), gameID, 24*time.Hour)
	gt := strings.TrimSpace(gameType)
	if gt == "" {
		if v, err := rdb.HGet(ctx, "game:"+gameID, "game_type").Result(); err == nil {
			gt = strings.TrimSpace(v)
		}
	}
	if gt != "" {
		rdb.Set(ctx, userObservingGameTypeKey(userID), gt, 24*time.Hour)
	}
}

func clearUserObservingGame(ctx context.Context, rdb *redis.Client, userID uuid.UUID) {
	if rdb == nil {
		return
	}
	rdb.Del(ctx, userObservingGameKey(userID))
	rdb.Del(ctx, userObservingGameTypeKey(userID))
}

func clearUserObservingGameIfMatch(ctx context.Context, rdb *redis.Client, userID uuid.UUID, gameID string) {
	if rdb == nil || gameID == "" {
		return
	}
	cur, err := rdb.Get(ctx, userObservingGameKey(userID)).Result()
	if err != nil || cur != gameID {
		return
	}
	rdb.Del(ctx, userObservingGameKey(userID))
	rdb.Del(ctx, userObservingGameTypeKey(userID))
}

// observationPayload — карточка «Наблюдение», пока партия ещё идёт.
func (h *GamesHandler) observationPayload(ctx context.Context, userID uuid.UUID) map[string]any {
	if h.Rdb == nil {
		return nil
	}
	gameID, err := h.Rdb.Get(ctx, userObservingGameKey(userID)).Result()
	if err != nil || gameID == "" {
		return nil
	}
	m, _ := h.Rdb.HGetAll(ctx, "game:"+gameID).Result()
	if len(m) == 0 || m["status"] != gameStatusActive {
		clearUserObservingGame(ctx, h.Rdb, userID)
		return nil
	}
	gt := ""
	if stored, err := h.Rdb.Get(ctx, userObservingGameTypeKey(userID)).Result(); err == nil {
		gt = strings.TrimSpace(stored)
	}
	if gt == "" {
		gt = strings.TrimSpace(m["game_type"])
	}
	if gt == "" {
		gt = "tictactoe"
	}
	inGame := false
	if gt == durakGameType || gt == pokerGameType || gt == unoGameType ||
		gt == nardyGameType || gt == dominoGameType {
		for _, p := range parsePlayerIDsCSV(m["player_ids"]) {
			if p == userID.String() {
				inGame = true
				break
			}
		}
	} else if gt == battleshipGameType {
		inGame = battleshipSide(m, userID.String()) != ""
	} else if ret, ok := classifyNonTictactoeActive(m, userID.String()); ok {
		inGame = ret.Class == activeClassPlay || ret.Class == activeClassObserve
	} else {
		inGame = markForUserID(m, userID.String()) != ""
	}
	if !inGame {
		clearUserObservingGame(ctx, h.Rdb, userID)
		return nil
	}
	// Подтянуть тип в Redis, если ещё не записан.
	if stored, _ := h.Rdb.Get(ctx, userObservingGameTypeKey(userID)).Result(); strings.TrimSpace(stored) == "" {
		h.Rdb.Set(ctx, userObservingGameTypeKey(userID), gt, 24*time.Hour)
	}
	return map[string]any{
		"game_id":   gameID,
		"lobby_id":  m["lobby_id"],
		"game_type": gt,
	}
}

func writeActiveJSON(w http.ResponseWriter, active map[string]any, observation map[string]any) {
	if len(active) == 0 && len(observation) == 0 {
		w.WriteHeader(http.StatusNoContent)
		return
	}
	resp := map[string]any{}
	for k, v := range active {
		resp[k] = v
	}
	if len(observation) > 0 {
		resp["observation"] = observation
	}
	w.Header().Set("Content-Type", "application/json")
	_ = json.NewEncoder(w).Encode(resp)
}

func (h *GamesHandler) GetActive(w http.ResponseWriter, r *http.Request) {
	userID, ok := currentUserIDFromGames(r)
	if !ok {
		WriteErr(w, r, http.StatusUnauthorized, "unauthorized")
		return
	}
	ctx := r.Context()

	var active map[string]any

	gameID, err := h.Rdb.Get(ctx, userActiveGameKey(userID)).Result()
	if err == nil && gameID != "" {
		key := "game:" + gameID
		m, err := h.Rdb.HGetAll(ctx, key).Result()
		if err == nil && len(m) > 0 && m["status"] == gameStatusActive {
			// Протухший ход применяем и здесь — иначе «Игры» показывает
			// чужой/старый ход, пока кто-то не откроет GetGame.
			if m["game_type"] == durakGameType {
				h.armDurakTurnAfterDeal(ctx, gameID, m)
				m, _ = h.Rdb.HGetAll(ctx, key).Result()
				h.applyDurakTurnTimeout(ctx, gameID, m)
			} else if m["game_type"] == battleshipGameType {
				h.applyBattleshipTimeout(ctx, gameID, m)
			} else if m["game_type"] == pokerGameType {
				h.applyPokerTurnTimeout(ctx, gameID, m)
			} else if m["game_type"] == unoGameType {
				h.applyUnoTurnTimeout(ctx, gameID, m)
			} else if m["game_type"] == dominoGameType {
				h.applyDominoTurnTimeout(ctx, gameID, m)
			} else if m["game_type"] == nardyGameType {
				h.applyNardyTurnTimeout(ctx, gameID, m)
			} else if m["game_type"] == store.GameTypeChess {
				h.applyChessTimeout(ctx, gameID, m)
			} else if m["game_type"] == store.GameTypeCheckers {
				h.applyCheckersTimeout(ctx, gameID, m)
			} else if h.applyGameTimeout(ctx, key, m) {
				// applied
			}
			m, _ = h.Rdb.HGetAll(ctx, key).Result()
		}
		if err == nil && len(m) > 0 && m["status"] == gameStatusActive {
			if m["game_type"] == durakGameType {
				// Durak: определяем участие по player_ids CSV (нет x/o marks).
				players := parsePlayerIDsCSV(m["player_ids"])
				inGame := false
				for _, p := range players {
					if p == userID.String() {
						inGame = true
						break
					}
				}
				if !inGame {
					clearUserActiveGame(ctx, h.Rdb, userID)
				} else if st, serr := durak.Decode(m["state"]); serr == nil {
					idx := st.PlayerIndex(userID.String())
					// Вышел «в ноль» или сдался — observation, не active.
					if idx >= 0 && !st.IsAlive(idx) {
						moveActiveToObserving(ctx, h.Rdb, userID, gameID)
						h.promoteDurakFinishedPlayers(ctx, gameID, m, st)
					} else {
						actor := durakTurnActorIdx(st)
						active = map[string]any{
							"type":       "game",
							"game_id":    gameID,
							"lobby_id":   m["lobby_id"],
							"game_type":  durakGameType,
							"is_my_turn": idx >= 0 && actor == idx,
						}
					}
				} else {
					active = map[string]any{
						"type":      "game",
						"game_id":   gameID,
						"lobby_id":  m["lobby_id"],
						"game_type": durakGameType,
					}
				}
			} else if m["game_type"] == battleshipGameType {
				side := battleshipSide(m, userID.String())
				if side == "" {
					clearUserActiveGame(ctx, h.Rdb, userID)
				} else {
					active = map[string]any{
						"type":       "game",
						"game_id":    gameID,
						"lobby_id":   m["lobby_id"],
						"is_my_turn": m["turn"] == userID.String(),
						"game_type":  battleshipGameType,
					}
				}
			} else if m["game_type"] == pokerGameType {
				players := parsePlayerIDsCSV(m["player_ids"])
				inGame := false
				for _, p := range players {
					if p == userID.String() {
						inGame = true
						break
					}
				}
				if !inGame {
					clearUserActiveGame(ctx, h.Rdb, userID)
				} else if st, serr := poker.Decode(m["state"]); serr == nil {
					idx := pokerPlayerIndex(st, userID.String())
					// Без фишек, стол идёт — observation, не active.
					if idx >= 0 && st.IsEliminated(idx) && !st.TableOver {
						moveActiveToObserving(ctx, h.Rdb, userID, gameID)
						h.promotePokerEliminatedPlayers(ctx, gameID, m, st)
					} else {
						myTurn := idx >= 0 &&
							!st.TableOver &&
							!st.HandOver &&
							st.Status == poker.StatusActive &&
							idx == st.ActingIndex &&
							!st.IsEliminated(idx)
						active = map[string]any{
							"type":       "game",
							"game_id":    gameID,
							"lobby_id":   m["lobby_id"],
							"game_type":  pokerGameType,
							"is_my_turn": myTurn,
						}
					}
				} else {
					active = map[string]any{
						"type":      "game",
						"game_id":   gameID,
						"lobby_id":  m["lobby_id"],
						"game_type": pokerGameType,
					}
				}
			} else if m["game_type"] == unoGameType {
				players := parsePlayerIDsCSV(m["player_ids"])
				if !stringSliceContains(players, userID.String()) {
					clearUserActiveGame(ctx, h.Rdb, userID)
				} else if state, decodeErr := uno.Decode(m["state"]); decodeErr == nil {
					index := unoPlayerIndex(state, userID.String())
					if index >= 0 && state.Players[index].Forfeited && !state.IsOver() {
						moveActiveToObserving(ctx, h.Rdb, userID, gameID)
					} else {
						active = map[string]any{
							"type":      "game",
							"game_id":   gameID,
							"lobby_id":  m["lobby_id"],
							"game_type": unoGameType,
							"is_my_turn": index >= 0 &&
								index == state.CurrentIndex &&
								!state.Players[index].Forfeited &&
								!state.IsOver(),
						}
					}
				} else {
					active = map[string]any{
						"type":      "game",
						"game_id":   gameID,
						"lobby_id":  m["lobby_id"],
						"game_type": unoGameType,
					}
				}
			} else if m["game_type"] == dominoGameType {
				players := parsePlayerIDsCSV(m["player_ids"])
				if !stringSliceContains(players, userID.String()) {
					clearUserActiveGame(ctx, h.Rdb, userID)
				} else if state, decodeErr := domino.Decode(m["state"]); decodeErr == nil {
					index := state.PlayerIndex(userID.String())
					if index >= 0 && state.Players[index].Forfeited && !state.IsOver() {
						moveActiveToObserving(ctx, h.Rdb, userID, gameID)
					} else {
						active = map[string]any{
							"type":      "game",
							"game_id":   gameID,
							"lobby_id":  m["lobby_id"],
							"game_type": dominoGameType,
							"is_my_turn": index >= 0 &&
								index == state.Turn &&
								state.Status == domino.StatusPlaying &&
								!state.Players[index].Forfeited &&
								!state.IsOver(),
						}
					}
				} else {
					active = map[string]any{
						"type":      "game",
						"game_id":   gameID,
						"lobby_id":  m["lobby_id"],
						"game_type": dominoGameType,
					}
				}
			} else if m["game_type"] == nardyGameType {
				players := parsePlayerIDsCSV(m["player_ids"])
				if !stringSliceContains(players, userID.String()) {
					clearUserActiveGame(ctx, h.Rdb, userID)
				} else if state, decodeErr := nardy.Decode(m["state"]); decodeErr == nil {
					seat := nardySeatOf(players, userID.String())
					active = map[string]any{
						"type":       "game",
						"game_id":    gameID,
						"lobby_id":   m["lobby_id"],
						"game_type":  nardyGameType,
						"is_my_turn": seat >= 0 && seat == state.Turn && !nardyIsOver(state),
					}
				} else {
					active = map[string]any{
						"type":      "game",
						"game_id":   gameID,
						"lobby_id":  m["lobby_id"],
						"game_type": nardyGameType,
					}
				}
			} else if m["game_type"] == store.GameTypeChess {
				players := parsePlayerIDsCSV(m["player_ids"])
				if !stringSliceContains(players, userID.String()) {
					clearUserActiveGame(ctx, h.Rdb, userID)
				} else if state, decodeErr := chess.Decode(m["state"]); decodeErr == nil {
					seat := simple1v1SeatOf(players, userID.String())
					active = map[string]any{
						"type":       "game",
						"game_id":    gameID,
						"lobby_id":   m["lobby_id"],
						"game_type":  store.GameTypeChess,
						"is_my_turn": seat >= 0 && seat == state.Turn && !state.IsOver(),
					}
				} else {
					active = map[string]any{
						"type":      "game",
						"game_id":   gameID,
						"lobby_id":  m["lobby_id"],
						"game_type": store.GameTypeChess,
					}
				}
			} else if gt := strings.TrimSpace(m["game_type"]); gt != "" && gt != store.GameTypeTicTacToe {
				// Шашки и любая новая игра: тип берётся из хеша / RegisterActiveReturn,
				// а не подменяется на крестики.
				if res, ok := classifyNonTictactoeActive(m, userID.String()); ok {
					switch res.Class {
					case activeClassObserve:
						moveActiveToObserving(ctx, h.Rdb, userID, gameID)
					case activeClassClear:
						clearUserActiveGame(ctx, h.Rdb, userID)
					default:
						active = map[string]any{
							"type":       "game",
							"game_id":    gameID,
							"lobby_id":   m["lobby_id"],
							"game_type":  res.GameType,
							"is_my_turn": res.MyTurn,
						}
					}
				} else {
					myMark := markForUserID(m, userID.String())
					if myMark == "" {
						clearUserActiveGame(ctx, h.Rdb, userID)
					} else if parseEliminatedMarks(m["eliminated_marks"])[myMark] {
						moveActiveToObserving(ctx, h.Rdb, userID, gameID)
					} else {
						active = map[string]any{
							"type":       "game",
							"game_id":    gameID,
							"lobby_id":   m["lobby_id"],
							"is_my_turn": m["turn"] == myMark,
							"game_type":  gt,
						}
					}
				}
			} else {
				myMark := markForUserID(m, userID.String())
				if myMark == "" {
					clearUserActiveGame(ctx, h.Rdb, userID)
				} else if parseEliminatedMarks(m["eliminated_marks"])[myMark] {
					// Миграция: выбывший больше не в active, а в observation.
					moveActiveToObserving(ctx, h.Rdb, userID, gameID)
				} else {
					active = map[string]any{
						"type":       "game",
						"game_id":    gameID,
						"lobby_id":   m["lobby_id"],
						"is_my_turn": m["turn"] == myMark,
						"game_type":  store.GameTypeTicTacToe,
					}
				}
			}
		} else {
			clearUserActiveGame(ctx, h.Rdb, userID)
		}
	}

	if len(active) == 0 {
		lobbyID, lerr := h.Rdb.Get(ctx, userActiveLobbyKey(userID)).Result()
		if lerr == nil && lobbyID != "" {
			m, merr := h.Rdb.HGetAll(ctx, "lobby:"+lobbyID).Result()
			if merr != nil || len(m) == 0 {
				clearUserActiveLobby(ctx, h.Rdb, userID)
			} else {
				gameID := strings.TrimSpace(m["game_id"])
				gameStatus := ""
				if gameID != "" {
					if gm, _ := h.Rdb.HGetAll(ctx, "game:"+gameID).Result(); len(gm) > 0 {
						gameStatus = gm["status"]
					}
				}
				kind, clear := classifyGetActiveLobby(m["status"], gameID, gameStatus)
				if clear {
					clearUserActiveLobby(ctx, h.Rdb, userID)
				} else {
					gt := m["game_type"]
					if gt == "" {
						gt = "tictactoe"
					}
					if kind == getActiveLobbyAsGame {
						setUserActiveGame(ctx, h.Rdb, userID, gameID)
						active = map[string]any{
							"type":      "game",
							"game_id":   gameID,
							"lobby_id":  lobbyID,
							"game_type": gt,
						}
					} else {
						active = map[string]any{
							"type":      "lobby",
							"lobby_id":  lobbyID,
							"game_type": gt,
							"mode":      strings.TrimSpace(m["mode"]),
						}
					}
				}
			}
		}
	}

	writeActiveJSON(w, active, h.observationPayload(ctx, userID))
}

func minUUID(a, b uuid.UUID) string {
	if a.String() < b.String() {
		return a.String()
	}
	return b.String()
}

func maxUUID(a, b uuid.UUID) string {
	if a.String() > b.String() {
		return a.String()
	}
	return b.String()
}

// centerCellIndices возвращает индексы центральных клеток (запрещены для первого хода при first_move_restriction).
func centerCellIndices(gridSize int) []int {
	switch gridSize {
	case 3:
		return []int{4}
	case 4:
		return []int{5, 6, 9, 10}
	case 5:
		return []int{12}
	case 6:
		return []int{14, 15, 20, 21}
	case 7:
		return []int{24}
	case 8:
		return []int{27, 28, 35, 36}
	default:
		return nil
	}
}

func parseBoard(s string, gridSize int) []string {
	var b []string
	_ = json.Unmarshal([]byte(s), &b)
	n := gridSize * gridSize
	if gridSize == 9 {
		n = 81 // ultimate
	}
	if n <= 0 || n > 225 {
		n = 9
	}
	if len(b) == n {
		return b
	}
	// Доверяем только известным размерам вариантов (gomoku/ultimate/multi).
	switch len(b) {
	case 9, 64, 81, 100, 225:
		return b
	default:
		return make([]string, n)
	}
}

// winLength: для 3–5 — N в ряд, для 6–8 — 5 в ряд (гомоку).
func winLength(gridSize int) int {
	if gridSize >= 6 {
		return 5
	}
	return gridSize
}

func formatBoard(b []string) string {
	if len(b) == 0 {
		b = make([]string, 9)
	}
	raw, _ := json.Marshal(b)
	return string(raw)
}

// checkWin: N в ряд для 3–5, 5 в ряд для 6–8 (гомоку).
func checkWin(board []string, mark string, gridSize int) bool {
	wl := winLength(gridSize)
	return len(checkWinLine(board, mark, gridSize)) == wl
}

// checkWinLine возвращает индексы клеток победной линии или nil.
func checkWinLine(board []string, mark string, gridSize int) []int {
	n := gridSize * gridSize
	wl := winLength(gridSize)
	if len(board) < n || wl > gridSize {
		return nil
	}
	// Горизонтали
	for row := 0; row < gridSize; row++ {
		for col := 0; col <= gridSize-wl; col++ {
			line := make([]int, wl)
			all := true
			for k := 0; k < wl; k++ {
				idx := row*gridSize + col + k
				line[k] = idx
				if board[idx] != mark {
					all = false
					break
				}
			}
			if all {
				return line
			}
		}
	}
	// Вертикали
	for col := 0; col < gridSize; col++ {
		for row := 0; row <= gridSize-wl; row++ {
			line := make([]int, wl)
			all := true
			for k := 0; k < wl; k++ {
				idx := (row+k)*gridSize + col
				line[k] = idx
				if board[idx] != mark {
					all = false
					break
				}
			}
			if all {
				return line
			}
		}
	}
	// Диагональ \
	for row := 0; row <= gridSize-wl; row++ {
		for col := 0; col <= gridSize-wl; col++ {
			line := make([]int, wl)
			all := true
			for k := 0; k < wl; k++ {
				idx := (row+k)*gridSize + (col + k)
				line[k] = idx
				if board[idx] != mark {
					all = false
					break
				}
			}
			if all {
				return line
			}
		}
	}
	// Диагональ /
	for row := 0; row <= gridSize-wl; row++ {
		for col := wl - 1; col <= gridSize-1; col++ {
			line := make([]int, wl)
			all := true
			for k := 0; k < wl; k++ {
				idx := (row+k)*gridSize + (col - k)
				line[k] = idx
				if board[idx] != mark {
					all = false
					break
				}
			}
			if all {
				return line
			}
		}
	}
	return nil
}

func isDraw(board []string, gridSize int) bool {
	n := gridSize * gridSize
	if len(board) < n {
		return false
	}
	for _, c := range board {
		if c == "" {
			return false
		}
	}
	return true
}

func writeJSON(w http.ResponseWriter, status int, v any) {
	w.Header().Set("Content-Type", "application/json")
	w.WriteHeader(status)
	_ = json.NewEncoder(w).Encode(v)
}

// GetStats — GET /api/games/stats — агрегированная статистика текущего игрока
// (победы/ничьи/поражения, всего партий, win-rate, суммарное время в игре)
// и топ соперников (больше всего побед/поражений).
func (h *GamesHandler) GetStats(w http.ResponseWriter, r *http.Request) {
	currentID, ok := currentUserIDFromGames(r)
	if !ok {
		WriteErr(w, r, http.StatusUnauthorized, "unauthorized")
		return
	}
	// Опциональный user_id: если задан и не равен текущему — статистика
	// другого игрока (для перехода из попапа профиля). Иначе — своя.
	targetID := currentID
	if raw := strings.TrimSpace(r.URL.Query().Get("user_id")); raw != "" {
		if parsed, err := uuid.Parse(raw); err == nil {
			targetID = parsed
		}
	}
	ctx := r.Context()
	if targetID != currentID {
		target, err := store.GetUserByID(ctx, h.Pool, targetID)
		if err != nil {
			WriteErr(w, r, http.StatusNotFound, "user not found")
			return
		}
		if !target.ShowStatsToOthers {
			WriteErr(w, r, http.StatusForbidden, "stats are private")
			return
		}
	}
	stats, err := store.GetGameStats(ctx, h.Pool, targetID)
	if err != nil {
		WriteErr(w, r, http.StatusInternalServerError, "server error")
		return
	}
	byGame, err := store.GetGameStatsByType(ctx, h.Pool, targetID)
	if err != nil {
		WriteErr(w, r, http.StatusInternalServerError, "server error")
		return
	}
	topWon, err := store.GetTopOpponents(ctx, h.Pool, targetID, "won", 3, "", "")
	if err != nil {
		WriteErr(w, r, http.StatusInternalServerError, "server error")
		return
	}
	topDrawn, err := store.GetTopOpponents(ctx, h.Pool, targetID, "drawn", 3, "", "")
	if err != nil {
		WriteErr(w, r, http.StatusInternalServerError, "server error")
		return
	}
	topLost, err := store.GetTopOpponents(ctx, h.Pool, targetID, "lost", 3, "", "")
	if err != nil {
		WriteErr(w, r, http.StatusInternalServerError, "server error")
		return
	}
	if byGame == nil {
		byGame = []store.GameTypeStats{}
	}
	for i := range byGame {
		gWon, err := store.GetTopOpponents(ctx, h.Pool, targetID, "won", 3, byGame[i].GameType, "")
		if err != nil {
			WriteErr(w, r, http.StatusInternalServerError, "server error")
			return
		}
		gDrawn, err := store.GetTopOpponents(ctx, h.Pool, targetID, "drawn", 3, byGame[i].GameType, "")
		if err != nil {
			WriteErr(w, r, http.StatusInternalServerError, "server error")
			return
		}
		gLost, err := store.GetTopOpponents(ctx, h.Pool, targetID, "lost", 3, byGame[i].GameType, "")
		if err != nil {
			WriteErr(w, r, http.StatusInternalServerError, "server error")
			return
		}
		if gWon == nil {
			gWon = []store.OpponentStat{}
		}
		if gDrawn == nil {
			gDrawn = []store.OpponentStat{}
		}
		if gLost == nil {
			gLost = []store.OpponentStat{}
		}
		byGame[i].TopWon = gWon
		byGame[i].TopDrawn = gDrawn
		byGame[i].TopLost = gLost
	}
	byMode, err := store.GetGameModeStats(ctx, h.Pool, targetID)
	if err != nil {
		WriteErr(w, r, http.StatusInternalServerError, "server error")
		return
	}
	if byMode == nil {
		byMode = []store.GameModeStats{}
	}
	for i := range byMode {
		mWon, err := store.GetTopOpponents(ctx, h.Pool, targetID, "won", 3, byMode[i].GameType, byMode[i].Mode)
		if err != nil {
			WriteErr(w, r, http.StatusInternalServerError, "server error")
			return
		}
		mDrawn, err := store.GetTopOpponents(ctx, h.Pool, targetID, "drawn", 3, byMode[i].GameType, byMode[i].Mode)
		if err != nil {
			WriteErr(w, r, http.StatusInternalServerError, "server error")
			return
		}
		mLost, err := store.GetTopOpponents(ctx, h.Pool, targetID, "lost", 3, byMode[i].GameType, byMode[i].Mode)
		if err != nil {
			WriteErr(w, r, http.StatusInternalServerError, "server error")
			return
		}
		if mWon == nil {
			mWon = []store.OpponentStat{}
		}
		if mDrawn == nil {
			mDrawn = []store.OpponentStat{}
		}
		if mLost == nil {
			mLost = []store.OpponentStat{}
		}
		byMode[i].TopWon = mWon
		byMode[i].TopDrawn = mDrawn
		byMode[i].TopLost = mLost
	}
	recent, err := store.ListRecentGames(ctx, h.Pool, targetID, 10)
	if err != nil {
		WriteErr(w, r, http.StatusInternalServerError, "server error")
		return
	}
	if recent == nil {
		recent = []store.RecentGame{}
	}
	writeJSON(w, http.StatusOK, map[string]any{
		"wins":               stats.Wins,
		"draws":              stats.Draws,
		"losses":             stats.Losses,
		"total_played":       stats.TotalPlayed,
		"win_rate":           stats.WinRate(),
		"total_duration_sec": stats.TotalDurationSec,
		"games":              byGame,
		"top_won":            topWon,
		"top_drawn":          topDrawn,
		"top_lost":           topLost,
		"modes":              byMode,
		"recent":             recent,
	})
}

// GetHeadToHead — GET /api/games/head-to-head?user_id=<uuid> — счёт между
// текущим игроком и указанным соперником (только живые PvP, без ботов).
func (h *GamesHandler) GetHeadToHead(w http.ResponseWriter, r *http.Request) {
	userID, ok := currentUserIDFromGames(r)
	if !ok {
		WriteErr(w, r, http.StatusUnauthorized, "unauthorized")
		return
	}
	opponentIDStr := strings.TrimSpace(r.URL.Query().Get("user_id"))
	opponentID, err := uuid.Parse(opponentIDStr)
	if err != nil {
		WriteErr(w, r, http.StatusBadRequest, "invalid user_id")
		return
	}
	if opponentID == userID {
		WriteErr(w, r, http.StatusBadRequest, "invalid user_id")
		return
	}
	ctx := r.Context()
	h2h, err := store.GetHeadToHead(ctx, h.Pool, userID, opponentID)
	if err != nil {
		WriteErr(w, r, http.StatusInternalServerError, "server error")
		return
	}
	showStats := false
	if opponent, err := store.GetUserByID(ctx, h.Pool, opponentID); err == nil && opponent != nil {
		showStats = opponent.ShowStatsToOthers
	}
	writeJSON(w, http.StatusOK, map[string]any{
		"opponent_id":          h2h.OpponentID,
		"display_name":         h2h.DisplayName,
		"won":                  h2h.Won,
		"drawn":                h2h.Drawn,
		"lost":                 h2h.Lost,
		"games":                h2h.Games,
		"show_stats_to_others": showStats,
	})
}
