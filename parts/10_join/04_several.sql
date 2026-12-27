-- Part 10, JOIN: several joins, the same table twice, a table with itself
USE sql_playground.velo;

-- stations twice: start and end
SELECT
  r.rental_id,
  c.last_name,
  start_station.name AS from_station,
  end_station.name AS to_station
FROM rentals AS r
JOIN customers AS c
  ON r.customer_id = c.customer_id
JOIN stations AS start_station
  ON r.start_station_id = start_station.station_id
JOIN stations AS end_station
  ON r.end_station_id = end_station.station_id
WHERE r.rental_id >= 27
ORDER BY r.rental_id;

-- with a left join for the end, rental 30 is back
SELECT
  r.rental_id,
  c.last_name,
  start_station.name AS from_station,
  end_station.name AS to_station
FROM rentals AS r
JOIN customers AS c
  ON r.customer_id = c.customer_id
JOIN stations AS start_station
  ON r.start_station_id = start_station.station_id
LEFT JOIN stations AS end_station
  ON r.end_station_id = end_station.station_id
WHERE r.rental_id >= 27
ORDER BY r.rental_id;

-- a left join, and an inner join after it: customer 10 is gone again
SELECT
  c.customer_id,
  c.last_name,
  count(r.rental_id) AS rentals
FROM customers AS c
LEFT JOIN rentals AS r
  ON c.customer_id = r.customer_id
JOIN bikes AS b
  ON r.bike_id = b.bike_id
WHERE c.customer_id >= 8
GROUP BY
  c.customer_id,
  c.last_name
ORDER BY c.customer_id;

-- left joins all the way
SELECT
  c.customer_id,
  c.last_name,
  count(r.rental_id) AS rentals
FROM customers AS c
LEFT JOIN rentals AS r
  ON c.customer_id = r.customer_id
LEFT JOIN bikes AS b
  ON r.bike_id = b.bike_id
WHERE c.customer_id >= 8
GROUP BY
  c.customer_id,
  c.last_name
ORDER BY c.customer_id;

-- a table with itself: bikes with the same price
SELECT
  b1.bike_id AS bike,
  b2.bike_id AS other_bike,
  b1.purchase_price
FROM bikes AS b1
JOIN bikes AS b2
  ON b1.purchase_price = b2.purchase_price
  AND b1.bike_id < b2.bike_id
ORDER BY bike;

-- with <> every pair is there twice
SELECT
  b1.bike_id AS bike,
  b2.bike_id AS other_bike,
  b1.purchase_price
FROM bikes AS b1
JOIN bikes AS b2
  ON b1.purchase_price = b2.purchase_price
  AND b1.bike_id <> b2.bike_id
ORDER BY bike;
