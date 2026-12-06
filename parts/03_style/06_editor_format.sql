SELECT
  s.name,
  count(*) rentals,
  sum(r.price_chf) revenue
FROM
  rentals r
    JOIN stations s
      ON r.start_station_id = s.station_id
WHERE
  r.ended_at IS NOT NULL
  AND r.price_chf > 0
GROUP BY
  s.name
ORDER BY
  revenue DESC;
