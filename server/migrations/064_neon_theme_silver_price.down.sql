-- Откат цены темы «Неон» к 25000 бронзы (#713).

UPDATE shop_items
SET price_bronze = 25000
WHERE code = 'theme_neon';
