SELECT manufacturers.manufacturer_id, manufacturers.name, SUM(order_items.qty)
FROM order_items
INNER JOIN orders ON order_items.order_id = orders.order_id
INNER JOIN products ON order_items.product_id = products.product_id
INNER JOIN manufacturers ON products.manufacturer_id = manufacturers.manufacturer_id
WHERE orders.status = 'delivered'
GROUP BY manufacturers.manufacturer_id, manufacturers.name
ORDER BY order_items.qty DESC, manufacturers.name ASC;

