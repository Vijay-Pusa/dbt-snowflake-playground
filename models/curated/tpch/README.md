# Curated TPCH Models

Analytical models built on top of the [TPCH SF1](https://docs.snowflake.com/en/user-guide/sample-data-tpch) staging layer. Source data is the TPC-H benchmark dataset (~1GB scale factor) available in every Snowflake account under `SNOWFLAKE_SAMPLE_DATA.TPCH_SF1`.

## Dependency Graph

```
stg_tpch_parts ──────────┐
stg_tpch_suppliers ───────┤──► tpch_order_items ──────────────────────────────┐
stg_tpch_line_items ──────┘         │                                         │
                                    │                                         │
stg_tpch_orders ────────────────────┴──► tpch_orders ──┬──► tpch_customers   │
stg_tpch_customers ─────────────────────────────────────┘    tpch_suppliers ◄─┘
stg_tpch_nations ──┐                                         tpch_revenue_by_nation
stg_tpch_regions ──┴─────────────────────────────────────────────────────────┘
```

## Models

### `tpch_order_items`
**Grain:** one row per order line item (`order_key` + `line_number`)

The base fact table for all revenue analysis. Enriches raw line items with part and supplier details, and computes derived price fields.

| Column | Description |
|---|---|
| `order_key` | Foreign key to `tpch_orders` |
| `line_number` | Position of the item within the order |
| `part_key` | Foreign key to the part |
| `part_name` / `part_type` / `brand` | Part attributes from `stg_tpch_parts` |
| `supplier_key` | Foreign key to the supplier |
| `supplier_name` | Supplier name from `stg_tpch_suppliers` |
| `quantity` | Units ordered |
| `extended_price` | Gross price before discount/tax |
| `discount_percentage` | Fractional discount (e.g. `0.05` = 5%) |
| `tax_rate` | Fractional tax rate |
| `discounted_price` | `extended_price × (1 - discount_percentage)` |
| `net_price` | `discounted_price × (1 + tax_rate)` — the billable amount |
| `return_flag` | `R` = returned, `A` = accepted, `N` = none |
| `status_code` | Line item fulfillment status (`O` = open, `F` = filled) |
| `ship_date` / `commit_date` / `receipt_date` | Key shipping milestones |
| `ship_mode` | Shipping method (AIR, MAIL, SHIP, etc.) |

---

### `tpch_orders`
**Grain:** one row per order (`order_key`)

Order-level summary joining `stg_tpch_orders`, `stg_tpch_customers`, and aggregated metrics from `tpch_order_items`.

| Column | Description |
|---|---|
| `order_key` | Primary key |
| `customer_key` / `customer_name` | Customer who placed the order |
| `market_segment` | Customer's market segment (AUTOMOBILE, BUILDING, etc.) |
| `status_code` | Order status (`O` = open, `F` = filled, `P` = partial) |
| `priority_code` | Order priority (1-URGENT through 5-LOW) |
| `clerk_name` | Clerk who processed the order |
| `order_date` | Date order was placed |
| `ship_priority` | Shipping priority flag |
| `count_order_items` | Number of line items in the order |
| `total_quantity` | Sum of quantities across all line items |
| `gross_item_sales_amount` | Sum of `extended_price` across line items |
| `discounted_item_sales_amount` | Sum of `discounted_price` across line items |
| `net_item_sales_amount` | Sum of `net_price` across line items (post-tax) |

---

### `tpch_customers`
**Grain:** one row per customer (`customer_key`)

Customer dimension enriched with geographic hierarchy (nation → region) and lifetime order metrics from `tpch_orders`.

| Column | Description |
|---|---|
| `customer_key` | Primary key |
| `customer_name` | Customer display name |
| `market_segment` | Market segment classification |
| `account_balance` | Account balance (can be negative) |
| `phone` | Contact phone number |
| `nation_name` | Customer's nation |
| `region_name` | Customer's region (AFRICA, AMERICA, ASIA, EUROPE, MIDDLE EAST) |
| `total_orders` | Lifetime count of orders placed |
| `first_order_date` | Date of first order |
| `most_recent_order_date` | Date of most recent order |
| `lifetime_value` | Sum of `net_item_sales_amount` across all orders |

---

### `tpch_suppliers`
**Grain:** one row per supplier (`supplier_key`)

Supplier dimension enriched with geographic hierarchy and aggregated performance metrics from `tpch_order_items`.

| Column | Description |
|---|---|
| `supplier_key` | Primary key |
| `supplier_name` | Supplier display name |
| `account_balance` | Account balance |
| `phone` | Contact phone number |
| `nation_name` | Supplier's nation |
| `region_name` | Supplier's region |
| `total_orders_supplied` | Distinct orders the supplier contributed to |
| `total_quantity_supplied` | Total units supplied across all orders |
| `total_revenue_generated` | Sum of `net_price` for all line items supplied |
| `avg_discount_pct` | Average discount applied across supplied line items |

---

### `tpch_revenue_by_nation`
**Grain:** one row per `region_name` × `nation_name` × `order_year`

Summary aggregate for regional revenue reporting. Useful for time-series and geographic breakdowns.

| Column | Description |
|---|---|
| `region_name` | Geographic region |
| `nation_name` | Nation within the region |
| `order_year` | Year the orders were placed (truncated from `order_date`) |
| `total_orders` | Count of distinct orders |
| `total_customers` | Count of distinct customers who ordered |
| `gross_revenue` | Sum of `gross_item_sales_amount` |
| `discounted_revenue` | Sum of `discounted_item_sales_amount` |
| `net_revenue` | Sum of `net_item_sales_amount` |
| `avg_order_value` | Average `net_item_sales_amount` per order |

---

## Running the Models

```bash
# Run only curated TPCH models
dbt run --select curated.tpch

# Run full lineage from staging through curated
dbt run --select staging.tpch+ curated.tpch

# Run a single model and its upstream dependencies
dbt run --select +tpch_orders

# Run tests
dbt test --select curated.tpch
```

## Sample Queries

**Top 10 customers by lifetime value:**
```sql
select customer_name, nation_name, region_name, lifetime_value
from analytics.curated.tpch_customers
order by lifetime_value desc
limit 10;
```

**Annual revenue by region:**
```sql
select region_name, order_year, sum(net_revenue) as net_revenue
from analytics.curated.tpch_revenue_by_nation
group by 1, 2
order by 1, 2;
```

**Top suppliers by revenue:**
```sql
select supplier_name, nation_name, total_revenue_generated, total_orders_supplied
from analytics.curated.tpch_suppliers
order by total_revenue_generated desc
limit 10;
```
