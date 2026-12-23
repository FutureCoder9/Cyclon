-- Trigger: prevent_vendor_deletion
-- Purpose: stop a vendor being deleted while it still has products, with a clear message.
--
-- Note: the foreign key fk_products_vendor already blocks this delete (ORA-02292).
-- This trigger runs first and replaces that technical error with a business message.
-- The foreign key stays as the real protection.

CREATE OR REPLACE TRIGGER prevent_vendor_deletion
BEFORE DELETE ON Vendors
FOR EACH ROW
DECLARE
    v_product_count NUMBER;
BEGIN
    SELECT COUNT(*)
    INTO   v_product_count
    FROM   Products
    WHERE  VendorID = :OLD.VendorID;

    IF v_product_count > 0 THEN
        RAISE_APPLICATION_ERROR(
            -20001,
            'Cannot delete vendor ' || :OLD.VendorID || ': it has ' || v_product_count || ' product(s).'
        );
    END IF;
END prevent_vendor_deletion;
/

-- Check the trigger exists and is enabled:
SELECT trigger_name, trigger_type, triggering_event, status
FROM   user_triggers
WHERE  trigger_name = 'PREVENT_VENDOR_DELETION';

-- Test: vendor 2 has products in the sample data.
-- Expected: ORA-20001 Cannot delete vendor 2: it has 2 product(s).
DELETE FROM Vendors WHERE VendorID = 2;
