SELECT 
  ROUND(SUM(item_count * order_occurrences)::DECIMAL / 
    (SELECT SUM(order_occurrences) FROM items_per_order), 1) AS mean   
FROM items_per_order