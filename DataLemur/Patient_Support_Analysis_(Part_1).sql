SELECT
  COUNT(policy_holder_id) AS policy_holder_count
FROM
  (SELECT
    policy_holder_id
  FROM callers
  GROUP BY 1
  HAVING COUNT(case_id) >= 3) AS t1