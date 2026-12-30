-- Part 11, SEMI JOIN: rows that have a partner
USE sql_playground.velo;

-- an inner join returns a customer once per rental
SELECT
  count(*) AS rows,
  count(DISTINCT c.customer_id) AS customers
FROM customers AS c
JOIN rentals AS r
  ON c.customer_id = r.customer_id;

-- customers with a rental, each one once
SELECT
  c.customer_id,
  c.last_name
FROM customers AS c
LEFT SEMI JOIN rentals AS r
  ON c.customer_id = r.customer_id
ORDER BY c.customer_id;

-- with EXISTS
SELECT
  c.customer_id,
  c.last_name
FROM customers AS c
WHERE EXISTS (
  SELECT 1
  FROM rentals AS r
  WHERE r.customer_id = c.customer_id
)
ORDER BY c.customer_id;

-- with IN
SELECT
  customer_id,
  last_name
FROM customers
WHERE customer_id IN (
  SELECT customer_id
  FROM rentals
)
ORDER BY customer_id;

-- the right table isn't there any more
-- @expect-error
SELECT
  c.last_name,
  r.price_chf
FROM customers AS c
LEFT SEMI JOIN rentals AS r
  ON c.customer_id = r.customer_id;

-- a condition on the partner goes into ON
SELECT
  c.customer_id,
  c.last_name
FROM customers AS c
LEFT SEMI JOIN rentals AS r
  ON c.customer_id = r.customer_id
  AND r.price_chf > 10
ORDER BY c.customer_id;

-- the figure, left: all customers
SELECT
  customer_id,
  last_name
FROM customers
ORDER BY customer_id;
