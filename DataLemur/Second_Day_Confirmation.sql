SELECT 
  user_id
FROM 
  emails 
  JOIN texts USING(email_id)
WHERE 
  signup_action = 'Confirmed'
  AND DATE_PART('day', AGE(action_date, signup_date)) = 1;