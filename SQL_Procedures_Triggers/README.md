# SQL Procedures and Triggers

PL/SQL code that enforces business rules inside the Cyclon database. Every file contains its own tests at the bottom, and the tests roll back, so the sample data stays unchanged.

## Procedures

| File | What it does |
|------|--------------|
| `add_new_product.sql` | Adds a product after validating name, price and stock. The database generates the ID and returns it in an OUT parameter |
| `update_product_stock.sql` | Adds or removes stock. Locks the row, and refuses to take stock below zero |
| `calculate_order_total.sql` | Recalculates an order's total from its lines. A repair tool: the trigger below normally does this |

## Triggers

| File | What it does |
|------|--------------|
| `update_orders_total_amount.sql` | Keeps `Orders.TotalAmount` equal to the sum of its lines on every insert, update and delete in `OrderDetails`. A compound trigger, which avoids the mutating table error |
| `prevent_vendor_deletion.sql` | Blocks deleting a vendor that still has products, with a clear message. The foreign key is the real protection |
| `log_product_changes.sql` | Audit trail in `ProductChangeLog`: new products, deleted products and stock changes, with user and time |

## How to run

1. Run `Database_Schema/schema.sql` and `Database_Schema/sample_data.sql`.
2. Run the files in `procedures/`, then the files in `triggers/`.
3. Read the output of the tests at the bottom of each file. The expected result is written in a comment next to each test.

## Design decisions

- **No `COMMIT` inside procedures.** The caller decides when to commit or roll back.
- **No `WHEN OTHERS`.** It would hide the real error number. Only errors that can be explained in plain words are translated.
- **IDs are never typed by hand.** The tables use identity columns, so the database numbers the rows.
- **Compound trigger.** A normal row trigger cannot read the table it is changing. The compound trigger notes the affected orders row by row and recalculates them after the statement.
- **Errors use fixed numbers:** `-20001` not found, `-20002` rule broken (such as not enough stock), `-20003` and above for input validation.
