SELECT name, age FROM users ORDER BY name, age, birthday LIMIT 500;

UPDATE users SET age = age + 777;

SELECT name, age FROM users ORDER BY name, age, birthday LIMIT 500;

-- OK WTF SQLITE3 WILL ACTUALLY INSERT FLOAT VALUES INTO MY INTEGER FIELD? TF ARE YOU DOING SQLITE3? 
--   for that reason, the expected output needs to be generated with literally any other DB that respects your types.
UPDATE users SET age = age * 2.5;

SELECT name, age FROM users ORDER BY name, age, birthday LIMIT 500;

UPDATE users SET age = 0 WHERE name='Tim';

UPDATE users SET age = age - 1 WHERE name='Tim';

SELECT name, age FROM users WHERE name='Tim' LIMIT 500;

