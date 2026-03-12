SELECT 
  ROUND(SUM(run_time) / (3600*24)) AS total_uptime_days
FROM 
  (SELECT 
    server_id,
    session_status,
    status_time,
    EXTRACT(EPOCH FROM status_time - prev_time) AS run_time
  FROM
    (SELECT 
      server_id,
      session_status,
      status_time,
      LAG(status_time) OVER(PARTITION BY server_id ORDER BY status_time) 
        AS prev_time
    FROM 
      server_utilization) AS t1
  WHERE 
    session_status = 'stop') AS t2