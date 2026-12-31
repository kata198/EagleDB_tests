SELECT id, name, age, birthday FROM users ORDER BY id DESC LIMIT 100;

SELECT id, name, age, birthday FROM users ORDER BY id DESC LIMIT 100;

SELECT id, name, age, birthday FROM users ORDER BY id DESC LIMIT 100 OFFSET 50;

SELECT id, name, age, birthday FROM users ORDER BY id ASC LIMIT 100 OFFSET 50;

SELECT id, name, age, birthday FROM users ORDER BY id DESC LIMIT 100 OFFSET 50000; -- only 14K users, no results

SELECT id, name, age, birthday FROM users WHERE name='Tim' ORDER BY id DESC LIMIT 100;
SELECT id, name, age, birthday FROM users WHERE name='Tim' ORDER BY id DESC LIMIT 100 OFFSET 50;


-- test sortless.. this may be complicated for consistant test results. If this starts failing, find another way.
select name from users limit 5;
select name from users limit 5 offset 5;
select name from users limit 100 offset 14;

-- NOTE: sqlite3 and postgres cannot perform these queries, but we can!: 

-- another unsorted result, this one is bare offset no filter no sort
select name from users offset 13000;

SELECT id, name, age, birthday FROM users ORDER BY id ASC OFFSET 200;

SELECT id, name, age, birthday FROM users ORDER BY id ASC OFFSET 50000;
SELECT id, name, age, birthday FROM users ORDER BY id ASC OFFSET 0;
