WITH clock AS (SELECT 90 AS cutoff),
ranked AS (
  SELECT s.*, cutoff, ROW_NUMBER() OVER (
    PARTITION BY parcel ORDER BY event_min DESC, scan_id DESC
  ) AS rn
  FROM scans s CROSS JOIN clock WHERE event_min <= cutoff
), cohort AS (
  SELECT depot,
    CASE WHEN state = 'delivered' AND event_min <= due_min THEN 1 ELSE 0 END AS met,
    CASE WHEN state <> 'delivered' THEN 1 ELSE 0 END AS outstanding
  FROM ranked WHERE rn = 1 AND due_min < cutoff
)
SELECT depot, COUNT(*) AS due, SUM(met) AS on_time, SUM(outstanding) AS overdue,
       COUNT(*) - SUM(met) - SUM(outstanding) AS late,
       ROUND(100.0 * SUM(met) / COUNT(*), 2) AS sla_pct
FROM cohort GROUP BY depot ORDER BY depot;
