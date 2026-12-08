USE SuperstoreDB;
GO

-- 02_analysis.sql
-- Superstore sales & discount analysis.
-- Run 01_cleaning.sql first.


-- Q1: Overall KPIs (sales, profit, margin)
-- Expected: 2297200.86 | 286397.02 | 12.47
SELECT ROUND(SUM(Sales), 2)                     AS total_sales,
       ROUND(SUM(Profit), 2)                    AS total_profit,
       ROUND(SUM(Profit) / SUM(Sales) * 100, 2) AS profit_margin_pct
FROM SampleSuperstore;


-- Q2: Profit by Category
-- Expected profit: Technology 145454.95 | Office Supplies 122490.80 | Furniture 18451.27
SELECT Category,
       ROUND(SUM(Profit), 2)                     AS total_profit,
       ROUND(SUM(Sales), 2)                      AS total_sales,
       ROUND(SUM(Profit) / SUM(Sales) * 100, 2)  AS profit_margin_pct
FROM SampleSuperstore
GROUP BY Category
ORDER BY total_profit DESC;


-- Q3: Profit by Category and Sub_Category (17 rows)
-- Expected: Copiers 55617.82 is highest; Tables -17725.48 is lowest
SELECT Category,
       Sub_Category,
       ROUND(SUM(Profit), 2)                                AS total_profit,
       ROUND(SUM(Sales), 2)                                 AS total_sales,
       ROUND(SUM(Profit) * 100 / NULLIF(SUM(Sales), 0), 2)  AS profit_margin_pct
FROM SampleSuperstore
GROUP BY Category, Sub_Category
ORDER BY total_profit DESC;


-- Q4: Profit by discount band (CTE)
-- Expected: No_Discount 4798 rows 320987.60 | 0.01-0.20 3803 rows 100785.47
--           0.21-0.40 460 rows -35817.47    | > 0.40 933 rows -99558.59
WITH banded AS (
    SELECT Profit,
           CASE
               WHEN Discount = 0    THEN 'No_Discount'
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


-- Q5: Top 3 Sub_Categories per Category (ROW_NUMBER)
-- Expected: Furniture: Chairs, Furnishings, Bookcases (negative)
--           Office Supplies: Paper, Binders, Storage
--           Technology: Copiers, Phones, Accessories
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


-- Q6: Worst 5 states by profit
-- Expected: Texas -25729.36 | Ohio -16971.38 | Pennsylvania -15559.96
--           Illinois -12607.89 | North Carolina -7490.91
SELECT TOP 5
       Region,
       State,
       ROUND(SUM(Profit), 2) AS total_profit
FROM SampleSuperstore
GROUP BY Region, State
ORDER BY total_profit ASC;


-- Q7: Average discount in the loss-making states
-- Expected avg discount: Texas 0.37 | Ohio 0.32 | Pennsylvania 0.33 | Illinois 0.39 | North Carolina 0.28
SELECT State,
       ROUND(AVG(Discount), 2) AS avg_discount,
       ROUND(SUM(Profit), 2)   AS total_profit
FROM SampleSuperstore
WHERE State IN ('Texas', 'Ohio', 'Pennsylvania', 'Illinois', 'North Carolina')
GROUP BY State
ORDER BY total_profit;


-- Q8: Loss-making rows per Sub_Category
SELECT Sub_Category,
       COUNT(*)                                                    AS total_rows,
       SUM(CASE WHEN Profit < 0 THEN 1 ELSE 0 END)                 AS loss_rows,
       ROUND(SUM(CASE WHEN Profit < 0 THEN Profit ELSE 0 END), 2)  AS total_loss
FROM SampleSuperstore
GROUP BY Sub_Category
ORDER BY total_loss ASC;


-- Q9: Texas deep-discount rows (discount above 40%) by Sub_Category
-- Expected: Binders 153 rows -14705.07 | Appliances 47 rows -6147.22 | Furnishings 81 rows -3312.68
SELECT Sub_Category,
       COUNT(*)              AS rows_count,
       ROUND(SUM(Sales), 2)  AS total_sales,
       ROUND(SUM(Profit), 2) AS total_profit
FROM SampleSuperstore
WHERE State = 'Texas'
  AND Discount > 0.4
GROUP BY Sub_Category
ORDER BY total_profit;


-- Q10: Binders profit by discount level
-- Expected rows: 337 | 573 | 380 | 233 for discounts 0 | 0.2 | 0.7 | 0.8
SELECT Discount,
       COUNT(*)              AS rows_count,
       ROUND(SUM(Profit), 2) AS total_profit
FROM SampleSuperstore
WHERE Sub_Category = 'Binders'
GROUP BY Discount
ORDER BY Discount;
