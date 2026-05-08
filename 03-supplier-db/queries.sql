----------------------------
-- CASE STUDY #3: SUPPLIER DB
----------------------------

USE Supplier;
GO

-- ============================================================
-- Q1. Month-wise average supply quantity, only where avg > 250.
--
-- Concept: GROUP BY month + HAVING on AVG aggregate.
-- DATEPART gives the month number (for sorting); DATENAME gives the name.
-- ============================================================
SELECT
    DATEPART(MM, DOS)  AS month_no,
    DATENAME(MM, DOS)  AS month_name,
    AVG(QTYSUPPLIED)   AS avg_qty_supplied
FROM   SuplDetl
GROUP BY DATENAME(MM, DOS), DATEPART(MM, DOS)
HAVING AVG(QTYSUPPLIED) > 250
ORDER BY month_no;

-- ============================================================
-- Q2. Suppliers who do NOT supply part with PID = 1.
--
-- Concept: NOT IN with a subquery.
-- Find all SIDs that have ever supplied PID=1, then exclude them.
-- ============================================================
SELECT DISTINCT Name
FROM   SupplierMaster
WHERE  SID NOT IN (
    SELECT DISTINCT SID
    FROM   SuplDetl
    WHERE  PID = 1
);

-- ============================================================
-- Q3. Part ID, name, price, and difference from overall average.
--
-- Concept: Scalar subquery in SELECT clause.
-- The subquery (AVG of all prices) runs once and is reused per row.
-- ROUND avoids floating-point noise.
-- ============================================================
SELECT
    PID,
    Name,
    Price,
    Price - (SELECT ROUND(AVG(Price), 0) FROM PartMaster) AS diff_from_avg
FROM PartMaster
ORDER BY PID;

-- ============================================================
-- Q4. Suppliers who supplied AT LEAST 2 parts with qty < 500.
--
-- Concept: JOIN + WHERE qty filter + GROUP BY + HAVING COUNT >= 2.
-- The WHERE eliminates individual rows with high qty first,
-- then HAVING checks the group size.
-- ============================================================
SELECT
    sm.Name,
    COUNT(sd.SID) AS parts_supplied_under_500
FROM   SupplierMaster sm
JOIN   SuplDetl       sd ON sm.SID = sd.SID
WHERE  sd.QTYSUPPLIED < 500
GROUP BY sm.Name
HAVING COUNT(sd.SID) >= 2
ORDER BY parts_supplied_under_500 DESC;

-- ============================================================
-- Q5. Suppliers who live in a city where NO supply was delivered.
--
-- Concept: EXISTS with a correlated subquery.
-- "Lives in city X but has supplied to a different city" means
-- at least one supply record where SD.CITY != SM.CITY for the same SID.
-- ============================================================
SELECT DISTINCT sm.Name
FROM   SupplierMaster sm
WHERE EXISTS (
    SELECT 1
    FROM   SuplDetl sd
    WHERE  sd.SID  = sm.SID
      AND  sd.CITY <> sm.CITY
);

-- ============================================================
-- Q6. Parts NOT supplied in May 2019.
--
-- Concept: NOT IN with date-range subquery.
-- Inner query finds all PIDs that WERE supplied in May 2019.
-- Outer query returns everything not in that set.
-- ============================================================
SELECT Name
FROM   PartMaster
WHERE  PID NOT IN (
    SELECT PID
    FROM   SuplDetl
    WHERE  DATENAME(MM, DOS) = 'May'
      AND  DATEPART(YY, DOS) = 2019
);

-- ============================================================
-- Q7. Price category per part: Cheap / Medium / Costly.
--
-- Concept: CASE WHEN on a raw column value in SELECT.
-- Thresholds: < 200 = Cheap, 200-499 = Medium, >= 500 = Costly.
-- ============================================================
SELECT
    Name,
    Price,
    CASE
        WHEN Price >= 500 THEN 'Costly'
        WHEN Price >= 200 THEN 'Medium'
        ELSE                   'Cheap'
    END AS price_category
FROM PartMaster
ORDER BY Price DESC;

-- ============================================================
-- Q8. Suppliers who supplied exactly 100 units of part PID 16.
--
-- Concept: IN with a filtered subquery — clean and readable.
-- ============================================================
SELECT Name, SID
FROM   SupplierMaster
WHERE  SID IN (
    SELECT SID
    FROM   SuplDetl
    WHERE  PID         = 16
      AND  QTYSUPPLIED = 100
);

-- ============================================================
-- Q9. Parts whose price is above the overall average.
--
-- Concept: CTE for average, then LEFT JOIN on price > avg.
-- Alternative: scalar subquery in WHERE — both are valid.
-- CTE approach is more readable and reusable.
-- ============================================================
WITH avg_price AS (
    SELECT ROUND(AVG(Price), 0) AS avg_val
    FROM   PartMaster
)
SELECT
    p.Name,
    p.Price,
    a.avg_val AS overall_avg_price
FROM   PartMaster  p
JOIN   avg_price   a ON p.Price > a.avg_val
ORDER BY p.Price DESC;

-- ============================================================
-- Q10. Parts and total quantity supplied by supplier SID = 70.
--
-- Concept: Subquery to isolate one supplier's supply records,
-- then JOIN PartMaster to get the part name.
-- ============================================================
SELECT
    pm.Name       AS part_name,
    sd.QTYSUPPLIED AS qty_supplied
FROM (
    SELECT DISTINCT PID, QTYSUPPLIED
    FROM   SuplDetl
    WHERE  SID = 70
) sd
JOIN PartMaster pm ON sd.PID = pm.PID
ORDER BY pm.Name;
