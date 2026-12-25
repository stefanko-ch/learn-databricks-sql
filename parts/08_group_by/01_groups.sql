USE sql_playground.velo;

-- without GROUP BY: the whole table is one group
SELECT
  count(*) AS bikes,
  sum(purchase_price) AS total_price
FROM bikes;

-- the rows behind it
SELECT
  bike_id,
  bike_type,
  purchase_price
FROM bikes
ORDER BY
  bike_type,
  bike_id;

-- one row per bike type
SELECT
  bike_type,
  count(*) AS bikes,
  sum(purchase_price) AS total_price
FROM bikes
GROUP BY bike_type
ORDER BY bike_type;

-- a column that is neither grouped nor aggregated
-- @expect-error
SELECT
  bike_type,
  model,
  count(*) AS bikes
FROM bikes
GROUP BY bike_type;

-- fix 1: group by it as well
SELECT
  bike_type,
  model,
  count(*) AS bikes
FROM bikes
GROUP BY
  bike_type,
  model
ORDER BY
  bike_type,
  model;

-- fix 2: collect the values
SELECT
  bike_type,
  array_sort(collect_set(model)) AS models,
  count(*) AS bikes
FROM bikes
GROUP BY bike_type
ORDER BY bike_type;

-- fix 3: any of them will do
SELECT
  bike_type,
  any_value(model) AS a_model
FROM bikes
GROUP BY bike_type
ORDER BY bike_type;

-- the grouped column doesn't have to be in the list
SELECT count(*) AS bikes
FROM bikes
GROUP BY bike_type
ORDER BY bikes;

-- without an aggregate it is a DISTINCT
SELECT bike_type
FROM bikes
GROUP BY bike_type
ORDER BY bike_type;

-- an aggregate of an aggregate
-- @expect-error
SELECT max(count(*)) AS most_bikes
FROM bikes
GROUP BY bike_type;

SELECT max(bikes) AS most_bikes
FROM (
  SELECT count(*) AS bikes
  FROM bikes
  GROUP BY bike_type
);
