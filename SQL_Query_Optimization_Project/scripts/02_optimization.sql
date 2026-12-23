-- SQL Query Optimization: total sales per customer.
-- Run after 01_generate_test_data.sql. Use SQL Developer or SQL*Plus.
-- Run the steps in order. After each step, write down the numbers in the results table at the bottom.
--
-- How to measure: the hint gather_plan_statistics makes Oracle record the REAL work done.
-- DISPLAY_CURSOR then shows actual rows, time (A-Time) and block reads (Buffers).
-- EXPLAIN PLAN only shows estimates, so we do not use it for results.
-- In SQL*Plus first run:  SET SERVEROUTPUT OFF   (DISPLAY_CURSOR needs it off)

-- STEP 0: statistics + baseline without foreign key indexes
-- schema.sql creates these two indexes. Drop them so the baseline is honest.
DROP INDEX idx_orders_userid;
DROP INDEX idx_orderdetails_orderid;

BEGIN
    FOR t IN (SELECT table_name FROM user_tables
              WHERE  table_name IN ('USERS', 'ORDERS', 'ORDERDETAILS')) LOOP
        DBMS_STATS.GATHER_TABLE_STATS(USER, t.table_name);
    END LOOP;
END;
/

SELECT /*+ gather_plan_statistics */
       u.UserID, u.Username, SUM(od.Quantity * od.Price) AS TotalSales
FROM   Users u
JOIN   Orders o         ON o.UserID  = u.UserID
JOIN   OrderDetails od  ON od.OrderID = o.OrderID
GROUP  BY u.UserID, u.Username
ORDER  BY TotalSales DESC;

SELECT * FROM TABLE(DBMS_XPLAN.DISPLAY_CURSOR(format => 'ALLSTATS LAST'));
-- Record: total A-Time and Buffers (top row of the plan).
-- Expect full table scans (TABLE ACCESS FULL). For a report over ALL customers,
-- that may be the right plan. The test is whether indexes actually beat it.

-- STEP 1: covering composite indexes
-- A covering index holds every column the query needs, so Oracle can skip the table.
--   Orders:       join column + the column we need (UserID, OrderID)
--   OrderDetails: join column + the columns we sum (OrderID, Quantity, Price)
CREATE INDEX idx_orders_user_order    ON Orders(UserID, OrderID);
CREATE INDEX idx_od_order_qty_price   ON OrderDetails(OrderID, Quantity, Price);

BEGIN
    DBMS_STATS.GATHER_TABLE_STATS(USER, 'ORDERS');
    DBMS_STATS.GATHER_TABLE_STATS(USER, 'ORDERDETAILS');
END;
/

SELECT /*+ gather_plan_statistics */
       u.UserID, u.Username, SUM(od.Quantity * od.Price) AS TotalSales
FROM   Users u
JOIN   Orders o         ON o.UserID  = u.UserID
JOIN   OrderDetails od  ON od.OrderID = o.OrderID
GROUP  BY u.UserID, u.Username
ORDER  BY TotalSales DESC;

SELECT * FROM TABLE(DBMS_XPLAN.DISPLAY_CURSOR(format => 'ALLSTATS LAST'));
-- Record A-Time and Buffers again.
-- If Oracle still scans the tables and the numbers barely move, say so in the README.
-- An honest "indexes did not help this report" is a good finding.

-- STEP 2: materialized view (precomputed totals)
-- COMPLETE refresh rebuilds the whole view. START WITH / NEXT does it automatically every hour.
-- Between refreshes the numbers can be up to an hour old. That is the trade-off.
CREATE MATERIALIZED VIEW mv_total_sales_per_user
BUILD IMMEDIATE
REFRESH COMPLETE
START WITH SYSDATE NEXT SYSDATE + 1/24
AS
SELECT u.UserID, u.Username, SUM(od.Quantity * od.Price) AS TotalSales
FROM   Users u
JOIN   Orders o         ON o.UserID  = u.UserID
JOIN   OrderDetails od  ON od.OrderID = o.OrderID
GROUP  BY u.UserID, u.Username;

SELECT /*+ gather_plan_statistics */
       UserID, Username, TotalSales
FROM   mv_total_sales_per_user
ORDER  BY TotalSales DESC;

SELECT * FROM TABLE(DBMS_XPLAN.DISPLAY_CURSOR(format => 'ALLSTATS LAST'));
-- Record A-Time and Buffers again.

-- To refresh by hand:
-- EXEC DBMS_MVIEW.REFRESH('MV_TOTAL_SALES_PER_USER', 'C');

-- Results (fill in from your own runs; do not publish guesses)
-- | Version                   | A-Time | Buffers | Plan notes |
-- |---------------------------|--------|---------|------------|
-- | Step 0: no indexes        |        |         |            |
-- | Step 1: covering indexes  |        |         |            |
-- | Step 2: materialized view |        |         |            |
