WITH 
lowest_opens AS (
    SELECT 
        ticker,
        lowest_mth,
        lowest_open
    FROM
        (SELECT 
            DISTINCT ticker,

        CASE 
        WHEN open = MIN(open) OVER(PARTITION BY ticker)
        THEN CONCAT(TO_CHAR(date, 'Mon'), '-', EXTRACT(YEAR FROM date)) 
        ELSE 'error'
        END AS lowest_mth,
        
        MIN(open) OVER(PARTITION BY ticker) AS lowest_open  

        FROM 
            stock_prices) AS t1
    WHERE lowest_mth <> 'error'
    ),

highest_opens AS (
    SELECT 
        ticker,
        highest_mth,
        highest_open
    FROM
        (SELECT 
            DISTINCT ticker,

        CASE 
        WHEN open = MAX(open) OVER(PARTITION BY ticker)
        THEN CONCAT(TO_CHAR(date, 'Mon'), '-', EXTRACT(YEAR FROM date)) 
        ELSE 'error'
        END AS highest_mth,
        
        MAX(open) OVER(PARTITION BY ticker) AS highest_open  

        FROM 
            stock_prices) AS t1
    WHERE highest_mth <> 'error'
    )

SELECT 
    ticker,
    highest_mth,
    highest_open,
    lowest_mth,
    lowest_open
FROM 
    lowest_opens
    JOIN highest_opens
    USING(ticker)
ORDER BY 1
