-- webstore_queries.sql
-- Journey and measurement queries for the webstore fixture.
-- Dialect notes:
--   INNER JOIN and LEFT JOIN only (no comma-join).
--   No table aliases; every column is table.column.
--   No AS aliases.
--   Composite use is automatic if each field is indexed.
--   ADD INDEX ON table field bytes|numeric.
--   Subqueries only where the WHERE parser accepts them.
--   No INSERT...VALUES with a nested SELECT.
--   No IN/NOT IN yet.
--   Re-running ADD INDEX on an existing index is fine (warning only).
--   Same-table join only via subquery until aliases exist.
--   One aggregate of a field can be referenced later by that field name.
--   If a field appears twice, later refs bind to the first appearance.

--echo;
--echo Query 0) Sanity checks, counts
--echo;

SELECT COUNT(*) FROM manufacturers;
SELECT COUNT(*) FROM categories;
SELECT COUNT(*) FROM users;
SELECT COUNT(*) FROM products;
SELECT COUNT(*) FROM carts;
SELECT COUNT(*) FROM cart_items;
SELECT COUNT(*) FROM orders;
SELECT COUNT(*) FROM order_items;


-- ECHO;
-- ECHO QUERY 1) Catalog search: active in-stock tools, multi-field sort;
-- ECHO;


-- 1) Catalog search: active in-stock tools, multi-field sort
SELECT product_id, sku, name, manufacturer_id, category_id, price_cents, stock_qty
FROM products
WHERE is_active = 1 AND stock_qty > 0 AND category_id = 2
ORDER BY price_cents ASC, name ASC
LIMIT 50;

-- ECHO;
-- ECHO QUERY 2) Same search, name-leading sort (string compare path);
-- ECHO;

-- 2) Same search, name-leading sort (string compare path)
SELECT product_id, name, price_cents, stock_qty
FROM products
WHERE is_active = 1 AND category_id = 14
ORDER BY name ASC, price_cents ASC
LIMIT 50;

-- ECHO;
-- ECHO QUERY 3) Manufacturer catalog page;
-- ECHO;

-- 3) Manufacturer catalog page
SELECT products.product_id, products.name, products.price_cents, products.stock_qty, manufacturers.name
FROM products
INNER JOIN manufacturers ON products.manufacturer_id = manufacturers.manufacturer_id
WHERE manufacturers.manufacturer_id = 1
AND products.is_active = 1
ORDER BY products.category_id ASC, products.price_cents DESC, products.name ASC;

-- ECHO;
-- ECHO QUERY 4) User 12 current cart;
-- ECHO;
-- 4) User 12 current cart
SELECT carts.cart_id, carts.status, cart_items.cart_item_id, cart_items.product_id, cart_items.qty, cart_items.unit_price_cents,
       cart_items.qty * cart_items.unit_price_cents, products.name
FROM carts
INNER JOIN cart_items ON carts.cart_id = cart_items.cart_id
INNER JOIN products ON cart_items.product_id = products.product_id
WHERE carts.user_id = 12
ORDER BY products.name ASC;

-- ECHO;
-- ECHO QUERY 5) Cart subtotal for checkout preview;
-- ECHO;

-- 5) Cart subtotal for checkout preview
SELECT cart_items.cart_id, SUM(cart_items.qty * cart_items.unit_price_cents), SUM(cart_items.qty)
FROM cart_items
WHERE cart_items.cart_id = 12
GROUP BY cart_items.cart_id;

-- ECHO;
-- ECHO QUERY  6) Transformation: add a line to an open cart (user 3 / cart 3);
-- ECHO;

-- 6) Transformation: add a line to an open cart (user 3 / cart 3)
INSERT INTO cart_items (cart_item_id, cart_id, product_id, qty, unit_price_cents)
VALUES (90001, 3, 25, 2, 0);

SELECT cart_item_id, unit_price_cents FROM cart_items WHERE cart_item_id=90001;
UPDATE cart_items SET unit_price_cents = 2499 WHERE cart_item_id = 90001;
SELECT cart_item_id, unit_price_cents FROM cart_items WHERE cart_item_id=90001;

-- ECHO;
-- ECHO QUERY  7) Transformation: change qty then remove a line;
-- ECHO;

-- 7) Transformation: change qty then remove a line
SELECT qty FROM cart_items WHERE cart_item_id = 90001;
UPDATE cart_items SET qty = 3 WHERE cart_item_id = 90001;
SELECT qty FROM cart_items WHERE cart_item_id = 90001;
DELETE FROM cart_items WHERE cart_item_id = 90001;
SELECT qty FROM cart_items WHERE cart_item_id = 90001;


-- ECHO;
-- ECHO QUERY  8) Checkout for user 4: freeze cart -> order 9001;
-- ECHO;

