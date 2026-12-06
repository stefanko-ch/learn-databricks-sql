-- one column
SELECT name FROM stations;

-- several columns, in the order you ask for them
SELECT
  name,
  postal_code,
  capacity
FROM stations;

-- an expression instead of a column
SELECT
  model,
  purchase_price,
  purchase_price * 0.9
FROM bikes
WHERE bike_id <= 3;

-- the same with a column alias
SELECT
  model,
  purchase_price,
  purchase_price * 0.9 AS price_with_discount
FROM bikes
WHERE bike_id <= 3;

-- AS is optional
SELECT
  model,
  purchase_price * 0.9 price_with_discount
FROM bikes
WHERE bike_id <= 3;

-- an alias with a space or special characters needs backticks
SELECT
  model,
  purchase_price AS `price in CHF`
FROM bikes
WHERE bike_id <= 3;

-- an alias can rename a plain column
SELECT
  name AS station,
  postal_code AS plz
FROM stations
WHERE station_id <= 2;

-- without an alias, Databricks derives the column name from the expression
SELECT
  upper(name),
  capacity + 1,
  capacity > 15,
  'fixed text',
  42,
  NULL
FROM stations
WHERE station_id = 1;

-- a literal becomes a column with the same value in every row
SELECT
  name,
  'Luzern' AS city,
  2026 AS season
FROM stations
WHERE station_id <= 3;

-- functions, operators, CASE: anything that results in a value
SELECT
  model || ' (' || bike_type || ')' AS label,
  year(purchased_on) AS purchase_year,
  CASE
    WHEN purchase_price >= 3000 THEN 'expensive'
    ELSE 'cheap'
  END AS price_class
FROM bikes
WHERE bike_id IN (1, 6, 10);

-- CAST: change the type of an expression; :: is a shortcut
SELECT
  purchase_price,
  CAST(purchase_price AS INT) AS price_int,
  purchase_price::INT AS also_price_int
FROM bikes
WHERE bike_id <= 3;

-- CAST fails when the value doesn't fit the target type
-- @expect-error
SELECT CAST(name AS INT) FROM stations WHERE station_id = 1;

-- try_cast returns NULL instead of failing
SELECT name, try_cast(name AS INT) AS as_int
FROM stations
WHERE station_id = 1;

-- the same column twice, and the same alias twice: both allowed in the result
SELECT
  name,
  name,
  postal_code AS x,
  capacity AS x
FROM stations
WHERE station_id = 1;

-- an alias defined earlier in the list can be used later in the same list
SELECT
  purchase_price,
  purchase_price * 0.9 AS discounted,
  discounted * 1.081 AS discounted_with_vat
FROM bikes
WHERE bike_id = 1;

-- but an alias cannot be used in WHERE
-- @expect-error
SELECT purchase_price * 0.9 AS discounted
FROM bikes
WHERE discounted > 3000;

-- a column that doesn't exist
-- @expect-error
SELECT nmae FROM stations;

-- qualify a column with its table
SELECT
  stations.name,
  stations.postal_code
FROM stations
WHERE stations.station_id = 1;

-- ... or with the table's alias
SELECT
  s.name,
  s.postal_code
FROM stations AS s
WHERE s.station_id = 1;

-- once the table has an alias, its name is gone
-- @expect-error
SELECT stations.name FROM stations AS s;

-- two tables with the same column name: the unqualified name is ambiguous
-- @expect-error
SELECT name
FROM stations AS a, stations AS b;

-- SELECT without FROM: one row
SELECT
  1 + 1 AS two,
  current_date() IS NOT NULL AS has_date,
  upper('velo') AS shout;

-- a forgotten comma: postal_code becomes the alias of name
SELECT name postal_code
FROM stations
WHERE station_id <= 2;
