-- Part 13, rules: columns, types, order, parentheses
USE sql_playground.velo;

-- columns go by position
SELECT
  first_name,
  last_name
FROM customers
WHERE customer_id = 1
UNION ALL
SELECT
  last_name,
  first_name
FROM customers
WHERE customer_id = 2
ORDER BY first_name;

-- a different number of columns
-- @expect-error
SELECT
  station_id,
  name
FROM stations
UNION ALL
SELECT bike_id
FROM bikes;

-- types that don't go together
-- @expect-error
SELECT opened_on
FROM stations
UNION ALL
SELECT capacity
FROM stations;

-- a number and a string
-- @expect-error
SELECT station_id
FROM stations
UNION ALL
SELECT name
FROM stations;

-- ORDER BY in the middle
-- @expect-error
SELECT station_id
FROM stations
ORDER BY station_id
UNION ALL
SELECT bike_id
FROM bikes;

-- the shortest and the longest trip
(
  SELECT
    rental_id,
    distance_km
  FROM rentals
  WHERE distance_km IS NOT NULL
  ORDER BY distance_km
  LIMIT 1
)
UNION ALL
(
  SELECT
    rental_id,
    distance_km
  FROM rentals
  ORDER BY distance_km DESC
  LIMIT 1
)
ORDER BY distance_km;

-- INTERSECT comes first
SELECT r.customer_id
FROM rentals AS r
JOIN bikes AS b
  ON r.bike_id = b.bike_id
WHERE b.bike_type = 'cargo'
UNION
SELECT r.customer_id
FROM rentals AS r
JOIN bikes AS b
  ON r.bike_id = b.bike_id
WHERE b.bike_type = 'e-bike'
INTERSECT
SELECT customer_id
FROM rentals
WHERE payment_method = 'invoice'
ORDER BY customer_id;

-- with parentheses
(
  SELECT r.customer_id
  FROM rentals AS r
  JOIN bikes AS b
    ON r.bike_id = b.bike_id
  WHERE b.bike_type = 'cargo'
  UNION
  SELECT r.customer_id
  FROM rentals AS r
  JOIN bikes AS b
    ON r.bike_id = b.bike_id
  WHERE b.bike_type = 'e-bike'
)
INTERSECT
SELECT customer_id
FROM rentals
WHERE payment_method = 'invoice'
ORDER BY customer_id;
