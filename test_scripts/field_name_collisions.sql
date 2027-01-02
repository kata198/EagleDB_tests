-- Uses normalized users db

-- echo Order by age column;

SELECT name, age, birthday, AVG(age) FROM users GROUP BY name, birthday ORDER BY age;


-- echo Order by AVG(age) column;
SELECT name, age, birthday, AVG(age) FROM users GROUP BY name, birthday ORDER BY AVG(age);

-- echo Order by age column, reverse order;

SELECT name, AVG(age), birthday, age FROM users GROUP BY name, birthday ORDER BY age;

-- echo Order by AVG(age) column, reverse order;
SELECT name, AVG(age), birthday, age FROM users GROUP BY name, birthday ORDER BY AVG(age);

-- echo Order by AVG(age) using alias age, no aggregate. Should sort by AVG.;

SELECT name, age, birthday, AVG(age) as age FROM users GROUP BY name, birthday ORDER BY age;

-- echo;
-- echo ORDER BY 'name as age' overruling both the age field and the aggregate. Should be sorted by name.;

SELECT name as age, age, birthday, AVG(age) FROM users GROUP BY name, birthday ORDER BY age;

-- echo;
-- echo All the aggregates, pick the last one (count);
SELECT name, MIN(age), MAX(age), SUM(age), AVG(age), COUNT(age) FROM users GROUP BY name ORDER BY COUNT(age);

-- echo;
-- echo All the aggregates, pick the middle one (sum);
SELECT name, MIN(age), MAX(age), SUM(age), AVG(age), COUNT(age) FROM users GROUP BY name ORDER BY SUM(age);


-- Because alias always wins, this should order on the MAX of SUM(age). TODO: Uncomment when we have ghost aggregates
--SELECT name, SUM(age) AS age, MAX(age) FROM users GROUP BY name ORDER BY MAX(age);


-- Ensure that fully qualifying the field will skip the alias. TODO: Need to think about how to implement this
--echo Ensure that fully qualifying field name users.age skips the alias on users.name. Should be sorted by numeric age, not the aliased name.;
--SELECT name AS age, age FROM users GROUP BY name ORDER BY users.age;

-- echo Order by a ghost field named "age";
SELECT name, id_job FROM users WHERE age > 20000 AND age < 20300 ORDER BY age;

--
-- echo order by an unnamed special field -  count(*);
SELECT name, COUNT(*), MIN(age) FROM users GROUP BY name ORDER BY COUNT(*);


-- echo No result expected, contains a filter discarding all rows.;
SELECT name, sum(age) FROM users WHERE age < 0 ORDER BY sum(age);


-- Test on a join, back to self. Sort by right side.
-- echo Test on a join back to self, sort by right side.;
SELECT a.name, MAX(a.age), MAX(b.age) FROM users a INNER JOIN users b ON a.id_job = b.id_job WHERE a.age < 500 AND b.age > 98000 GROUP BY a.name ORDER BY MAX(b.age);

-- Test on a join, back to self. Sort by left side.
-- echo Test on a join back to self, sort by left side.;
SELECT a.name, MAX(a.age), MAX(b.age) FROM users a INNER JOIN users b ON a.id_job = b.id_job WHERE a.age < 500 AND b.age > 98000 GROUP BY a.name ORDER BY MAX(a.age);

