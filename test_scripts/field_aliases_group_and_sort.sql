SELECT manufacturers.manufacturer_id mi, manufacturers.name as nam, SUM(order_items.qty) as oqty
FROM order_items
INNER JOIN orders ON order_items.order_id = orders.order_id
INNER JOIN products ON order_items.product_id = products.product_id
INNER JOIN manufacturers ON products.manufacturer_id = manufacturers.manufacturer_id
WHERE orders.status = 'delivered'
GROUP BY mi, nam
ORDER BY oqty, nam;

