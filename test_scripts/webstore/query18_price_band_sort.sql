SELECT product_id, name, price_cents, category_id
FROM products
WHERE is_active = 1 AND price_cents >= 2000 AND price_cents < 8000 AND stock_qty > 0
ORDER BY category_id ASC, price_cents ASC, name ASC
LIMIT 100;

