# Case Study 7 — OYO Hotels

## Business Context

OYO Rooms wants to analyse hotel booking performance across Indian cities — understanding cancellations, revenue leakage, discount patterns, and customer retention.

## Dataset Setup

Load the provided Excel files into SQL Server:
- `Oyo_Sales.xlsx` → `OYO.Hotel_Sales`
- `Oyo_City.xlsx`  → `OYO.City`

Then run the `ALTER TABLE` + `UPDATE` block at the top of `queries.sql` to add the derived columns `Price`, `no_of_nights`, and `rate`.

## Schema

```
OYO.City                OYO.Hotel_Sales
---------               ---------------
hotel_id (PK)  ──────── hotel_id (FK)
city                     customer_id
                         date_of_booking
                         check_in / check_out
                         no_of_rooms
                         status (Stayed / Cancelled / No Show)
                         amount
                         discount
                         Price  (derived = amount + discount)
                         no_of_nights (derived)
                         rate   (derived = price per room per night)
```

## Key Business Insights

1. **Bangalore, Gurgaon & Delhi** have the highest booking volumes.
2. ~50% of bookings are made on the day of check-in itself — very last-minute behaviour.
3. **Pune, Kolkata & Mumbai** have higher average room rates — potential expansion opportunity.
4. Cancellation rate is high in most cities — OYO should investigate root causes.

## Key SQL Concepts

| Q | Question | Key Concept |
|---|----------|-------------|
| 3 | Cancellation rate | Conditional SUM / COUNT |
| 5 | Lead-time distribution | DATEDIFF in GROUP BY |
| 7 | Gross vs net revenue | SUM(CASE WHEN status IN ...) |
| 9 | Repeat vs new customers | INTERSECT and EXCEPT set operators |

## Interview Talking Point: INTERSECT vs EXCEPT

```sql
-- Customers in both January AND February (repeat)
SELECT customer_id FROM feb_customers
INTERSECT
SELECT customer_id FROM jan_customers

-- Customers in February but NOT January (new)
SELECT customer_id FROM feb_customers
EXCEPT
SELECT customer_id FROM jan_customers
```

`INTERSECT` and `EXCEPT` are **set operators** (like `UNION`) that work on full result sets. They're often cleaner than `IN` + subquery for cohort analysis, and they automatically deduplicate.
