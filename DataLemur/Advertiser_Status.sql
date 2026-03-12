SELECT 
  CASE 
  WHEN Ad.user_id IS NULL THEN DP.user_id
  WHEN DP.user_id IS NULL THEN Ad.user_id
  ELSE Ad.user_id
  END AS user_id,

  CASE 
  WHEN status IS NULL AND paid IS NOT NULL THEN 'NEW'
  WHEN status IS NOT NULL
    AND status <> 'CHURN'
    AND paid IS NOT NULL THEN 'EXISTING'
  WHEN status IS NOT NULL AND paid IS NULL THEN 'CHURN'
  WHEN status = 'CHURN' AND paid IS NOT NULL THEN 'RESURRECT'
  END AS status
FROM
  advertiser AS Ad 
  FULL JOIN daily_pay AS DP 
  ON Ad.user_id = DP.user_id
ORDER BY user_id