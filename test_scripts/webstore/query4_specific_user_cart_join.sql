SELECT carts.cart_id, carts.status, cart_items.cart_item_id, cart_items.product_id, cart_items.qty, cart_items.unit_price_cents,
       cart_items.qty * cart_items.unit_price_cents, products.name
FROM carts
INNER JOIN cart_items ON carts.cart_id = cart_items.cart_id
INNER JOIN products ON cart_items.product_id = products.product_id
WHERE carts.user_id = 12
ORDER BY products.name ASC;

