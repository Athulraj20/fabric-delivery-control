-- Analyticliya | Delivery promises lab | SQLite 3
-- Paste into a local SQLite session. Synthetic rows only, no tables created.
-- Predictions at 14:00 (840 minutes): North 60% due / 100% completed,
-- South 80% due / 80% completed. Change the cutoff to 870 and repeat.
WITH
params(cutoff) AS (VALUES (840)),
depots(depot) AS (VALUES ('North'), ('South')),
ids(parcel) AS (VALUES (1),(2),(3),(4),(5),(6),(7),(8),(9),(10)),
manifest AS (
  SELECT depot, parcel, 720 AS due FROM depots CROSS JOIN ids
),
scans AS (
  SELECT 'North' AS depot, parcel, 700 AS delivered, 710 AS received
  FROM ids WHERE parcel <= 6
  UNION ALL SELECT 'North', 1, 700, 712  -- repeated scan
  UNION ALL SELECT 'North', 7, 750, 870 -- late delivery, delayed report
  UNION ALL SELECT 'South', parcel, CASE WHEN parcel <= 8 THEN 700 ELSE 750 END, 760
  FROM ids
),
known AS (
  SELECT depot, parcel, MIN(delivered) AS first_delivery
  FROM scans CROSS JOIN params WHERE received <= cutoff
  GROUP BY depot, parcel
),
counts AS (
  SELECT m.depot, COUNT(*) AS due_count, COUNT(k.first_delivery) AS complete,
         SUM(CASE WHEN k.first_delivery <= m.due THEN 1 ELSE 0 END) AS on_time
  FROM manifest m CROSS JOIN params
  LEFT JOIN known k ON m.depot = k.depot AND m.parcel = k.parcel
  WHERE m.due <= cutoff
  GROUP BY m.depot
)
SELECT depot, due_count, on_time, complete - on_time AS late,
       due_count - complete AS open_count,
       ROUND(100.0 * on_time / NULLIF(due_count, 0), 1) AS due_pct,
       ROUND(100.0 * on_time / NULLIF(complete, 0), 1) AS completed_pct
FROM counts ORDER BY depot;
