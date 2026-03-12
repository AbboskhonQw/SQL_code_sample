SELECT 
  measurement_day,
  SUM(measurement_value) FILTER (WHERE row_num % 2 = 1) AS odd_sum,
  SUM(measurement_value) FILTER (WHERE row_num % 2 = 0) AS even_sum
FROM
  (SELECT 
    DATE_TRUNC('day', measurement_time) AS measurement_day,
    measurement_id, 
    measurement_value,
    ROW_NUMBER() OVER(PARTITION BY DATE_TRUNC('day', measurement_time) 
                      ORDER BY measurement_time) AS row_num
  FROM  
    measurements) AS t1
GROUP BY 1
  