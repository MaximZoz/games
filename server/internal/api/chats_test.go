package api

import (
	"bytes"
	"context"
	"net/http"
	"net/http/httptest"
	"testing"

	"github.com/google/uuid"
	"github.com/jackc/pgx/v5/pgxpool"
)

func chatsHandlerForValidation() *ChatsHandler {
	return &ChatsHandler{Pool: (*pgxpool.Pool)(nil)}
}

func withChatUserID(req *http.Request) *http.Request {
	ctx := context.WithValue(req.Context(), UserIDKey, uuid.New())
	return req.WithContext(ctx)
}

func TestChats_List_MethodNotAllowed(t *testing.T) {
	h := chatsHandlerForValidation()
	req := httptest.NewRequest(http.MethodPost, "/api/chats", nil)
	req = withChatUserID(req)
	rec := httptest.NewRecorder()

	h.List(rec, req)

	if rec.Code != http.StatusMethodNotAllowed {
		t.Fatalf("status = %d, want %d", rec.Code, http.StatusMethodNotAllowed)
	}
}

func TestChats_Start_InvalidJSON(t *testing.T) {
	h := chatsHandlerForValidation()
	req := httptest.NewRequest(http.MethodPost, "/api/chats/start", bytes.NewReader([]byte("{")))
	req = withChatUserID(req)
	rec := httptest.NewRecorder()

	h.Start(rec, req)

	if rec.Code != http.StatusBadRequest {
		t.Fatalf("status = %d, want %d", rec.Code, http.StatusBadRequest)
	}
}

func TestChats_Start_InvalidUUID(t *testing.T) {
	h := chatsHandlerForValidation()
	req := httptest.NewRequest(
		http.MethodPost,
		"/api/chats/start",
		bytes.NewReader([]byte(`{"target_user_id":"bad"}`)),
	)
	req = withChatUserID(req)
	rec := httptest.NewRecorder()

	h.Start(rec, req)

	if rec.Code != http.StatusBadRequest {
		t.Fatalf("status = %d, want %d", rec.Code, http.StatusBadRequest)
	}
}

func TestChats_Messages_MethodNotAllowed(t *testing.T) {
	h := chatsHandlerForValidation()
	req := httptest.NewRequest(http.MethodDelete, "/api/chats/messages", nil)
	req = withChatUserID(req)
	rec := httptest.NewRecorder()

	h.Messages(rec, req)

	if rec.Code != http.StatusMethodNotAllowed {
		t.Fatalf("status = %d, want %d", rec.Code, http.StatusMethodNotAllowed)
	}
}

func TestChats_ListMessages_InvalidChatID(t *testing.T) {
	h := chatsHandlerForValidation()
	req := httptest.NewRequest(http.MethodGet, "/api/chats/messages?chat_id=bad", nil)
	req = withChatUserID(req)
	rec := httptest.NewRecorder()

	h.Messages(rec, req)

	if rec.Code != http.StatusBadRequest {
		t.Fatalf("status = %d, want %d", rec.Code, http.StatusBadRequest)
	}
}

func TestChats_ListMessages_InvalidLimit(t *testing.T) {
	h := chatsHandlerForValidation()
	req := httptest.NewRequest(
		http.MethodGet,
		"/api/chats/messages?chat_id=550e8400-e29b-41d4-a716-446655440000&limit=bad",
		nil,
	)
	req = withChatUserID(req)
	rec := httptest.NewRecorder()

	h.Messages(rec, req)

	if rec.Code != http.StatusBadRequest {
		t.Fatalf("status = %d, want %d", rec.Code, http.StatusBadRequest)
	}
}

func TestChats_SendMessage_InvalidJSON(t *testing.T) {
	h := chatsHandlerForValidation()
	req := httptest.NewRequest(http.MethodPost, "/api/chats/messages", bytes.NewReader([]byte("{")))
	req = withChatUserID(req)
	rec := httptest.NewRecorder()

	h.Messages(rec, req)

	if rec.Code != http.StatusBadRequest {
		t.Fatalf("status = %d, want %d", rec.Code, http.StatusBadRequest)
	}
}

func TestChats_SendMessage_InvalidChatID(t *testing.T) {
	h := chatsHandlerForValidation()
	req := httptest.NewRequest(
		http.MethodPost,
		"/api/chats/messages",
		bytes.NewReader([]byte(`{"chat_id":"bad","body":"hello"}`)),
	)
	req = withChatUserID(req)
	rec := httptest.NewRecorder()

	h.Messages(rec, req)

	if rec.Code != http.StatusBadRequest {
		t.Fatalf("status = %d, want %d", rec.Code, http.StatusBadRequest)
	}
}

func TestChats_SendMessage_InvalidCreatedAt(t *testing.T) {
	h := chatsHandlerForValidation()
	req := httptest.NewRequest(
		http.MethodPost,
		"/api/chats/messages",
		bytes.NewReader([]byte(
			`{"chat_id":"550e8400-e29b-41d4-a716-446655440000","body":"hi","created_at":"вчера"}`,
		)),
	)
	req = withChatUserID(req)
	rec := httptest.NewRecorder()

	h.Messages(rec, req)

	if rec.Code != http.StatusBadRequest {
		t.Fatalf("status = %d, want %d", rec.Code, http.StatusBadRequest)
	}
}

func TestChats_Read_MethodNotAllowed(t *testing.T) {
	h := chatsHandlerForValidation()
	req := httptest.NewRequest(http.MethodGet, "/api/chats/read", nil)
	req = withChatUserID(req)
	rec := httptest.NewRecorder()

	h.Read(rec, req)

	if rec.Code != http.StatusMethodNotAllowed {
		t.Fatalf("status = %d, want %d", rec.Code, http.StatusMethodNotAllowed)
	}
}

