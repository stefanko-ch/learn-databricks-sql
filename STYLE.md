# SQL style — a Databricks-first guide

A tight set of rules for writing SQL that's still readable a week later. Opinionated;
written for Databricks SQL, but most of it carries to Postgres, Snowflake, BigQuery
and friends.

## The short version

- Keywords UPPER, functions lower.
- Every clause on its own line, at the left edge.
- Multi-item `SELECT` list: one per line, 2-space indent, trailing comma.
- `AND` / `OR` at the start of a line, indented under `WHERE`.
- `JOIN` on its own line, `ON` indented below.
- `AS` always for aliases.
- Line length ≤ 100.
- One-line queries only for `SELECT name FROM table`.

Eight rules cover ~80% of the SQL you'll ever write. The rest of this file covers edge
cases, Databricks specifics, and why these choices.

## Why these rules

Four ideas drive everything below:

- **The reader is human.** The warehouse doesn't care; the next person does.
- **No colour.** Printouts, diffs, chat messages, PDF exports. The skeleton has to show
  through without syntax highlighting.
- **Consistency over cleverness.** Pick one way, apply it everywhere.
- **Fits on a phone.** 100 chars max, so it survives a narrow terminal and a PR review
  on a laptop.

## Case

### Keywords and types in UPPER

```
SELECT, FROM, WHERE, JOIN, ON, GROUP BY, HAVING, ORDER BY, LIMIT, QUALIFY,
WITH, UNION, INTERSECT, EXCEPT, CASE, WHEN, THEN, ELSE, END, AS, DISTINCT,
ALL, AND, OR, NOT, IS, NULL, TRUE, FALSE, IN, BETWEEN, LIKE, EXISTS, DESC, ASC,
INT, STRING, DECIMAL, DATE, TIMESTAMP, STRUCT, ARRAY, MAP
```

```sql
-- yes
SELECT id FROM users WHERE created_at IS NOT NULL;

-- no
select id from users where created_at is not null;
```

Reason: upper-case keywords show a query's shape even in grayscale.

### Functions in lower case

Built-in functions and UDFs all lower case: `count, sum, avg, min, max, coalesce, cast,
date_trunc, from_unixtime, regexp_extract, json_extract_scalar, array_agg, lag, lead,
row_number, rank, dense_rank`.

```sql
-- yes
SELECT count(*), coalesce(score, 0) FROM entries;

-- no
SELECT COUNT(*), COALESCE(score, 0) FROM entries;
```

Reason: `COUNT(*)` next to `SELECT` is noise; `count(*)` stays visually distinct from
the clause keywords around it.

### Identifiers: as the catalog has them

Table and column names as the catalog spells them — usually `snake_case`. Don't shout
them back; don't `camelCase` them.

```sql
-- yes
SELECT rental_id, started_at FROM rentals;

-- no
SELECT RENTAL_ID, STARTED_AT FROM RENTALS;
SELECT rentalId, startedAt FROM rentals;
```

### Literals: UPPER for NULL, TRUE, FALSE

```sql
-- yes
WHERE status = 'active' AND is_deleted = FALSE AND ended_at IS NOT NULL;

-- no
WHERE status = 'active' AND is_deleted = false AND ended_at is not null;
```

## Layout

### Clauses on their own line, at the left edge

Root clauses start on a new line, at column 1: `SELECT, FROM, WHERE, GROUP BY, HAVING,
QUALIFY, ORDER BY, LIMIT`, and the join clauses `JOIN, LEFT JOIN, RIGHT JOIN, INNER
JOIN, CROSS JOIN, LEFT ANTI JOIN, LEFT SEMI JOIN`.

```sql
-- yes
SELECT name
FROM stations
WHERE postal_code = 6004
ORDER BY name;

-- no (right-aligned "river")
SELECT name
  FROM stations
 WHERE postal_code = 6004
 ORDER BY name;
```

Reason: a left edge is one column to scan. A river shifts as soon as a longer keyword
(`LEFT ANTI JOIN`, `QUALIFY`, `|>`) appears, and every query above has to be realigned.

### The SELECT list

One item: same line as `SELECT`.

```sql
SELECT count(*) FROM rentals;
```

Two or more items: one per line, 2-space indent, comma at end of line.

```sql
SELECT
  rental_id,
  started_at,
  ended_at,
  price_chf
FROM rentals;
```

