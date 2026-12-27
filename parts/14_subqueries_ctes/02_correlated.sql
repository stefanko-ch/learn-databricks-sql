-- Part 14, a subquery that looks outside
USE sql_playground.velo;

-- the average price per type
SELECT
  b.bike_type,
  round(avg(r.price_chf), 2) AS average_price
FROM rentals AS r
JOIN bikes AS b
  ON r.bike_id = b.bike_id
GROUP BY b.bike_type
ORDER BY b.bike_type;

-- more expensive than the average of the same type
SELECT
  r.rental_id,
  b.bike_type,
  r.price_chf
FROM rentals AS r
JOIN bikes AS b
  ON r.bike_id = b.bike_id
WHERE r.price_chf > (
  SELECT avg(r2.price_chf)
  FROM rentals AS r2
  JOIN bikes AS b2
    ON r2.bike_id = b2.bike_id
  WHERE b2.bike_type = b.bike_type
)
ORDER BY
  b.bike_type,
  r.rental_id;

-- rentals per customer, everybody is there
SELECT
  c.customer_id,
  c.last_name,
  (SELECT count(*) FROM rentals AS r WHERE r.customer_id = c.customer_id) AS rentals
FROM customers AS c
ORDER BY c.customer_id;

-- without an aggregate
-- @expect-error
SELECT
  c.customer_id,
  (SELECT r.price_chf FROM rentals AS r WHERE r.customer_id = c.customer_id) AS price_chf
FROM customers AS c;

-- which stations are the home of a bike? wrong column
SELECT
  station_id,
  name
FROM stations
WHERE station_id IN (SELECT station_id FROM bikes)
ORDER BY station_id;

-- with the alias, the mistake shows
-- @expect-error
SELECT
  s.station_id,
  s.name
FROM stations AS s
WHERE s.station_id IN (SELECT b.station_id FROM bikes AS b)
ORDER BY s.station_id;

-- the right column
SELECT
  s.station_id,
  s.name
FROM stations AS s
WHERE s.station_id IN (SELECT b.home_station_id FROM bikes AS b)
ORDER BY s.station_id;
