-- all columns of a table, in the order of the table
SELECT * FROM price_changes;

-- star with other columns and expressions
SELECT
  *,
  unlock_fee + price_per_30_min AS first_30_min
FROM price_changes
WHERE bike_type = 'city';

-- star does not have to come first
SELECT
  upper(bike_type) AS type,
  *
FROM price_changes
WHERE bike_type = 'city';

-- star twice
SELECT
  *,
  *
FROM price_changes
WHERE bike_type = 'cargo';

-- two tables: all columns of the first, then all columns of the second
SELECT *
FROM bikes AS b, stations AS s
WHERE b.home_station_id = s.station_id
  AND b.bike_id <= 2;

-- the columns of one table only
SELECT s.*
FROM bikes AS b, stations AS s
WHERE b.home_station_id = s.station_id
  AND b.bike_id <= 2;

-- one table's star plus single columns of the other
SELECT
  b.bike_id,
  b.model,
  s.*
FROM bikes AS b, stations AS s
WHERE b.home_station_id = s.station_id
  AND b.bike_id <= 2;

-- qualified with the table name instead of an alias
SELECT price_changes.*
FROM price_changes
WHERE bike_type = 'cargo';

-- fully qualified with the schema
SELECT velo.price_changes.*
FROM velo.price_changes
WHERE bike_type = 'cargo';

-- once a table has an alias, its name is gone
-- @expect-error
SELECT price_changes.* FROM price_changes AS p;

-- a table that isn't in FROM
-- @expect-error
SELECT bikes.* FROM stations;

-- star does not include the hidden _metadata column - ask for it by name
SELECT
  station_id,
  _metadata.file_name IS NOT NULL AS has_file_name
FROM stations
WHERE station_id = 1;
