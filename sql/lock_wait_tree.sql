WITH waits AS (
  SELECT pid, unnest(pg_blocking_pids(pid)) AS blocker
  FROM pg_stat_activity
  WHERE application_name = 'mail-header-ingest'
), dedup AS (
  SELECT pid, blocker, lag(blocker) OVER (ORDER BY pid, blocker) AS prev
  FROM waits
)
SELECT coalesce(json_agg(json_build_object('pid', pid, 'blocker', blocker)), '[]'::json)
FROM dedup
WHERE blocker IS DISTINCT FROM prev;