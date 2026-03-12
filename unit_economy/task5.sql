-- Для каждого дня в таблицах orders и user_actions рассчитайте следующие показатели:

-- Выручку, полученную в этот день.
-- Выручку с заказов новых пользователей, полученную в этот день.
-- Долю выручки с заказов новых пользователей в общей выручке, полученной за этот день.
-- Долю выручки с заказов остальных пользователей в общей выручке, полученной за этот день.
-- Колонки с показателями назовите соответственно revenue, new_users_revenue, new_users_revenue_share, old_users_revenue_share. Колонку с датами назовите date. 

-- Все показатели долей необходимо выразить в процентах. При их расчёте округляйте значения до двух знаков после запятой.

-- Результат должен быть отсортирован по возрастанию даты.

-- Поля в результирующей таблице:

-- date, revenue, new_users_revenue, new_users_revenue_share, old_users_revenue_share

WITH
priced_orders AS 
(SELECT
    creation_time::DATE AS date,
    order_id,
    SUM(price) AS order_price
FROM
    (SELECT
        creation_time,
        order_id,
        UNNEST(product_ids) AS product_id
    FROM 
        orders) AS unnested_orders
    JOIN products USING(product_id)
GROUP BY order_id, creation_time),

modified_ua AS (
SELECT 
    user_id,
    order_id, 
    time::DATE AS date,
    action
FROM user_actions
),

revenue_date as 
(SELECT date,
        sum(price) as revenue
FROM   
     (SELECT creation_time::date as date,
             unnest(product_ids) as product_id
      FROM   orders
      WHERE  order_id not in (SELECT order_id
                              FROM   user_actions
                              WHERE  action = 'cancel_order')) AS unnested_orders 
      JOIN products using(product_id)
GROUP BY date
ORDER BY date),

priced_new_users_order AS 
(SELECT 
    new_users_orders.date,
    SUM(order_price) AS revenue_new_users
FROM
    (SELECT 
        mua.date AS date,
        order_id
    FROM
        (SELECT 
            user_id,
            MIN(time)::DATE AS date
        FROM user_actions
        GROUP BY user_id) AS t1
        JOIN modified_ua AS mua 
        ON t1.user_id = mua.user_id 
        AND t1.date = mua.date
    WHERE action = 'create_order' AND 
          order_id NOT IN (SELECT order_id
                               FROM user_actions
                               WHERE action = 'cancel_order')) new_users_orders
    JOIN priced_orders USING(order_id)
GROUP BY 1)

SELECT 
    date,
    revenue,
    revenue_new_users AS new_users_revenue,
    ROUND(revenue_new_users::DECIMAL * 100 / revenue, 2) AS new_users_revenue_share,
    ROUND((1 - revenue_new_users::DECIMAL / revenue) * 100, 2) AS old_users_revenue_share
FROM 
    revenue_date
    JOIN priced_new_users_order USING(date)