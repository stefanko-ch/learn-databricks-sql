USE sql_playground.velo;

-- AND and OR: WHERE takes a boolean expression, that's all it is
SELECT rental_id, distance_km, price_chf
FROM rentals
WHERE distance_km > 5
  AND price_chf < 5
ORDER BY rental_id;

-- OR
SELECT rental_id, payment_method, price_chf
FROM rentals
WHERE payment_method = 'invoice'
   OR price_chf > 10
ORDER BY rental_id;

-- precedence: AND binds tighter than OR
-- "rentals paid by card, that either went far or cost a lot"
-- WRONG: without parens, this reads as (card AND distance > 8) OR price > 10
SELECT rental_id, payment_method, distance_km, price_chf
FROM rentals
WHERE payment_method = 'card'
  AND distance_km > 8
   OR price_chf > 10
ORDER BY rental_id;

-- RIGHT: parens force the intended grouping
SELECT rental_id, payment_method, distance_km, price_chf
FROM rentals
WHERE payment_method = 'card'
  AND (distance_km > 8 OR price_chf > 10)
ORDER BY rental_id;

-- NOT negates a single condition
SELECT rental_id, payment_method
FROM rentals
WHERE NOT payment_method = 'card'
ORDER BY rental_id;

-- NOT and NULL: NOT UNKNOWN is UNKNOWN, so NULLs are dropped either way
SELECT rental_id, payment_method
FROM rentals
WHERE payment_method = 'card';

SELECT rental_id, payment_method
FROM rentals
WHERE NOT payment_method = 'card';

-- the missing rentals (NULL payment_method) are in neither. To include them:
SELECT rental_id, payment_method
FROM rentals
WHERE payment_method <> 'card' OR payment_method IS NULL
ORDER BY rental_id;
