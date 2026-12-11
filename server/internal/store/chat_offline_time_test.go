package store

import (
	"testing"
	"time"
)

func TestOfflineMessageCreatedAt(t *testing.T) {
	now := time.Date(2026, 12, 11, 12, 0, 0, 0, time.UTC)

	at, ok := OfflineMessageCreatedAt(now.Add(-2*time.Hour), now)
	if !ok || !at.Equal(now.Add(-2*time.Hour)) {
		t.Fatalf("past = %v ok=%v", at, ok)
	}

	skew, ok := OfflineMessageCreatedAt(now.Add(30*time.Second), now)
	if !ok || !skew.Equal(now) {
		t.Fatalf("skew = %v ok=%v", skew, ok)
	}

	if _, ok := OfflineMessageCreatedAt(now.Add(time.Hour), now); ok {
		t.Fatal("far future must be rejected")
	}
	if _, ok := OfflineMessageCreatedAt(now.Add(-400*24*time.Hour), now); ok {
		t.Fatal("older than a year must be rejected")
	}
	if _, ok := OfflineMessageCreatedAt(time.Time{}, now); ok {
		t.Fatal("zero time must be rejected")
	}
}
