-- Part 9, ORDER BY: text, capital letters and umlauts
USE sql_playground.velo;

-- capital letters before small ones
SELECT DISTINCT city
FROM customers
ORDER BY city;

-- four lakes, one in lower case, one with an umlaut
SELECT lake
FROM VALUES
  ('Zugersee'),
  ('Ägerisee'),
  ('sempachersee'),
  ('Vierwaldstättersee') AS t(lake)
ORDER BY lake;

-- lower() helps with the capital letters only
SELECT lake
FROM VALUES
  ('Zugersee'),
  ('Ägerisee'),
  ('sempachersee'),
  ('Vierwaldstättersee') AS t(lake)
ORDER BY lower(lake);

-- the German collation helps with both
SELECT lake
FROM VALUES
  ('Zugersee'),
  ('Ägerisee'),
  ('sempachersee'),
  ('Vierwaldstättersee') AS t(lake)
ORDER BY lake COLLATE DE;
