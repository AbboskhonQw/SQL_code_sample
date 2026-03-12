SELECT 
  email
FROM
(SELECT 
  contact_id, 
  email,
  event_id,
  event_date,
  DATE_TRUNC('week', event_date) AS week,
  LAG(DATE_TRUNC('week', event_date)) 
    OVER(PARTITION BY contact_id ORDER BY event_date) AS prev,
  COALESCE(
    DATE_PART('day',
      AGE(DATE_TRUNC('week', event_date), 
          LAG(DATE_TRUNC('week', event_date)) 
            OVER(PARTITION BY contact_id ORDER BY event_date))), 7) AS diff
FROM 
  marketing_touches
  JOIN crm_contacts
  USING(contact_id)
WHERE contact_id IN (SELECT contact_id
                  FROM marketing_touches
                  WHERE event_type = 'trial_request')
ORDER BY contact_id) AS t1
GROUP BY email
HAVING
  COUNT(event_id) > 2
  AND SUM(diff) >= 21
  