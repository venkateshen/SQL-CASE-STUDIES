# Case Study 1 — Danny's Diner

## Business Context

Danny opened a small Japanese restaurant and wants to understand customer behaviour well enough to decide whether to expand his loyalty program. He has 3 months of data across three tables.

## Entity Relationship Diagram

```
sales              menu              members
-----------        ----------        -----------
customer_id  ──┐   product_id  PK    customer_id PK
order_date      │   product_name     join_date
product_id  ────┘── price
                FK
```

## Tables

| Table | Rows | Description |
|-------|------|-------------|
| `sales` | 15 | One row per item ordered (no timestamp) |
| `menu` | 3 | Product ID → name + price |
| `members` | 2 | Loyalty join date (only A and B; C is non-member) |

## Questions & Concepts

| Q | Question | Key Concept |
|---|----------|-------------|
| 1 | Total spend per customer | JOIN + GROUP BY + SUM |
| 2 | Visit days per customer | COUNT(DISTINCT date) |
| 3 | First item purchased | Correlated subquery with MIN |
| 4 | Most purchased item overall | TOP 1 + ORDER BY DESC |
| 5 | Most popular item per customer | CTE + RANK() OVER PARTITION |
| 6 | First item after joining loyalty | Temp table + RANK() |
| 7 | Last item before joining loyalty | RANK() ORDER BY DESC |
| 8 | Spend before membership | Filter on temp table flag |
| 9 | Loyalty points (sushi 2×) | CASE WHEN inside SUM |
| 10 | Jan points with first-week bonus | DATEADD + tiered CASE WHEN |

## Key Interview Talking Points

**Why `RANK()` instead of `ROW_NUMBER()` for Q5?**
`ROW_NUMBER()` assigns unique numbers even for ties — if two items have equal order counts, one would arbitrarily get rank 1. `RANK()` gives both tied items rank 1, which is the correct business answer ("all equally popular items").

**Why a temp table for Q6–Q10?**
The membership validation table is used repeatedly across multiple questions. Building it once as `#membership_validation` avoids repeating the three-way JOIN and CASE logic in every query — the same principle as normalising a CTE that would otherwise be duplicated.

**`COUNT(DISTINCT order_date)` vs `COUNT(order_date)`**
A customer ordering 3 items on the same day should count as 1 visit, not 3. `DISTINCT` collapses duplicate dates per customer before counting.
