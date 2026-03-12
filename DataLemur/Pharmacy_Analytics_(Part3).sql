SELECT 
  manufacturer,
  CONCAT('$',ROUND(ROUND(SUM(total_sales), -6) / 1000000), ' million') 
    AS sales_mil
FROM pharmacy_sales
GROUP BY 1
ORDER BY 
  ROUND(ROUND(SUM(total_sales), -6) / 1000000) DESC,
  manufacturer DESC