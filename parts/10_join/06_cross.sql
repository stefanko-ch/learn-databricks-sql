-- Part 10, CROSS JOIN: every row with every row
USE sql_playground.velo;

-- twelve bikes, six stations
SELECT count(*) AS rows
FROM bikes
CROSS JOIN stations;

-- JOIN without a condition does the same
SELECT count(*) AS rows
FROM bikes
JOIN stations;

-- even a LEFT JOIN
SELECT count(*) AS rows
FROM bikes
LEFT JOIN stations;

-- and so does a comma
SELECT count(*) AS rows
FROM
  bikes,
  stations;

-- bikes per station and type: only what exists
SELECT
  s.name,
  b.bike_type,
  count(*) AS bikes
FROM stations AS s
JOIN bikes AS b
  ON s.station_id = b.home_station_id
GROUP BY
  s.name,
  b.bike_type
ORDER BY
  s.name,
  b.bike_type;

-- every combination, and then the bikes
SELECT
  s.name,
  t.bike_type,
  count(b.bike_id) AS bikes
FROM stations AS s
CROSS JOIN (SELECT DISTINCT bike_type FROM bikes) AS t
LEFT JOIN bikes AS b
  ON s.station_id = b.home_station_id
  AND t.bike_type = b.bike_type
GROUP BY
  s.name,
  t.bike_type
ORDER BY
  s.name,
  t.bike_type;
