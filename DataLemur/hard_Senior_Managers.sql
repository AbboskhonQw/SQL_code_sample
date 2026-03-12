WITH 
leveled_manager AS 
  (SELECT 
    DISTINCT first_manager.manager_id AS second_manager,
    first_manager.manager_name AS second_manager_name,
    first_manager.emp_id AS first_manager
  FROM 
    employees AS employee
    JOIN employees AS first_manager
    ON employee.manager_id = first_manager.emp_id
  WHERE first_manager.manager_id IS NOT NULL),

not_valid_managers AS 
(SELECT 
  second_manager_name AS not_valid_ones
FROM 
  leveled_manager
WHERE first_manager IN (SELECT second_manager
                        FROM leveled_manager))
                        
SELECT 
  second_manager_name AS second_manager,
  COUNT(DISTINCT first_manager) AS direct_reportees
FROM 
  leveled_manager
WHERE 
  second_manager_name NOT IN (SELECT not_valid_ones 
                              FROM not_valid_managers)
GROUP BY 1
ORDER BY 2 DESC


