SELECT 
  ROUND(COUNT(*) FILTER(WHERE call_category IS NULL OR call_category='n/a')*100.0
   / COUNT(*), 1) AS uncategorised_call_pct
FROM 
  callers