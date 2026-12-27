-- Part 10, JOIN: USING, NATURAL, NULL in the condition
USE sql_playground.velo;

-- USING: the column exists once in the result
SELECT
  bike_id,
  model,
  count(rental_id) AS rentals
FROM bikes
LEFT JOIN rentals
  USING (bike_id)
GROUP BY
  bike_id,
  model
ORDER BY
  rentals DESC,
  bike_id
LIMIT 3;

-- the star with ON: customer_id twice
SELECT *
FROM VALUES (1, 'Luca') AS c(customer_id, first_name)
JOIN VALUES (1, 2.50) AS r(customer_id, price_chf)
  ON c.customer_id = r.customer_id;

-- the star with USING: customer_id once, and first
SELECT *
FROM VALUES (1, 'Luca') AS c(customer_id, first_name)
JOIN VALUES (1, 2.50) AS r(customer_id, price_chf)
  USING (customer_id);

-- the column has to exist in both tables
-- @expect-error
SELECT *
FROM bikes
JOIN stations
  USING (station_id);

-- NATURAL: all columns with the same name
SELECT count(*) AS rows
FROM rentals
NATURAL JOIN bikes;

-- NATURAL without a common column
SELECT count(*) AS rows
FROM bikes
NATURAL JOIN stations;

-- a label for every payment method, and NULL has one too
SELECT
  l.label,
  count(*) AS rentals
FROM rentals AS r
JOIN VALUES
  ('card', 'Card'),
  ('twint', 'TWINT'),
  ('invoice', 'Invoice'),
  (NULL, 'No payment method') AS l(payment_method, label)
  ON r.payment_method = l.payment_method
GROUP BY l.label
ORDER BY rentals DESC;

-- with the null-safe comparison
SELECT
  l.label,
  count(*) AS rentals
FROM rentals AS r
JOIN VALUES
  ('card', 'Card'),
  ('twint', 'TWINT'),
  ('invoice', 'Invoice'),
  (NULL, 'No payment method') AS l(payment_method, label)
  ON r.payment_method <=> l.payment_method
GROUP BY l.label
ORDER BY rentals DESC;

-- the condition has to be a BOOLEAN
-- @expect-error
SELECT count(*) AS rows
FROM bikes
JOIN stations
  ON 1;

-- FULL JOIN with USING: the value from the side that has one
SELECT
  customer_id,
  c.last_name,
  r.rental_id
FROM customers AS c
FULL JOIN rentals AS r
  USING (customer_id)
WHERE c.customer_id IS NULL
  OR r.customer_id IS NULL
ORDER BY customer_id;
