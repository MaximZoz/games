-- Персональный питомец игрока: один бесплатный компаньон, не товар магазина.

CREATE TABLE IF NOT EXISTS user_pets (
    user_id UUID PRIMARY KEY REFERENCES users(id) ON DELETE CASCADE,
    pet_class TEXT NOT NULL DEFAULT 'base'
        CHECK (pet_class IN ('base', 'smart', 'cheerful', 'cunning', 'bold')),
    appearance TEXT NOT NULL DEFAULT 'base'
        CHECK (appearance IN ('base', 'smart', 'cheerful', 'cunning', 'bold')),
    stage TEXT NOT NULL DEFAULT 'chick'
        CHECK (stage IN ('chick', 'adult', 'wise')),
    health INT NOT NULL DEFAULT 75 CHECK (health >= 0 AND health <= 100),
    hunger INT NOT NULL DEFAULT 25 CHECK (hunger >= 0 AND hunger <= 100),
    games_played INT NOT NULL DEFAULT 0 CHECK (games_played >= 0),
    gold_fed INT NOT NULL DEFAULT 0 CHECK (gold_fed >= 0),
    progress INT NOT NULL DEFAULT 0 CHECK (progress >= 0 AND progress <= 100),
    bonus_percent INT NOT NULL DEFAULT 0 CHECK (bonus_percent >= 0 AND bonus_percent <= 100),
    recent_games JSONB NOT NULL DEFAULT '[]'::jsonb,
    last_fed_at TIMESTAMPTZ NOT NULL DEFAULT now(),
    last_game_at TIMESTAMPTZ,
    last_decay_at TIMESTAMPTZ NOT NULL DEFAULT now(),
    hunger_paused_until TIMESTAMPTZ,
    last_find_at TIMESTAMPTZ,
    last_win_bonus_bronze INT NOT NULL DEFAULT 0,
    last_win_base_bronze INT NOT NULL DEFAULT 0,
    last_win_at TIMESTAMPTZ,
    created_at TIMESTAMPTZ NOT NULL DEFAULT now(),
    updated_at TIMESTAMPTZ NOT NULL DEFAULT now()
);

INSERT INTO user_pets (user_id)
SELECT id FROM users
ON CONFLICT (user_id) DO NOTHING;
