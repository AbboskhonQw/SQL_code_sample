SELECT *
FROM
  (SELECT 
    COUNT(user_id) AS "latop_views"
  FROM 
    viewership
  WHERE device_type = 'laptop') AS laptop_info
  CROSS JOIN
  (SELECT 
    COUNT(user_id) AS "mobile_views"
  FROM 
    viewership
  WHERE device_type IN ('tablet', 'phone')) AS mobile_info



  -- (SELECT 
  --   CASE 
  --   WHEN device_type IN ('tablet', 'phone') THEN 'mobile_views'
  --   WHEN device_type = 'laptop' THEN 'laptop_views'
  --   END AS device_type,
  --   COUNT(user_id) AS num_views
  -- FROM 
  --   viewership 
  -- GROUP BY 1) AS t1