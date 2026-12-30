

SELECT COUNT(*) FROM USERS WHERE name='Tim';

SELECT name, age, birthday FROM users ORDER BY name, age, birthday;

UPDATE users SET birthday = 'HELLO WORLD' WHERE name <> 'Tim' AND age < 3000;

SELECT name, age, birthday FROM users ORDER BY name, age, birthday;

SELECT COUNT(*) from users WHERE age < 3000;

UPDATE users SET birthday = 'HELLO WORLD' WHERE name <> 'Tim' AND age < 3000;

SELECT name, age, birthday FROM users ORDER BY name, age, birthday;

UPDATE users SET birthday = 'Goodbye World' WHERE name <> 'Tim' AND name NOT LIKE 'Jim%' AND age > 2000;

SELECT name, age, birthday FROM users ORDER BY name, age, birthday;

SELECT COUNT(*) from users WHERE age < 3000;

UPDATE users SET name='Tim';

SELECT COUNT(*) FROM users WHERE name <> 'Tim';
SELECT COUNT(*) FROM users WHERE name = 'Tim';

