USE sql_playground.velo;

-- group by an expression
SELECT
  cast(started_at AS DATE) AS day,
  count(*) AS rentals
FROM rentals
GROUP BY cast(started_at AS DATE)
ORDER BY day;

-- by its alias
SELECT
  cast(started_at AS DATE) AS day,
  count(*) AS rentals
FROM rentals
GROUP BY day
ORDER BY day;

-- the alias has the name of a column: the column wins
SELECT
  lower(city) AS city,
  count(*) AS customers
FROM customers
GROUP BY city
ORDER BY
  city,
  customers;

-- the expression says what is meant
SELECT
  lower(city) AS city,
  count(*) AS customers
FROM customers
GROUP BY lower(city)
ORDER BY
  customers DESC,
  lower(city);

-- by position
SELECT
  bike_type,
  count(*) AS bikes
FROM bikes
GROUP BY 1
ORDER BY bike_type;

-- a position that doesn't exist
-- @expect-error
SELECT
  bike_type,
  count(*) AS bikes
FROM bikes
GROUP BY 3;

-- a position that is an aggregate
-- @expect-error
SELECT
  bike_type,
  count(*) AS bikes
FROM bikes
GROUP BY 2;

-- an aggregate in GROUP BY
-- @expect-error
SELECT count(*) AS bikes
FROM bikes
GROUP BY count(*);

-- a CASE as a group
SELECT
  CASE
    WHEN distance_km < 5 THEN 'short'
    WHEN distance_km < 10 THEN 'medium'
    WHEN distance_km >= 10 THEN 'long'
  END AS ride,
  count(*) AS rentals,
  round(avg(price_chf), 2) AS avg_price
FROM rentals
GROUP BY ride
ORDER BY rentals DESC;
