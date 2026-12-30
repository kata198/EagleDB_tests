SELECT products.product_id, products.name, SUM(order_items.qty)
FROM order_items
INNER JOIN orders ON order_items.order_id = orders.order_id
INNER JOIN products ON order_items.product_id = products.product_id
WHERE orders.status <> 'cancelled'
AND orders.status <> 'pending'
GROUP BY products.product_id, products.name
ORDER BY order_items.qty DESC, products.name ASC
LIMIT 25;

