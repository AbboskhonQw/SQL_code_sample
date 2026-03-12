WITH 
users_by_month AS
  (SELECT 
    user_id,
    login_date, 
    DATE_PART('month', login_date) AS mth 
  FROM  
    user_logins),
    
diff_by_month AS 
  (SELECT 
    user_id,
    mth,
    LAG(mth) OVER(PARTITION BY user_id ORDER BY login_date) AS prev_mth,
    mth - LAG(mth) OVER(PARTITION BY user_id ORDER BY login_date) AS diff_mth
  FROM 
    users_by_month)

SELECT 
  mth,
  COUNT(user_id) AS reactivated_users
FROM 
  diff_by_month
WHERE 
  diff_mth IS NULL
  OR diff_mth > 1
GROUP BY 1
ORDER BY 1
  
  