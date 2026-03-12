SELECT 
  unique_queries,
  COUNT(all_employee_id) AS employee_count
FROM
  (SELECT 
    Em.employee_id AS all_employee_id,
    COALESCE(COUNT(DISTINCT query_id), 0) AS unique_queries
  FROM
    employees AS Em
    LEFT JOIN queries AS Qr
    ON Em.employee_id = Qr.employee_id
    AND Qr.query_starttime >= '2023-07-01'
    AND Qr.query_starttime < '2023-10-01'
  GROUP BY 1) AS t1
GROUP BY 1
ORDER BY 1






-- MY WRONG VERSION:

-- SELECT 
--   unique_queries,
--   COUNT(all_employee_id) AS employee_count
-- FROM
--   (SELECT 
--     Em.employee_id AS all_employee_id,
--     COALESCE(COUNT(DISTINCT query_id), 0) AS unique_queries
--   FROM
--     employees AS Em
--     LEFT JOIN queries AS Qr
--     ON Em.employee_id = Qr.employee_id
--   WHERE 
--     Qr.query_starttime >= '2023-07-01'
--     AND Qr.query_starttime < '2023-10-01'
--   GROUP BY 1) AS t1
-- GROUP BY 1
-- ORDER BY 1