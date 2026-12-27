USE sql_playground.velo;

-- GROUP BY ALL
SELECT
  bike_type,
  status,
  count(*) AS bikes
FROM bikes
GROUP BY ALL
ORDER BY
  bike_type,
  status;

-- nothing to group by: one group
SELECT count(*) AS bikes
FROM bikes
GROUP BY ALL;

-- a column mixed with an aggregate in one expression
-- @expect-error
SELECT home_station_id + count(*) AS mix
FROM bikes
GROUP BY ALL;

-- one more column in the list, other groups
SELECT
  bike_type,
  status,
  model,
  count(*) AS bikes
FROM bikes
GROUP BY ALL
ORDER BY
  bike_type,
  status,
  model;

-- FILTER: a condition per aggregate
SELECT
  start_station_id,
  count(*) AS rentals,
  count(*) FILTER (WHERE payment_method = 'card') AS by_card,
  sum(price_chf) FILTER (WHERE payment_method = 'card') AS card_revenue
FROM rentals
GROUP BY start_station_id
ORDER BY start_station_id;

-- the older ways
SELECT
  start_station_id,
  count_if(payment_method = 'card') AS by_card,
  sum(CASE WHEN payment_method = 'card' THEN price_chf END) AS card_revenue
FROM rentals
GROUP BY start_station_id
ORDER BY start_station_id;

-- nothing passes the filter: count is 0, sum is NULL
SELECT
  payment_method,
  count(*) FILTER (WHERE price_chf > 20) AS expensive,
  sum(price_chf) FILTER (WHERE price_chf > 20) AS revenue
FROM rentals
GROUP BY payment_method
ORDER BY payment_method;

-- together with DISTINCT
SELECT
  count(DISTINCT customer_id) AS customers,
  count(DISTINCT customer_id) FILTER (WHERE price_chf > 10) AS big_spenders
FROM rentals;
