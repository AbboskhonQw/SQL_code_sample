SELECT 
  7 AS "mth",
  COUNT(DISTINCT user_id) AS monthly_active_users
FROM 
  user_actions
WHERE user_id IN 
  (SELECT 
    DISTINCT user_id AS monthly_active_users
  FROM 
    user_actions 
  WHERE 
    EXTRACT(MONTH FROM event_date) = 6
    AND EXTRACT(YEAR FROM event_date) = 2022)