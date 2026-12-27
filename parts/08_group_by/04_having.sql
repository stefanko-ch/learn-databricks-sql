USE sql_playground.velo;

-- an aggregate in WHERE
-- @expect-error
SELECT
  start_station_id,
  count(*) AS rentals
FROM rentals
WHERE count(*) >= 5
GROUP BY start_station_id;

-- HAVING filters groups
SELECT
  start_station_id,
  count(*) AS rentals
FROM rentals
GROUP BY start_station_id
HAVING count(*) >= 5
ORDER BY start_station_id;

-- the alias works too
SELECT
  start_station_id,
  count(*) AS rentals
FROM rentals
GROUP BY start_station_id
HAVING rentals >= 5
ORDER BY start_station_id;

-- an aggregate that is not in the list
SELECT start_station_id
FROM rentals
GROUP BY start_station_id
HAVING max(price_chf) > 15
ORDER BY start_station_id;

-- question 1: the average of the rentals above 5 francs
SELECT
  start_station_id,
  count(*) AS rentals,
  round(avg(price_chf), 2) AS avg_price
FROM rentals
WHERE price_chf > 5
GROUP BY start_station_id
ORDER BY start_station_id;

-- question 2: the stations with an average above 5 francs
SELECT
  start_station_id,
  count(*) AS rentals,
  round(avg(price_chf), 2) AS avg_price
FROM rentals
GROUP BY start_station_id
HAVING avg(price_chf) > 5
ORDER BY start_station_id;

-- both in one query
SELECT
  start_station_id,
  count(*) AS rentals,
  round(avg(price_chf), 2) AS avg_price
FROM rentals
WHERE payment_method = 'card'
GROUP BY start_station_id
HAVING count(*) >= 3
ORDER BY start_station_id;

-- a condition on the grouped column works in both places
SELECT
  start_station_id,
  count(*) AS rentals
FROM rentals
GROUP BY start_station_id
HAVING start_station_id = 1;

SELECT
  start_station_id,
  count(*) AS rentals
FROM rentals
WHERE start_station_id = 1
GROUP BY start_station_id;

-- a column that is neither grouped nor aggregated
-- @expect-error
SELECT
  start_station_id,
  count(*) AS rentals
FROM rentals
GROUP BY start_station_id
HAVING price_chf > 5;

-- without GROUP BY: one group, kept or not
SELECT count(*) AS rentals
FROM rentals
HAVING count(*) > 100;

-- finding duplicates
SELECT
  lower(trim(email)) AS address,
  count(*) AS customers
FROM customers
GROUP BY address
HAVING count(*) > 1;

-- the rows behind the duplicate
SELECT
  customer_id,
  email
FROM customers
WHERE lower(trim(email)) = 'anna.meier@example.com'
ORDER BY customer_id;

-- WHERE or HAVING on the grouped column: both plans filter in the table scan
-- @no-result
EXPLAIN
SELECT
  start_station_id,
  count(*) AS rentals
FROM rentals
GROUP BY start_station_id
HAVING start_station_id = 1;

-- @no-result
EXPLAIN
SELECT
  start_station_id,
  count(*) AS rentals
FROM rentals
WHERE start_station_id = 1
GROUP BY start_station_id;
