SELECT
    users.user_id,
    users.display_name,
    carts.cart_id,          -- NULL when the user’s cart is not open
    carts.status,
    orders.order_id,
    orders.status,
    orders.total_cents
FROM users
LEFT JOIN carts
    ON users.user_id = carts.user_id
INNER JOIN orders
    ON users.user_id = orders.user_id
WHERE users.status = 'active'
  AND carts.status = 'open'
ORDER BY users.user_id, orders.order_id;
