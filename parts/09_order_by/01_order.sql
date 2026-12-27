-- Part 9, ORDER BY: columns, directions, expressions, and what the sort key may be
USE sql_playground.velo;

-- the figure, left: no ORDER BY
SELECT
  bike_id,
  model,
  purchase_price
FROM bikes;

-- the figure, right: the three most expensive bikes
SELECT
  bike_id,
  model,
  purchase_price
FROM bikes
ORDER BY
  purchase_price DESC,
  bike_id
LIMIT 3;

-- one column, ascending is the default
SELECT
  name,
  opened_on
FROM stations
ORDER BY name;

-- two columns, each with its own direction
SELECT
  name,
  opened_on
FROM stations
ORDER BY
  opened_on DESC,
  name;

-- the sort key doesn't have to be in the list
SELECT name
FROM stations
ORDER BY
  opened_on DESC,
  name;

-- an expression: the three longest rentals
SELECT
  rental_id,
  timestampdiff(MINUTE, started_at, ended_at) AS minutes
FROM rentals
ORDER BY timestampdiff(MINUTE, started_at, ended_at) DESC
LIMIT 3;

-- the alias does the same
SELECT
  rental_id,
  timestampdiff(MINUTE, started_at, ended_at) AS minutes
FROM rentals
ORDER BY minutes DESC
LIMIT 3;

-- an order of our own
SELECT
  customer_id,
  last_name,
  plan
FROM customers
ORDER BY
  CASE plan
    WHEN 'business' THEN 1
    WHEN 'plus' THEN 2
    WHEN 'basic' THEN 3
    ELSE 4
  END,
  customer_id;

-- an aggregate that isn't in the list
SELECT
  bike_type,
  count(*) AS bikes
FROM bikes
GROUP BY bike_type
ORDER BY max(purchase_price) DESC;

-- DISTINCT: the sort key has to be in the list
-- @expect-error
SELECT DISTINCT model
FROM bikes
ORDER BY purchase_price;

-- every column of the list, from left to right
SELECT
  postal_code,
  name
FROM stations
ORDER BY ALL;

-- by position
SELECT
  postal_code,
  name
FROM stations
ORDER BY
  1,
  2;

-- a position that doesn't exist
-- @expect-error
SELECT
  postal_code,
  name
FROM stations
ORDER BY 3;

-- a type without an order
-- @expect-error
SELECT map('city', 5) AS bikes
ORDER BY bikes;
