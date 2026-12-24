DELETE FROM user_inventory WHERE item_code = 'theme_neon';
DELETE FROM shop_items WHERE code = 'theme_neon';

ALTER TABLE shop_items DROP CONSTRAINT IF EXISTS shop_items_kind_check;
ALTER TABLE shop_items ADD CONSTRAINT shop_items_kind_check
    CHECK (kind IN ('emoji', 'emoji_pack', 'stake_unlock', 'frame', 'collection', 'elixir'));
