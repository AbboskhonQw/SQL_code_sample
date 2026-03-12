WITH date_diff_table AS 
  (SELECT 
      policy_holder_id,
      call_date,
      LAG(call_date) OVER(PARTITION BY policy_holder_id 
                          ORDER BY call_date) AS prev_call,
      DATE_PART('day',
                call_date - LAG(call_date) OVER(PARTITION BY policy_holder_id 
                                                ORDER BY call_date)) AS date_diff
    FROM 
      callers)
      
SELECT 
  COUNT(DISTINCT policy_holder_id)
FROM 
  date_diff_table
WHERE 
  date_diff < 7
