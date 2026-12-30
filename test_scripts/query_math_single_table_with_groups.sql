SELECT cart_items.cart_id,
       SUM(cart_items.qty * cart_items.unit_price_cents),
       SUM(cart_items.qty + 2)
FROM cart_items
WHERE cart_items.cart_id IN (3, 4, 12)
GROUP BY cart_items.cart_id
ORDER BY cart_items.cart_id ASC;
