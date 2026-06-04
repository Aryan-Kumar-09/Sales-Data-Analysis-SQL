# Entity-Relationship Diagram

## Tables & Relationships

```
┌──────────────┐        ┌──────────────┐        ┌──────────────────┐
│   regions    │        │  categories  │        │     products     │
│──────────────│        │──────────────│        │──────────────────│
│ region_id PK │        │ category_id  │◄───────│ product_id    PK │
│ region_name  │        │ category_name│  N:1   │ product_name     │
│ country      │        │ description  │        │ category_id   FK │
└──────┬───────┘        └──────────────┘        │ unit_price       │
       │                                         │ cost_price       │
       │  1:N                                    │ stock_qty        │
       ▼                                         └────────┬─────────┘
┌──────────────────┐                                      │
│    customers     │                                      │ N:1
│──────────────────│                                      │
│ customer_id   PK │                             ┌────────▼─────────┐
│ first_name       │                             │   order_items    │
│ last_name        │                             │──────────────────│
│ email            │     ┌──────────────┐        │ item_id       PK │
│ region_id     FK │     │    orders    │        │ order_id      FK │
│ signup_date      │◄────│──────────────│◄───────│ product_id    FK │
│ customer_tier    │ N:1 │ order_id  PK │  1:N   │ quantity         │
└──────────────────┘     │ customer_id  │        │ unit_price       │
                         │ order_date   │        └──────────────────┘
                         │ ship_date    │
                         │ status       │
                         │ discount_pct │
                         │ region_id FK │
                         └──────────────┘
```

## Cardinalities

| Relationship | Type | Description |
|---|---|---|
| regions → customers | 1:N | One region has many customers |
| regions → orders | 1:N | One region has many orders |
| customers → orders | 1:N | One customer places many orders |
| orders → order_items | 1:N | One order has many line items |
| products → order_items | 1:N | One product appears in many order items |
| categories → products | 1:N | One category contains many products |

## Key Constraints

- `customers.email` — UNIQUE
- `customers.customer_tier` — CHECK: Bronze, Silver, Gold, Platinum
- `orders.status` — CHECK: Pending, Shipped, Delivered, Cancelled, Returned
- `products.unit_price`, `cost_price` — CHECK > 0
- `order_items.quantity` — CHECK > 0
