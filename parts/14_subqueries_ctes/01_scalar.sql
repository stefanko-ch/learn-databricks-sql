-- Part 14, a subquery as a value
USE sql_playground.velo;

-- an aggregate can't stand in WHERE
-- @expect-error
SELECT
  rental_id,
  price_chf
FROM rentals
WHERE price_chf > avg(price_chf);

-- the average as a query of its own
SELECT round(avg(price_chf), 2) AS average_price
FROM rentals;

-- both in one
SELECT
  rental_id,
  price_chf
FROM rentals
WHERE price_chf > (SELECT avg(price_chf) FROM rentals)
ORDER BY rental_id;

-- in the SELECT list
SELECT
  rental_id,
  price_chf,
  round(price_chf - (SELECT avg(price_chf) FROM rentals), 2) AS above_average
FROM rentals
WHERE payment_method = 'invoice'
ORDER BY rental_id;

-- more than one row
-- @expect-error
SELECT rental_id
FROM rentals
WHERE price_chf > (
  SELECT price_chf
  FROM rentals
  WHERE payment_method = 'invoice'
);

-- more than one column
-- @expect-error
SELECT rental_id
FROM rentals
WHERE price_chf > (
  SELECT
    min(price_chf),
    max(price_chf)
  FROM rentals
  WHERE payment_method = 'invoice'
);

-- no row: NULL, and so nothing is more expensive
SELECT count(*) AS rentals
FROM rentals
WHERE price_chf > (
  SELECT price_chf
  FROM rentals
  WHERE rental_id = 1000
);
