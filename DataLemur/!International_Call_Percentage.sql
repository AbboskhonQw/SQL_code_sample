WITH 
caller_info AS 
  (SELECT
    Pc.receiver_id,
    Pc.caller_id,
    Pi.country_id AS caller_country
  FROM
    phone_calls AS Pc
    LEFT JOIN phone_info  AS Pi
    ON Pc.caller_id = Pi.caller_id),
    
receiver_info AS
  (SELECT 
    Pc.caller_id,
    Pc.receiver_id,
    Pi.country_id AS receiver_country
  FROM
    phone_calls AS Pc
    LEFT JOIN phone_info  AS Pi
    ON Pc.receiver_id = Pi.caller_id)
    
SELECT 
  ROUND(COUNT(*) FILTER(WHERE caller_country <> receiver_country)*100.0 /
    COUNT(*), 1) AS international_calls_pct
FROM 
  caller_info
  JOIN receiver_info 
  USING (caller_id, receiver_id)
