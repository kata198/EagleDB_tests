select name, birthday, SUM(age) from users  group by name, birthday order by name, birthday;
