WITH
pre_table AS 
  (SELECT
    DATE_PART('year', call_date) AS yr,
    DATE_PART('month', call_date) AS mth,
    COUNT(case_id) AS monthly_calls
  FROM 
    callers
  WHERE 
    call_duration_secs / 60.0 > 5
  GROUP BY 1, 2
  ORDER BY 1, 2)
  
SELECT 
  yr, 
  mth,
  ROUND(100.0 * (monthly_calls - LAG(monthly_calls) OVER(ORDER BY yr, mth)) 
    / LAG(monthly_calls) OVER(ORDER BY yr, mth), 1) AS long_calls_growth_pct
FROM  
  pre_table
ORDER BY 1, 2