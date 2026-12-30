SELECT products.manufacturer_id,
       SUM(cart_items.qty * cart_items.unit_price_cents),
       SUM(cart_items.qty)
FROM cart_items
INNER JOIN products ON cart_items.product_id = products.product_id
WHERE cart_items.cart_id IN (3, 4, 12)
GROUP BY products.manufacturer_id
ORDER BY products.manufacturer_id ASC;
