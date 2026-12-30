SELECT cart_items.cart_item_id,
       products.product_id,
       cart_items.qty * cart_items.unit_price_cents,
       products.price_cents + 100
FROM cart_items
INNER JOIN products ON cart_items.product_id = products.product_id
WHERE cart_items.cart_id = 12
ORDER BY cart_items.cart_item_id ASC;
