-- Part 13, comparing two tables
USE sql_playground.velo;

-- the table and the list of stations: what is different?
SELECT
  'table' AS only_in,
  *
FROM (
  SELECT
    station_id,
    name,
    capacity
  FROM stations
  EXCEPT
  SELECT *
  FROM VALUES
    (1, 'Bahnhof', 24),
    (2, 'Schwanenplatz', 16),
    (3, 'Verkehrshaus', 20),
    (4, 'Allmend', 14),
    (5, 'Kantonsspital', 10),
    (7, 'Tribschen', 8)
    AS list(station_id, name, capacity)
)
UNION ALL
SELECT
  'list',
  *
FROM (
  SELECT *
  FROM VALUES
    (1, 'Bahnhof', 24),
    (2, 'Schwanenplatz', 16),
    (3, 'Verkehrshaus', 20),
    (4, 'Allmend', 14),
    (5, 'Kantonsspital', 10),
    (7, 'Tribschen', 8)
    AS list(station_id, name, capacity)
  EXCEPT
  SELECT
    station_id,
    name,
    capacity
  FROM stations
)
ORDER BY
  station_id,
  only_in DESC;

-- rentals and rentals_raw: no difference in these columns
SELECT
  'rentals' AS only_in,
  *
FROM (
  SELECT
    rental_id,
    price_chf,
    payment_method
  FROM rentals
  EXCEPT
  SELECT
    raw:rental_id::INT,
    raw:price_chf::DECIMAL(6, 2),
    raw:payment::STRING
  FROM rentals_raw
)
UNION ALL
SELECT
  'rentals_raw',
  *
FROM (
  SELECT
    raw:rental_id::INT,
    raw:price_chf::DECIMAL(6, 2),
    raw:payment::STRING
  FROM rentals_raw
  EXCEPT
  SELECT
    rental_id,
    price_chf,
    payment_method
  FROM rentals
)
ORDER BY
  rental_id,
  only_in;
