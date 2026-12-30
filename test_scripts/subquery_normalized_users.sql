select name, age, birthday from users where age in ( select age from users where name='Tim' ) ORDER BY age, birthday ASC
