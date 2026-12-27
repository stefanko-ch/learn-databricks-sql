USE sql_playground.velo;

-- one row per row of the input, kept only when the condition is true
SELECT rental_id, distance_km, price_chf
FROM rentals
WHERE price_chf > 10;

-- every comparison operator
-- equal, not equal, less, greater, less-or-equal, greater-or-equal
SELECT name, capacity
FROM stations
WHERE capacity = 24;

SELECT name, capacity
FROM stations
WHERE capacity <> 24;

-- <> and != do the same thing; pick one and stick to it (the series uses <>)
SELECT name, capacity
FROM stations
WHERE capacity != 24;

SELECT name, capacity
FROM stations
WHERE capacity < 20;

SELECT name, capacity
FROM stations
WHERE capacity >= 20
ORDER BY capacity;

-- strings compare lexicographically, case-sensitive by default in Databricks
SELECT name
FROM stations
WHERE name > 'K'
ORDER BY name;

-- dates compare like you'd expect
SELECT rental_id, started_at
FROM rentals
WHERE started_at >= DATE '2026-03-25'
ORDER BY started_at
LIMIT 3;

-- WHERE runs before SELECT, so you can filter on columns you don't output
SELECT rental_id
FROM rentals
WHERE distance_km > 10;

-- but you cannot filter on an alias defined in the same SELECT
-- the alias doesn't exist yet when WHERE runs
-- @expect-error
SELECT
  rental_id,
  price_chf * 1.077 AS price_incl_vat
FROM rentals
WHERE price_incl_vat > 20;

-- the fix: repeat the expression, or wrap in a subquery or CTE
SELECT
  rental_id,
  price_chf * 1.077 AS price_incl_vat
FROM rentals
WHERE price_chf * 1.077 > 20;
