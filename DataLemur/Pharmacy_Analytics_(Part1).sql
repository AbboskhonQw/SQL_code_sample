SELECT 
  drug,
  SUM(total_sales - cogs) AS total_profit
FROM pharmacy_sales
GROUP BY drug
ORDER BY 2 DESC
LIMIT 3;