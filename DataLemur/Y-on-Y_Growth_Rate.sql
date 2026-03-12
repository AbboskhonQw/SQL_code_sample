SELECT 
  year,
  product_id,
  curr_year_spend,
  prev_year_spend,
  ROUND((curr_year_spend - prev_year_spend)*100.0 / prev_year_spend, 2) AS yoy_rate
FROM
  (SELECT 
    year,
    product_id,
    curr_year_spend,
    LAG(curr_year_spend) 
      OVER(PARTITION BY product_id ORDER BY year) AS prev_year_spend
  FROM
    (SELECT 
      EXTRACT(YEAR FROM transaction_date) AS "year",
      product_id,
      SUM(spend) AS curr_year_spend
    FROM 
      user_transactions
    GROUP BY 1, 2
    ORDER BY 2, 1) AS t1) AS t2
  