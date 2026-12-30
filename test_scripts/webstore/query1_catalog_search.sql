SELECT product_id, sku, name, manufacturer_id, category_id, price_cents, stock_qty
FROM products
WHERE is_active = 1 AND stock_qty > 0 AND category_id = 2
ORDER BY price_cents ASC, name ASC
LIMIT 50;

