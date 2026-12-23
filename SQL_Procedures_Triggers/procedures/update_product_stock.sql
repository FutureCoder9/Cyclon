-- Procedure: update_product_stock
-- Purpose: add to or remove from a product's stock. Positive number = stock in, negative = stock out.
--
-- Rules:
--  * The product row is locked (FOR UPDATE) so two sessions cannot change stock at the same time.
--  * Stock can never go below zero. If it would, the call fails with an error.
--    (The old version silently set stock to 0, which hid overselling.)
--  * No COMMIT inside: the caller controls the transaction.

CREATE OR REPLACE PROCEDURE update_product_stock (
    p_productid       IN Products.ProductID%TYPE,
    p_quantity_change IN NUMBER
) AS
    v_current_stock Products.StockQuantity%TYPE;
BEGIN
    IF p_quantity_change IS NULL THEN
        RAISE_APPLICATION_ERROR(-20003, 'Quantity change is required.');
    END IF;

    SELECT StockQuantity
    INTO   v_current_stock
    FROM   Products
    WHERE  ProductID = p_productid
    FOR UPDATE;

    IF v_current_stock + p_quantity_change < 0 THEN
        RAISE_APPLICATION_ERROR(
            -20002,
            'Not enough stock for product ' || p_productid ||
            ': in stock ' || v_current_stock || ', requested change ' || p_quantity_change || '.'
        );
    END IF;

    UPDATE Products
    SET    StockQuantity = StockQuantity + p_quantity_change
    WHERE  ProductID = p_productid;

EXCEPTION
    WHEN NO_DATA_FOUND THEN
        RAISE_APPLICATION_ERROR(-20001, 'Product ' || p_productid || ' not found.');
END update_product_stock;
/

-- Test 1: add 10 to product 1 (Mountain Bike, stock 20 in the sample data). Expected: 30.
BEGIN
    update_product_stock(1, 10);
END;
/
SELECT ProductID, ProductName, StockQuantity FROM Products WHERE ProductID = 1;

-- Test 2: remove 5. Expected: 25.
BEGIN
    update_product_stock(1, -5);
END;
/
SELECT ProductID, ProductName, StockQuantity FROM Products WHERE ProductID = 1;

-- Test 3: remove more than is in stock. Expected: ORA-20002.
BEGIN
    update_product_stock(1, -1000);
END;
/

-- Test 4: unknown product. Expected: ORA-20001.
BEGIN
    update_product_stock(999999, 1);
END;
/

ROLLBACK;  -- put the sample data back to its original state
