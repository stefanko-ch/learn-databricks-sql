-- count(*) counts rows
SELECT count(*) AS rentals FROM rentals;

-- star as the arguments of a function: the first text column that is not NULL
SELECT
  customer_id,
  coalesce(* EXCEPT (customer_id, signed_up_on)) AS first_text
FROM customers
WHERE customer_id IN (7, 8);

-- the function still has its rules: coalesce wants one type
-- @expect-error
SELECT coalesce(*) FROM customers;

-- pack a whole row into a struct
SELECT struct(*) AS station
FROM stations
WHERE station_id = 1;

-- ... or into JSON
SELECT to_json(struct(*)) AS station_json
FROM stations
WHERE station_id = 1;

-- ... or into an array, if the types fit
SELECT array(* EXCEPT (bike_type, valid_from)) AS prices
FROM price_changes
WHERE bike_type = 'city';

-- a hash over the whole row
SELECT
  bike_type,
  valid_from,
  hash(*) AS row_hash
FROM price_changes
WHERE bike_type = 'city';

-- concatenate all columns
SELECT concat_ws(' | ', *) AS line
FROM price_changes
WHERE bike_type = 'city';

-- star of one table as function arguments
SELECT
  b.bike_id,
  struct(s.*) AS home_station
FROM bikes AS b, stations AS s
WHERE b.home_station_id = s.station_id
  AND b.bike_id = 1;

-- star in WHERE: rows with a NULL in any column
SELECT
  customer_id,
  first_name,
  email,
  plan
FROM customers
WHERE concat(*) IS NULL;

-- star in a list of values: is this value in any column of the row?
SELECT
  rental_id,
  bike_id,
  customer_id,
  start_station_id,
  end_station_id
FROM rentals
WHERE 5 IN (* EXCEPT (started_at, ended_at, distance_km, price_chf, payment_method))
  AND rental_id <= 8;

-- star cannot stand alone in WHERE
-- @expect-error
SELECT name
FROM stations
WHERE *;

-- star cannot be used in GROUP BY
-- @expect-error
SELECT count(1)
FROM price_changes
GROUP BY *;

-- star cannot be used in ORDER BY
-- @expect-error
SELECT name
FROM stations
ORDER BY *;
