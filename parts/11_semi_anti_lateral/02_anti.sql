-- Part 11, ANTI JOIN: rows that don't have a partner
USE sql_playground.velo;

-- customers without a rental
SELECT
  c.customer_id,
  c.last_name
FROM customers AS c
LEFT ANTI JOIN rentals AS r
  ON c.customer_id = r.customer_id;

-- rentals with a customer who doesn't exist
SELECT
  r.rental_id,
  r.customer_id
FROM rentals AS r
LEFT ANTI JOIN customers AS c
  ON r.customer_id = c.customer_id;

-- with NOT EXISTS
SELECT
  c.customer_id,
  c.last_name
FROM customers AS c
WHERE NOT EXISTS (
  SELECT 1
  FROM rentals AS r
  WHERE r.customer_id = c.customer_id
);

-- customers who have never paid with TWINT
SELECT
  c.customer_id,
  c.last_name
FROM customers AS c
LEFT ANTI JOIN rentals AS r
  ON c.customer_id = r.customer_id
  AND r.payment_method = 'twint'
ORDER BY c.customer_id;

-- stations without a bike
SELECT
  s.station_id,
  s.name
FROM stations AS s
LEFT ANTI JOIN bikes AS b
  ON s.station_id = b.home_station_id;

-- with NOT IN: nothing
SELECT
  station_id,
  name
FROM stations
WHERE station_id NOT IN (
  SELECT home_station_id
  FROM bikes
);

-- without the NULL
SELECT
  station_id,
  name
FROM stations
WHERE station_id NOT IN (
  SELECT home_station_id
  FROM bikes
  WHERE home_station_id IS NOT NULL
);

-- the NULL on the left: the anti join returns bike 11
SELECT
  b.bike_id,
  b.home_station_id
FROM bikes AS b
LEFT ANTI JOIN stations AS s
  ON b.home_station_id = s.station_id;

-- NOT IN doesn't
SELECT
  bike_id,
  home_station_id
FROM bikes
WHERE home_station_id NOT IN (
  SELECT station_id
  FROM stations
);