Reason: trailing commas diff cleanly — adding a column changes one line, not two.
Leading commas (`, rental_id`) catch missing commas earlier but look odd and lose
against `git diff`.

### WHERE with multiple conditions

First condition on the `WHERE` line. Further conditions start a new line, prefixed
with `AND` / `OR`, indented 2 spaces under `WHERE`.

```sql
-- yes
WHERE status = 'active'
  AND created_at >= '2026-01-01'
  AND country = 'CH';

-- no (first condition on its own line too)
WHERE
  status = 'active'
  AND created_at >= '2026-01-01';

-- no (AND at end of line)
WHERE status = 'active' AND
  created_at >= '2026-01-01';
```

Reason: operators at the start of a line let the eye scan the connective (`AND` vs
`OR`) immediately. The first condition stays with `WHERE` to save a line when there's
only one.

A common variant while iterating: start with `WHERE 1 = 1` so every condition is an
`AND ...` and can be commented out individually.

```sql
WHERE 1 = 1
  AND ended_at IS NOT NULL
  -- AND price_chf > 0
  AND start_station_id = 3;
```

Strip it before committing — the tautology reads like leftover debug code in a
finished statement.

### JOIN and ON

`JOIN` on its own line. `ON` on the next line, 2-space indent.

```sql
SELECT r.rental_id, s.name
FROM rentals AS r
JOIN stations AS s
  ON r.start_station_id = s.station_id;
```

Multi-condition `ON`:

```sql
JOIN price_changes AS pc
  ON pc.bike_type = b.bike_type
  AND pc.valid_from <= cast(r.started_at AS DATE);
```

Reason: a join is two things — which table, and how. Both deserve a line. Keeps
left-edge alignment with every other clause.

### GROUP BY and ORDER BY by name, not position

```sql
-- yes
SELECT country, count(*) AS users
FROM users
GROUP BY country
ORDER BY country;

-- no (positions)
GROUP BY 1
ORDER BY 1;
```

Reason: positions break when the `SELECT` list changes order. Names survive refactors.

Exception: a quick ad-hoc query in the SQL editor — fine. Not in a scheduled job.

### Aliases: AS always

Column aliases and table aliases both with `AS`.

```sql
-- yes
SELECT count(*) AS orders FROM orders AS o;

-- no
SELECT count(*) orders FROM orders o;
```

Reason: catches missing commas. Without `AS`:

```sql
-- intended two columns, forgot the comma
SELECT first_name last_name FROM users;
-- → one column, aliased "last_name". Silent.
```

Exception: the part of the series that explains `AS` must show it is optional.

### Line length

Soft limit 100, hard limit 120.

```sql
-- yes (wraps at the clause boundary)
WHERE started_at >= '2026-01-01'
  AND customer_id IN (SELECT customer_id FROM premium_customers)
  AND country = 'CH';

-- no (one long WHERE)
WHERE started_at >= '2026-01-01' AND customer_id IN (SELECT customer_id FROM premium_customers) AND country = 'CH';
```

### One-line queries

Only when **all** of:

- one item in the `SELECT` list, and
- one `FROM`, and
- nothing else (no `WHERE`, no `JOIN`, no `GROUP BY`).

```sql
-- yes
SELECT name FROM stations;
SELECT count(*) FROM rentals;

-- no
SELECT name, capacity FROM stations WHERE postal_code = 6004;
```

### Parentheses (subqueries, grouped expressions)

Opening at the end of the line, body indented, closing on its own line.

```sql
SELECT
  customer_id,
  (
    SELECT count(*)
    FROM rentals AS r
    WHERE r.customer_id = c.customer_id
  ) AS rentals
FROM customers AS c;
```

Short expressions stay on one line:

```sql
SELECT (a + b) / c AS rate FROM metrics;
```

### CASE expressions

Multi-line for anything with more than one `WHEN`.

```sql
SELECT
  rental_id,
  CASE
    WHEN price_chf < 10 THEN 'cheap'
    WHEN price_chf < 25 THEN 'standard'
    ELSE 'premium'
  END AS tier
FROM rentals;
```

Single `WHEN`, short: one line is fine.

```sql
SELECT CASE WHEN ended_at IS NULL THEN 'open' ELSE 'closed' END AS status FROM rentals;
```

### IN lists

Short (≤ 5 items): one line.

```sql
WHERE country IN ('CH', 'DE', 'AT', 'FR', 'IT');
```

