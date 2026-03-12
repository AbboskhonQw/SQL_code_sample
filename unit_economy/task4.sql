-- Для каждого дня недели в таблицах orders и user_actions рассчитайте следующие показатели:

-- Выручку на пользователя (ARPU).
-- Выручку на платящего пользователя (ARPPU).
-- Выручку на заказ (AOV).
-- При расчётах учитывайте данные только за период с 26 августа 2022 года по 8 сентября 2022 года включительно — так, чтобы в анализ попало одинаковое количество всех дней недели (ровно по два дня).

-- В результирующую таблицу включите как наименования дней недели (например, Monday), так и порядковый номер дня недели (от 1 до 7, где 1 — это Monday, 7 — это Sunday).

-- Колонки с показателями назовите соответственно arpu, arppu, aov. Колонку с наименованием дня недели назовите weekday, а колонку с порядковым номером дня недели weekday_number.

WITH
revenue_date AS (
    SELECT
        DATE_PART('isodow', date) AS weekday_number,
        TO_CHAR(date, 'Day') AS weekday,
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
    WHERE date BETWEEN '2022-08-26'::DATE AND '2022-09-09'::DATE
    GROUP BY 1, 2
    ORDER BY 1),

paying_users AS 
    (SELECT
        DATE_PART('isodow', time::DATE) AS weekday_number,
        TO_CHAR(time::DATE, 'Day') AS weekday,
        COUNT(DISTINCT user_id) AS paying_users
    FROM user_actions
    WHERE order_id NOT IN (SELECT order_id 
                          FROM user_actions
                          WHERE action = 'cancel_order')
          AND time BETWEEN '2022-08-26'::DATE AND '2022-09-09'::DATE
    GROUP BY 1, 2),

users_per_day AS (
    SELECT 
        DATE_PART('isodow', time::DATE) AS weekday_number,
        TO_CHAR(time::DATE, 'Day') AS weekday,
        COUNT(DISTINCT user_id) AS users_day
    FROM user_actions
    WHERE time BETWEEN '2022-08-26'::DATE AND '2022-09-09'::DATE
    GROUP BY 1, 2
),

orders_date AS (
    SELECT
        DATE_PART('isodow', creation_time::DATE) AS weekday_number,
        TO_CHAR(creation_time::DATE, 'Day') AS weekday,
        COUNT(order_id) AS orders_date
    FROM orders
    WHERE order_id NOT IN (SELECT order_id 
                          FROM user_actions
                          WHERE action = 'cancel_order')
          AND creation_time BETWEEN '2022-08-26'::DATE AND '2022-09-09'::DATE
    GROUP BY 1, 2
    ORDER BY 1)
    

SELECT 
    revenue_date.weekday AS weekday,
    revenue_date.weekday_number AS weekday_number,
    ROUND(revenue::DECIMAL / users_day, 2) AS arpu,
    ROUND(revenue::DECIMAL / paying_users, 2) AS arppu,
    ROUND(revenue::DECIMAL / orders_date, 2) AS aov 
FROM 
    revenue_date 
    JOIN paying_users USING(weekday_number, weekday)
    JOIN users_per_day USING(weekday_number, weekday)
    JOIN orders_date USING(weekday_number, weekday)
ORDER BY weekday_number 

