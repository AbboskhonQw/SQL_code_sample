SELECT 
  sender_id,
  COUNT(message_id) AS message_count
FROM 
  messages
WHERE 
  DATE_PART('year', sent_date) = 2022
  AND DATE_PART('month', sent_date) = 8
GROUP BY 1
ORDER BY 2 DESC
LIMIT 2;