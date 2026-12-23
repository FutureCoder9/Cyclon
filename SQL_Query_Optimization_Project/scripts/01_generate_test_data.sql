-- Generate realistic volume so tuning results mean something.
-- Result: 1,000 users (20 vendors), 200 products, 100,000 orders, about 300,000 order lines.
--
-- Run on an EMPTY schema, right after schema.sql.
-- Do NOT create the update_orders_total_amount trigger before this script.
-- It would fire for every inserted line. Create it afterwards.
--
-- Note: 980 below = number of customers (1,000 users minus 20 vendors).
-- If you change the user numbers, change it too.

INSERT INTO Users (Username, PasswordHash, Role, Email)
SELECT 'user' || LEVEL,
       'FAKE_HASH_' || LEVEL,
       CASE WHEN LEVEL <= 20 THEN 'Vendor' ELSE 'Customer' END,
       'user' || LEVEL || '@example.com'
FROM   dual
CONNECT BY LEVEL <= 1000;

INSERT INTO Vendors (UserID, StoreName, Location, VendorStatus)
SELECT UserID, 'Store ' || UserID, 'Johannesburg', 'Active'
FROM   Users
WHERE  Role = 'Vendor';

INSERT INTO Products (ProductName, VendorID, Category, Price, StockQuantity)
SELECT 'Product ' || g.n,
       v.VendorID,
       'Category ' || MOD(g.n, 10),
       ROUND(DBMS_RANDOM.VALUE(20, 2000), 2),
       TRUNC(DBMS_RANDOM.VALUE(0, 500))
FROM   (SELECT LEVEL n FROM dual CONNECT BY LEVEL <= 200) g
JOIN   (SELECT VendorID, ROW_NUMBER() OVER (ORDER BY VendorID) rn FROM Vendors) v
       ON v.rn = MOD(g.n, 20) + 1;

INSERT INTO Orders (UserID, OrderDate, TotalAmount, PaymentStatus, ShippingStatus, ShippingAddress)
SELECT c.UserID,
       SYSTIMESTAMP - NUMTODSINTERVAL(TRUNC(DBMS_RANDOM.VALUE(0, 365)), 'DAY'),
       0, 'Paid', 'Delivered', '1 Test Street, Johannesburg'
FROM   (SELECT LEVEL n FROM dual CONNECT BY LEVEL <= 100000) g
JOIN   (SELECT UserID, ROW_NUMBER() OVER (ORDER BY UserID) rn
        FROM   Users WHERE Role = 'Customer') c
       ON c.rn = MOD(g.n, 980) + 1;

INSERT INTO OrderDetails (OrderID, ProductID, Quantity, Price)
SELECT o.OrderID,
       p.ProductID,
       TRUNC(DBMS_RANDOM.VALUE(1, 6)),
       p.Price
FROM   Orders o
JOIN   (SELECT LEVEL k FROM dual CONNECT BY LEVEL <= 3) k ON 1 = 1
JOIN   (SELECT ProductID, Price, ROW_NUMBER() OVER (ORDER BY ProductID) rn
        FROM   Products) p
       ON p.rn = MOD(o.OrderID * k.k, 200) + 1;

-- Fill Orders.TotalAmount from the lines (the trigger does this later, row by row).
UPDATE Orders o
SET    TotalAmount = (SELECT NVL(SUM(d.Quantity * d.Price), 0)
                      FROM   OrderDetails d
                      WHERE  d.OrderID = o.OrderID);

COMMIT;

-- Check the volume:
SELECT (SELECT COUNT(*) FROM Users)        AS users,
       (SELECT COUNT(*) FROM Products)     AS products,
       (SELECT COUNT(*) FROM Orders)       AS orders,
       (SELECT COUNT(*) FROM OrderDetails) AS order_lines
FROM   dual;
