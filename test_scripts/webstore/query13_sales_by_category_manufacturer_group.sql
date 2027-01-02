SELECT products.category_id, products.manufacturer_id, SUM(order_items.qty)
FROM order_items
INNER JOIN orders ON order_items.order_id = orders.order_id
INNER JOIN products ON order_items.product_id = products.product_id
WHERE orders.status = 'delivered'
GROUP BY products.category_id, products.manufacturer_id
ORDER BY products.category_id ASC, SUM(order_items.qty) DESC;

