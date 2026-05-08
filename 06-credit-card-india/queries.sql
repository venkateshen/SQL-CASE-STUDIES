---------------------------------------------
-- CASE STUDY #6: CREDIT CARD SPENDING INDIA
---------------------------------------------
-- Domain  : FinTech / Exploratory Data Analysis
-- Tool    : MS SQL Server
-- Dataset : 26,052 credit card transactions (Oct 2013 – May 2015)
-- Table   : credit_card_transactions
--
-- Columns:
--   [Index], City, Date (DATE), Card_Type, Exp_Type,
--   Gender ('M'/'F'), Amount (numeric)
--
-- Card types  : Silver, Gold, Platinum, Signature
-- Expense types: Bills, Food, Fuel, Grocery, Entertainment, Travel

-- USE Your_Database_Name;
GO

-- ============================================================
-- EXPLORATORY — data quality and basic shape
-- ============================================================
SELECT
    SUM(CASE WHEN City      IS NULL THEN 1 ELSE 0 END) AS city_nulls,
    SUM(CASE WHEN Date      IS NULL THEN 1 ELSE 0 END) AS date_nulls,
    SUM(CASE WHEN Card_Type IS NULL THEN 1 ELSE 0 END) AS card_nulls,
    SUM(CASE WHEN Exp_Type  IS NULL THEN 1 ELSE 0 END) AS exptype_nulls,
    SUM(CASE WHEN Gender    IS NULL THEN 1 ELSE 0 END) AS gender_nulls,
    SUM(CASE WHEN Amount    IS NULL THEN 1 ELSE 0 END) AS amount_nulls
FROM credit_card_transactions;

SELECT COUNT(1)       AS total_rows FROM credit_card_transactions;
SELECT MIN(Date)      AS earliest_date FROM credit_card_transactions;
SELECT MAX(Date)      AS latest_date   FROM credit_card_transactions;

-- ============================================================
-- Q1. Top 5 cities by total spend + their % of total spend.
--
-- Concept: Two CTEs — one for top-5 cities, one for grand total.
-- Cross-join the totals CTE (single row) to calculate percentage.
-- FORMAT(..., 'f2') gives 2 decimal places.
-- ============================================================
WITH top5_cities AS (
    SELECT TOP 5
        City,
        SUM(Amount) AS city_spend
    FROM credit_card_transactions
    GROUP BY City
    ORDER BY city_spend DESC
),
grand_total AS (
    SELECT SUM(Amount) AS total_spend
    FROM credit_card_transactions
)
SELECT
    t.City,
    t.city_spend,
    FORMAT(100.0 * t.city_spend / g.total_spend, 'f2') AS pct_of_total
FROM top5_cities t
CROSS JOIN grand_total g
ORDER BY t.city_spend DESC;

-- ============================================================
-- Q2. Highest-spend month per card type and that month's total.
--
-- Concept: CTE with month aggregation, then RANK() per card type.
-- PARTITION BY Card_Type → ranks months independently per card.
-- ============================================================
WITH monthly_spend AS (
    SELECT
        Card_Type,
        DATEPART(YEAR,  Date) AS yr,
        DATEPART(MONTH, Date) AS mo,
        SUM(Amount)           AS total_spend
    FROM credit_card_transactions
    GROUP BY Card_Type, DATEPART(YEAR, Date), DATEPART(MONTH, Date)
),
ranked AS (
    SELECT *,
        RANK() OVER (PARTITION BY Card_Type ORDER BY total_spend DESC) AS rn
    FROM monthly_spend
)
SELECT
    Card_Type,
    DATENAME(MONTH, DATEFROMPARTS(yr, mo, 1)) AS highest_spend_month,
    yr,
    total_spend
FROM ranked
WHERE rn = 1
ORDER BY Card_Type;

-- ============================================================
-- Q3. Transaction where each card type first hits ₹10,00,000 cumulative spend.
--
-- Concept: Running total using SUM() as a window function.
-- MIN() over the partition gives the first row crossing the threshold.
-- ============================================================
WITH running_total AS (
    SELECT *,
        SUM(Amount) OVER (
            PARTITION BY Card_Type
            ORDER BY Date, [Index]
            ROWS BETWEEN UNBOUNDED PRECEDING AND CURRENT ROW
        ) AS cumulative_spend
    FROM credit_card_transactions
)
SELECT *
FROM running_total
WHERE cumulative_spend >= 1000000
  AND cumulative_spend - Amount < 1000000;  -- this row crossed the threshold

-- ============================================================
-- Q4. City with the lowest Gold card spend percentage.
--
-- Concept: Conditional SUM (Gold spend) / total spend per city.
-- NULLIF prevents divide-by-zero on cities with no Gold txns.
-- ============================================================
WITH city_spend AS (
    SELECT
        City,
        SUM(CASE WHEN Card_Type = 'Gold' THEN Amount ELSE 0 END) AS gold_spend,
        SUM(Amount)                                               AS total_spend
    FROM credit_card_transactions
    GROUP BY City
)
SELECT TOP 1
    City,
    FORMAT(100.0 * gold_spend / NULLIF(total_spend, 0), 'f2') AS gold_pct
FROM city_spend
ORDER BY gold_pct ASC;

