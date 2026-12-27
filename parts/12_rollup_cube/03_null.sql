-- Part 12, grouping(): a total, or a group that is NULL
USE sql_playground.velo;

-- two rows with NULL
SELECT
  payment_method,
  count(*) AS rentals,
  sum(price_chf) AS revenue
FROM rentals
GROUP BY ROLLUP (payment_method)
ORDER BY payment_method;

-- coalesce can't tell them apart
SELECT
  coalesce(payment_method, 'Total') AS payment,
  count(*) AS rentals
FROM rentals
GROUP BY ROLLUP (payment_method)
ORDER BY rentals;

-- grouping() can
SELECT
  payment_method,
  grouping(payment_method) AS is_total,
  count(*) AS rentals
FROM rentals
GROUP BY ROLLUP (payment_method)
ORDER BY
  is_total,
  payment_method;

-- a label for each
SELECT
  CASE
    WHEN grouping(payment_method) = 1 THEN 'Total'
    ELSE coalesce(payment_method, 'No payment method')
  END AS payment,
  count(*) AS rentals,
  sum(price_chf) AS revenue
FROM rentals
GROUP BY ROLLUP (payment_method)
ORDER BY
  grouping(payment_method),
  payment;

-- the alias has the name of the column
-- @expect-error
SELECT
  CASE
    WHEN grouping(payment_method) = 1 THEN 'Total'
    ELSE coalesce(payment_method, 'No payment method')
  END AS payment_method,
  count(*) AS rentals
FROM rentals
GROUP BY ROLLUP (payment_method)
ORDER BY grouping(payment_method);

-- one number for all columns
SELECT
  bike_type,
  status,
  grouping_id(bike_type, status) AS level,
  count(*) AS bikes
FROM bikes
GROUP BY CUBE (bike_type, status)
ORDER BY
  level,
  bike_type,
  status;

-- only the subtotals and the total
SELECT
  bike_type,
  model,
  count(*) AS bikes
FROM bikes
GROUP BY ROLLUP (bike_type, model)
HAVING grouping(model) = 1
ORDER BY bike_type NULLS LAST;

-- not without ROLLUP, CUBE or GROUPING SETS
-- @expect-error
SELECT
  payment_method,
  grouping(payment_method) AS is_total
FROM rentals
GROUP BY payment_method;
