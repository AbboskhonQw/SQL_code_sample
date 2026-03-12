-- Для каждого товара, представленного в таблице products, за весь период времени в таблице orders рассчитайте следующие показатели:

-- Суммарную выручку, полученную от продажи этого товара за весь период.
-- Долю выручки от продажи этого товара в общей выручке, полученной за весь период.
-- Колонки с показателями назовите соответственно revenue и share_in_revenue. Колонку с наименованиями товаров назовите product_name.

-- Долю выручки с каждого товара необходимо выразить в процентах. При её расчёте округляйте значения до двух знаков после запятой.

-- Товары, округлённая доля которых в выручке составляет менее 0.5%, объедините в общую группу с названием «ДРУГОЕ» (без кавычек), просуммировав округлённые доли этих товаров.

-- Результат должен быть отсортирован по убыванию выручки от продажи товара.

-- Поля в результирующей таблице: product_name, revenue, share_in_revenue

WITH
named_revenue AS 
    (SELECT 
        name,
        SUM(price) AS revenue
    FROM
        (SELECT 
            creation_time::DATE AS date,
            order_id,
            UNNEST(product_ids) AS product_id
        FROM orders
        WHERE order_id NOT IN (SELECT order_id 
                                FROM user_actions
                                WHERE action = 'cancel_order')) AS unnested_orders
        JOIN products USING(product_id)
    GROUP BY name
    ORDER BY revenue DESC)

SELECT 
    CASE
    WHEN share_in_revenue < 0.5 THEN 'ДРУГОЕ'
    ELSE name
    END AS product_name,
    SUM(revenue) AS revenue,
    SUM(share_in_revenue) AS share_in_revenue
FROM
    (SELECT 
        name,
        revenue,
        ROUND(revenue::DECIMAL * 100 / SUM(revenue) OVER(), 2) AS share_in_revenue
    FROM named_revenue) AS t1
GROUP BY 1
ORDER BY 2 DESC