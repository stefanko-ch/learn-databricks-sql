-- a view with a STRUCT column, to have something nested
CREATE OR REPLACE TEMPORARY VIEW stations_nested AS
SELECT
  station_id,
  name,
  named_struct('lat', latitude, 'lon', longitude, 'postal_code', postal_code) AS position
FROM stations;

SELECT *
FROM stations_nested
WHERE station_id <= 2;

-- star on a struct column: one column per field
SELECT
  name,
  position.*
FROM stations_nested
WHERE station_id <= 2;

-- qualified all the way
SELECT
  n.name,
  n.position.*
FROM stations_nested AS n
WHERE station_id <= 2;

-- EXCEPT on the expanded struct
SELECT
  name,
  position.* EXCEPT (postal_code)
FROM stations_nested
WHERE station_id <= 2;

-- EXCEPT a field inside the struct: the struct stays, the field is gone
SELECT * EXCEPT (position.postal_code)
FROM stations_nested
WHERE station_id <= 2;

-- two fields
SELECT * EXCEPT (position.postal_code, position.lon)
FROM stations_nested
WHERE station_id <= 2;

-- all fields: an empty struct remains
SELECT * EXCEPT (position.lat, position.lon, position.postal_code)
FROM stations_nested
WHERE station_id <= 2;

-- a column and one of its fields overlap
-- @expect-error
SELECT * EXCEPT (position, position.lat)
FROM stations_nested;

-- star on a column that is not a struct
-- @expect-error
SELECT name.* FROM stations_nested;

-- struct star straight from a JSON document
SELECT
  doc.rental_id,
  doc.bike.*
FROM (
  SELECT from_json(raw, 'rental_id INT, bike STRUCT<id: INT, type: STRING>') AS doc
  FROM rentals_raw
)
WHERE doc.rental_id <= 3;
