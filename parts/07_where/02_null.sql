USE sql_playground.velo;

-- how many rentals are not finished? ended_at is NULL
SELECT count(*) AS n FROM rentals WHERE ended_at IS NULL;

-- = NULL never matches, not even NULL itself
SELECT count(*) AS n FROM rentals WHERE ended_at = NULL;

-- <> NULL doesn't work either
SELECT count(*) AS n FROM rentals WHERE ended_at <> NULL;

-- IS NULL, IS NOT NULL — the only right way
SELECT count(*) AS n FROM rentals WHERE ended_at IS NOT NULL;

-- three-valued logic: TRUE, FALSE, UNKNOWN
-- anything compared to NULL is UNKNOWN, and UNKNOWN filters as if false
SELECT
  NULL = NULL     AS null_eq_null,
  NULL <> NULL    AS null_neq_null,
  NULL = 1        AS null_eq_one,
  NULL > 1        AS null_gt_one,
  1 = 1           AS one_eq_one;

-- NULL in a boolean expression propagates UNKNOWN
SELECT
  NULL AND TRUE   AS null_and_true,
  NULL AND FALSE  AS null_and_false,
  NULL OR TRUE    AS null_or_true,
  NULL OR FALSE   AS null_or_false,
  NOT NULL        AS not_null;

-- IS [NOT] DISTINCT FROM — NULL-safe equality, treats NULL as a value
SELECT count(*) AS n FROM rentals WHERE ended_at IS NOT DISTINCT FROM NULL;
SELECT count(*) AS n FROM rentals WHERE ended_at IS DISTINCT FROM NULL;

-- compare two columns NULL-safely: IS NOT DISTINCT FROM
-- a small constructed example shows the difference cleanly:
SELECT
  a,
  b,
  a =                      b AS eq,
  a IS NOT DISTINCT FROM   b AS ndf
FROM VALUES (1, 1), (1, 2), (1, NULL), (NULL, NULL) AS t(a, b);

-- in the rentals table: same-station rentals. Both forms give the same result here,
-- because we don't have rows where both start and end are NULL. In data with two
-- optional foreign keys, the = version silently drops the both-NULL rows.
SELECT rental_id, start_station_id, end_station_id
FROM rentals
WHERE start_station_id IS NOT DISTINCT FROM end_station_id;

-- coalesce can also fix it, at the cost of picking a sentinel value
SELECT rental_id, distance_km
FROM rentals
WHERE coalesce(distance_km, 0) < 5
ORDER BY rental_id;