-- ============================================================
-- Q5. Per city: highest and lowest expense type.
--
-- Concept: Three-layer CTE.
--   Layer 1: city × expense type totals
--   Layer 2: min and max total per city
--   Layer 3: pivot using conditional MAX(CASE WHEN ...)
--            to get the type names that match min/max values.
-- ============================================================
WITH city_exp AS (
    SELECT City, Exp_Type, SUM(Amount) AS spent
    FROM credit_card_transactions
    GROUP BY City, Exp_Type
),
city_minmax AS (
    SELECT City,
           MIN(spent) AS min_spent,
           MAX(spent) AS max_spent
    FROM city_exp
    GROUP BY City
)
SELECT
    ce.City,
    MAX(CASE WHEN mm.max_spent = ce.spent THEN ce.Exp_Type END) AS highest_expense_type,
    MAX(CASE WHEN mm.min_spent = ce.spent THEN ce.Exp_Type END) AS lowest_expense_type
FROM city_exp    ce
JOIN city_minmax mm ON ce.City = mm.City
GROUP BY ce.City
ORDER BY ce.City;

-- ============================================================
-- Q6. Female spend percentage by expense type.
--
-- Concept: Filter to Gender='F', group by Exp_Type,
-- then divide by total female spend (cross-joined single row).
-- ============================================================
WITH female_by_type AS (
    SELECT Exp_Type, SUM(Amount) AS type_spend
    FROM credit_card_transactions
    WHERE Gender = 'F'
    GROUP BY Exp_Type
),
female_total AS (
    SELECT SUM(Amount) AS total_female_spend
    FROM credit_card_transactions
    WHERE Gender = 'F'
)
SELECT
    f.Exp_Type,
    FORMAT(100.0 * f.type_spend / ft.total_female_spend, 'f2') AS pct_female_contribution
FROM female_by_type  f
CROSS JOIN female_total ft
ORDER BY pct_female_contribution DESC;

-- ============================================================
-- Q7. Card type + expense type with highest MoM growth in Jan 2014.
--
-- Concept: LAG() to get the previous month's spend.
-- MoM growth % = (current - previous) / previous * 100
-- Filter to Jan 2014 after calculating LAG.
-- ============================================================
WITH monthly AS (
    SELECT
        Card_Type,
        Exp_Type,
        DATEPART(YEAR,  Date) AS yr,
        DATEPART(MONTH, Date) AS mo,
        SUM(Amount)           AS total_spend
    FROM credit_card_transactions
    GROUP BY Card_Type, Exp_Type, DATEPART(YEAR, Date), DATEPART(MONTH, Date)
),
with_lag AS (
    SELECT *,
        LAG(total_spend, 1) OVER (
            PARTITION BY Card_Type, Exp_Type
            ORDER BY yr, mo
        ) AS prev_month_spend
    FROM monthly
),
growth AS (
    SELECT *,
        100.0 * (total_spend - prev_month_spend) / NULLIF(prev_month_spend, 0) AS mom_growth_pct
    FROM with_lag
    WHERE yr = 2014 AND mo = 1
)
SELECT TOP 1
    Card_Type,
    Exp_Type,
    FORMAT(mom_growth_pct, 'f2') AS mom_growth_pct
FROM growth
ORDER BY mom_growth_pct DESC;

-- ============================================================
-- Q8. City with highest spend-per-transaction on weekends.
--
-- Concept: DATEPART(WEEKDAY,...) — 1=Sunday, 7=Saturday in SQL Server
-- (depends on @@DATEFIRST setting; default is 7 for Sunday).
-- Ratio = total spend / number of transactions.
-- ============================================================
SELECT TOP 1
    City,
    SUM(Amount)         AS total_spend,
    COUNT(1)            AS txn_count,
    SUM(Amount)/COUNT(1) AS spend_per_txn
FROM credit_card_transactions
WHERE DATEPART(WEEKDAY, Date) IN (1, 7)   -- Sunday=1, Saturday=7
GROUP BY City
ORDER BY spend_per_txn DESC;

-- ============================================================
-- Q9. City that reached its 500th transaction in the fewest days.
--
-- Concept: Three-layer CTE.
--   CTE1: cities that have at least 500 transactions.
--   CTE2: ROW_NUMBER per city ordered by date → label each txn.
--   CTE3: JOIN to find the date of the 500th transaction.
-- DATEDIFF(DAY, first_date, 500th_txn_date) → days elapsed.
-- ============================================================
WITH cities_500 AS (
    SELECT City, MIN(Date) AS first_txn_date
    FROM credit_card_transactions
    GROUP BY City
    HAVING COUNT(1) >= 500
),
numbered AS (
    SELECT
        City,
        Date,
        ROW_NUMBER() OVER (PARTITION BY City ORDER BY Date) AS txn_no
    FROM credit_card_transactions
    WHERE City IN (SELECT City FROM cities_500)
),
five_hundredth AS (
    SELECT n.City, n.Date AS txn_500_date, c.first_txn_date
    FROM numbered n
    JOIN cities_500 c ON n.City = c.City
    WHERE n.txn_no = 500
)
SELECT TOP 1
    City,
    first_txn_date,
    txn_500_date,
    DATEDIFF(DAY, first_txn_date, txn_500_date) AS days_to_500th_txn
FROM five_hundredth
ORDER BY days_to_500th_txn;
