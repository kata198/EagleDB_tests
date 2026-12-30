

SELECT COUNT(*) FROM USERS WHERE name='Tim';

DELETE FROM users WHERE name='Tim' and age > 5000;

SELECT name, age, birthday FROM users WHERE name='Tim' order by name, age, birthday;

INSERT INTO users ( name, age, birthday) VALUES ( 'Tim', 5023, '12/23/45 NEW');
SELECT COUNT(*) FROM USERS WHERE name='Tim';
INSERT INTO users ( name, age, birthday) VALUES ( 'Tim', 23, '12/23/47 NEW');

SELECT COUNT(*) FROM USERS WHERE name='Tim';
DELETE FROM users WHERE name='Tim' and age > 5000;

SELECT name, age, birthday FROM users ORDER BY name, age, birthday;

DELETE FROM users WHERE name <> 'Tim';

SELECT name, age FROM users ORDER BY birthday, age, name;

DELETE FROM users;

SELECT count(*) from users;

