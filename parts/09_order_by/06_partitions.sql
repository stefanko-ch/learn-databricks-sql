-- Part 9, SORT BY, DISTRIBUTE BY and CLUSTER BY: sorted within a partition
USE sql_playground.velo;

-- three partitions, each one sorted
SELECT
  spark_partition_id() AS partition,
  bike_id,
  purchase_price
FROM (
  SELECT /*+ REPARTITION(3) */
    *
  FROM bikes
)
SORT BY purchase_price;

-- DISTRIBUTE BY: the same type always goes into the same partition
SELECT
  spark_partition_id() AS partition,
  bike_type,
  bike_id
FROM (
  SELECT *
  FROM bikes
  DISTRIBUTE BY bike_type
)
SORT BY bike_id DESC;

-- three partitions by type, asked for with the hint
SELECT
  spark_partition_id() AS partition,
  bike_type,
  bike_id
FROM (
  SELECT /*+ REPARTITION(3, bike_type) */
    *
  FROM bikes
)
SORT BY bike_id DESC;

-- CLUSTER BY is short for DISTRIBUTE BY and SORT BY with the same column
SELECT
  bike_type,
  bike_id
FROM bikes
CLUSTER BY bike_type;

-- not together with ORDER BY
-- @expect-error
SELECT bike_id
FROM bikes
ORDER BY bike_id
SORT BY bike_id;

-- a subquery with ORDER BY: the plan has no sort
-- @no-result
EXPLAIN
SELECT
  bike_type,
  count(*) AS bikes
FROM (
  SELECT *
  FROM bikes
  ORDER BY purchase_price DESC
)
GROUP BY bike_type;
