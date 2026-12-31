SELECT id, name, age, birthday FROM users ORDER BY id DESC LIMIT 100;

SELECT id, name, age, birthday FROM users ORDER BY id DESC LIMIT 100;

SELECT id, name, age, birthday FROM users ORDER BY id DESC LIMIT 100 OFFSET 50;

SELECT id, name, age, birthday FROM users ORDER BY id ASC LIMIT 100 OFFSET 50;

SELECT id, name, age, birthday FROM users ORDER BY id DESC LIMIT 100 OFFSET 50000; -- only 14K users, no results

-- NOTE: sqlite3 and postgres cannot perform these queries, but we can!: 

SELECT id, name, age, birthday FROM users ORDER BY id ASC OFFSET 200;

SELECT id, name, age, birthday FROM users ORDER BY id ASC OFFSET 50000;
SELECT id, name, age, birthday FROM users ORDER BY id ASC OFFSET 0;
