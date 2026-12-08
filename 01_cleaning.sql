USE SuperstoreDB;
GO


SELECT COUNT(*) AS rows_count,
       ROUND(SUM(Sales), 2)  AS total_sales,
       ROUND(SUM(Profit), 2) AS total_profit
FROM SampleSuperstore;

SELECT TOP 5 * FROM SampleSuperstore;

SELECT COUNT(*)               AS rows_count,
       COUNT(Profit)          AS profit_not_null,
       ROUND(SUM(Profit), 2)  AS total_profit
FROM SampleSuperstore ;

SELECT * FROM SampleSuperstore WHERE Profit IS NULL;


UPDATE SampleSuperstore
SET Profit = -420
WHERE Profit IS NULL
  AND City = 'Jacksonville'
  AND Sub_Category = 'Tables'
  AND Quantity = 6;


  SELECT COUNT(*)              AS rows_count,
       COUNT(Profit)         AS profit_not_null,
       ROUND(SUM(Sales), 2)  AS total_sales,
       ROUND(SUM(Profit), 2) AS total_profit
FROM SampleSuperstore;

SELECT COLUMN_NAME, DATA_TYPE, NUMERIC_PRECISION
FROM INFORMATION_SCHEMA.COLUMNS
WHERE TABLE_NAME = 'SampleSuperstore';


SELECT
  SUM(CASE WHEN Discount = 0.2  THEN 1 ELSE 0 END) AS eq_020,
  SUM(CASE WHEN Discount = 0.45 THEN 1 ELSE 0 END) AS eq_045,
  SUM(CASE WHEN Discount = 0.8  THEN 1 ELSE 0 END) AS eq_080,
  SUM(CASE WHEN Discount > 0.2  THEN 1 ELSE 0 END) AS gt_020
FROM SampleSuperstore;

UPDATE SampleSuperstore
SET Discount = ROUND(Discount, 2);

SELECT ROUND(SUM(Profit), 2)                     AS total_profit,
       ROUND(SUM(Sales), 2)                      AS total_sales,
       ROUND(SUM(Profit) / SUM(Sales) * 100, 2)  AS profit_margin_pct
FROM SampleSuperstore;


SELECT Category,
       ROUND(SUM(Profit), 2)                     AS total_profit,
       ROUND(SUM(Sales), 2)                      AS total_sales,
       ROUND(SUM(Profit) / SUM(Sales) * 100, 2)  AS profit_margin_pct
FROM SampleSuperstore
group by Category
Order by total_profit Desc;


SELECT Category,Sub_Category,
       ROUND(SUM(Profit), 2)                     AS total_profit,
       ROUND(SUM(Sales), 2)                      AS total_sales,
       ROUND(SUM(Profit)* 100 / NULLIF(SUM(Sales) ,0), 2)  AS profit_margin_pct
FROM SampleSuperstore
group by Category,Sub_Category
Order by profit_margin_pct Desc;



SELECT Discount,
       COUNT(*)              AS rows_count,
       ROUND(SUM(Profit), 2) AS total_profit
FROM SampleSuperstore
WHERE Sub_Category = 'Tables'
GROUP BY Discount
ORDER BY Discount;


WITH banded AS (
    SELECT Profit,
           CASE
               WHEN Discount = 0   THEN 'No_Discount'
               WHEN Discount <= 0.2 THEN '0.01-0.20'
               WHEN Discount <= 0.4 THEN '0.21-0.40'
               ELSE '> 0.40'
           END AS discount_band
    FROM SampleSuperstore
)
SELECT discount_band,
       COUNT(*)              AS rows_count,
       ROUND(SUM(Profit), 2) AS total_profit
FROM banded
GROUP BY discount_band
ORDER BY total_profit DESC;





WITH sub_profit AS (
    SELECT Category,
           Sub_Category,
           ROUND(SUM(Profit), 2) AS total_profit
    FROM SampleSuperstore
    GROUP BY Category, Sub_Category
),
ranked AS (
    SELECT Category,
           Sub_Category,
           total_profit,
           ROW_NUMBER() OVER (
               PARTITION BY Category
               ORDER BY total_profit DESC
           ) AS rn
    FROM sub_profit
)
SELECT *
FROM ranked
WHERE rn <= 3
ORDER BY Category, rn;





Select TOP 5
Region,
State,
ROUND(SUM(Profit),2) as total_profit
from SampleSuperstore
group BY State, Region 
Order BY  total_profit ASC;





SELECT State,
       ROUND(AVG(Discount), 2) AS avg_discount,
       ROUND(SUM(Profit), 2)   AS total_profit
FROM SampleSuperstore
WHERE State IN ('Texas', 'Ohio', 'Pennsylvania', 'Illinois', 'North Carolina')
GROUP BY State
ORDER BY total_profit;



SELECT Sub_Category,
       COUNT(*)                                          AS total_rows,
       SUM(CASE WHEN Profit < 0 THEN 1 ELSE 0 END)       AS loss_rows,
       ROUND(SUM(CASE WHEN Profit < 0 THEN Profit ELSE 0 END), 2) AS total_loss
FROM SampleSuperstore
GROUP BY Sub_Category
ORDER BY total_loss ASC;


SELECT Sub_Category,
       COUNT(*)              AS rows_count,
       ROUND(SUM(Sales), 2)  AS total_sales,
       ROUND(SUM(Profit), 2) AS total_profit
FROM SampleSuperstore
WHERE State = 'Texas' AND Discount > 0.4
GROUP BY Sub_Category
ORDER BY total_profit;