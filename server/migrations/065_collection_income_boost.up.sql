-- Дневной доход предметов и бонус полного набора выше: покупка коллекции
-- окупается за разумный срок. Состояния и их доли не меняются.

UPDATE shop_items
SET payload = jsonb_set(
  payload,
  '{weekly_bronze}',
  to_jsonb(COALESCE((payload->>'weekly_bronze')::int, 0) * 10)
)
WHERE kind = 'collection' AND active = TRUE;

UPDATE shop_items
SET description = 'Коллекция · витрина · подарок · продажа · +' ||
  CASE
    WHEN COALESCE((payload->>'weekly_bronze')::int, 0) >= 10000
         AND COALESCE((payload->>'weekly_bronze')::int, 0) % 10000 = 0
      THEN (COALESCE((payload->>'weekly_bronze')::int, 0) / 10000)::text || ' золота/день'
    WHEN COALESCE((payload->>'weekly_bronze')::int, 0) >= 100
         AND COALESCE((payload->>'weekly_bronze')::int, 0) % 100 = 0
      THEN (COALESCE((payload->>'weekly_bronze')::int, 0) / 100)::text || ' серебра/день'
    ELSE COALESCE(payload->>'weekly_bronze', '0') || ' бронзы/день'
  END
WHERE kind = 'collection';
