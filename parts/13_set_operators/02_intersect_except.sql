-- Part 13, INTERSECT and EXCEPT: in both, or only in the first
USE sql_playground.velo;

-- both types
SELECT r.customer_id
FROM rentals AS r
JOIN bikes AS b
  ON r.bike_id = b.bike_id
WHERE b.bike_type = 'cargo'
INTERSECT
SELECT r.customer_id
FROM rentals AS r
JOIN bikes AS b
  ON r.bike_id = b.bike_id
WHERE b.bike_type = 'e-bike'
ORDER BY customer_id;

-- cargo, but no e-bike
SELECT r.customer_id
FROM rentals AS r
JOIN bikes AS b
  ON r.bike_id = b.bike_id
WHERE b.bike_type = 'cargo'
EXCEPT
SELECT r.customer_id
FROM rentals AS r
JOIN bikes AS b
  ON r.bike_id = b.bike_id
WHERE b.bike_type = 'e-bike'
ORDER BY customer_id;

-- e-bike, but no cargo
SELECT r.customer_id
FROM rentals AS r
JOIN bikes AS b
  ON r.bike_id = b.bike_id
WHERE b.bike_type = 'e-bike'
EXCEPT
SELECT r.customer_id
FROM rentals AS r
JOIN bikes AS b
  ON r.bike_id = b.bike_id
WHERE b.bike_type = 'cargo'
ORDER BY customer_id;

-- stations without a bike, although bike 11 has no home station
SELECT station_id
FROM stations
EXCEPT
SELECT home_station_id
FROM bikes;

-- the anti join can also return the name
SELECT
  s.station_id,
  s.name
FROM stations AS s
LEFT ANTI JOIN bikes AS b
  ON s.station_id = b.home_station_id;

-- two NULLs are the same
SELECT home_station_id
FROM bikes
INTERSECT
SELECT end_station_id
FROM rentals
ORDER BY home_station_id;

-- in a join they aren't
SELECT DISTINCT b.home_station_id
FROM bikes AS b
JOIN rentals AS r
  ON b.home_station_id = r.end_station_id
ORDER BY b.home_station_id;

-- stations where bikes left, but none arrived
SELECT start_station_id
FROM rentals
EXCEPT
SELECT end_station_id
FROM rentals;

-- one arrival cancels one departure
SELECT start_station_id
FROM rentals
EXCEPT ALL
SELECT end_station_id
FROM rentals
ORDER BY start_station_id;