Long: one group per line, 2-space indent.

```sql
WHERE country IN (
  'CH', 'DE', 'AT',
  'FR', 'IT', 'ES',
  'PT', 'BE', 'NL'
);
```

A subquery as the `IN` source — always multi-line:

```sql
WHERE customer_id IN (
  SELECT customer_id
  FROM customers
  WHERE plan = 'premium'
);
```

### BETWEEN

Short: one line.

```sql
WHERE started_at BETWEEN '2026-01-01' AND '2026-01-31';
```

Long (expressions on either side): break after `BETWEEN`, align `AND` under it.

```sql
WHERE started_at BETWEEN date_trunc('month', current_date() - interval 1 month)
                     AND current_date();
```

### Window functions (OVER)

`OVER` on the same line as the function when short.

```sql
SELECT
  rental_id,
  row_number() OVER (PARTITION BY customer_id ORDER BY started_at) AS rn
FROM rentals;
```

Long `OVER`: break after `OVER (`, indent 2, close on its own line.

```sql
SELECT
  rental_id,
  row_number() OVER (
    PARTITION BY customer_id, payment_method
    ORDER BY started_at DESC
  ) AS rn
FROM rentals;
```

### VALUES

One row per line, 2-space indent, column names after the closing paren with `AS t(...)`.

```sql
SELECT * FROM VALUES
  ('Bahnhof', 24),
  ('Schwanenplatz', 16),
  ('Allmend', 20)
AS t(station, capacity);
```

Short, one or two rows: one line.

```sql
SELECT * FROM VALUES (1, 'a'), (2, 'b') AS t(id, name);
```

### Trailing semicolon

Always. One statement, one `;`.

```sql
SELECT count(*) FROM rentals;
```

Reason: scripts of several statements need them; editors that don't need them ignore
the one you wrote. Habit saves the next copy-paste.

## Naming

### Table aliases

Short. One letter when the table name starts with it; two or three when ambiguous.

```sql
-- yes
FROM rentals AS r
JOIN stations AS s       ON s.station_id = r.start_station_id
JOIN bikes AS b          ON b.bike_id = r.bike_id
JOIN price_changes AS pc ON pc.bike_type = b.bike_type

-- no
FROM rentals AS rentals_table   -- not an alias
FROM rentals AS x               -- meaningless
```

Reuse the same alias for the same table across the project. `rentals` is always `r`.
`stations` is always `s`. Reduces mental load.

### Column aliases

`snake_case`, descriptive, short enough to type.

```sql
-- yes
SELECT count(*) AS rentals, sum(price_chf) AS revenue_chf FROM rentals;

-- no
SELECT count(*) AS "Number Of Rentals", sum(price_chf) AS r FROM rentals;
```

Avoid single-letter aliases (`c`, `n`, `r`) — they collide with table aliases.

### CTE names

`snake_case`, describe the **result**, not the operation.

```sql
-- yes
WITH active_rentals AS (
  SELECT * FROM rentals WHERE ended_at IS NULL
),
rentals_per_station AS (
  SELECT start_station_id, count(*) AS n
  FROM active_rentals
  GROUP BY start_station_id
)
SELECT * FROM rentals_per_station;

-- no
WITH cte1 AS (...),
cte2 AS (...)
SELECT * FROM cte2;
```

### Qualified names

Always `catalog.schema.table` in DDL and in scheduled jobs. `USE catalog.schema;` plus
unqualified names is fine in a notebook that's one job.

```sql
-- in a job
CREATE TABLE workspace.main.orders_summary AS
SELECT ...;

-- in a notebook
USE workspace.main;
SELECT ... FROM orders;
```

Reason: a scheduled job runs in whatever session it gets. Unqualified names depending
on a `USE` that ran in a different session are a quiet trap.

### Quoting

Backticks only when the name demands them (reserved word, hyphen, space).

```sql
-- reserved word
SELECT `order` FROM meta;

-- normal column
SELECT order_number FROM orders;
```

Prefer renaming the column to an unquoted name over keeping a backtick-dependent one.

## Structure

### CTE over subquery

Any subquery used more than once, or longer than three lines, lifts to a CTE.

```sql
-- yes
WITH last_rental AS (
  SELECT customer_id, max(started_at) AS last_at
  FROM rentals
  GROUP BY customer_id
)
SELECT c.name, lr.last_at
FROM customers AS c
JOIN last_rental AS lr
  ON lr.customer_id = c.customer_id;

-- no
SELECT c.name,
  (SELECT max(started_at) FROM rentals WHERE customer_id = c.customer_id) AS last_at
FROM customers AS c;
```

