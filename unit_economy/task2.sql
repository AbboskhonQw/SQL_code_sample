-- Для каждого дня в таблицах orders и user_actions рассчитайте следующие показатели:

-- Выручку на пользователя (ARPU) за текущий день.
-- Выручку на платящего пользователя (ARPPU) за текущий день.
-- Выручку с заказа, или средний чек (AOV) за текущий день.
-- Колонки с показателями назовите соответственно arpu, arppu, aov. Колонку с датами назовите date. 

-- При расчёте всех показателей округляйте значения до двух знаков после запятой.

-- Результат должен быть отсортирован по возрастанию даты. 

-- Поля в результирующей таблице: date, arpu, arppu, aov

WITH
revenue_date AS (
    SELECT
        date,
        SUM(price) AS revenue
    FROM
        (SELECT
            creation_time::DATE AS date,
            UNNEST(product_ids) AS product_id
        FROM orders
        WHERE order_id NOT IN (SELECT order_id 
                               FROM user_actions
                               WHERE action = 'cancel_order')) AS unnested_orders
        JOIN products USING(product_id)
    GROUP BY date
    ORDER BY date),

paying_users AS 
    (SELECT 
        time::DATE AS date,
        COUNT(DISTINCT user_id) AS paying_users
    FROM user_actions
    WHERE order_id NOT IN (SELECT order_id 
                           FROM user_actions
                           WHERE action = 'cancel_order')
    GROUP BY date),

users_per_day AS (
    SELECT 
        time::DATE AS date,
        COUNT(DISTINCT user_id) AS users_day
    FROM user_actions
    GROUP BY date
),

orders_date AS (
    SELECT 
        creation_time::DATE AS date,
        COUNT(order_id) AS orders_date
    FROM orders
    WHERE order_id NOT IN (SELECT order_id 
                           FROM user_actions
                           WHERE action = 'cancel_order')
    GROUP BY date
    ORDER BY date)
    
SELECT 
    revenue_date.date,
    ROUND(revenue::DECIMAL / users_day, 2) AS arpu,
    ROUND(revenue::DECIMAL / paying_users, 2) AS arppu,
    ROUND(revenue::DECIMAL / orders_date, 2) AS aov 
FROM 
    revenue_date 
    JOIN paying_users USING(date)
    JOIN users_per_day USING(date)
    JOIN orders_date USING(date)
ORDER BY date;