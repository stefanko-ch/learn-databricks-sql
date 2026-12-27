-- Part 9, ORDER BY: where the NULLs go
USE sql_playground.velo;

-- ascending: first
SELECT
  name,
  capacity
FROM stations
ORDER BY capacity;

-- descending: last
SELECT
  name,
  capacity
FROM stations
ORDER BY capacity DESC;

-- ascending, but last
SELECT
  name,
  capacity
FROM stations
ORDER BY capacity NULLS LAST;

-- descending, but first: the rental that is still on the road, then the latest returns
SELECT
  rental_id,
  ended_at
FROM rentals
ORDER BY ended_at DESC NULLS FIRST
LIMIT 3;

-- ORDER BY ALL takes a direction and a place for the NULLs, for every column
SELECT
  capacity,
  name
FROM stations
ORDER BY ALL DESC NULLS FIRST;
