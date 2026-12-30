-- Part 11, LATERAL: a subquery for every row
USE sql_playground.velo;

-- without LATERAL, the subquery doesn't know the customer
-- @expect-error
SELECT
  c.last_name,
  r.rental_id
FROM customers AS c
JOIN (
  SELECT rental_id
  FROM rentals
  WHERE customer_id = c.customer_id
  ORDER BY started_at DESC
  LIMIT 2
) AS r;

-- the last two rentals of every customer
SELECT
  c.customer_id,
  c.last_name,
  r.rental_id,
  r.started_at
FROM customers AS c
JOIN LATERAL (
  SELECT
    rental_id,
    started_at
  FROM rentals
  WHERE customer_id = c.customer_id
  ORDER BY started_at DESC
  LIMIT 2
) AS r
ORDER BY
  c.customer_id,
  r.started_at DESC;

-- LEFT JOIN LATERAL keeps the customer without a rental
SELECT
  c.customer_id,
  c.last_name,
  r.rental_id,
  r.started_at
FROM customers AS c
LEFT JOIN LATERAL (
  SELECT
    rental_id,
    started_at
  FROM rentals
  WHERE customer_id = c.customer_id
  ORDER BY started_at DESC
  LIMIT 2
) AS r
WHERE c.customer_id >= 9
ORDER BY
  c.customer_id,
  r.started_at DESC;

-- an aggregate always returns a row, so everyone stays without LEFT
SELECT
  c.customer_id,
  c.last_name,
  r.rentals,
  r.revenue
FROM customers AS c
JOIN LATERAL (
  SELECT
    count(*) AS rentals,
    sum(price_chf) AS revenue
  FROM rentals
  WHERE customer_id = c.customer_id
) AS r
ORDER BY c.customer_id;

-- a table function for every row: the tags of the rentals
SELECT
  t.tag,
  count(*) AS rentals
FROM rentals_raw AS r
JOIN LATERAL explode(from_json(r.raw:tags, 'ARRAY<STRING>')) AS t(tag)
GROUP BY t.tag
ORDER BY
  rentals DESC,
  t.tag;

-- not with every type of join
-- @expect-error
SELECT
  c.last_name,
  r.rental_id
FROM customers AS c
RIGHT JOIN LATERAL (
  SELECT rental_id
  FROM rentals
  WHERE customer_id = c.customer_id
) AS r;
