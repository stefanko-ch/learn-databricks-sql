-- ALL is the default: every row, duplicates included
SELECT bike_type FROM bikes;

-- writing ALL changes nothing
SELECT ALL bike_type FROM bikes;

-- DISTINCT removes duplicate rows from the result
SELECT DISTINCT bike_type FROM bikes;

-- DISTINCT looks at the whole row, not at the first column
SELECT DISTINCT
  bike_type,
  model
FROM bikes;

-- NULL counts as one value
SELECT DISTINCT plan FROM customers;

-- DISTINCT compares exactly: 'Luzern', 'luzern' and 'LUZERN' are three values
SELECT DISTINCT city FROM customers;

-- DISTINCT works on expressions
SELECT DISTINCT lower(city) AS city FROM customers;

-- DISTINCT *
SELECT DISTINCT *
FROM price_changes
WHERE bike_type = 'city';

-- how many rows, how many distinct values
SELECT
  count(*) AS all_rows,
  count(payment_method) AS not_null,
  count(DISTINCT payment_method) AS distinct_values
FROM rentals;

-- DISTINCT belongs directly after SELECT, not to a single column
-- @expect-error
SELECT
  bike_type,
  DISTINCT model
FROM bikes;
