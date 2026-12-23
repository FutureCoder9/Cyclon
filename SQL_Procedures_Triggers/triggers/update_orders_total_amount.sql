-- Trigger: update_orders_total_amount
-- Purpose: keep Orders.TotalAmount equal to the sum of the order's lines in OrderDetails,
--          whenever a line is inserted, updated or deleted.
--
-- Why a compound trigger?
-- A normal row-level trigger cannot read the table that is being changed (ORA-04091, mutating table).
-- The compound trigger notes which orders were touched row by row, then recalculates each
-- of them once, after the statement has finished, when reading OrderDetails is allowed.
--
-- Details:
--  * An UPDATE that moves a line to another order recalculates BOTH orders.
--  * NVL(..., 0): an order whose last line is deleted gets a total of 0, not NULL
--    (TotalAmount is NOT NULL).
--  * The orders are visited with FIRST / NEXT, so only touched orders are updated.

CREATE OR REPLACE TRIGGER update_orders_total_amount
FOR INSERT OR UPDATE OR DELETE ON OrderDetails
COMPOUND TRIGGER

    TYPE t_order_set IS TABLE OF BOOLEAN INDEX BY PLS_INTEGER;
    g_touched t_order_set;

    AFTER EACH ROW IS
    BEGIN
        IF INSERTING OR UPDATING THEN
            g_touched(:NEW.OrderID) := TRUE;
        END IF;
        IF UPDATING OR DELETING THEN
            g_touched(:OLD.OrderID) := TRUE;
        END IF;
    END AFTER EACH ROW;

    AFTER STATEMENT IS
        v_orderid PLS_INTEGER;
    BEGIN
        v_orderid := g_touched.FIRST;
        WHILE v_orderid IS NOT NULL LOOP
            UPDATE Orders
            SET    TotalAmount = (SELECT NVL(SUM(Quantity * Price), 0)
                                  FROM   OrderDetails
                                  WHERE  OrderID = v_orderid)
            WHERE  OrderID = v_orderid;

            v_orderid := g_touched.NEXT(v_orderid);
        END LOOP;

        g_touched.DELETE;
    END AFTER STATEMENT;

END update_orders_total_amount;
/

-- Test 1: add a Helmet (product 2, price 500) to order 1. The total should go from 15500 to 16000.
SELECT OrderID, TotalAmount FROM Orders WHERE OrderID = 1;

INSERT INTO OrderDetails (OrderID, ProductID, Quantity, Price) VALUES (1, 2, 1, 500);

SELECT OrderID, TotalAmount FROM Orders WHERE OrderID = 1;

-- Test 2: delete that line again. The total should return to 15500.
DELETE FROM OrderDetails
WHERE  OrderID = 1 AND ProductID = 2 AND Quantity = 1 AND Price = 500
AND    ROWNUM = 1;

SELECT OrderID, TotalAmount FROM Orders WHERE OrderID = 1;

ROLLBACK;  -- leave the sample data untouched
