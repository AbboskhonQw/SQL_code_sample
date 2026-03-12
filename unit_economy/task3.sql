-- По таблицам orders и user_actions для каждого дня рассчитайте следующие показатели:

-- Накопленную выручку на пользователя (Running ARPU).
-- Накопленную выручку на платящего пользователя (Running ARPPU).
-- Накопленную выручку с заказа, или средний чек (Running AOV).
-- Колонки с показателями назовите соответственно running_arpu, running_arppu, running_aov. Колонку с датами назовите date. 

-- При расчёте всех показателей округляйте значения до двух знаков после запятой.

-- Результат должен быть отсортирован по возрастанию даты. 

-- Поля в результирующей таблице: date, running_arpu, running_arppu, running_aov

WITH
accumulated_revenue AS 
(SELECT 
    date,
    SUM(daily_revenue) OVER(ORDER BY date) AS accumulated_revenue
FROM
(SELECT
    date,
    SUM(price) AS daily_revenue
FROM
(SELECT 
    creation_time::DATE AS date,
    UNNEST(product_ids) AS product_id
FROM orders
WHERE order_id NOT IN (SELECT order_id
                        FROM user_actions
                        WHERE action = 'cancel_order')) unnested_orders
JOIN products USING(product_id)
GROUP BY date) daily_revenue_table),

--first order is activation of users 
accumulated_paying_users AS (
SELECT
    date, 
    SUM(first_orders) OVER(ORDER BY date) AS acc_paying_users
FROM
    (SELECT
        min_time::DATE AS date,
        COUNT(user_id) AS first_orders
    FROM
        (SELECT 
            user_id,
            MIN(time) AS min_time
        FROM user_actions
        WHERE order_id NOT IN (SELECT order_id 
                              FROM user_actions
                              WHERE action = 'cancel_order')
        GROUP BY user_id) AS t1
    GROUP BY date
    ORDER BY date) first_orders
),

accumulated_users AS (
SELECT
    date, 
    SUM(first_action) OVER(ORDER BY date) AS acc_users
FROM
    (SELECT
        min_time::DATE AS date,
        COUNT(user_id) AS first_action
    FROM
        (SELECT 
            user_id,
            MIN(time) AS min_time
        FROM user_actions
        GROUP BY user_id) AS t1
    GROUP BY date
    ORDER BY date) first_actions
),

accumulated_orders AS
(
SELECT 
    date,
    SUM(orders_date) OVER(ORDER BY date) AS acc_orders
FROM
    (SELECT 
            creation_time::DATE AS date,
            COUNT(order_id) AS orders_date
        FROM orders
        WHERE order_id NOT IN (SELECT order_id 
                               FROM user_actions
                               WHERE action = 'cancel_order')
        GROUP BY date
        ORDER BY date) orders_daily
)

SELECT 
    accumulated_revenue.date,
    ROUND(accumulated_revenue::DECIMAL / acc_users, 2) AS running_arpu,
    ROUND(accumulated_revenue::DECIMAL / acc_paying_users, 2) AS running_arppu,
    ROUND(accumulated_revenue::DECIMAL / acc_orders, 2) AS running_aov
FROM 
    accumulated_revenue
    JOIN accumulated_paying_users USING(date)
    JOIN accumulated_users USING(date)
    JOIN accumulated_orders USING(date)
