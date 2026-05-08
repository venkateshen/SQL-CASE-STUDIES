# Case Study 6 — Credit Card Spending in India

## Business Context

EDA on 26,052 credit card transactions across Indian cities (Oct 2013 – May 2015). One flat table. Questions focus on city-level performance, gender spend patterns, card type growth, and weekend behaviour.

## Dataset

Download from Kaggle. Import into SQL Server as table `credit_card_transactions`.

Columns: `[Index]`, `City`, `Date`, `Card_Type`, `Exp_Type`, `Gender`, `Amount`

## Questions & Concepts

| Q | Question | Key SQL Concept |
|---|----------|----------------|
| 1 | Top 5 cities + % contribution | CTE + CROSS JOIN grand total |
| 2 | Highest spend month per card type | CTE + RANK() OVER PARTITION |
| 3 | Transaction hitting ₹10L cumulative | Running SUM window function |
| 4 | City with lowest Gold card % | Conditional SUM + NULLIF |
| 5 | Highest + lowest expense type per city | Pivot with MAX(CASE WHEN) |
| 6 | Female spend % per expense type | Filtered aggregation |
| 7 | Highest MoM growth in Jan 2014 | LAG() window function |
| 8 | Weekend city with highest spend/txn ratio | DATEPART(WEEKDAY) |
| 9 | City reaching 500th transaction fastest | ROW_NUMBER + DATEDIFF |

## Key Interview Talking Points

**Running totals (Q3)**
```sql
SUM(Amount) OVER (
    PARTITION BY Card_Type
    ORDER BY Date, [Index]
    ROWS BETWEEN UNBOUNDED PRECEDING AND CURRENT ROW
)
```
`ROWS BETWEEN UNBOUNDED PRECEDING AND CURRENT ROW` makes SUM accumulate from the beginning of the partition to the current row — this is a **running total**.

**LAG() for month-over-month (Q7)**
```sql
LAG(total_spend, 1) OVER (PARTITION BY Card_Type, Exp_Type ORDER BY yr, mo)
```
`LAG(col, n)` returns the value from `n` rows back within the partition. Perfect for comparing current period to previous period without a self-join.

**Pivot without PIVOT keyword (Q5)**
```sql
MAX(CASE WHEN max_spent = spent THEN Exp_Type END) AS highest_expense_type
```
Conditional MAX(CASE WHEN) is a portable, readable way to pivot rows into columns — works in SQL Server, PostgreSQL, and MySQL.
