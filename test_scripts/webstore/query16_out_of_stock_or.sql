SELECT product_id, sku, name, stock_qty, is_active
FROM products
WHERE stock_qty = 0 OR is_active = 0
ORDER BY is_active ASC, stock_qty ASC, name ASC;

