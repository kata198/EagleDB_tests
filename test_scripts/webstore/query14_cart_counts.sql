SELECT carts.status, count(*)
FROM carts
GROUP BY carts.status
ORDER BY carts.status ASC;

