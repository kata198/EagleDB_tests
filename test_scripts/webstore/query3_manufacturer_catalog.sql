SELECT products.product_id, products.name, products.price_cents, products.stock_qty, manufacturers.name
FROM products
INNER JOIN manufacturers ON products.manufacturer_id = manufacturers.manufacturer_id
WHERE manufacturers.manufacturer_id = 1
AND products.is_active = 1
ORDER BY products.category_id ASC, products.price_cents DESC, products.name ASC;

