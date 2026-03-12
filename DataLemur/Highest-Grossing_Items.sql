SELECT 
  category,
  product,
  total_spend
FROM 
  (SELECT 
    category,
    product,
    SUM(spend) AS total_spend,
    ROW_NUMBER() OVER(PARTITION BY category ORDER BY SUM(spend) DESC)
      AS row_num
  FROM 
    product_spend
  WHERE EXTRACT(YEAR FROM transaction_date) = 2022
  GROUP BY 1, 2) AS t1
WHERE 
  row_num IN (1, 2)
ORDER BY category, row_num;
