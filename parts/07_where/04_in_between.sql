USE sql_playground.velo;

-- IN (list): short for a chain of = x OR = y OR = z
SELECT rental_id, payment_method
FROM rentals
WHERE payment_method IN ('twint', 'invoice')
ORDER BY rental_id;

-- NOT IN works... until the list contains NULL
SELECT rental_id, payment_method
FROM rentals
WHERE payment_method NOT IN ('twint', 'invoice')
ORDER BY rental_id;

-- the bomb: NOT IN with a NULL in the list returns nothing
-- NOT IN (a, b, NULL) expands to != a AND != b AND != NULL
-- that last comparison is UNKNOWN, so the whole AND is at most UNKNOWN. No rows.
SELECT count(*) AS n
FROM rentals
WHERE payment_method NOT IN ('twint', 'invoice', NULL);

-- "customers who never paid by card" — a real question of the data
-- NOT IN with a subquery, works here because customer_id is never NULL in rentals
SELECT c.customer_id, c.first_name
FROM customers c
WHERE c.customer_id NOT IN (
  SELECT customer_id FROM rentals WHERE payment_method = 'card'
)
ORDER BY c.customer_id;

-- NOT EXISTS: equivalent in result, NULL-safe by construction, generally preferred
SELECT c.customer_id, c.first_name
FROM customers c
WHERE NOT EXISTS (
  SELECT 1 FROM rentals r
  WHERE r.customer_id = c.customer_id
    AND r.payment_method = 'card'
)
ORDER BY c.customer_id;

-- LEFT JOIN + IS NULL: the anti-join pattern, same answer again
SELECT c.customer_id, c.first_name
FROM customers c
LEFT JOIN rentals r
  ON r.customer_id = c.customer_id
  AND r.payment_method = 'card'
WHERE r.rental_id IS NULL
ORDER BY c.customer_id;

-- BETWEEN is inclusive on both ends: a BETWEEN x AND y is a >= x AND a <= y
SELECT rental_id, distance_km
FROM rentals
WHERE distance_km BETWEEN 5 AND 7
ORDER BY distance_km, rental_id;

-- the classic date range trap: BETWEEN '2026-03-23' AND '2026-03-24' misses the 24th
-- because '2026-03-24' is really '2026-03-24 00:00:00'
SELECT rental_id, started_at
FROM rentals
WHERE started_at BETWEEN DATE '2026-03-23' AND DATE '2026-03-24'
ORDER BY started_at;

-- the fix: half-open interval with >= and <
SELECT rental_id, started_at
FROM rentals
WHERE started_at >= DATE '2026-03-23'
  AND started_at <  DATE '2026-03-25'
ORDER BY started_at;

-- NOT BETWEEN
SELECT rental_id, distance_km
FROM rentals
WHERE distance_km NOT BETWEEN 5 AND 7
ORDER BY distance_km, rental_id;