Reason: CTEs read top-down and show up in query plans with names.

### Many small CTEs over one big one

Each CTE does one thing. Chain them.

```sql
WITH
  valid_rentals AS (
    SELECT *
    FROM rentals
    WHERE ended_at IS NOT NULL
  ),
  rental_hours AS (
    SELECT
      rental_id,
      (unix_timestamp(ended_at) - unix_timestamp(started_at)) / 3600 AS hours
    FROM valid_rentals
  ),
  station_hours AS (
    SELECT r.start_station_id, sum(rh.hours) AS total_hours
    FROM rentals AS r
    JOIN rental_hours AS rh USING (rental_id)
    GROUP BY r.start_station_id
  )
SELECT *
FROM station_hours
ORDER BY total_hours DESC;
```

Reason: each CTE is independently runnable in the editor during debugging.

### QUALIFY over subquery with row_number

Databricks has `QUALIFY`. Use it.

```sql
-- yes
SELECT customer_id, rental_id, started_at
FROM rentals
QUALIFY row_number() OVER (PARTITION BY customer_id ORDER BY started_at DESC) = 1;

-- no
SELECT customer_id, rental_id, started_at
FROM (
  SELECT
    customer_id,
    rental_id,
    started_at,
    row_number() OVER (PARTITION BY customer_id ORDER BY started_at DESC) AS rn
  FROM rentals
)
WHERE rn = 1;
```

### Explicit JOIN over implicit

Never `FROM a, b WHERE a.id = b.id`. Always `JOIN ... ON`.

```sql
-- yes
SELECT * FROM a JOIN b ON a.id = b.id;

-- no (ANSI-83 syntax; reads like an accidental cartesian product)
SELECT * FROM a, b WHERE a.id = b.id;
```

Exception: when demonstrating a legacy or a deliberate cartesian — and labelled.

### USING vs ON

`USING` when the column name matches on both sides.

```sql
-- yes
FROM rentals JOIN customers USING (customer_id)

-- also fine
FROM rentals AS r
JOIN customers AS c
  ON r.customer_id = c.customer_id
```

`USING` reduces noise; the result has one `customer_id` column, not two.

### UNION ALL over UNION

`UNION` deduplicates and is slow. If you want all rows (the common case), say so.

```sql
-- yes
SELECT * FROM a UNION ALL SELECT * FROM b;

-- UNION (deduped) only when you actually need unique rows
SELECT customer_id FROM orders
UNION
SELECT customer_id FROM leads;
```

## Databricks-specific

### QUALIFY

See above. Databricks has it; most dialects don't. Use it when you can.

### Pipe syntax (`|>`)

Reads left-to-right as the data flows.

```sql
FROM rentals
|> WHERE ended_at IS NOT NULL
|> AGGREGATE sum(price_chf) AS revenue
   GROUP BY customer_id
|> ORDER BY revenue DESC
|> LIMIT 10;
```

Use it when you're building up a query step by step or when the pipeline reads better
than the nested-CTE version. Mix with classic SELECT where both halves are clearer.

Not in scheduled jobs yet — tooling (BI, dbt, lineage) still catches up.

### FROM-first

Databricks accepts `FROM` before `SELECT`.

```sql
FROM rentals
SELECT customer_id, count(*) AS n
GROUP BY customer_id;
```

Use it when the query is "data first" — the subject is the table, the columns are
secondary. Not for stable scheduled jobs; most tooling still assumes `SELECT`-first.

### SELECT * EXCEPT

`*` with `EXCEPT` names the columns to drop, not to keep.

```sql
-- yes (three columns to drop, eight to keep)
SELECT * EXCEPT (created_at, updated_at, deleted_at) FROM users;

-- no (eight to keep, verbose and brittle)
SELECT id, email, name, country, plan, ... FROM users;
```

### Struct and nested fields

Dot notation. The velo tables are flat, so the examples build a struct with `named_struct`:

```sql
SELECT a.city, a.postal_code
FROM VALUES (named_struct('city', 'Luzern', 'postal_code', 6004, 'country', 'CH')) AS t(a);

-- EXCEPT works on nested fields too
SELECT * EXCEPT (a.country)
FROM VALUES (named_struct('city', 'Luzern', 'postal_code', 6004, 'country', 'CH')) AS t(a);
```

