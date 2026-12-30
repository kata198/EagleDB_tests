SELECT users.user_id, 'cheese', carts.cart_id, cart_items.cart_item_id, cart_items.qty, cart_items.product_id, 777
FROM users
INNER JOIN carts ON users.user_id = carts.user_id
--LEFT JOIN cart_items ON carts.cart_id = cart_items.cart_id
INNER JOIN cart_items ON cart_items.cart_id = carts.cart_id 
WHERE users.shipping_state = 'MD'
AND users.status = 'active'
AND carts.status = 'open'
ORDER BY users.user_id ASC, cart_items.cart_item_id ASC;
