SELECT cart_items.cart_item_id,
       cart_items.qty,
       cart_items.unit_price_cents,
       cart_items.qty * cart_items.unit_price_cents + 500
FROM cart_items
WHERE cart_items.cart_id = 12
ORDER BY cart_items.cart_item_id ASC;
