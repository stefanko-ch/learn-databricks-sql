-- everything except one column
SELECT * EXCEPT (latitude) FROM stations;

-- everything except several columns
SELECT * EXCEPT (latitude, longitude, opened_on)
FROM stations;

-- EXCEPT with a qualified star
SELECT
  b.model,
  s.* EXCEPT (latitude, longitude)
FROM bikes AS b, stations AS s
WHERE b.home_station_id = s.station_id
  AND b.bike_id <= 2;

-- EXCEPT over two tables: the names refer to the columns of all tables in FROM
SELECT * EXCEPT (station_id, latitude, longitude, opened_on, purchased_on, purchase_price)
FROM bikes AS b, stations AS s
WHERE b.home_station_id = s.station_id
  AND b.bike_id <= 2;

-- "replace" a column: take it out and add your own version
SELECT
  * EXCEPT (email),
  lower(trim(email)) AS email
FROM customers
WHERE customer_id IN (4, 9);

-- the replaced column moves to the end; star keeps the order of the rest
SELECT
  * EXCEPT (purchase_price),
  round(purchase_price) AS purchase_price
FROM bikes
WHERE bike_id = 1;

-- a column in EXCEPT that doesn't exist
-- @expect-error
SELECT * EXCEPT (lat) FROM stations;

-- the same column twice in EXCEPT
-- @expect-error
SELECT * EXCEPT (latitude, latitude) FROM stations;

-- a column that exists in both tables is ambiguous in EXCEPT, too
-- @expect-error
SELECT * EXCEPT (name)
FROM stations AS a, stations AS b
WHERE a.station_id = 1
  AND b.station_id = 2;

-- qualify it
SELECT * EXCEPT (a.name, a.latitude, a.longitude, b.latitude, b.longitude, a.opened_on, b.opened_on)
FROM stations AS a, stations AS b
WHERE a.station_id = 1
  AND b.station_id = 2;

-- EXCEPT every column: rows without columns
SELECT * EXCEPT (bike_type, valid_from, unlock_fee, price_per_30_min)
FROM price_changes;

-- EXCEPT needs the parentheses
-- @expect-error
SELECT * EXCEPT latitude FROM stations;

-- the whole table, for the figure
SELECT * FROM stations;

-- other dialects have SELECT * REPLACE - does Databricks SQL?
-- @expect-error
SELECT * REPLACE (round(purchase_price) AS purchase_price)
FROM bikes
WHERE bike_id = 1;
