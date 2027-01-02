-- Part 14, WITH: a query with a name
USE sql_playground.velo;

-- the same with a name
WITH per_customer AS (
  SELECT
    customer_id,
    sum(price_chf) AS revenue
  FROM rentals
  GROUP BY customer_id
)
SELECT
  customer_id,
  revenue
FROM per_customer
WHERE revenue > (SELECT avg(revenue) FROM per_customer)
ORDER BY
  revenue DESC,
  customer_id;

-- one step after the other
WITH per_customer AS (
  SELECT
    customer_id,
    sum(price_chf) AS revenue
  FROM rentals
  GROUP BY customer_id
),
total AS (
  SELECT sum(revenue) AS total_revenue
  FROM per_customer
)
SELECT
  p.customer_id,
  c.last_name,
  p.revenue,
  round(100 * p.revenue / t.total_revenue, 1) AS percent
FROM per_customer AS p
CROSS JOIN total AS t
LEFT JOIN customers AS c
  ON p.customer_id = c.customer_id
ORDER BY
  p.revenue DESC,
  p.customer_id;

-- the first step alone
WITH per_customer AS (
  SELECT
    customer_id,
    sum(price_chf) AS revenue
  FROM rentals
  GROUP BY customer_id
)
SELECT *
FROM per_customer
ORDER BY
  revenue DESC,
  customer_id;

-- a step can't use one that comes later
-- @expect-error
WITH total AS (
  SELECT sum(revenue) AS total_revenue
  FROM per_customer
),
per_customer AS (
  SELECT
    customer_id,
    sum(price_chf) AS revenue
  FROM rentals
  GROUP BY customer_id
)
SELECT total_revenue
FROM total;

-- the name of a table: the CTE wins
WITH stations AS (
  SELECT *
  FROM stations
  WHERE opened_on >= DATE'2024-01-01'
)
SELECT
  station_id,
  name
FROM stations
ORDER BY station_id;

-- the average of this query
WITH per_customer AS (
  SELECT
    customer_id,
    sum(price_chf) AS revenue
  FROM rentals
  GROUP BY customer_id
)
SELECT round(avg(revenue), 2) AS average_revenue
FROM per_customer;
