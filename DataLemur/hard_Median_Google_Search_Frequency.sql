WITH 
summary AS
  (SELECT
    CASE
    WHEN SUM(num_users)::DECIMAL % 2 = 1 THEN FLOOR(SUM(num_users)) / 2 + 1
    ELSE SUM(num_users)::DECIMAL / 2 + 1
    END AS median_index,
    
    CASE 
    WHEN SUM(num_users)::DECIMAL % 2 = 1 THEN 'odd'
    ELSE 'even'
    END AS even_odd
  FROM
    search_frequency ),
    
ordered_nums AS     
  (SELECT 
    searches,
    num_users,
    SUM(num_users) OVER(ORDER BY searches ROWS BETWEEN UNBOUNDED PRECEDING AND CURRENT ROW) 
      AS cum_sum
  FROM 
    search_frequency
  ORDER BY cum_sum DESC),

semi_ready AS     
  (SELECT
    searches
  FROM 
    ordered_nums
  WHERE 
    cum_sum <= (SELECT median_index FROM summary)
  ORDER BY cum_sum DESC
  LIMIT 2)

SELECT
  CASE 
  WHEN (SELECT even_odd FROM summary) = 'even' 
    THEN ROUND(AVG(searches), 1)
  ELSE MAX(searches) 
  END AS median
FROM 
  semi_ready

   