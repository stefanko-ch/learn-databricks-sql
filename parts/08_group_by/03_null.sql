USE sql_playground.velo;

-- NULL is a group
SELECT
  plan,
  count(*) AS customers
FROM customers
GROUP BY plan
ORDER BY plan;

-- three ways to count
SELECT
  count(*) AS all_rows,
  count(payment_method) AS with_method,
  count(DISTINCT payment_method) AS methods
FROM rentals;

-- count per group: the NULL group has rows, but no values
SELECT
  payment_method,
  count(*) AS all_rows,
  count(payment_method) AS with_method
FROM rentals
GROUP BY payment_method
ORDER BY payment_method;

-- avg leaves NULL out
SELECT
  avg(capacity) AS avg_known,
  sum(capacity) / count(*) AS avg_all,
  avg(coalesce(capacity, 0)) AS avg_zero
FROM stations;

-- no rows: one group without GROUP BY, none with it
SELECT
  count(*) AS rentals,
  sum(price_chf) AS revenue
FROM rentals
WHERE started_at < timestamp '2020-01-01 00:00:00';

SELECT
  payment_method,
  count(*) AS rentals,
  sum(price_chf) AS revenue
FROM rentals
WHERE started_at < timestamp '2020-01-01 00:00:00'
GROUP BY payment_method;

-- a group that doesn't show up
SELECT
  start_station_id,
  count(*) AS rentals
FROM rentals
GROUP BY start_station_id
ORDER BY start_station_id;
