-- Procedure: add_new_product
-- Purpose: add a product after validating the input. The database generates ProductID.
--
-- Design choices:
--  * No ID parameter. ProductID is an identity column, so the database numbers it.
--  * No COMMIT inside. The caller decides when to commit or roll back.
--  * No "WHEN OTHERS". It would catch our own -20001 error and hide it behind a vague one.
--    Only the one error we can explain (unknown vendor) is translated.
--  * The new ID is returned in an OUT parameter.

CREATE OR REPLACE PROCEDURE add_new_product (
    p_productname   IN  Products.ProductName%TYPE,
    p_vendorid      IN  Products.VendorID%TYPE,
    p_category      IN  Products.Category%TYPE,
    p_price         IN  Products.Price%TYPE,
    p_stockquantity IN  Products.StockQuantity%TYPE,
    p_productid     OUT Products.ProductID%TYPE
) AS
    e_vendor_not_found EXCEPTION;
    PRAGMA EXCEPTION_INIT(e_vendor_not_found, -2291);  -- ORA-02291: parent key not found
BEGIN
    IF p_productname IS NULL OR TRIM(p_productname) IS NULL THEN
        RAISE_APPLICATION_ERROR(-20003, 'Product name is required.');
    END IF;

    IF p_price IS NULL OR p_price < 0 THEN
        RAISE_APPLICATION_ERROR(-20004, 'Price must be zero or more.');
    END IF;

    IF p_stockquantity IS NULL OR p_stockquantity < 0 THEN
        RAISE_APPLICATION_ERROR(-20001, 'Stock quantity cannot be negative.');
    END IF;

    INSERT INTO Products (ProductName, VendorID, Category, Price, StockQuantity)
    VALUES (p_productname, p_vendorid, p_category, p_price, p_stockquantity)
    RETURNING ProductID INTO p_productid;

EXCEPTION
    WHEN e_vendor_not_found THEN
        RAISE_APPLICATION_ERROR(-20005, 'Vendor ' || p_vendorid || ' does not exist.');
END add_new_product;
/

-- Test 1: a valid product. Needs at least one vendor in the Vendors table.
-- Replace 1 with a real VendorID from your sample data.
DECLARE
    v_new_id Products.ProductID%TYPE;
BEGIN
    add_new_product('Lamp', 1, 'Furniture', 350, 50, v_new_id);
    DBMS_OUTPUT.PUT_LINE('Created product ' || v_new_id);
    ROLLBACK;  -- remove the test row. Delete this line to keep it.
END;
/

-- Test 2: negative stock. Expected: ORA-20001 'Stock quantity cannot be negative.'
DECLARE
    v_new_id Products.ProductID%TYPE;
BEGIN
    add_new_product('Lamp', 1, 'Furniture', 350, -5, v_new_id);
END;
/

-- Test 3: vendor that does not exist. Expected: ORA-20005.
DECLARE
    v_new_id Products.ProductID%TYPE;
BEGIN
    add_new_product('Lamp', 999999, 'Furniture', 350, 50, v_new_id);
END;
/
