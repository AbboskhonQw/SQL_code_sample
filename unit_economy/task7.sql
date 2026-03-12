-- Для каждого дня в таблицах orders и courier_actions рассчитайте следующие показатели:

-- Выручку, полученную в этот день.
-- Затраты, образовавшиеся в этот день.
-- Сумму НДС с продажи товаров в этот день.
-- Валовую прибыль в этот день (выручка за вычетом затрат и НДС).
-- Суммарную выручку на текущий день.
-- Суммарные затраты на текущий день.
-- Суммарный НДС на текущий день.
-- Суммарную валовую прибыль на текущий день.
-- Долю валовой прибыли в выручке за этот день (долю п.4 в п.1).
-- Долю суммарной валовой прибыли в суммарной выручке на текущий день (долю п.8 в п.5).
-- Колонки с показателями назовите соответственно revenue, costs, tax, gross_profit, total_revenue, total_costs, total_tax, total_gross_profit, gross_profit_ratio, total_gross_profit_ratio

-- Колонку с датами назовите date.

-- Долю валовой прибыли в выручке необходимо выразить в процентах, округлив значения до двух знаков после запятой.

-- Результат должен быть отсортирован по возрастанию даты.

-- Поля в результирующей таблице: date, revenue, costs, tax, gross_profit, total_revenue, total_costs, total_tax, total_gross_profit, gross_profit_ratio,total_gross_profit_ratio

WITH
priced_orders AS
    (SELECT 
        date,
        price,
        name
    FROM
        (SELECT 
            creation_time::DATE AS date,
            order_id, 
            UNNEST(product_ids) AS product_id
        FROM orders
        WHERE order_id NOT IN (SELECT order_id 
                               FROM user_actions
                               WHERE action = 'cancel_order')) unnested_orders
        JOIN products USING(product_id)),

daily_revenue AS (
    SELECT 
        date,
        SUM(price) AS revenue
    FROM priced_orders
    GROUP BY date
    ORDER BY date),
    
temporary_spendings_couriers AS 
    (SELECT 
        date,
        SUM(daily_courier_salary) AS daily_couriers_spendings
    FROM
        (SELECT     
            date,
            courier_id,
            CASE
            WHEN daily_delivered_orders >= 5 AND DATE_PART('month', date) = 8 
                THEN 400 + daily_delivered_orders * 150
            WHEN daily_delivered_orders >= 5 AND DATE_PART('month', date) = 9 
                THEN 500 + daily_delivered_orders * 150
            WHEN daily_delivered_orders < 5 AND DATE_PART('month', date) = 8
                THEN daily_delivered_orders * 150
            WHEN daily_delivered_orders < 5 AND DATE_PART('month', date) = 9 
                THEN daily_delivered_orders * 150
            ELSE -1
            END AS daily_courier_salary
        FROM
            (SELECT 
                time::DATE AS date,
                courier_id,
                COUNT(order_id)  AS daily_delivered_orders
            FROM courier_actions
            WHERE order_id NOT IN (SELECT order_id
                                    FROM user_actions
                                    WHERE action = 'cancel_order')
                  AND action = 'deliver_order'
            GROUP BY date, courier_id) AS daily_deliver_count) couriers_salary
    GROUP BY date),

temporary_spendings_orders AS
    (SELECT 
        date,
        SUM(orders_cost) AS daily_orders_cost
    FROM
        (SELECT 
            creation_time::DATE AS date,
            order_id,
            CASE
            WHEN DATE_PART('month', creation_time) = 8 THEN 140
            WHEN DATE_PART('month', creation_time) = 9 THEN 115
            ELSE -1
            END AS orders_cost
        FROM orders
        WHERE order_id NOT IN (SELECT order_id 
                               FROM user_actions
                               WHERE action = 'cancel_order')) orders_cost
    GROUP BY date),
    
costs_table AS     
    (SELECT 
        date,
        CASE
        WHEN DATE_PART('month', date) = 8 
            THEN daily_orders_cost + daily_couriers_spendings + 120000
        WHEN DATE_PART('month', date) = 9
            THEN daily_orders_cost + daily_couriers_spendings + 150000
        ELSE -1
        END AS costs
    FROM 
        temporary_spendings_couriers
        JOIN temporary_spendings_orders USING(date)
    ORDER BY date),
    
tax_table AS
    (SELECT 
        date,
        SUM(CASE
        WHEN name IN ('сахар', 'сухарики', 'сушки', 'семечки', 
                        'масло льняное', 'виноград', 'масло оливковое', 
                        'арбуз', 'батон', 'йогурт', 'сливки', 'гречка', 
                        'овсянка', 'макароны', 'баранина', 'апельсины', 
                        'бублики', 'хлеб', 'горох', 'сметана', 'рыба копченая', 
                        'мука', 'шпроты', 'сосиски', 'свинина', 'рис', 
                        'масло кунжутное', 'сгущенка', 'ананас', 'говядина', 
                        'соль', 'рыба вяленая', 'масло подсолнечное', 'яблоки', 
                        'груши', 'лепешка', 'молоко', 'курица', 'лаваш', 'вафли', 'мандарины')
            THEN ROUND(price / 110 * 10, 2)
        ELSE ROUND(price / 120 * 20, 2)
        END) AS tax
    FROM priced_orders
    GROUP BY date)
    
SELECT
    date,
    revenue,
    costs,
    tax,
    revenue - costs - tax AS gross_profit,
    SUM(revenue) OVER(ORDER BY date) AS total_revenue,
    SUM(costs) OVER(ORDER BY date) AS total_costs,
    SUM(tax) OVER(ORDER BY date) AS total_tax,
    SUM(revenue - costs - tax) OVER(ORDER BY date) AS total_gross_profit,
    ROUND((revenue - costs - tax)::DECIMAL / revenue * 100, 2) AS gross_profit_ratio,
    ROUND(SUM(revenue - costs - tax) OVER(ORDER BY date) / 
            (SUM(revenue) OVER(ORDER BY date))::DECIMAL * 100, 2) AS total_gross_profit_ratio
FROM 
    daily_revenue
    JOIN costs_table USING(date)
    JOIN tax_table USING(date)