-- Сезоны: календарные этапы, прогресс по победам и коллекция «Сезонные награды».

CREATE TABLE IF NOT EXISTS season_meta (
    id SMALLINT PRIMARY KEY DEFAULT 1 CHECK (id = 1),
    launched_at TIMESTAMPTZ NOT NULL
);

INSERT INTO season_meta (id, launched_at)
VALUES (1, now())
ON CONFLICT (id) DO NOTHING;

CREATE TABLE IF NOT EXISTS season_month_progress (
    user_id UUID NOT NULL REFERENCES users(id) ON DELETE CASCADE,
    year INT NOT NULL,
    month INT NOT NULL CHECK (month BETWEEN 1 AND 12),
    wins INT NOT NULL DEFAULT 0 CHECK (wins >= 0),
    claimed_mask INT NOT NULL DEFAULT 0,
    PRIMARY KEY (user_id, year, month)
);

CREATE TABLE IF NOT EXISTS season_win_credits (
    user_id UUID NOT NULL REFERENCES users(id) ON DELETE CASCADE,
    game_id TEXT NOT NULL,
    year INT NOT NULL,
    month INT NOT NULL,
    opponent_id UUID NOT NULL,
    credited_at TIMESTAMPTZ NOT NULL DEFAULT now(),
    PRIMARY KEY (user_id, game_id)
);

CREATE TABLE IF NOT EXISTS season_opponent_daily (
    user_id UUID NOT NULL REFERENCES users(id) ON DELETE CASCADE,
    opponent_id UUID NOT NULL,
    utc_date DATE NOT NULL,
    wins INT NOT NULL DEFAULT 0 CHECK (wins >= 0),
    PRIMARY KEY (user_id, opponent_id, utc_date)
);

INSERT INTO shop_items (code, kind, title, description, price_bronze, payload, stock_remaining, sort_order, active)
VALUES
    ('coll_season_01', 'collection', 'Январский иней', 'Сезонная награда · витрина · +1 серебро/день', 500000,
     '{"emoji":"❄️","animated_name":"sparkles","set":"seasonal","season":"winter","month":1,"weekly_bronze":100,"no_trade":true}'::jsonb, NULL, 5101, TRUE),
    ('coll_season_02', 'collection', 'Февральский снегирь', 'Сезонная награда · витрина · +1 серебро/день', 500000,
     '{"emoji":"🐦","animated_name":"sparkles","set":"seasonal","season":"winter","month":2,"weekly_bronze":100,"no_trade":true}'::jsonb, NULL, 5102, TRUE),
    ('coll_season_03', 'collection', 'Мартовский подснежник', 'Сезонная награда · витрина · +1 серебро/день', 500000,
     '{"emoji":"🌱","animated_name":"sparkles","set":"seasonal","season":"spring","month":3,"weekly_bronze":100,"no_trade":true}'::jsonb, NULL, 5103, TRUE),
    ('coll_season_04', 'collection', 'Апрельский тюльпан', 'Сезонная награда · витрина · +1 серебро/день', 500000,
     '{"emoji":"🌷","animated_name":"sparkles","set":"seasonal","season":"spring","month":4,"weekly_bronze":100,"no_trade":true}'::jsonb, NULL, 5104, TRUE),
    ('coll_season_05', 'collection', 'Майский ландыш', 'Сезонная награда · витрина · +1 серебро/день', 500000,
     '{"emoji":"🌼","animated_name":"sparkles","set":"seasonal","season":"spring","month":5,"weekly_bronze":100,"no_trade":true}'::jsonb, NULL, 5105, TRUE),
    ('coll_season_06', 'collection', 'Июньское солнце', 'Сезонная награда · витрина · +1 серебро/день', 500000,
     '{"emoji":"☀️","animated_name":"sparkles","set":"seasonal","season":"summer","month":6,"weekly_bronze":100,"no_trade":true}'::jsonb, NULL, 5106, TRUE),
    ('coll_season_07', 'collection', 'Июльский подсолнух', 'Сезонная награда · витрина · +1 серебро/день', 500000,
     '{"emoji":"🌻","animated_name":"sparkles","set":"seasonal","season":"summer","month":7,"weekly_bronze":100,"no_trade":true}'::jsonb, NULL, 5107, TRUE),
    ('coll_season_08', 'collection', 'Августовский колос', 'Сезонная награда · витрина · +1 серебро/день', 500000,
     '{"emoji":"🌾","animated_name":"sparkles","set":"seasonal","season":"summer","month":8,"weekly_bronze":100,"no_trade":true}'::jsonb, NULL, 5108, TRUE),
    ('coll_season_09', 'collection', 'Сентябрьский клён', 'Сезонная награда · витрина · +1 серебро/день', 500000,
     '{"emoji":"🍁","animated_name":"sparkles","set":"seasonal","season":"autumn","month":9,"weekly_bronze":100,"no_trade":true}'::jsonb, NULL, 5109, TRUE),
    ('coll_season_10', 'collection', 'Октябрьская тыква', 'Сезонная награда · витрина · +1 серебро/день', 500000,
     '{"emoji":"🎃","animated_name":"sparkles","set":"seasonal","season":"autumn","month":10,"weekly_bronze":100,"no_trade":true}'::jsonb, NULL, 5110, TRUE),
    ('coll_season_11', 'collection', 'Ноябрьский лист', 'Сезонная награда · витрина · +1 серебро/день', 500000,
     '{"emoji":"🍂","animated_name":"sparkles","set":"seasonal","season":"autumn","month":11,"weekly_bronze":100,"no_trade":true}'::jsonb, NULL, 5111, TRUE),
    ('coll_season_12', 'collection', 'Декабрьская ель', 'Сезонная награда · витрина · +1 серебро/день', 500000,
     '{"emoji":"🎄","animated_name":"sparkles","set":"seasonal","season":"winter","month":12,"weekly_bronze":100,"no_trade":true}'::jsonb, NULL, 5112, TRUE)
ON CONFLICT (code) DO UPDATE
SET kind = EXCLUDED.kind,
    title = EXCLUDED.title,
    description = EXCLUDED.description,
    price_bronze = EXCLUDED.price_bronze,
    payload = EXCLUDED.payload,
    sort_order = EXCLUDED.sort_order,
    active = EXCLUDED.active;
