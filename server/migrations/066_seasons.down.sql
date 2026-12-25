DELETE FROM user_inventory WHERE item_code LIKE 'coll_season_%';
DELETE FROM shop_items WHERE code LIKE 'coll_season_%';

DROP TABLE IF EXISTS season_opponent_daily;
DROP TABLE IF EXISTS season_win_credits;
DROP TABLE IF EXISTS season_month_progress;
DROP TABLE IF EXISTS season_meta;
