-- one row
VALUES ('Bahnhof', 24);

-- several rows
VALUES
  ('Bahnhof', 24),
  ('Schwanenplatz', 16),
  ('Verkehrshaus', 20);

-- one column: the parentheses are optional
VALUES 1, 2, 3;

-- name the table and its columns
SELECT *
FROM VALUES
  ('Bahnhof', 24),
  ('Schwanenplatz', 16) AS t(station, capacity);

-- AS is optional here, too
SELECT station
FROM VALUES
  ('Bahnhof', 24),
  ('Schwanenplatz', 16) t(station, capacity);

-- a table alias without column names: the columns are col1, col2, ...
SELECT
  t.col1,
  t.col2
FROM VALUES
  ('Bahnhof', 24),
  ('Schwanenplatz', 16) AS t;

-- expressions are allowed
VALUES (1 + 1, upper('velo'), current_date() > DATE'2020-01-01');

-- NULL is allowed; the column takes the type of the other rows
SELECT
  *,
  typeof(capacity) AS type_of_capacity
FROM VALUES
  ('Littau', NULL),
  ('Kantonsspital', 10) AS t(station, capacity);

-- different types in one column: the least common type wins
SELECT
  *,
  typeof(n) AS type_of_n
FROM VALUES
  (1),
  (2.5),
  (3e0) AS t(n);

-- complex types
SELECT *
FROM VALUES
  ('rental 4', array('shopping', 'kids')),
  ('rental 13', array()) AS t(rental, tags);

-- a struct and a map
SELECT *
FROM VALUES
  (named_struct('lat', 47.0502, 'lon', 8.3102), map('os', 'iOS', 'version', '2.4.1')) AS t(position, app);

-- VALUES as a lookup table in a join
SELECT
  c.customer_id,
  c.plan,
  p.monthly_fee
FROM customers AS c, VALUES
  ('basic', 0),
  ('plus', 9),
  ('business', 49) AS p(plan, monthly_fee)
WHERE c.plan = p.plan
  AND c.customer_id <= 3;

-- VALUES with ORDER BY and LIMIT, like any query
VALUES
  ('Verkehrshaus', 20),
  ('Bahnhof', 24),
  ('Schwanenplatz', 16)
ORDER BY col2 DESC
LIMIT 2;

-- the SELECT form: one row without FROM
SELECT
  'Bahnhof' AS station,
  24 AS capacity;

-- rows with a different number of columns
-- @expect-error
VALUES
  ('Bahnhof', 24),
  ('Schwanenplatz');

-- types without a common type
-- @expect-error
VALUES
  (1),
  (array(2));

-- more column names than columns
-- @expect-error
SELECT *
FROM VALUES ('Bahnhof', 24) AS t(station, capacity, postal_code);

-- a column of another table is not a value VALUES can evaluate
-- @expect-error
SELECT *
FROM stations AS s, VALUES (s.name) AS t(n);

-- neither is a subquery
-- @expect-error
VALUES ((SELECT max(capacity) FROM stations));
