SELECT manufacturers.manufacturer_id, manufacturers.name, SUM(order_items.qty)
FROM order_items
INNER JOIN orders ON order_items.order_id = orders.order_id
INNER JOIN products ON order_items.product_id = products.product_id
INNER JOIN manufacturers ON products.manufacturer_id = manufacturers.manufacturer_id
WHERE orders.status = 'delivered'
GROUP BY manufacturers.manufacturer_id, manufacturers.name
ORDER BY order_items.qty DESC, manufacturers.name ASC;

SELECT products.category_id, products.manufacturer_id, SUM(order_items.qty)
FROM order_items
INNER JOIN orders ON order_items.order_id = orders.order_id
INNER JOIN products ON order_items.product_id = products.product_id
WHERE orders.status = 'delivered'
GROUP BY products.category_id, products.manufacturer_id
ORDER BY products.category_id ASC, order_items.qty DESC;

SELECT carts.status, count(*)
FROM carts
GROUP BY carts.status
ORDER BY carts.status ASC;

SELECT product_id, sku, name, stock_qty, is_active
FROM products
WHERE stock_qty = 0 OR is_active = 0
ORDER BY is_active ASC, stock_qty ASC, name ASC;

SELECT product_id, name, price_cents, category_id
FROM products
WHERE is_active = 1 AND price_cents >= 2000 AND price_cents < 8000 AND stock_qty > 0
ORDER BY category_id ASC, price_cents ASC, name ASC
LIMIT 100;

SELECT products.product_id, products.name, SUM(order_items.qty)
FROM order_items
INNER JOIN orders ON order_items.order_id = orders.order_id
INNER JOIN products ON order_items.product_id = products.product_id
WHERE orders.status <> 'cancelled'
AND orders.status <> 'pending'
GROUP BY products.product_id, products.name
ORDER BY order_items.qty DESC, products.name ASC
LIMIT 25;

SELECT products.product_id, products.name, SUM(order_items.qty)
FROM order_items
INNER JOIN orders ON order_items.order_id = orders.order_id
INNER JOIN products ON order_items.product_id = products.product_id
WHERE orders.status <> 'cancelled'
AND orders.status <> 'pending'
GROUP BY products.product_id, products.name
ORDER BY order_items.qty DESC, products.name ASC
LIMIT 25;

SELECT product_id, sku, name, manufacturer_id, category_id, price_cents, stock_qty
FROM products
WHERE is_active = 1 AND stock_qty > 0 AND category_id = 2
ORDER BY price_cents ASC, name ASC
LIMIT 50;

SELECT product_id, name, price_cents, stock_qty
FROM products
WHERE is_active = 1 AND category_id = 14
ORDER BY name ASC, price_cents ASC
LIMIT 50;

SELECT products.product_id, products.name, products.price_cents, products.stock_qty, manufacturers.name
FROM products
INNER JOIN manufacturers ON products.manufacturer_id = manufacturers.manufacturer_id
WHERE manufacturers.manufacturer_id = 1
AND products.is_active = 1
ORDER BY products.category_id ASC, products.price_cents DESC, products.name ASC;
