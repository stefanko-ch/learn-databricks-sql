-- TABLE name: the whole table, same as SELECT * FROM name
TABLE price_changes;

-- with the other clauses of a query
TABLE stations
ORDER BY capacity DESC
LIMIT 2;

-- a table that doesn't exist
-- @expect-error
TABLE station;

-- FROM first: also the whole table
FROM price_changes;

-- FROM with two tables: every combination of rows
FROM
  (VALUES ('city'), ('cargo')) AS t(bike_type),
  (VALUES (2026), (2027)) AS y(season);

-- FROM first is the start of a pipeline (see the part on pipe syntax)
FROM stations
|> SELECT name, capacity
|> WHERE capacity > 15;

-- a query in parentheses is a query
(SELECT name FROM stations WHERE station_id = 1);

-- a query as a table: subquery in FROM
SELECT label
FROM (
  SELECT model || ' #' || bike_id AS label
  FROM bikes
  WHERE bike_id <= 2
);
