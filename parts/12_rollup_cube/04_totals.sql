-- Part 12, totals: what they add up to, and what they don't
USE sql_playground.velo;

-- a total isn't always the sum of the rows above it
SELECT
  s.name,
  count(*) AS rentals,
  count(DISTINCT r.customer_id) AS customers,
  round(avg(r.price_chf), 2) AS average_price
FROM rentals AS r
JOIN stations AS s
  ON r.start_station_id = s.station_id
GROUP BY ROLLUP (s.name)
ORDER BY s.name NULLS LAST;

-- a sum over a result with totals counts everything twice
SELECT sum(bikes) AS bikes
FROM (
  SELECT
    bike_type,
    count(*) AS bikes
  FROM bikes
  GROUP BY ROLLUP (bike_type)
);

-- no rows, no total
SELECT
  bike_type,
  count(*) AS bikes
FROM bikes
WHERE purchase_price > 10000
GROUP BY ROLLUP (bike_type);

-- without GROUP BY, there is one
SELECT count(*) AS bikes
FROM bikes
WHERE purchase_price > 10000;

-- HAVING applies to the total as well
SELECT
  bike_type,
  count(*) AS bikes
FROM bikes
GROUP BY ROLLUP (bike_type)
HAVING count(*) < 5;
