-- Part 9, ORDER BY: when the query sorts by something else than it seems to
USE sql_playground.velo;

-- the alias wins over the column: sorted as text
SELECT
  bike_id,
  date_format(purchased_on, 'dd.MM.yyyy') AS purchased_on
FROM bikes
ORDER BY
  purchased_on,
  bike_id;

-- the column, with the name of the table in front
SELECT
  bike_id,
  date_format(purchased_on, 'dd.MM.yyyy') AS purchased_on
FROM bikes
ORDER BY
  bikes.purchased_on,
  bike_id;

-- numbers as text
SELECT cast(bike_id AS STRING) AS bike
FROM bikes
ORDER BY bike;

-- quotes: a constant, not a column
SELECT
  name,
  capacity
FROM stations
ORDER BY 'capacity' DESC;

-- the plan has no sort
-- @no-result
EXPLAIN
SELECT
  name,
  capacity
FROM stations
ORDER BY 'capacity' DESC;

-- backticks: the column
SELECT
  name,
  capacity
FROM stations
ORDER BY `capacity` DESC;
