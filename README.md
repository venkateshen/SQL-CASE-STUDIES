# SQL Case Studies Portfolio

A collection of **7 SQL case studies** covering real-world business domains — restaurants, banking, e-commerce, hospitality, and more. All queries are written in **MS SQL Server (T-SQL)**.

---

## Case Studies

| # | Case Study | Domain | Key SQL Concepts |
|---|------------|--------|-----------------|
| 1 | [Danny's Diner](./01-dannys-diner/) | Restaurant | Joins, CTEs, Window Functions, CASE WHEN |
| 2 | [School DB](./02-school-db/) | Education | Subqueries, HAVING, LEFT JOIN, NOT IN |
| 3 | [Supplier DB](./03-supplier-db/) | Supply Chain | EXISTS, Correlated Subqueries, AVG |
| 4 | [Indian Bank](./04-indian-bank/) | Banking | ROW_NUMBER, UNION, GROUP BY, ROLLUP |
| 5 | [Murder Mystery](./05-murder-mystery/) | Investigation | Multi-table JOINs, LIKE, Deductive Logic |
| 6 | [Credit Card India](./06-credit-card-india/) | FinTech / EDA | LAG, DENSE_RANK, DATEPART, CTE chains |
| 7 | [OYO Hotels](./07-oyo-hotels/) | Hospitality | DATEDIFF, EXCEPT, Aggregation, Cohorts |

---

## Interview Cheat Sheet

### Window Functions
```sql
ROW_NUMBER() OVER (PARTITION BY col ORDER BY col)  -- unique sequential rank
RANK()        OVER (PARTITION BY col ORDER BY col)  -- gaps on tie
DENSE_RANK()  OVER (PARTITION BY col ORDER BY col)  -- no gaps on tie
LAG(col, 1)   OVER (PARTITION BY col ORDER BY col)  -- value from previous row
```

### CTE Pattern
```sql
WITH cte1 AS (
    SELECT ...
),
cte2 AS (
    SELECT ... FROM cte1
)
SELECT * FROM cte2;
```

### CASE WHEN
```sql
CASE
    WHEN price >= 500 THEN 'Costly'
    WHEN price >= 200 THEN 'Medium'
    ELSE 'Cheap'
END AS price_category
```

### Correlated Subquery
```sql
-- Runs once per outer row; references outer alias (s) inside
WHERE order_date = (
    SELECT MIN(order_date)
    FROM sales
    WHERE customer_id = s.customer_id  -- <-- outer reference
)
```

### SQL Execution Order (memorise this for interviews)
```
FROM / JOIN  →  WHERE  →  GROUP BY  →  HAVING
→  Window Functions  →  SELECT  →  DISTINCT
→  UNION / INTERSECT / EXCEPT  →  ORDER BY  →  TOP / LIMIT
```

---

## How to Run

1. Open **SQL Server Management Studio (SSMS)**
2. Inside each case study folder, run `schema.sql` first — creates tables and inserts data
3. Then run `queries.sql` — every question has a comment + the SQL answer
4. Concepts transfer to PostgreSQL/MySQL with minor syntax changes (e.g. `TOP 1` → `LIMIT 1`)
