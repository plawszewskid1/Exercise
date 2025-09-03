WITH map_dist AS (
  SELECT DISTINCT dimension_1, correct_dimension_2
  FROM TableMAP
),

mapped_A AS (
  SELECT a.dimension_1,
         m.correct_dimension_2 AS dimension_2,
         a.measure_1
  FROM TableA a
  INNER JOIN map_dist m
          ON m.dimension_1 = a.dimension_1
),

mapped_B AS (
  SELECT b.dimension_1,
         m.correct_dimension_2 AS dimension_2,
         b.measure_2
  FROM TableB b
  INNER JOIN map_dist m
          ON m.dimension_1 = b.dimension_1
),

agg_A AS (
  SELECT dimension_1, dimension_2, SUM(measure_1) AS measure_1
  FROM mapped_A
  GROUP BY dimension_1, dimension_2
),

agg_B AS (
  SELECT dimension_1, dimension_2, SUM(measure_2) AS measure_2
  FROM mapped_B
  GROUP BY dimension_1, dimension_2
)

SELECT
  a.dimension_1,
  a.dimension_2,
  COALESCE(a.measure_1, 0) AS measure_1,
  COALESCE(b.measure_2, 0) AS measure_2
FROM agg_A a
LEFT JOIN agg_B b
  ON b.dimension_1 = a.dimension_1
 AND b.dimension_2 = a.dimension_2

UNION ALL

SELECT
  b.dimension_1,
  b.dimension_2,
  0 AS measure_1,
  COALESCE(b.measure_2, 0) AS measure_2
FROM agg_B b
LEFT JOIN agg_A a
  ON a.dimension_1 = b.dimension_1
 AND a.dimension_2 = b.dimension_2
WHERE a.dimension_1 IS NULL

ORDER BY dimension_1, dimension_2;
