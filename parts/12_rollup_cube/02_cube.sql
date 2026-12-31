-- Part 12, CUBE and GROUPING SETS: every combination, or exactly the ones you list
USE sql_playground.velo;

-- type and status: both directions
SELECT
  bike_type,
  status,
  count(*) AS bikes
FROM bikes
GROUP BY CUBE (bike_type, status)
ORDER BY
  bike_type NULLS LAST,
  status NULLS LAST;

-- only the totals, without the combinations
SELECT
  bike_type,
  status,
  count(*) AS bikes
FROM bikes
GROUP BY GROUPING SETS ((bike_type), (status), ())
ORDER BY
  bike_type NULLS LAST,
  status NULLS LAST;

-- the ROLLUP from the first file, written out
SELECT
  bike_type,
  model,
  count(*) AS bikes,
  sum(purchase_price) AS total_price
FROM bikes
GROUP BY GROUPING SETS ((bike_type, model), (bike_type), ())
ORDER BY
  bike_type NULLS LAST,
  model NULLS LAST;
