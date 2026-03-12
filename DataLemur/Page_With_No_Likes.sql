SELECT 
  page_id,
  COALESCE(COUNT(user_id), 0) AS like_counts
FROM 
  pages 
  LEFT JOIN page_likes USING(page_id)
GROUP BY page_id;