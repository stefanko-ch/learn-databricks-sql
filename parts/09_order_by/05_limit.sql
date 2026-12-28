-- Part 9, LIMIT and OFFSET: top n, ties and pages
USE sql_playground.velo;

-- the four most expensive bikes: which ones?
SELECT
  bike_id,
  purchase_price
FROM bikes
ORDER BY purchase_price DESC
LIMIT 4;

-- the bikes at that price
SELECT
  bike_id,
  purchase_price
FROM bikes
WHERE purchase_price = 3890
ORDER BY bike_id;

-- a second key decides
SELECT
  bike_id,
  purchase_price
FROM bikes
ORDER BY
  purchase_price DESC,
  bike_id
LIMIT 4;

-- everything that costs at least as much as number four
SELECT
  bike_id,
  purchase_price
FROM bikes
WHERE purchase_price >= (
  SELECT purchase_price
  FROM bikes
  ORDER BY purchase_price DESC
  LIMIT 1 OFFSET 3
)
ORDER BY
  purchase_price DESC,
  bike_id;

-- the second page, without a second key
SELECT
  bike_id,
  purchase_price
FROM bikes
ORDER BY purchase_price DESC
LIMIT 4 OFFSET 4;

-- the third page, without a second key
SELECT
  bike_id,
  purchase_price
FROM bikes
ORDER BY purchase_price DESC
LIMIT 4 OFFSET 8;

-- the second page, with a second key
SELECT
  bike_id,
  purchase_price
FROM bikes
ORDER BY
  purchase_price DESC,
  bike_id
LIMIT 4 OFFSET 4;

-- the second page without OFFSET: start after bike 8, the last row of the first page
SELECT
  bike_id,
  purchase_price
FROM bikes
WHERE purchase_price < 3890
  OR (purchase_price = 3890 AND bike_id > 8)
ORDER BY
  purchase_price DESC,
  bike_id
LIMIT 4;

-- OFFSET without LIMIT
SELECT name
FROM stations
ORDER BY name
OFFSET 4;

-- past the end
SELECT name
FROM stations
ORDER BY name
LIMIT 2 OFFSET 10;

-- only the columns, no rows
SELECT *
FROM stations
LIMIT 0;

-- no limit
SELECT name
FROM stations
ORDER BY name
LIMIT ALL;

-- a constant expression
SELECT name
FROM stations
ORDER BY name
LIMIT 1 + 1;

-- not a subquery
-- @expect-error
SELECT name
FROM stations
ORDER BY name
LIMIT (SELECT 2);

-- not negative
-- @expect-error
SELECT name
FROM stations
ORDER BY name
LIMIT -1;

-- LIMIT before ORDER BY
-- @expect-error
SELECT name
FROM stations
LIMIT 2
ORDER BY name;

-- LIMIT after OFFSET
-- @expect-error
SELECT name
FROM stations
ORDER BY name
OFFSET 2
LIMIT 2;
