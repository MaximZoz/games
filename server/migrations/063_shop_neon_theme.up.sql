-- Платная тема оформления «Неон» (#713). Это не рамка frame_neon.

ALTER TABLE shop_items DROP CONSTRAINT IF EXISTS shop_items_kind_check;
ALTER TABLE shop_items ADD CONSTRAINT shop_items_kind_check
    CHECK (kind IN ('emoji', 'emoji_pack', 'stake_unlock', 'frame', 'collection', 'elixir', 'theme'));

INSERT INTO shop_items (code, kind, title, description, price_bronze, payload, stock_remaining, sort_order, active)
VALUES
    ('theme_neon', 'theme', 'Неон', 'Киберпанк: почти чёрный фон, циан и маджента', 25000,
     '{"theme_id":"neon"}'::jsonb, NULL, 230, TRUE)
ON CONFLICT (code) DO UPDATE
SET kind = EXCLUDED.kind,
    title = EXCLUDED.title,
    description = EXCLUDED.description,
    price_bronze = EXCLUDED.price_bronze,
    payload = EXCLUDED.payload,
    active = TRUE,
    sort_order = EXCLUDED.sort_order;
