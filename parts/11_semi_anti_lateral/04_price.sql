-- Part 11, LATERAL: the price that was valid on the day
USE sql_playground.velo;

-- the prices of a city bike
SELECT
  bike_type,
  valid_from,
  unlock_fee,
  price_per_30_min
FROM price_changes
WHERE bike_type = 'city'
ORDER BY valid_from;

-- the last price before or on the day of the rental
SELECT
  r.rental_id,
  b.bike_type,
  cast(r.started_at AS DATE) AS started_on,
  p.valid_from,
  p.unlock_fee,
  p.price_per_30_min
FROM rentals AS r
JOIN bikes AS b
  ON r.bike_id = b.bike_id
JOIN LATERAL (
  SELECT
    valid_from,
    unlock_fee,
    price_per_30_min
  FROM price_changes
  WHERE bike_type = b.bike_type
    AND valid_from <= cast(r.started_at AS DATE)
  ORDER BY valid_from DESC
  LIMIT 1
) AS p
WHERE r.rental_id BETWEEN 17 AND 20
ORDER BY r.rental_id;

-- one price per rental: rows and revenue stay
SELECT
  count(*) AS rows,
  sum(r.price_chf) AS revenue
FROM rentals AS r
JOIN bikes AS b
  ON r.bike_id = b.bike_id
JOIN LATERAL (
  SELECT valid_from
  FROM price_changes
  WHERE bike_type = b.bike_type
    AND valid_from <= cast(r.started_at AS DATE)
  ORDER BY valid_from DESC
  LIMIT 1
) AS p;

-- calculate every price again, and show those that differ
SELECT
  r.rental_id,
  r.price_chf,
  m.minutes,
  p.unlock_fee + ceil(m.minutes / 30) * p.price_per_30_min AS calculated
FROM rentals AS r
JOIN bikes AS b
  ON r.bike_id = b.bike_id
JOIN LATERAL (
  SELECT timestampdiff(MINUTE, r.started_at, r.ended_at) AS minutes
) AS m
JOIN LATERAL (
  SELECT
    unlock_fee,
    price_per_30_min
  FROM price_changes
  WHERE bike_type = b.bike_type
    AND valid_from <= cast(r.started_at AS DATE)
  ORDER BY valid_from DESC
  LIMIT 1
) AS p
WHERE NOT r.price_chf <=> p.unlock_fee + ceil(m.minutes / 30) * p.price_per_30_min;
