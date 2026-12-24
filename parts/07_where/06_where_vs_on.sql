USE sql_playground.velo;

-- goal: every customer, and for the ones who had a card rental, the rental id
-- WRONG: filter in WHERE kills the LEFT JOIN
--   WHERE runs AFTER the join, so rows with NULL rental_id (no match) are
--   dropped because NULL = 'card' is UNKNOWN
SELECT c.customer_id, r.rental_id, r.payment_method
FROM customers c
LEFT JOIN rentals r
  ON r.customer_id = c.customer_id
WHERE r.payment_method = 'card'
ORDER BY c.customer_id;

-- RIGHT: the filter belongs in ON, as part of the join condition
--   customers without a card rental still appear, with NULL for rental_id
SELECT c.customer_id, r.rental_id, r.payment_method
FROM customers c
LEFT JOIN rentals r
  ON r.customer_id = c.customer_id
  AND r.payment_method = 'card'
ORDER BY c.customer_id, r.rental_id;

-- the WHERE version works like an INNER JOIN. If that's what you want, write INNER JOIN:
SELECT c.customer_id, r.rental_id, r.payment_method
FROM customers c
INNER JOIN rentals r
  ON r.customer_id = c.customer_id
WHERE r.payment_method = 'card'
ORDER BY c.customer_id, r.rental_id;

-- one more: the rule is about the filter's side
-- a filter on the LEFT table in WHERE is fine, it never removes NULL-matched rows
SELECT c.customer_id, c.plan, r.rental_id
FROM customers c
LEFT JOIN rentals r
  ON r.customer_id = c.customer_id
WHERE c.plan = 'plus'
ORDER BY c.customer_id, r.rental_id;
