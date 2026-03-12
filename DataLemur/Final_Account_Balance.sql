SELECT 
  account_id,
  SUM(better_amount) AS final_balance
FROM
  (SELECT 
    CASE 
    WHEN transaction_type = 'Deposit' THEN amount
    WHEN transaction_type = 'Withdrawal' THEN -1*amount
    END AS better_amount,
    account_id
  FROM  transactions) AS t1
GROUP BY 1;