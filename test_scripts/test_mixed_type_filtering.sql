delete from users;

INSERT INTO users (name, age, birthday)  VALUES ( 'Tim', 100, '01/02/03');
INSERT INTO users (name, age, birthday)  VALUES ( 'Jim', 200, '05/01/16');
INSERT INTO users (name, age, birthday)  VALUES ( 'Bim', 300, '08/08/14');
INSERT INTO users (name, age, birthday)  VALUES ( 'Slim', 400, '09/12/11');

--echo Just Tim;
SELECT name, age, birthday FROM users WHERE age < 101 ORDER BY name;
--echo just tim;
SELECT name, age, birthday FROM users WHERE age < 101.5 ORDER BY name;
--echo nobody;
SELECT name, age, birthday FROM users WHERE age < -101.5 ORDER BY name;
--echo everybody;
SELECT name, age, birthday FROM users WHERE age > -101.5 ORDER BY name;

--echo The questionable one, should this include Jim? We will perform calculation as double, and truncate afterwards, so result should NOT include Jim.;
SELECT name, age, birthday FROM users WHERE age >= 200.5 ORDER BY name;
