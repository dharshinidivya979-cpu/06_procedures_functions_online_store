# Module 06: Procedures and Functions
**Mini project:** Online Store Order System
**Script:** `06_procedures_functions_online_store.sql`
**Database created:** `m6_store_db`

## What this project does
Adds products, places orders with stock checks and discounts, and reports sales.

## Routines
| Routine | Type | Shows |
|---|---|---|
| `sp_add_product` | Procedure | IN parameters and an OUT parameter |
| `sp_place_order` | Procedure | Uses functions, returns a status through OUT |
| `sp_apply_price_hike` | Procedure | INOUT parameter |
| `sp_sales_summary` | Procedure | Returns a result set |
| `fn_get_price` | Function | Returns one value, reads a table |
| `fn_discount` | Function | 5 percent discount at 10,000 or more, 10 percent at 100,000 or more |
| `fn_stock_status` | Function | OUT OF STOCK, LOW STOCK, IN STOCK |

## How to run
Execute the whole file. Test calls and function queries are at the bottom.

## What you should see
- `@new_id` returns the new product id (5).
- Laptop order of 2 (110,000) gets a 10 percent discount, giving 99,000.
- Orders for too much stock or a missing product return a FAILED status message.
- `sp_apply_price_hike(1000, 15)` returns 1150.
- `SELECT` queries using `fn_stock_status` and `fn_get_price` work like built-in functions.

## Notes for the video
- Procedures are run with `CALL`. Functions are used inside `SELECT` or `WHERE`.
- If creating a function fails with error 1418, run `SET GLOBAL log_bin_trust_function_creators = 1;` once as root.
