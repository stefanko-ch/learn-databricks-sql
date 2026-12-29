-- Part 10, JOIN: what to look out for with outer joins
USE sql_playground.velo;

-- rentals per station, with the station that has none
SELECT
  s.name,
  count(r.rental_id) AS rentals
FROM stations AS s
LEFT JOIN rentals AS r
  ON s.station_id = r.start_station_id
GROUP BY s.name
ORDER BY
  rentals DESC,
  s.name;

-- count(*) counts the row that the join has filled up
SELECT
  s.name,
  count(*) AS rentals
FROM stations AS s
LEFT JOIN rentals AS r
  ON s.station_id = r.start_station_id
GROUP BY s.name
ORDER BY
  rentals DESC,
  s.name;

-- the condition in WHERE: stations without an e-bike are gone
SELECT
  s.name,
  b.bike_id
FROM stations AS s
LEFT JOIN bikes AS b
  ON s.station_id = b.home_station_id
WHERE b.bike_type = 'e-bike'
ORDER BY
  s.station_id,
  b.bike_id;

-- the condition in ON: every station stays
SELECT
  s.name,
  b.bike_id
FROM stations AS s
LEFT JOIN bikes AS b
  ON s.station_id = b.home_station_id
  AND b.bike_type = 'e-bike'
ORDER BY
  s.station_id,
  b.bike_id;

-- a condition on the left table in ON doesn't filter
SELECT
  s.name,
  s.opened_on,
  b.bike_id
FROM stations AS s
LEFT JOIN bikes AS b
  ON s.station_id = b.home_station_id
  AND s.opened_on >= DATE'2024-01-01'
ORDER BY
  s.station_id,
  b.bike_id;

-- customers without a rental
SELECT
  c.customer_id,
  c.last_name
FROM customers AS c
LEFT JOIN rentals AS r
  ON c.customer_id = r.customer_id
WHERE r.rental_id IS NULL;

-- rentals with a customer who doesn't exist
SELECT
  r.rental_id,
  r.customer_id
FROM rentals AS r
LEFT JOIN customers AS c
  ON r.customer_id = c.customer_id
WHERE c.customer_id IS NULL;
