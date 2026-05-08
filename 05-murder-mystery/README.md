# Case Study 5 — SQL Murder Mystery

## The Crime

> A murder was committed in **SQL City** on **January 15, 2018**. The detective needs your help to find the killer using only the database.

Original puzzle: [mystery.knightlab.com](https://mystery.knightlab.com)

## Dataset Setup

Import the provided CSV files into your SQL Server database:

| File | Table Name |
|------|-----------|
| `Crime Scene.csv` | `[Crime Scene]` |
| `Person.csv` | `Person` |
| `Interviews.csv` | `Interviews` |
| `GetFitNow members.csv` | `[GetFitNow members]` |
| `GetFitNow check in.csv` | `[GetFitNow check in]` |
| `Drivers license.csv` | `[Drivers license]` |

## Investigation Flow

```
Crime Scene Report
       ↓
  2 Witnesses identified (Northwestern Dr + Franklin Ave)
       ↓
  Witness Interviews read
       ↓
  Gym check-in: Jan 9, membership starts with "48Z"
       ↓
  Gold members only: Joe Germuska or Jeremy Bowers
       ↓
  Car plate "H42W" → Jeremy Bowers confirmed
```

## Key SQL Concepts

| Concept | Where Used |
|---------|-----------|
| `CAST(Date AS DATE)` — strip time from datetime | Step 1 |
| `ORDER BY ... DESC` + `TOP 1` — last house = highest address number | Step 2 |
| `LIKE 'Annabel%'` — partial name match | Step 2 |
| `IN (id1, id2)` — multi-value filter | Step 3 |
| `LIKE '%H42W%'` — substring plate match | Step 6 |
| Subquery in FROM (derived table) | Step 6 |

## Interview Talking Point

This case study demonstrates **deductive reasoning through SQL** — each query narrows the suspect list using clues from the previous result. This mirrors real analytical work where you iteratively filter and join data to reach a conclusion, rather than writing one giant query upfront.
