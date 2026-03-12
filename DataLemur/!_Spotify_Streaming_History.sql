SELECT 
  CASE
  WHEN t1.user_id IS NULL THEN SH.user_id
  ELSE t1.user_id
  END AS user_id,
  
  CASE
  WHEN t1.song_id IS NULL THEN SH.song_id
  ELSE t1.song_id
  END AS song_id,
  
  COALESCE(listened_weekly, 0) + COALESCE(song_plays, 0) AS song_plays
FROM 
  (SELECT 
    user_id,
    song_id,
    COUNT(listen_time) AS listened_weekly
  FROM 
    songs_weekly
  WHERE listen_time < '2022-08-05'
  GROUP BY 1, 2) AS t1
  FULL JOIN songs_history AS SH
  ON t1.user_id = SH.user_id
  AND t1.song_id = SH.song_id
ORDER BY 3 DESC;

 