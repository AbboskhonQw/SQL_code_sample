SELECT
  ROUND(COUNT(Txt.text_id) / COUNT(Em.email_id)::DECIMAL, 2) 
    AS confirm_rate
FROM 
  emails AS Em 
  LEFT JOIN texts AS Txt
  ON Em.email_id = Txt.email_id
  AND signup_action = 'Confirmed'