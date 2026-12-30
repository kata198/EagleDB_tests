select AVG(age) FROM users;

INSERT INTO Users (name, age) VALUES ( 'Jimbob', ( SELECT AVG(age) FROM users ) );

SELECT name, age FROM users WHERE name='Jimbob';
