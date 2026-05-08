# Case Study 4 — Indian Bank

## Business Context

A bank needs operational reporting across its branches, products, accounts, and transactions — understanding balance distribution, transaction volume by type/branch, and manager-authorised activity.

## Schema (6 tables)

```
RegionMaster ←── BranchMaster ←── AccountMaster ←── TxnMaster
                                         │                │
                              ProductMaster           UserMaster
```

## Key Concepts

| Q | Question | Key Concept |
|---|----------|-------------|
| 1 | 2nd-highest + minimum balance | ROW_NUMBER() + UNION |
| 2 | TXN type × branch totals | Multi-column GROUP BY |
| 3 | Product with most accounts | COUNT in subquery + JOIN |
| 4 | Manager-authorised transactions | IN with subquery |
| 5a–d | Account counts at various granularities | Varied GROUP BY dimensions |

## Interview Talking Point: ROW_NUMBER vs RANK vs DENSE_RANK

For "2nd highest balance":
- `ROW_NUMBER()` always works — it gives a unique number per row even with ties, so rank 2 is always exactly one row. But if two accounts share the highest balance, row 2 is not truly the "2nd highest" — it's just the second row.
- `DENSE_RANK()` is semantically correct: if two accounts tie for rank 1, the next distinct value gets rank 2. This is what "2nd highest" usually means in business.

**Rule of thumb for interviews:** use `DENSE_RANK()` for "Nth highest/lowest" questions unless told otherwise.
