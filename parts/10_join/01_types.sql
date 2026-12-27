-- Part 10, JOIN: inner, left, right and full, with the same two tables
USE sql_playground.velo;

-- the bikes and the station they belong to: bike 11 has none
SELECT
  bike_id,
  model,
  home_station_id
FROM bikes;

-- the stations
SELECT
  station_id,
  name
FROM stations;

-- inner join: only the pairs that match
SELECT
  b.bike_id,
  b.model,
  s.name AS station
FROM bikes AS b
JOIN stations AS s
  ON b.home_station_id = s.station_id
ORDER BY b.bike_id;

-- left join: every bike
SELECT
  b.bike_id,
  b.model,
  s.name AS station
FROM bikes AS b
LEFT JOIN stations AS s
  ON b.home_station_id = s.station_id
ORDER BY b.bike_id;

-- right join: every station
SELECT
  b.bike_id,
  b.model,
  s.name AS station
FROM bikes AS b
RIGHT JOIN stations AS s
  ON b.home_station_id = s.station_id
ORDER BY
  s.station_id,
  b.bike_id;

-- the same as a left join, with the tables swapped
SELECT
  b.bike_id,
  b.model,
  s.name AS station
FROM stations AS s
LEFT JOIN bikes AS b
  ON b.home_station_id = s.station_id
ORDER BY
  s.station_id,
  b.bike_id;

-- full join: every bike and every station
SELECT
  b.bike_id,
  b.model,
  s.name AS station
FROM bikes AS b
FULL JOIN stations AS s
  ON b.home_station_id = s.station_id
ORDER BY
  s.station_id NULLS LAST,
  b.bike_id;

-- a name that both tables have
-- @expect-error
SELECT
  rental_id,
  customer_id,
  last_name
FROM rentals
JOIN customers
  ON rentals.customer_id = customers.customer_id;

-- after an alias, the name of the table is gone
-- @expect-error
SELECT bikes.model
FROM bikes AS b
JOIN stations AS s
  ON b.home_station_id = s.station_id;
