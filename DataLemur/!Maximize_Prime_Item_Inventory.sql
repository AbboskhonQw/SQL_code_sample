WITH totall_nums AS 
  (SELECT 
    item_type,
    SUM(square_footage) AS totall_footage,
    COUNT(item_id) AS totall_count
  FROM
    inventory
  GROUP BY 1),
  
prime_nums AS 
  (SELECT 
    item_type,
    FLOOR(500000.0 / totall_footage) * totall_count AS item_count
  FROM 
    totall_nums
  WHERE item_type = 'prime_eligible'),

not_prime_nums AS  
  (SELECT 
    item_type,
    FLOOR((500000 - 
          (SELECT FLOOR(500000.0 / totall_footage) * totall_footage 
          FROM totall_nums
          WHERE item_type = 'prime_eligible')) /
          totall_footage) * totall_count AS item_count
  FROM  
    totall_nums
  WHERE item_type = 'not_prime')
 
SELECT * FROM prime_nums
UNION 
SELECT * FROM not_prime_nums
ORDER BY 2 DESC


  
-- My correct, but not accepted one
-- FLOOR(500000.0 / totall_footage * totall_count) AS item_count
-- NOT FLOOR(500000.0 / totall_footage) * totall_count

WITH totall_nums AS 
  (SELECT 
    item_type,
    SUM(square_footage) AS totall_footage,
    COUNT(item_id) AS totall_count
  FROM
    inventory
  GROUP BY 1),
  
prime_nums AS 
  (SELECT 
    item_type,
    FLOOR(500000.0 / totall_footage * totall_count) AS item_count
  FROM 
    totall_nums
  WHERE item_type = 'prime_eligible'),

not_prime_nums AS  
  (SELECT 
    item_type,
    FLOOR((500000 - 
          (SELECT FLOOR(500000.0 / totall_footage) * totall_footage 
          FROM totall_nums
          WHERE item_type = 'prime_eligible')) /
          totall_footage * totall_count) AS item_count
  FROM  
    totall_nums
  WHERE item_type = 'not_prime')
 
SELECT * FROM prime_nums
UNION 
SELECT * FROM not_prime_nums
ORDER BY 2 DESC
  




