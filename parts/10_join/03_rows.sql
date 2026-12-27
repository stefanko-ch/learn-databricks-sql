-- Part 10, JOIN: how many rows come out
USE sql_playground.velo;

-- the revenue
SELECT
  count(*) AS rows,
  sum(price_chf) AS revenue
FROM rentals;

-- joined with the bikes: one bike per rental
SELECT
  count(*) AS rows,
  sum(r.price_chf) AS revenue
FROM rentals AS r
JOIN bikes AS b
  ON r.bike_id = b.bike_id;

-- and with the prices: two prices per bike type
SELECT
  count(*) AS rows,
  sum(r.price_chf) AS revenue
FROM rentals AS r
JOIN bikes AS b
  ON r.bike_id = b.bike_id
JOIN price_changes AS p
  ON b.bike_type = p.bike_type;

-- rental 1 is there twice
SELECT
  r.rental_id,
  b.bike_type,
  p.valid_from,
  r.price_chf
FROM rentals AS r
JOIN bikes AS b
  ON r.bike_id = b.bike_id
JOIN price_changes AS p
  ON b.bike_type = p.bike_type
WHERE r.rental_id = 1
ORDER BY p.valid_from;

-- is the join column unique?
SELECT
  bike_type,
  count(*) AS rows
FROM price_changes
GROUP BY bike_type
HAVING count(*) > 1
ORDER BY bike_type;

-- the condition that leaves one row per bike type
SELECT
  count(*) AS rows,
  sum(r.price_chf) AS revenue
FROM rentals AS r
JOIN bikes AS b
  ON r.bike_id = b.bike_id
JOIN price_changes AS p
  ON b.bike_type = p.bike_type
  AND p.valid_from = DATE'2026-03-28';
