USE sql_playground.velo;

-- LIKE: % matches any string (including empty), _ matches one character
SELECT name
FROM stations
WHERE name LIKE 'B%'
ORDER BY name;

-- underscore: exactly one character
SELECT name
FROM stations
WHERE name LIKE '______'
ORDER BY name;

-- % anywhere
SELECT first_name, last_name
FROM customers
WHERE last_name LIKE '%er'
ORDER BY last_name, first_name;

-- LIKE is case-sensitive in Databricks SQL (unlike PostgreSQL's ILIKE)
SELECT customer_id, city
FROM customers
WHERE city LIKE 'Luzern'
ORDER BY customer_id;

-- lowercase and UPPERCASE Luzern don't match
SELECT customer_id, city
FROM customers
WHERE city LIKE '%uzern%'
ORDER BY customer_id;

-- case-insensitive: lower() on both sides
SELECT customer_id, city
FROM customers
WHERE lower(city) = 'luzern'
ORDER BY customer_id;

-- or ILIKE, Databricks has it too
SELECT customer_id, city
FROM customers
WHERE city ILIKE 'luzern'
ORDER BY customer_id;

-- escape a literal % or _ with ESCAPE
-- (pick any single character as the escape, '/' here to keep the string plain)
-- "names that contain an underscore"
SELECT first_name, last_name
FROM customers
WHERE last_name LIKE '%/_%' ESCAPE '/';

-- RLIKE for real regex (and its alias REGEXP)
-- emails ending in example.com (no trailing spaces)
SELECT email
FROM customers
WHERE email RLIKE '@example\\.com$'
ORDER BY email;

-- whitespace around the email: regex with optional spaces
SELECT email
FROM customers
WHERE email RLIKE '^\\s*.+@example\\.com\\s*$'
ORDER BY email;

-- a quick anti-pattern: using LIKE where = would do
-- the first does a pattern match for no reason
SELECT customer_id FROM customers WHERE plan LIKE 'plus';
SELECT customer_id FROM customers WHERE plan = 'plus';
