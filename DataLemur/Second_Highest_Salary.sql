SELECT 
  salary AS second_highest_salary
FROM
  (SELECT 
    DISTINCT salary,
    ROW_NUMBER() OVER(ORDER BY salary DESC) AS row_num
  FROM 
    employee) AS t1
WHERE row_num = 2