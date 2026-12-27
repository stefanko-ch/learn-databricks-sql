USE sql_playground.velo;

-- any expression that returns boolean goes in WHERE
-- CASE expression:
SELECT rental_id, distance_km, price_chf
FROM rentals
WHERE CASE
        WHEN distance_km < 5 THEN price_chf < 3
        WHEN distance_km < 10 THEN price_chf < 6
        ELSE price_chf < 10
      END
ORDER BY rental_id;

-- functions on columns work, but can cost performance
-- date_trunc() on every row means the engine can't use statistics or clustering
-- on started_at as neatly as it could with a range
SELECT count(*) AS n
FROM rentals
WHERE date_trunc('day', started_at) = DATE '2026-03-23';

-- the rewrite: express it as a range on the raw column
SELECT count(*) AS n
FROM rentals
WHERE started_at >= DATE '2026-03-23'
  AND started_at <  DATE '2026-03-24';

-- same idea for year(), month(): rewrite as a range so Liquid Clustering and
-- partition pruning can help
SELECT count(*) AS n
FROM rentals
WHERE year(started_at) = 2026;

SELECT count(*) AS n
FROM rentals
WHERE started_at >= TIMESTAMP '2026-01-01 00:00:00'
  AND started_at <  TIMESTAMP '2027-01-01 00:00:00';

-- functions on constants are free: the engine evaluates them once
SELECT count(*) AS n
FROM rentals
WHERE started_at >= current_date() - INTERVAL 365 DAYS;

-- subquery as a boolean: EXISTS
-- customers who have at least one rental
SELECT c.customer_id, c.first_name, c.last_name
FROM customers c
WHERE EXISTS (
  SELECT 1 FROM rentals r WHERE r.customer_id = c.customer_id
)
ORDER BY c.customer_id;

-- customers who never rented
SELECT c.customer_id, c.first_name, c.last_name
FROM customers c
WHERE NOT EXISTS (
  SELECT 1 FROM rentals r WHERE r.customer_id = c.customer_id
)
ORDER BY c.customer_id;

-- IN with a subquery: works, and is NULL-safe only when used with IN, not NOT IN
SELECT c.customer_id
FROM customers c
WHERE c.customer_id IN (SELECT customer_id FROM rentals)
ORDER BY c.customer_id;
