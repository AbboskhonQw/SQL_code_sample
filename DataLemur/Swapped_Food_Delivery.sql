SELECT 
  order_id,
  CASE
  WHEN (order_id % 2 = 1) AND (order_id NOT IN (SELECT MAX(order_id) FROM orders))
    THEN LEAD(item, 1) OVER(ORDER BY order_id) 
  WHEN order_id % 2 = 0 
    THEN LAG(item, 1) OVER(ORDER BY order_id)
  WHEN (order_id % 2 = 1) AND (order_id IN (SELECT MAX(order_id) FROM orders))
    THEN item
  ELSE 'error'
  END AS item
FROM
  orders