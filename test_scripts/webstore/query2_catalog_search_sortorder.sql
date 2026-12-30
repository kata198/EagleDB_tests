SELECT product_id, name, price_cents, stock_qty
FROM products
WHERE is_active = 1 AND category_id = 14
ORDER BY name ASC, price_cents ASC
LIMIT 50;

