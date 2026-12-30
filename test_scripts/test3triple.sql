SELECT users.user_id, users.display_name, carts.cart_id, carts.status, cart_items.cart_item_id, cart_items.qty, cart_items.product_id
FROM users
LEFT JOIN carts ON users.user_id = carts.user_id
LEFT JOIN cart_items ON carts.cart_id = cart_items.cart_id AND carts.status = 'open'
LEFT JOIN products ON products.product_id = cart_items.product_id
WHERE users.shipping_state = 'MD'
AND users.status = 'active'
--AND carts.status = 'open'
ORDER BY users.display_name ASC, cart_items.cart_item_id ASC;
