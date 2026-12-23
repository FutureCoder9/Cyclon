-- Procedure: calculate_order_total
-- Purpose: recalculate Orders.TotalAmount from the order's lines in OrderDetails.
--
-- The trigger update_orders_total_amount already keeps the total correct automatically.
-- This procedure is the repair tool: run it if a total is ever found to be wrong.
--
-- Rules:
--  * Uses the OrderDetails table. (The old version created a second table, order_items,
--    that duplicated OrderDetails.)
--  * An order with no lines gets a total of 0, not NULL.
--  * An unknown order raises an error. (An aggregate query never raises NO_DATA_FOUND,
--    so the old handler for it could never run.)
--  * No COMMIT inside: the caller controls the transaction.

CREATE OR REPLACE PROCEDURE calculate_order_total (
    p_orderid IN Orders.OrderID%TYPE
) AS
    v_total Orders.TotalAmount%TYPE;
BEGIN
    SELECT NVL(SUM(Quantity * Price), 0)
    INTO   v_total
    FROM   OrderDetails
    WHERE  OrderID = p_orderid;

    UPDATE Orders
    SET    TotalAmount = v_total
    WHERE  OrderID = p_orderid;

    IF SQL%ROWCOUNT = 0 THEN
        RAISE_APPLICATION_ERROR(-20001, 'Order ' || p_orderid || ' not found.');
    END IF;
END calculate_order_total;
/

-- Test 1: break the total of order 1 on purpose, then repair it. Expected result: 15500.
UPDATE Orders SET TotalAmount = 0 WHERE OrderID = 1;

BEGIN
    calculate_order_total(1);
END;
/

SELECT OrderID, TotalAmount FROM Orders WHERE OrderID = 1;
ROLLBACK;

-- Test 2: unknown order. Expected: ORA-20001.
BEGIN
    calculate_order_total(999999);
END;
/
