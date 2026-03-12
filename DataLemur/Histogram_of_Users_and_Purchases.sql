SELECT 
  transaction_date,
  user_id,
  COUNT(product_id) AS purchase_count
FROM
  (SELECT 
    MAX(transaction_date) OVER(PARTITION BY user_id) AS last_purchase,
    user_id,
    transaction_date,
    product_id
  FROM user_transactions) AS t1
WHERE transaction_date = last_purchase
GROUP BY 1, 2
ORDER BY 1