func TestChats_Read_InvalidChatID(t *testing.T) {
	h := chatsHandlerForValidation()
	req := httptest.NewRequest(
		http.MethodPost,
		"/api/chats/read",
		bytes.NewReader([]byte(`{"chat_id":"bad"}`)),
	)
	req = withChatUserID(req)
	rec := httptest.NewRecorder()

	h.Read(rec, req)

	if rec.Code != http.StatusBadRequest {
		t.Fatalf("status = %d, want %d", rec.Code, http.StatusBadRequest)
	}
}

func TestChats_Delivered_MethodNotAllowed(t *testing.T) {
	h := chatsHandlerForValidation()
	req := httptest.NewRequest(http.MethodGet, "/api/chats/delivered", nil)
	req = withChatUserID(req)
	rec := httptest.NewRecorder()

	h.Delivered(rec, req)

	if rec.Code != http.StatusMethodNotAllowed {
		t.Fatalf("status = %d, want %d", rec.Code, http.StatusMethodNotAllowed)
	}
}

func TestChats_Delivered_InvalidChatID(t *testing.T) {
	h := chatsHandlerForValidation()
	req := httptest.NewRequest(
		http.MethodPost,
		"/api/chats/delivered",
		bytes.NewReader([]byte(`{"chat_id":"bad"}`)),
	)
	req = withChatUserID(req)
	rec := httptest.NewRecorder()

	h.Delivered(rec, req)

	if rec.Code != http.StatusBadRequest {
		t.Fatalf("status = %d, want %d", rec.Code, http.StatusBadRequest)
	}
}

func TestChats_Clear_MethodNotAllowed(t *testing.T) {
	h := chatsHandlerForValidation()
	req := httptest.NewRequest(http.MethodGet, "/api/chats/clear", nil)
	req = withChatUserID(req)
	rec := httptest.NewRecorder()

	h.Clear(rec, req)

	if rec.Code != http.StatusMethodNotAllowed {
		t.Fatalf("status = %d, want %d", rec.Code, http.StatusMethodNotAllowed)
	}
}

func TestChats_Clear_InvalidJSON(t *testing.T) {
	h := chatsHandlerForValidation()
	req := httptest.NewRequest(http.MethodPost, "/api/chats/clear", bytes.NewReader([]byte("{")))
	req = withChatUserID(req)
	rec := httptest.NewRecorder()

	h.Clear(rec, req)

	if rec.Code != http.StatusBadRequest {
		t.Fatalf("status = %d, want %d", rec.Code, http.StatusBadRequest)
	}
}

func TestChats_Clear_InvalidChatID(t *testing.T) {
	h := chatsHandlerForValidation()
	req := httptest.NewRequest(
		http.MethodPost,
		"/api/chats/clear",
		bytes.NewReader([]byte(`{"chat_id":"bad"}`)),
	)
	req = withChatUserID(req)
	rec := httptest.NewRecorder()

	h.Clear(rec, req)

	if rec.Code != http.StatusBadRequest {
		t.Fatalf("status = %d, want %d", rec.Code, http.StatusBadRequest)
	}
}

func TestChats_Block_MethodNotAllowed(t *testing.T) {
	h := chatsHandlerForValidation()
	req := httptest.NewRequest(http.MethodGet, "/api/chats/block", nil)
	req = withChatUserID(req)
	rec := httptest.NewRecorder()

	h.Block(rec, req)

	if rec.Code != http.StatusMethodNotAllowed {
		t.Fatalf("status = %d, want %d", rec.Code, http.StatusMethodNotAllowed)
	}
}

func TestChats_Block_InvalidJSON(t *testing.T) {
	h := chatsHandlerForValidation()
	req := httptest.NewRequest(http.MethodPost, "/api/chats/block", bytes.NewReader([]byte("{")))
	req = withChatUserID(req)
	rec := httptest.NewRecorder()

	h.Block(rec, req)

	if rec.Code != http.StatusBadRequest {
		t.Fatalf("status = %d, want %d", rec.Code, http.StatusBadRequest)
	}
}

func TestChats_Block_InvalidTargetUserID(t *testing.T) {
	h := chatsHandlerForValidation()
	req := httptest.NewRequest(
		http.MethodPost,
		"/api/chats/block",
		bytes.NewReader([]byte(`{"target_user_id":"bad"}`)),
	)
	req = withChatUserID(req)
	rec := httptest.NewRecorder()

	h.Block(rec, req)

	if rec.Code != http.StatusBadRequest {
		t.Fatalf("status = %d, want %d", rec.Code, http.StatusBadRequest)
	}
}

func TestChats_Unblock_InvalidTargetUserID(t *testing.T) {
	h := chatsHandlerForValidation()
	req := httptest.NewRequest(
		http.MethodPost,
		"/api/chats/unblock",
		bytes.NewReader([]byte(`{"target_user_id":"bad"}`)),
	)
	req = withChatUserID(req)
	rec := httptest.NewRecorder()

	h.Unblock(rec, req)

	if rec.Code != http.StatusBadRequest {
		t.Fatalf("status = %d, want %d", rec.Code, http.StatusBadRequest)
	}
}

func TestChats_Blocked_MethodNotAllowed(t *testing.T) {
	h := chatsHandlerForValidation()
	req := httptest.NewRequest(http.MethodPost, "/api/chats/blocked", nil)
	req = withChatUserID(req)
	rec := httptest.NewRecorder()

	h.Blocked(rec, req)

	if rec.Code != http.StatusMethodNotAllowed {
		t.Fatalf("status = %d, want %d", rec.Code, http.StatusMethodNotAllowed)
	}
}
