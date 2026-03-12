SELECT 
  department_name,
  name,
  salary
FROM
  (SELECT 
    department_name,
    name,
    salary,
    DENSE_RANK() OVER(PARTITION BY department_name ORDER BY salary DESC) 
      AS rank_num
  FROM 
    employee
    JOIN department USING(department_id)) AS t1
WHERE rank_num IN (1, 2, 3)
ORDER BY 
  department_name ASC, 
  salary DESC,
  name ASC;
