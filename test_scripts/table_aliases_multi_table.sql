
-- Alias on just one table
SELECT users.user_id, users.display_name, ca.cart_id, ca.status, cart_items.cart_item_id, cart_items.qty, cart_items.product_id
FROM users
INNER JOIN carts ca ON users.user_id = ca.user_id
--LEFT JOIN cart_items ON carts.cart_id = cart_items.cart_id
INNER JOIN cart_items ON cart_items.cart_id = ca.cart_id 
WHERE users.shipping_state = 'MD'
AND users.status = 'active'
AND ca.status = 'open'
ORDER BY users.display_name ASC, cart_items.cart_item_id ASC;



-- Alias on all tables
SELECT u.user_id, u.display_name, ca.cart_id, ca.status, ci.cart_item_id, ci.qty, ci.product_id
FROM users u
INNER JOIN carts ca ON u.user_id = ca.user_id
--LEFT JOIN cart_items ON carts.cart_id = cart_items.cart_id
INNER JOIN cart_items ci ON ci.cart_id = ca.cart_id 
WHERE u.shipping_state = 'MD'
AND u.status = 'active'
AND ca.status = 'open'
ORDER BY u.display_name ASC, ci.cart_item_id ASC;
