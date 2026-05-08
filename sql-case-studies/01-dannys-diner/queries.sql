----------------------------------
-- CASE STUDY #1: DANNY'S DINER --
----------------------------------

USE dannys_diner;
GO

-- ============================================================
-- Q1. What is the total amount each customer spent?
--
-- Concept: JOIN + GROUP BY + SUM aggregate
-- Join sales → menu to get prices, then sum per customer.
-- ============================================================
SELECT
    s.customer_id                AS customer,
    SUM(m.price)                 AS total_spent
FROM   sales  s
JOIN   menu   m ON s.product_id = m.product_id
GROUP BY s.customer_id
ORDER BY s.customer_id;

-- ============================================================
-- Q2. How many days has each customer visited?
--
-- Concept: COUNT(DISTINCT ...) eliminates duplicate dates
-- (a customer who orders twice on the same day counts once).
-- ============================================================
SELECT
    customer_id,
    COUNT(DISTINCT order_date) AS visit_days
FROM   sales
GROUP BY customer_id;

-- ============================================================
-- Q3. What was the first item purchased by each customer?
--
-- Concept: Correlated subquery to find each customer's
-- earliest order_date, then retrieve all items on that date.
-- Assumption: no timestamp → all items on day 1 are "first".
-- ============================================================
SELECT
    s.customer_id,
    m.product_name AS first_item
FROM   sales  s
JOIN   menu   m ON s.product_id = m.product_id
WHERE  s.order_date = (
    SELECT MIN(order_date)
    FROM   sales
    WHERE  customer_id = s.customer_id
)
ORDER BY s.customer_id, s.product_id;

-- ============================================================
-- Q4. Most purchased item overall and how many times?
--
-- Concept: TOP 1 + ORDER BY DESC to get the single highest
-- count. Could also use RANK() OVER (...) for ties.
-- ============================================================
SELECT TOP 1
    m.product_name,
    COUNT(s.product_id) AS order_count
FROM   sales  s
JOIN   menu   m ON s.product_id = m.product_id
GROUP BY m.product_name
ORDER BY order_count DESC;

-- ============================================================
-- Q5. Most popular item per customer (handles ties).
--
-- Concept: Two-layer CTE.
--   Layer 1 — count orders per (customer, product).
--   Layer 2 — RANK() within each customer by count DESC.
-- Selecting rank=1 returns ALL tied top items per customer.
-- ============================================================
WITH cte_order_count AS (
    SELECT
        s.customer_id,
        m.product_name,
        COUNT(*) AS order_count
    FROM   sales s
    JOIN   menu  m ON s.product_id = m.product_id
    GROUP BY s.customer_id, m.product_name
),
cte_ranked AS (
    SELECT *,
        RANK() OVER (PARTITION BY customer_id ORDER BY order_count DESC) AS rn
    FROM cte_order_count
)
SELECT
    customer_id,
    product_name AS favourite_item,
    order_count
FROM cte_ranked
WHERE rn = 1;

-- ============================================================
-- Q6 & Q7 setup — Membership validation table
--
-- Creates a temp table combining sales, menu, and members
-- with a flag showing whether each purchase was AFTER (X)
-- or BEFORE ('') the loyalty join date.
-- Only members A and B appear (C has no join_date).
-- ============================================================
DROP TABLE IF EXISTS #membership_validation;

CREATE TABLE #membership_validation (
    customer_id  VARCHAR(1),
    order_date   DATE,
    product_name VARCHAR(5),
    price        INT,
    join_date    DATE,
    membership   VARCHAR(5)
);

INSERT INTO #membership_validation
SELECT
    s.customer_id,
    s.order_date,
    m.product_name,
    m.price,
    mem.join_date,
    CASE WHEN s.order_date >= mem.join_date THEN 'X' ELSE '' END AS membership
FROM   sales   s
JOIN   menu    m   ON s.product_id   = m.product_id
LEFT JOIN members mem ON mem.customer_id = s.customer_id
WHERE  mem.join_date IS NOT NULL
ORDER BY s.customer_id, s.order_date;

-- ============================================================
-- Q6. First item purchased AFTER becoming a member.
--
-- Concept: Filter to membership='X' (after join), then
-- RANK() within each customer to grab purchase_order=1.
-- ============================================================
WITH cte_first_after AS (
    SELECT
        customer_id,
        product_name,
        order_date,
        RANK() OVER (PARTITION BY customer_id ORDER BY order_date) AS purchase_order
    FROM #membership_validation
    WHERE membership = 'X'
)
SELECT customer_id, product_name, order_date
FROM   cte_first_after
WHERE  purchase_order = 1;

-- ============================================================
-- Q7. Last item purchased BEFORE becoming a member.
--
-- Concept: Same as Q6 but filter membership='' (pre-join)
-- and ORDER BY order_date DESC so rank=1 = most recent.
-- ============================================================
WITH cte_last_before AS (
    SELECT
        customer_id,
        product_name,
        order_date,
        RANK() OVER (PARTITION BY customer_id ORDER BY order_date DESC) AS purchase_order
    FROM #membership_validation
    WHERE membership = ''
)
SELECT customer_id, product_name, order_date
FROM   cte_last_before
WHERE  purchase_order = 1;

-- ============================================================
-- Q8. Total items and amount spent before becoming a member.
-- ============================================================
WITH cte_pre_member AS (
    SELECT customer_id, price
    FROM   #membership_validation
    WHERE  membership = ''
)
SELECT
    customer_id,
    COUNT(*)   AS total_items,
    SUM(price) AS total_spent
FROM cte_pre_member
GROUP BY customer_id
ORDER BY customer_id;

-- ============================================================
-- Q9. Loyalty points: $1 = 10 pts; sushi = 2× multiplier.
--
-- Concept: CASE WHEN inside SUM to apply conditional
-- multiplication — a very common interview pattern.
-- ============================================================
SELECT
    customer_id,
    SUM(
        CASE
            WHEN product_name = 'sushi' THEN price * 20   -- 2× = 10 * 2
            ELSE                              price * 10
        END
    ) AS total_points
FROM #membership_validation
WHERE order_date >= join_date   -- points only after joining
GROUP BY customer_id
ORDER BY customer_id;

-- ============================================================
-- Q10. Points in Jan 2021 with first-week 2× bonus on ALL items.
--
-- Rules:
--   a) Only count orders on/after join_date and up to 2021-01-31
--   b) First 7 days of membership → ALL items get 2× (price*20)
--   c) After first week: sushi = 2× (price*20), others = 1× (price*10)
--
-- Concept: DATEADD to calculate the end of the first week.
--          Nested CASE WHEN to apply tiered point logic.
-- ============================================================
WITH program_window AS (
    SELECT
        customer_id,
        join_date,
        DATEADD(DAY, 6, join_date) AS first_week_end   -- inclusive of join day
    FROM members
)
SELECT
    s.customer_id,
    SUM(
        CASE
            WHEN s.order_date BETWEEN pw.join_date AND pw.first_week_end
                THEN m.price * 20                          -- first-week 2× on everything
            WHEN m.product_name = 'sushi'
                THEN m.price * 20                          -- sushi always 2×
            ELSE m.price * 10
        END
    ) AS january_points
FROM        sales          s
JOIN        menu           m  ON m.product_id   = s.product_id
JOIN        program_window pw ON pw.customer_id = s.customer_id
WHERE  s.order_date BETWEEN pw.join_date AND '2021-01-31'
GROUP BY s.customer_id
ORDER BY s.customer_id;
