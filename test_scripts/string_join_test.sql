-- Output generated on Eagle because different precision in floating point output, but values otherwise match

CREATE TABLE categories (
    category_name bytes,
    description bytes
);

CREATE TABLE products (
    product_id INTEGER,
    product_name bytes,
    category_name bytes,
    price float
);

ADD INDEX ON products category_name bytes;
ADD INDEX ON categories category_name bytes;

INSERT INTO categories (category_name, description) VALUES
('Electronics', 'Gadgets, devices, and consumer electronics'),
('Books', 'Printed books, ebooks, and reference materials'),
('Clothing', 'Apparel, shoes, and fashion accessories'),
('Home & Garden', 'Household goods, furniture, and outdoor living'),
('Toys', 'Toys, games, and children''s entertainment'),
('Sports', 'Sports equipment, apparel, and outdoor gear'),
('Food', 'Groceries, snacks, and beverages'),
('Health', 'Health, wellness, and personal care products'),
('Automotive', 'Car parts, accessories, and maintenance items'),
('Office', 'Office supplies, furniture, and business tools');

INSERT INTO products (product_id, product_name, category_name, price) VALUES
(1, 'Laptop Pro 16-inch', 'Electronics', 1299.99),
(2, 'Wireless Ergonomic Mouse', 'Electronics', 29.99),
(3, '4K Smart TV 55-inch', 'Electronics', 599.00),
(4, 'Python Programming Guide 2nd Ed', 'Books', 49.95),
(5, 'Advanced SQL Techniques', 'Books', 39.99),
(6, 'Mystery Thriller Novel', 'Books', 15.00),
(7, 'Cotton Crew-Neck T-Shirt', 'Clothing', 19.99),
(8, 'Slim-Fit Denim Jeans', 'Clothing', 59.99),
(9, 'Winter Wool Jacket', 'Clothing', 129.50),
(10, 'Heavy-Duty Garden Hose 50ft', 'Home & Garden', 24.50),
(11, 'Patio Lounge Chair', 'Home & Garden', 89.00),
(12, 'LED Solar Pathway Lights', 'Home & Garden', 34.99),
(13, 'Action Figure Collectible', 'Toys', 14.99),
(14, 'Strategy Board Game', 'Toys', 34.99),
(15, 'Building Block Set 500pcs', 'Toys', 27.50),
(16, 'Official Size Basketball', 'Sports', 25.00),
(17, 'Lightweight Running Shoes', 'Sports', 79.99),
(18, 'Yoga Mat Non-Slip', 'Sports', 22.00),
(19, 'Organic Granny Smith Apples 2lb', 'Food', 5.99),
(20, 'Dark Chocolate Bar 85%', 'Food', 3.50),
(21, 'Multivitamin Supplement', 'Health', 18.99),
(22, 'Wireless Blood Pressure Monitor', 'Health', 45.00),
(23, 'Synthetic Motor Oil 5W-30', 'Automotive', 32.99),
(24, 'All-Season Floor Mats', 'Automotive', 49.99),
(25, 'Ergonomic Office Chair', 'Office', 199.00),
(26, 'Wireless Keyboard and Mouse Combo', 'Office', 39.99),
(27, 'Laser Printer Ink Cartridges', 'Office', 54.50),
(28, 'Noise-Cancelling Headphones', 'Electronics', 149.99),
(29, 'Classic Literature Collection', 'Books', 75.00),
(30, 'Casual Sneakers', 'Clothing', 64.99);

SELECT
    products.product_id,
    products.product_name,
    products.price,
    categories.category_name,
    categories.description
FROM products
INNER JOIN categories
    ON products.category_name = categories.category_name
ORDER BY categories.category_name, products.product_name;