### LATERAL VIEW EXPLODE

Velo has no array columns, so the examples build one with `VALUES`. Classic form:

```sql
SELECT id, tag
FROM VALUES (1, array('new', 'checked')), (2, array('promo')) AS r(id, tags)
LATERAL VIEW explode(r.tags) tt AS tag;
```

Modern form:

```sql
SELECT id, tt.tag
FROM VALUES (1, array('new', 'checked')), (2, array('promo')) AS r(id, tags),
     LATERAL (SELECT explode(r.tags) AS tag) AS tt;
```

Pick one per project; the modern form composes better with multiple expansions.

### MERGE

```sql
MERGE INTO target AS t
USING source AS s
  ON t.id = s.id
WHEN MATCHED THEN UPDATE SET
  t.name = s.name,
  t.updated_at = current_timestamp()
WHEN NOT MATCHED THEN INSERT (id, name, created_at) VALUES (
  s.id,
  s.name,
  current_timestamp()
);
```

- `INTO` and `USING` on their own lines.
- `ON` indented below.
- Each `WHEN ... THEN` starts a new line.
- `SET` / `VALUES` fields one per line when more than two.

### COPY INTO

```sql
COPY INTO workspace.main.events
FROM '/Volumes/raw/events/'
FILEFORMAT = JSON
FORMAT_OPTIONS ('mergeSchema' = 'true')
COPY_OPTIONS ('mergeSchema' = 'true');
```

Each option block on its own line.

### Date and timestamp literals

Typed literals: `date '2026-01-01'`, `timestamp '2026-01-01 00:00:00'`.

```sql
-- yes
WHERE started_at >= timestamp '2026-01-01 00:00:00';

-- no (implicit string → timestamp cast)
WHERE started_at >= '2026-01-01';
```

Interval literals in lower case:

```sql
WHERE started_at >= current_timestamp() - interval 7 days;
```

## NULL handling

### IS NULL / IS NOT NULL, never = NULL

```sql
-- yes
WHERE ended_at IS NULL;
WHERE ended_at IS NOT NULL;

-- no (always returns NULL, never TRUE)
WHERE ended_at = NULL;
```

### COALESCE over IFNULL / NVL

ANSI-standard, variadic, portable.

```sql
-- yes
SELECT coalesce(last_name, first_name, 'anon') AS name FROM customers;

-- no (only two arguments)
SELECT ifnull(last_name, first_name) AS name FROM customers;
```

### NULL-safe equality (<=>)

Use when you need `NULL = NULL` to be TRUE (joining on nullable keys, deduping).

```sql
-- joins rows with NULL keys on both sides
SELECT * FROM a JOIN b ON a.key <=> b.key;
```

### GROUP BY includes NULL as a group

Know it. Document it.

```sql
-- NULLs form one group
SELECT country, count(*) FROM users GROUP BY country;
```

To exclude:

```sql
SELECT country, count(*)
FROM users
WHERE country IS NOT NULL
GROUP BY country;
```

## Comments

### Why, not what

Explain the choice, the constraint, the surprise. Never the obvious.

```sql
-- yes: why
-- A cancelled rental has ended_at IS NULL; count the cancellations as 0, not NULL,
-- so a station with only cancellations still shows up in the aggregate.
SELECT station_id, coalesce(count(rental_id), 0) AS n
FROM rentals
GROUP BY station_id;

-- no: what
-- select station_id and count of rentals, grouped by station
SELECT station_id, count(*) FROM rentals GROUP BY station_id;
```

### Header comment for scripts

Multi-statement file: a block at the top saying what and why.

```sql
-- Nightly aggregate of rentals by station.
-- Writes workspace.main.rentals_by_station_daily, partitioned by date.
-- Idempotent: safe to re-run for any date; MERGE on (station_id, date).

USE workspace.main;

MERGE INTO rentals_by_station_daily AS t
USING ...
```

### Inline for magic numbers

```sql
-- 24 h = premium tariff kicks in
WHERE rental_duration_hours > 24;
```

### Not inline for the obvious

```sql
-- no
WHERE status = 'active';  -- only active rentals
```

## Anti-patterns

### SELECT * in production

In an exploration query: fine. In a view, a CTE used downstream, a scheduled job, or a
`MERGE` source: no. Schema changes upstream silently break everything that depends on
column position.

