SELECT
    users.user_id,
    users.display_name,
    carts.cart_id,          -- will be NULL for non-open carts
    carts.status,
    orders.order_id,
    orders.status
FROM users
LEFT JOIN carts
    ON users.user_id = carts.user_id
   AND carts.status = 'open'          -- filter inside the ON so non-matches stay NULL
INNER JOIN orders
    ON users.user_id = orders.user_id
WHERE users.status = 'active'
ORDER BY users.user_id, orders.order_id;
