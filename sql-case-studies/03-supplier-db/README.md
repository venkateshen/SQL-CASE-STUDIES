# Case Study 3: Supplier Database

## Domain: Supply Chain & Inventory Management

This case study focuses on managing suppliers, parts, and their supply details. It covers core inventory concepts like price categorization, quantity tracking, and supplier-part relationships.

---

## Database Schema

The database consists of three main tables:

1.  **`SupplierMaster`**: Contains details of suppliers including their ID, Name, City, and Grade.
2.  **`PartMaster`**: Master list of parts with their ID, Name, Price, Category, and Quantity on Hand.
3.  **`SuplDetl`**: Transactional table recording which supplier (`SID`) supplied which part (`PID`) on a specific date (`DOS`) to a specific city, and the quantity supplied.

---

## Key SQL Concepts Covered

*   **Subqueries**: Using `IN`, `NOT IN`, and `EXISTS` to filter data across tables.
*   **Scalar Subqueries**: Calculating differences from the overall average price.
*   **Window Functions / CTEs**: Calculating averages and joining on aggregated values.
*   **Date Functions**: Extracting month names and numbers using `DATENAME` and `DATEPART`.
*   **Conditional Logic**: Categorizing part prices using `CASE WHEN`.
*   **Aggregations & Filtering**: Using `GROUP BY` with `HAVING` to find supply trends.

---

## How to Run

1.  Run `schema.sql` to create the `Supplier` database, tables, and insert sample data.
2.  Run `queries.sql` to see the answers to specific business questions.