```sql
-- yes (one-off)
SELECT * FROM rentals LIMIT 10;

-- no (view)
CREATE VIEW v_rentals AS SELECT * FROM rentals;
```

### Implicit joins

```sql
-- no
SELECT * FROM a, b WHERE a.id = b.id;
```

ANSI-83. Looks like a cartesian product someone filtered after the fact — because it
is one.

### Correlated subqueries where a JOIN works

```sql
-- no (runs the subquery once per row)
SELECT c.name,
  (SELECT count(*) FROM rentals AS r WHERE r.customer_id = c.customer_id) AS n
FROM customers AS c;

-- yes
SELECT c.name, coalesce(r.n, 0) AS n
FROM customers AS c
LEFT JOIN (
  SELECT customer_id, count(*) AS n
  FROM rentals
  GROUP BY customer_id
) AS r
  ON r.customer_id = c.customer_id;
```

### OR instead of IN

```sql
-- no
WHERE country = 'CH' OR country = 'DE' OR country = 'AT';

-- yes
WHERE country IN ('CH', 'DE', 'AT');
```

### Deprecated syntax

- `COUNT(1)` → `count(*)`. Same plan; `count(*)` is clearer.
- `NVL(x, y)` → `coalesce(x, y)`.
- `DECODE(...)` → `CASE WHEN ... THEN ... END`.

## SQLFluff

Config file `.sqlfluff` in the project root:

```ini
[sqlfluff]
dialect = databricks
rules = layout, capitalisation
max_line_length = 100

[sqlfluff:indentation]
indent_unit = space
tab_space_size = 2

[sqlfluff:rules:capitalisation.keywords]
capitalisation_policy = upper

[sqlfluff:rules:capitalisation.functions]
extended_capitalisation_policy = lower

[sqlfluff:rules:capitalisation.literals]
capitalisation_policy = upper

[sqlfluff:rules:capitalisation.types]
extended_capitalisation_policy = upper

[sqlfluff:rules:capitalisation.identifiers]
extended_capitalisation_policy = consistent
```

Run on the whole folder:

```bash
sqlfluff lint parts/
sqlfluff fix parts/
```

### Known gaps

SQLFluff 4.5.0 cannot parse:

- `TABLE name` as a query
- `FROM` first
- Pipe syntax (`|>`)
- `SELECT * EXCEPT (col)` as function arguments

Files that are *supposed* to be invalid (teaching examples of what not to do) go in
an `_ignore/` directory, excluded via `.sqlfluffignore`.

### The one rule SQLFluff disagrees with

SQLFluff wants the first `WHERE` condition on a new line too:

```sql
WHERE
  r.ended_at IS NOT NULL
  AND r.price_chf > 0;
```

This guide puts it on the `WHERE` line:

```sql
WHERE r.ended_at IS NOT NULL
  AND r.price_chf > 0;
```

No sqlfluff setting flips this. Live with it; the `LT02` warning on line N of each
such query is expected.

## References

Guides this one borrows from, roughly in the order it borrows:

- [Mozilla SQL Style Guide](https://docs.telemetry.mozilla.org/concepts/sql_style.html)
  — layout, left edge, UPPER keywords, lower functions.
- [Matt Mazur](https://github.com/mattm/sql-style-guide) — CTEs, trailing commas.
- [GitLab Data Team](https://handbook.gitlab.com/handbook/enterprise-data/platform/sql-style-guide/)
  — comprehensive dos and don'ts.
- [dbt Labs](https://docs.getdbt.com/best-practices/how-we-style/2-how-we-style-our-sql)
  — CTE patterns.
- [Simon Holywell](https://www.sqlstyle.guide/) — the river style, to know what this
  guide rejects and why.
- [Kickstarter](https://gist.github.com/fredbenenson/7bb92718e19138c20591) — CTEs early
  and often.

Databricks-specific:

- [Databricks SQL reference](https://docs.databricks.com/sql/language-manual/)
- [QUALIFY clause](https://docs.databricks.com/aws/en/sql/language-manual/sql-ref-syntax-qry-select-qualify.html)
- [Pipe syntax (|>)](https://docs.databricks.com/aws/en/sql/language-manual/sql-ref-syntax-qry-select-pipe.html)
- [Custom format SQL statements](https://docs.databricks.com/aws/en/sql/user/sql-editor/custom-format)
