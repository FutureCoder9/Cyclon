# Cyclon Database Schema

The core schema for Cyclon, a local e-commerce marketplace in South Africa. Customers buy products from independent vendors.

## Files

| File | Purpose |
|------|---------|
| `schema.sql` | Creates the tables, constraints and indexes (Oracle SQL) |
| `sample_data.sql` | Loads test data: 12 users, 3 vendors, 8 products, 8 orders and more |

## How to run

1. Run `schema.sql`
2. Run `sample_data.sql` on the fresh schema. It needs Oracle Database 23ai or later, because it uses multi-row `INSERT ... VALUES`.

The last query in `sample_data.sql` checks that every order total matches its lines. It should return no rows.

## Tables

| Table | Purpose |
|-------|---------|
| Users | Accounts for customers, vendors and admins. Stores a password hash, never a password |
| Vendors | Stores run by a user with the role Vendor |
| Products | Items for sale, each owned by one vendor |
| Orders | A customer's order, with status and total |
| OrderDetails | The lines of an order. Keeps the price at the time of purchase |
| Payments | Payments made for orders |
| Shipping | Shipping details for orders |
| Wishlists | Products a user wants to buy later (one row per user and product) |
| Reviews | Product ratings from 1 to 5 (one review per user and product) |

## Entity relationship diagram

```mermaid
erDiagram
    USERS ||--o{ VENDORS : "owns store"
    USERS ||--o{ ORDERS : places
    USERS ||--o{ WISHLISTS : saves
    USERS ||--o{ REVIEWS : writes
    VENDORS ||--o{ PRODUCTS : sells
    ORDERS ||--o{ ORDERDETAILS : contains
    PRODUCTS ||--o{ ORDERDETAILS : "appears in"
    ORDERS ||--o{ PAYMENTS : "paid by"
    ORDERS ||--o{ SHIPPING : "shipped by"
    PRODUCTS ||--o{ WISHLISTS : "saved in"
    PRODUCTS ||--o{ REVIEWS : "reviewed in"

    USERS {
        number UserID PK
        string Username
        string PasswordHash
        string Role
        string Email
    }
    VENDORS {
        number VendorID PK
        number UserID FK
        string StoreName
        string VendorStatus
    }
    PRODUCTS {
        number ProductID PK
        number VendorID FK
        string ProductName
        number Price
        number StockQuantity
    }
    ORDERS {
        number OrderID PK
        number UserID FK
        number TotalAmount
        string PaymentStatus
        string ShippingStatus
    }
    ORDERDETAILS {
        number OrderDetailID PK
        number OrderID FK
        number ProductID FK
        number Quantity
        number Price
    }
    PAYMENTS {
        number PaymentID PK
        number OrderID FK
        number PaymentAmount
    }
    SHIPPING {
        number ShippingID PK
        number OrderID FK
        string ShippingAddress
        number ShippingCost
    }
    WISHLISTS {
        number WishlistID PK
        number UserID FK
        number ProductID FK
    }
    REVIEWS {
        number ReviewID PK
        number UserID FK
        number ProductID FK
        number Rating
    }
```

## Design decisions

- **Constraints in the database.** Roles and statuses use `CHECK` lists. Prices and stock cannot be negative. Quantity must be above zero. Email and username are unique.
- **Price at purchase.** `OrderDetails.Price` is separate from `Products.Price`, so changing a product's price never changes old orders.
- **Stored total.** `Orders.TotalAmount` is stored for fast reads and kept correct by the trigger `update_orders_total_amount`.
- **Foreign key indexes.** Oracle does not index foreign keys automatically, so the schema creates them.
- **Known simplification.** The shipping address exists on both `Orders` and `Shipping`. A production design would keep it in one place.
