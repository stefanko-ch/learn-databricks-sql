-- Part 12, ROLLUP: subtotals and a total in one query
USE sql_playground.velo;

-- what the bikes cost, per type and model
SELECT
  bike_type,
  model,
  count(*) AS bikes,
  sum(purchase_price) AS total_price
FROM bikes
GROUP BY
  bike_type,
  model
ORDER BY
  bike_type,
  model;

-- with a subtotal per type and a total
SELECT
  bike_type,
  model,
  count(*) AS bikes,
  sum(purchase_price) AS total_price
FROM bikes
GROUP BY ROLLUP (bike_type, model)
ORDER BY
  bike_type NULLS LAST,
  model NULLS LAST;

-- the same with three queries
SELECT
  bike_type,
  model,
  count(*) AS bikes,
  sum(purchase_price) AS total_price
FROM bikes
GROUP BY
  bike_type,
  model
UNION ALL
SELECT
  bike_type,
  NULL,
  count(*),
  sum(purchase_price)
FROM bikes
GROUP BY bike_type
UNION ALL
SELECT
  NULL,
  NULL,
  count(*),
  sum(purchase_price)
FROM bikes
ORDER BY
  bike_type NULLS LAST,
  model NULLS LAST;

-- the columns the other way round
SELECT
  model,
  bike_type,
  count(*) AS bikes
FROM bikes
GROUP BY ROLLUP (model, bike_type)
ORDER BY
  model NULLS LAST,
  bike_type NULLS LAST;

-- subtotals without the total
SELECT
  bike_type,
  model,
  count(*) AS bikes
FROM bikes
GROUP BY
  bike_type,
  ROLLUP (model)
ORDER BY
  bike_type,
  model NULLS LAST;

-- the total without the subtotals: two columns in one pair of parentheses
SELECT
  bike_type,
  model,
  count(*) AS bikes
FROM bikes
GROUP BY ROLLUP ((bike_type, model))
ORDER BY
  bike_type NULLS LAST,
  model NULLS LAST;

-- another way to write it
SELECT
  bike_type,
  model,
  count(*) AS bikes,
  sum(purchase_price) AS total_price
FROM bikes
GROUP BY
  bike_type,
  model
WITH ROLLUP
ORDER BY
  bike_type NULLS LAST,
  model NULLS LAST;
