SELECT 
  age_bucket,
  ROUND(SUM(time_spent) FILTER(WHERE activity_type = 'send') * 100.0 /
        (SUM(time_spent) FILTER(WHERE activity_type = 'send') +
        SUM(time_spent) FILTER(WHERE activity_type = 'open')), 2) AS send_perc,
  ROUND(SUM(time_spent) FILTER(WHERE activity_type = 'open') * 100.0 /
      (SUM(time_spent) FILTER(WHERE activity_type = 'send') +
      SUM(time_spent) FILTER(WHERE activity_type = 'open')), 2) AS open_perc
FROM 
  activities 
  JOIN age_breakdown 
  USING(user_id)
GROUP BY 1