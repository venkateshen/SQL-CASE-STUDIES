# Case Study 2 — School DB

## Business Context

A training institute needs to analyse course enrolments, student demographics, grades, and fee waivers to understand which courses are popular, which students excel, and how the fee-waiver programme is working.

## Schema

```
CourseMaster          StudentMaster         EnrollmentMaster
-------------         --------------        ----------------
CID (PK)              SID (PK)              CID (FK → CourseMaster)
CourseName            Name                  SID (FK → StudentMaster)
Category (B/M/A)      Origin (L/F)          DOE (date of enrolment)
Fee                   Type (U/G)            FWF (fee waiver flag: 1/0)
                                            Grade (O/A/B/C)
```

## Key Concepts Demonstrated

| Concept | Used In |
|---------|---------|
| NOT IN with nested subquery | Q1 |
| CTE + MAX() to handle ties | Q2 |
| Multi-table JOIN + WHERE filters | Q3, Q9 |
| Anti-join (LEFT JOIN + IS NULL) | Q4 |
| CASE WHEN on aggregate in SELECT | Q5 |
| HAVING COUNT = exact value | Q6 |
| MONTH() + YEAR() date filtering | Q10 |

## Interview Talking Point: HAVING vs WHERE

`WHERE` filters individual rows **before** grouping.
`HAVING` filters **groups** after `GROUP BY` is applied.

You cannot use aggregate functions like `COUNT(*)` in a `WHERE` clause. They must go in `HAVING` (or in a CTE/subquery).

```sql
-- WRONG: aggregate in WHERE
WHERE COUNT(*) = 2

-- RIGHT: aggregate in HAVING
GROUP BY Name
HAVING COUNT(*) = 2
```
