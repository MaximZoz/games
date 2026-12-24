package store

import "testing"

func TestStakePotRefundsEveryone(t *testing.T) {
	t.Parallel()
	if !StakePotRefundsEveryone(true, []string{"a"}) {
		t.Fatal("draw must refund even if a winner id leaked")
	}
	if !StakePotRefundsEveryone(false, nil) {
		t.Fatal("empty winners must refund")
	}
	if StakePotRefundsEveryone(false, []string{"a"}) {
		t.Fatal("a winner must not refund the pot")
	}
}

func TestSingleWinnerIDs(t *testing.T) {
	t.Parallel()
	if got := SingleWinnerIDs(nil); got != nil {
		t.Fatalf("nil winners: %v", got)
	}
	if got := SingleWinnerIDs([]string{"", "a", "b"}); len(got) != 1 || got[0] != "a" {
		t.Fatalf("first non-empty winner: %v", got)
	}
	if got := SingleWinnerIDs([]string{"solo"}); len(got) != 1 || got[0] != "solo" {
		t.Fatalf("single winner: %v", got)
	}
}