-- 8) Checkout for user 4: freeze cart -> order 9001
-- Read the live cart first. Copy those rows with explicit INSERT VALUES
-- in the test harness; nested SELECT in VALUES is not parsed yet.
SELECT cart_items.cart_item_id, cart_items.product_id, cart_items.qty, cart_items.unit_price_cents,
       cart_items.qty * cart_items.unit_price_cents
FROM cart_items
WHERE cart_items.cart_id = 4
ORDER BY cart_items.cart_item_id ASC;

INSERT INTO orders (order_id, user_id, cart_id, status, placed_at, subtotal_cents, shipping_cents, total_cents)
VALUES (9001, 4, 4, 'pending', '2026-09-13T15:00:00', 0, 599, 599);

SELECT status FROM carts WHERE cart_id = 4;

UPDATE carts SET status = 'converted', updated_at = '2026-09-13T15:00:00' WHERE cart_id = 4;
UPDATE orders SET status = 'paid' WHERE order_id = 9001;

SELECT status FROM carts WHERE cart_id = 4;

-- ECHO;
-- ECHO QUERY  9) Fulfillment state walk;
-- ECHO;

-- 9) Fulfillment state walk
SELECT status FROM orders WHERE order_id = 9001;
UPDATE orders SET status = 'packed' WHERE order_id = 9001;
UPDATE orders SET status = 'shipped' WHERE order_id = 9001;
SELECT status FROM orders WHERE order_id = 9001;
UPDATE orders SET status = 'delivered' WHERE order_id = 9001;
SELECT status FROM orders WHERE order_id = 9001;

-- ECHO;
-- ECHO QUERY  10) Inventory decrement for one SKU after a sale;
-- ECHO;

-- 10) Inventory decrement for one SKU after a sale

SELECT product_id, stock_qty FROM products WHERE product_id = 25;
UPDATE products SET stock_qty = stock_qty - 1 WHERE product_id = 25 AND stock_qty > 0;
SELECT product_id, stock_qty FROM products WHERE product_id = 25;

-- ECHO;
-- ECHO QUERY  11) Order history for a user, newest first;
-- ECHO;

-- 11) Order history for a user, newest first
SELECT order_id, status, placed_at, total_cents
FROM orders
WHERE user_id = 4
ORDER BY placed_at DESC, order_id DESC;

-- ECHO;
-- ECHO QUERY  12) Sales by manufacturer (GROUP BY + multi-field ORDER BY);
-- ECHO;

-- 12) Sales by manufacturer (GROUP BY + multi-field ORDER BY)
SELECT manufacturers.manufacturer_id, manufacturers.name, SUM(order_items.qty)
FROM order_items
INNER JOIN orders ON order_items.order_id = orders.order_id
INNER JOIN products ON order_items.product_id = products.product_id
INNER JOIN manufacturers ON products.manufacturer_id = manufacturers.manufacturer_id
WHERE orders.status = 'delivered'
GROUP BY manufacturers.manufacturer_id, manufacturers.name
ORDER BY manufacturers.manufacturer_id DESC, manufacturers.name ASC;

-- ECHO;
-- ECHO QUERY  12b) Same grain, revenue only so unit_price_cents binds to one aggregate;
-- ECHO;

-- 12b) Same grain, revenue only so unit_price_cents binds to one aggregate
SELECT manufacturers.manufacturer_id, manufacturers.name, SUM(order_items.qty * order_items.unit_price_cents)
FROM order_items
INNER JOIN orders ON order_items.order_id = orders.order_id
INNER JOIN products ON order_items.product_id = products.product_id
INNER JOIN manufacturers ON products.manufacturer_id = manufacturers.manufacturer_id
WHERE orders.status = 'delivered'
GROUP BY manufacturers.manufacturer_id, manufacturers.name
ORDER BY manufacturers.manufacturer_id DESC, manufacturers.name ASC;

-- ECHO;
-- ECHO QUERY  13) Sales by category and manufacturer, units only;
-- ECHO;

-- 13) Sales by category and manufacturer, units only
SELECT products.category_id, products.manufacturer_id, SUM(order_items.qty)
FROM order_items
INNER JOIN orders ON order_items.order_id = orders.order_id
INNER JOIN products ON order_items.product_id = products.product_id
WHERE orders.status = 'delivered'
GROUP BY products.category_id, products.manufacturer_id
ORDER BY products.category_id ASC, products.manufacturer_id DESC;

-- ECHO;
-- ECHO QUERY  14) Open vs abandoned vs converted cart counts;
-- ECHO;

-- 14) Open vs abandoned vs converted cart counts
SELECT carts.status, count(*)
FROM carts
GROUP BY carts.status
ORDER BY carts.status ASC;

-- ECHO;
-- ECHO QUERY  15) Order pipeline snapshot;
-- ECHO;

-- 15) Order pipeline snapshot
SELECT orders.status, SUM(orders.total_cents)
FROM orders
GROUP BY orders.status
ORDER BY orders.status ASC;

