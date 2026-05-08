------------------------------
-- CASE STUDY #4: INDIAN BANK
------------------------------

USE INDIAN_BANK;
GO

-- ============================================================
-- Q1. Accounts with 2nd-highest AND minimum cleared balance.
--
-- Concept: ROW_NUMBER() OVER (ORDER BY CBALANCE DESC) to rank
-- all balances. Rank=2 gives the 2nd highest.
-- UNION combines two result sets: 2nd highest + global minimum.
-- ============================================================
SELECT am.NAME, bm.BranchName, am.CBALANCE
FROM   AccountMaster am
JOIN   BranchMaster  bm ON am.BRID = bm.BRID
WHERE  am.CBALANCE IN (
    -- 2nd highest balance
    SELECT CBALANCE
    FROM (
        SELECT CBALANCE,
               ROW_NUMBER() OVER (ORDER BY CBALANCE DESC) AS rnk
        FROM AccountMaster
    ) t
    WHERE rnk = 2

    UNION

    -- Minimum balance (could be same as 2nd highest — UNION handles it)
    SELECT MIN(CBALANCE)
    FROM AccountMaster
);

-- ============================================================
-- Q2. Transaction-type and branch-wise total amount.
--
-- Concept: Multi-column GROUP BY.
-- Two grouping keys produce a cross-product of all combinations.
-- ============================================================
SELECT
    TXN_TYPE,
    BRID,
    SUM(TXN_AMOUNT) AS total_amount
FROM TxnMaster
GROUP BY TXN_TYPE, BRID
ORDER BY TXN_TYPE, BRID;

-- ============================================================
-- Q3. Product with the maximum number of accounts.
--
-- Concept: Subquery to count accounts per product,
-- then JOIN to get the product name.
-- ============================================================
SELECT pm.ProductName, acc_counts.no_of_accounts
FROM   ProductMaster pm
JOIN (
    SELECT PID, COUNT(ACID) AS no_of_accounts
    FROM   AccountMaster
    GROUP BY PID
) acc_counts ON pm.PID = acc_counts.PID
ORDER BY no_of_accounts DESC;

-- ============================================================
-- Q4. Transactions authorised by a Manager.
--
-- Concept: IN clause with a hardcoded set, OR a subquery.
-- Managers have Designation = 'M' in UserMaster.
-- Using subquery is cleaner — doesn't rely on knowing user IDs.
-- ============================================================
SELECT COUNT(*) AS manager_authorised_txns
FROM   TxnMaster
WHERE  UserID IN (
    SELECT UserID
    FROM   UserMaster
    WHERE  Designation = 'M'
);

-- ============================================================
-- Q5. Product-wise + month-wise account counts (4 separate queries).
--
-- Q5a: Product × Month breakdown
-- Q5b: Total per product (all months)
-- Q5c: Total per month (all products)
-- Q5d: Grand total
--
-- Concept: Varying GROUP BY dimensions to drill up/down.
-- DATEPART(MM,...) for sorting, DATENAME(MM,...) for display.
-- ============================================================

-- Q5a: Product × Month
SELECT
    PID,
    DATENAME(MM, DOO) AS month_name,
    COUNT(DISTINCT ACID) AS no_of_accounts
FROM AccountMaster
GROUP BY PID, DATEPART(MM, DOO), DATENAME(MM, DOO)
ORDER BY PID, DATEPART(MM, DOO);

-- Q5b: Total per product
SELECT
    PID,
    COUNT(ACID) AS total_accounts
FROM AccountMaster
GROUP BY PID;

-- Q5c: Total per month
SELECT
    DATENAME(MM, DOO) AS month_name,
    COUNT(ACID)        AS total_accounts
FROM AccountMaster
GROUP BY DATEPART(MM, DOO), DATENAME(MM, DOO)
ORDER BY DATEPART(MM, DOO);

-- Q5d: Grand total
SELECT COUNT(*) AS total_accounts_in_bank
FROM AccountMaster;
