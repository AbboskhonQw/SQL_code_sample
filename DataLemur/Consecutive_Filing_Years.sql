WITH 
yearly_subscribtion AS 
  (SELECT 
    user_id,
    filing_date,
    EXTRACT(YEAR FROM filing_date) AS filing_year
  FROM 
    filed_taxes
  WHERE product LIKE 'TurboTax%'),
  
years_calculation AS 
  (SELECT 
    user_id,
    filing_year,
    filing_year 
      - LAG(filing_year) OVER(PARTITION BY user_id ORDER BY filing_date)
      AS diff_sub
  FROM
    yearly_subscribtion)

SELECT 
user_id
FROM 
  (SELECT 
    user_id,
    SUM(diff_sub) AS sum_diff,
    COUNT(user_id) AS total_sub
  FROM 
    years_calculation
  GROUP BY user_id) AS t1
WHERE 
  sum_diff + 1 > 2
  AND total_sub > 2
