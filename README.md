# Learn Databricks SQL

The code of the blog series **Learn Databricks SQL** on [Medium](https://stefanko-ch.medium.com/learn-databricks-sql-part-1-why-and-the-data-well-use-a0c5480da50c).

Every part of the series takes one piece of Databricks SQL and runs it, with its variations, on the same small
tables. This repository has the SQL of every part, and next to every `.sql` file what a Databricks SQL warehouse
returned for it: the result, or the error message.

![The six tables of the sample data velo as an entity-relationship diagram](parts/01_intro/figure.svg)

## Get started

You need a Databricks workspace with a SQL warehouse. [Databricks Free Edition](https://docs.databricks.com/aws/en/getting-started/free-edition)
is enough.

1. In your workspace, open **Workspace**, click **Create** > **Git folder** and paste the URL of this repository:
   `https://github.com/stefanko-ch/learn-databricks-sql`. That copies the repository into your workspace.
2. Open `setup/00_velo.sql`. It opens in the SQL editor. In the compute selector at the top right, choose your
   **SQL warehouse** (the file starts on "Serverless"), then click **Run**. The script creates the catalog
   `sql_playground` and, in it, the schema `velo` with the sample data.
3. Do the same with `setup/01_kino.sql`. It creates the schema `kino` with the data for the exercises.
4. Open a file under `parts/`, run `USE sql_playground.velo;` and then its statements.

Both scripts use `CREATE OR REPLACE TABLE`. Running one again resets its data.

## The data

Two small datasets, both made up, both set in Lucerne. Every row is written out in the setup scripts, nothing is
random. Some rows are missing something or are wrong on purpose: that's where SQL gets interesting.

| Schema | What | Tables |
|---|---|---|
| `sql_playground.velo` | a bike rental, used in the examples of the articles | `stations` (6 rows), `bikes` (12), `customers` (10), `price_changes` (6), `rentals` (30), `rentals_raw` (30) |
| `sql_playground.kino` | a cinema, used in the exercises | `movies` (8), `screens` (4), `members` (8), `screenings` (12), `tickets` (28) |

Part 1 of the series shows every table and its odd rows.

![The five tables of the exercise data kino as an entity-relationship diagram](parts/01_intro/kino.svg)

## The parts

| Part | Article | Code |
|---|---|---|
| 1 | [Why, and the data we'll use](https://stefanko-ch.medium.com/learn-databricks-sql-part-1-why-and-the-data-well-use-a0c5480da50c) | [`parts/01_intro/`](parts/01_intro/) |
| 2 | [Where and how to run it](https://stefanko-ch.medium.com/learn-databricks-sql-part-2-where-and-how-to-run-it-79874cf3933d) | [`parts/02_where_to_run/`](parts/02_where_to_run/) |
| 3 | [A SQL style, and why this one](https://stefanko-ch.medium.com/learn-databricks-sql-part-3-a-sql-style-and-why-this-one-659cedbd156c) | [`parts/03_style/`](parts/03_style/) |
| 4 | [The SELECT list: columns, expressions, aliases, DISTINCT](https://stefanko-ch.medium.com/learn-databricks-sql-part-4-the-select-list-columns-expressions-aliases-distinct-c73651a3cd20) | [`parts/04_select_list/`](parts/04_select_list/) |
| 5 | [The star: *, EXCEPT, structs](https://stefanko-ch.medium.com/learn-databricks-sql-part-5-the-star-except-structs-24fe1cc94530) | [`parts/05_star/`](parts/05_star/) |
| 6 | [VALUES, TABLE and FROM first](https://stefanko-ch.medium.com/learn-databricks-sql-part-6-values-table-and-from-first-f21b577ebd93) | [`parts/06_values_table_from/`](parts/06_values_table_from/) |
| 7 | [WHERE: filters, NULLs, and the traps](https://stefanko-ch.medium.com/learn-databricks-sql-part-7-where-filters-nulls-and-the-traps-dfc4e89dd543) | [`parts/07_where/`](parts/07_where/) |
| 8 | [GROUP BY and HAVING](https://stefanko-ch.medium.com/learn-databricks-sql-part-8-group-by-and-having-45d4516f6967) | [`parts/08_group_by/`](parts/08_group_by/) |
| 9 | [ORDER BY, LIMIT and OFFSET](https://stefanko-ch.medium.com/learn-databricks-sql-part-9-order-by-limit-and-offset-14f21fc9f207) | [`parts/09_order_by/`](parts/09_order_by/) |
| 10 | [JOIN: inner, left, right, full, cross](https://stefanko-ch.medium.com/learn-databricks-sql-part-10-join-inner-left-right-full-cross-a9fa6ae76320) | [`parts/10_join/`](parts/10_join/) |
| 11 | [SEMI JOIN, ANTI JOIN and LATERAL](https://stefanko-ch.medium.com/learn-databricks-sql-part-11-semi-join-anti-join-and-lateral-1d0fb9ea41e5) | [`parts/11_semi_anti_lateral/`](parts/11_semi_anti_lateral/) |
| 12 | [ROLLUP, CUBE and GROUPING SETS](https://stefanko-ch.medium.com/learn-databricks-sql-part-12-rollup-cube-and-grouping-sets-a38b6642bab1) | [`parts/12_rollup_cube/`](parts/12_rollup_cube/) |
| 13 | [UNION, INTERSECT and EXCEPT](https://stefanko-ch.medium.com/learn-databricks-sql-part-13-union-intersect-and-except-d74b9b35003e) | [`parts/13_set_operators/`](parts/13_set_operators/) |
| 14 | [Subqueries and WITH](https://stefanko-ch.medium.com/learn-databricks-sql-part-14-subqueries-and-with-0690ae25e8dd) | [`parts/14_subqueries_ctes/`](parts/14_subqueries_ctes/) |

## Exercises

Every article ends with a few exercises on `sql_playground.kino`. Each one shows the result you should get, so you
can check yourself. There are no solutions in this repository.

## What's in here

| Folder | Content |
|---|---|
| [`setup/`](setup/) | The two scripts that create the data. |
| [`parts/`](parts/) | One folder per part. Each `.sql` file has a `.result.json` next to it with the result or the error of every statement, as it came back from the warehouse. A statement marked `-- @expect-error` is supposed to fail. |
| [`STYLE.md`](STYLE.md) | How the SQL here is formatted. `.sqlfluff` has the same rules for SQLFluff. |

## Licence

[MIT](LICENSE) – © 2026 Stefan Koch
