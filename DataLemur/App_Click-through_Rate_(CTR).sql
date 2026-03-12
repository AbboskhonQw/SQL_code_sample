SELECT 
  app_id,
  ROUND(COUNT(timestamp) FILTER (WHERE event_type='click') * 100.0 
    / COUNT(timestamp) FILTER(WHERE event_type='impression'), 2) AS ctr
FROM events
WHERE DATE_PART('year', timestamp) = 2022
GROUP BY app_id;