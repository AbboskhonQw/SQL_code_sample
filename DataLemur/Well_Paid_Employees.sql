SELECT 
  em.employee_id,
  em.name
FROM 
  employee AS em
  JOIN employee AS man 
  ON em.manager_id = man.employee_id
WHERE em.salary > man.salary;
