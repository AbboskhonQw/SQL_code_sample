SELECT 
  user_id
FROM 
  (SELECT 
    user_id,
    amount,
    transaction_date,
    MIN(transaction_date) OVER(PARTITION BY user_id) AS first_day,
    EXTRACT(DAY FROM 
            transaction_date - 
            COALESCE(LAG(transaction_date) OVER(
                                            PARTITION BY user_id 
                                            ORDER BY transaction_date), 
                      transaction_date)) AS day_diff
  FROM transactions) AS t1
GROUP BY 1
HAVING 
  COUNT(day_diff) = 3
  AND SUM(day_diff) = 2
