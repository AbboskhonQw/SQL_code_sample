SELECT 
  COUNT(company_id) AS duplicate_companies
FROM
  (SELECT
    company_id,
    COUNT(job_id) AS duplicate_jobs
  FROM job_listings
  GROUP BY company_id
  HAVING COUNT(job_id) > 1) AS t1;