-- ECHO;
-- ECHO QUERY  16) Out of stock / inactive catalog holes;
-- ECHO;

-- 16) Out of stock / inactive catalog holes
SELECT product_id, sku, name, stock_qty, is_active
FROM products
WHERE stock_qty = 0 OR is_active = 0
ORDER BY is_active ASC, stock_qty ASC, name ASC;

-- ECHO;
-- ECHO QUERY  17) Users in MD with an open cart that has lines;
-- ECHO;

-- 17) Users in MD with an open cart that has lines
SELECT users.user_id, users.display_name, users.shipping_city, carts.cart_id, SUM(cart_items.qty)
FROM users
INNER JOIN carts ON users.user_id = carts.user_id
INNER JOIN cart_items ON carts.cart_id = cart_items.cart_id
WHERE users.shipping_state = 'MD'
AND users.status = 'active'
AND carts.status = 'open'
GROUP BY users.user_id, users.display_name, users.shipping_city, carts.cart_id
ORDER BY users.user_id DESC, users.display_name ASC;

-- ECHO;
-- ECHO QUERY  17b) Same population including empty open carts (LEFT JOIN);
-- ECHO;

-- 17b) Same population including empty open carts (LEFT JOIN)
SELECT users.user_id, users.display_name, carts.cart_id, carts.status, cart_items.cart_item_id, cart_items.qty
FROM users
INNER JOIN carts ON users.user_id = carts.user_id
LEFT JOIN cart_items ON carts.cart_id = cart_items.cart_id
WHERE users.shipping_state = 'MD'
AND users.status = 'active'
AND carts.status = 'open'
ORDER BY users.display_name ASC, cart_items.cart_item_id ASC;

-- ECHO;
-- ECHO QUERY  18) Price band sort used as a storefront page;
-- ECHO;

-- 18) Price band sort used as a storefront page
SELECT product_id, name, price_cents, category_id
FROM products
WHERE is_active = 1 AND price_cents >= 2000 AND price_cents < 8000 AND stock_qty > 0
ORDER BY category_id ASC, price_cents ASC, name ASC
LIMIT 100;

-- ECHO;
-- ECHO QUERY  19) Top line items across paid-or-later orders;
-- ECHO;

-- 19) Top line items across paid-or-later orders
SELECT products.product_id, products.name, SUM(order_items.qty)
FROM order_items
INNER JOIN orders ON order_items.order_id = orders.order_id
INNER JOIN products ON order_items.product_id = products.product_id
WHERE orders.status <> 'cancelled'
AND orders.status <> 'pending'
GROUP BY products.product_id, products.name
ORDER BY products.product_id DESC, products.name ASC
LIMIT 25;

-- ECHO;
-- ECHO QUERY  20) Orders with their originating cart status;
-- ECHO;

-- 20) Orders with their originating cart status
SELECT orders.order_id, orders.status, orders.total_cents, carts.cart_id, carts.status
FROM orders
INNER JOIN carts ON orders.cart_id = carts.cart_id
WHERE orders.user_id = 4
ORDER BY orders.placed_at DESC, orders.order_id DESC;

-- ECHO;
-- ECHO QUERY  21) Products with category name;
-- ECHO;

-- 21) Products with category name
SELECT products.product_id, products.name, products.category_id, categories.name
FROM products
INNER JOIN categories ON products.category_id = categories.category_id
WHERE products.is_active = 1
ORDER BY categories.name ASC, products.name ASC
LIMIT 50;

-- ECHO;
-- ECHO QUERY  21b) Child categories of Electronics via WHERE subquery;
-- ECHO;

-- 21b) Child categories of Electronics via WHERE subquery
-- Same-table join without aliases. Does not attach parent name to the row.
SELECT categories.category_id, categories.name, categories.parent_id
FROM categories
WHERE categories.parent_id = (
    SELECT categories.category_id FROM categories WHERE categories.name = 'Electronics'
);

-- ECHO;
-- ECHO QUERY  21c) Active audio products using that same parent lookup;
-- ECHO;

-- 21c) Active audio products using that same parent lookup
SELECT products.product_id, products.name, products.category_id, products.price_cents
FROM products
WHERE products.is_active = 1
AND products.category_id = (
    SELECT categories.category_id FROM categories WHERE categories.name = 'Audio'
)
ORDER BY products.price_cents ASC, products.name ASC;

-- ECHO;
-- ECHO QUERY  22) Sanity counts after load;
-- ECHO;

-- 22) Sanity counts after load
SELECT COUNT(*) FROM manufacturers;
SELECT COUNT(*) FROM categories;
SELECT COUNT(*) FROM users;
SELECT COUNT(*) FROM products;
SELECT COUNT(*) FROM carts;
SELECT COUNT(*) FROM cart_items;
SELECT COUNT(*) FROM orders;
SELECT COUNT(*) FROM order_items;

