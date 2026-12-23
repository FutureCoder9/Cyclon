# SQL Query Optimization

Tuning a reporting query on the Cyclon database: total sales per customer. The approach is to measure first, change one thing at a time, and measure again.

## The query

```sql
SELECT u.UserID, u.Username, SUM(od.Quantity * od.Price) AS TotalSales
FROM   Users u
JOIN   Orders o        ON o.UserID   = u.UserID
JOIN   OrderDetails od ON od.OrderID = o.OrderID
GROUP  BY u.UserID, u.Username
ORDER  BY TotalSales DESC;
```

## Files

| File | Purpose |
|------|---------|
| `scripts/01_generate_test_data.sql` | Generates 1,000 users, 200 products, 100,000 orders and about 300,000 order lines |
| `scripts/02_optimization.sql` | Baseline, then covering indexes, then a materialized view, with measurement after each step |
| `screenshots/` | Execution plans from the first run (10 rows) |

## Method

- Statistics are gathered before every measurement (`DBMS_STATS`).
- Each query runs with the hint `gather_plan_statistics`, and `DBMS_XPLAN.DISPLAY_CURSOR` shows the actual time and block reads. `EXPLAIN PLAN` only shows estimates, so it is not used for results.
- **Baseline:** no indexes on the foreign keys.
- **Step 1:** covering composite indexes, `Orders(UserID, OrderID)` and `OrderDetails(OrderID, Quantity, Price)`. They hold every column the query reads, so Oracle can answer from the index without reading the table.
- **Step 2:** a materialized view with the precomputed totals, refreshed every hour. Between refreshes the numbers can be up to an hour old.

## Run 1: 10 orders (screenshots)

| Version | Plan cost | Plan |
|---------|-----------|------|
| No indexes | 11 | Full scans of Orders, OrderDetails and Users, two hash joins |
| With indexes | 10 | Index scans, merge join |

With only 10 orders, the difference is too small to mean anything. The times shown in SQL Developer (3.2 s and 0.5 s) include fetching and caching, so they do not measure the plan. This run only shows that the optimizer reacts to the indexes. A fair test needs realistic volume.

## Run 2: 100,000 orders

| Version | Elapsed time | Buffer gets | Plan |
|---------|--------------|-------------|------|
| No indexes | | | |
| Covering indexes | | | |
| Materialized view | | | |

## Findings

- A full table scan is not automatically a problem. For a report over all customers, scanning and hash joining can be the best plan. Indexes help when a query reads a small part of a table.
- A materialized view trades freshness for speed. It suits reports that tolerate old data, such as a nightly sales summary.
