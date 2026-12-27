-- Part 13, UNION: one result below the other
USE sql_playground.velo;

-- customers who rented a cargo bike
SELECT DISTINCT r.customer_id
FROM rentals AS r
JOIN bikes AS b
  ON r.bike_id = b.bike_id
WHERE b.bike_type = 'cargo'
ORDER BY r.customer_id;

-- customers who rented an e-bike
SELECT DISTINCT r.customer_id
FROM rentals AS r
JOIN bikes AS b
  ON r.bike_id = b.bike_id
WHERE b.bike_type = 'e-bike'
ORDER BY r.customer_id;

-- one or the other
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
ORDER BY customer_id;

-- every row of both
SELECT r.customer_id
FROM rentals AS r
JOIN bikes AS b
  ON r.bike_id = b.bike_id
WHERE b.bike_type = 'cargo'
UNION ALL
SELECT r.customer_id
FROM rentals AS r
JOIN bikes AS b
  ON r.bike_id = b.bike_id
WHERE b.bike_type = 'e-bike'
ORDER BY customer_id;

-- the way of one bike: two columns of a rental become two rows
SELECT
  started_at AS happened_at,
  'leaves' AS event,
  start_station_id AS station_id
FROM rentals
WHERE bike_id = 10
UNION ALL
SELECT
  ended_at,
  'arrives',
  end_station_id
FROM rentals
WHERE bike_id = 10
ORDER BY happened_at;

-- bikes that arrived minus bikes that left, per station
SELECT
  station_id,
  sum(change) AS difference
FROM (
  SELECT
    start_station_id AS station_id,
    -1 AS change
  FROM rentals
  UNION ALL
  SELECT
    end_station_id,
    1
  FROM rentals
  WHERE end_station_id IS NOT NULL
)
GROUP BY station_id
ORDER BY station_id;

-- the same with UNION: wrong
SELECT
  station_id,
  sum(change) AS difference
FROM (
  SELECT
    start_station_id AS station_id,
    -1 AS change
  FROM rentals
  UNION
  SELECT
    end_station_id,
    1
  FROM rentals
  WHERE end_station_id IS NOT NULL
)
GROUP BY station_id
ORDER BY station_id;
