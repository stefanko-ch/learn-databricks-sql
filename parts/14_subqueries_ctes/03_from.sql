-- Part 14, a subquery as a table
USE sql_playground.velo;

-- two aggregates in each other
-- @expect-error
SELECT avg(count(*)) AS rentals_per_day
FROM rentals
GROUP BY to_date(started_at);

-- first count, then calculate the average
SELECT round(avg(rentals), 2) AS rentals_per_day
FROM (
  SELECT
    to_date(started_at) AS started_on,
    count(*) AS rentals
  FROM rentals
  GROUP BY to_date(started_at)
);

-- customers with more revenue than the average customer: everything twice
SELECT
  customer_id,
  revenue
FROM (
  SELECT
    customer_id,
    sum(price_chf) AS revenue
  FROM rentals
  GROUP BY customer_id
)
WHERE revenue > (
  SELECT avg(revenue)
  FROM (
    SELECT
      customer_id,
      sum(price_chf) AS revenue
    FROM rentals
    GROUP BY customer_id
  )
)
ORDER BY
  revenue DESC,
  customer_id;
