SELECT 
  manufacturer,
  COUNT(drug) AS drug_count,
  ABS(SUM(total_sales) - SUM(cogs)) AS total_loss
FROM pharmacy_sales
WHERE (total_sales - cogs) < 0
GROUP BY 1
ORDER BY 3 DESC;