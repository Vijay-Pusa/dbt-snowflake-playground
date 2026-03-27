# CLAUDE.md

This file provides guidance to Claude Code (claude.ai/code) when working with code in this repository.

## Project Overview

This is a dbt (data build tool) project connecting to Snowflake, modeling the classic "jaffle shop" tutorial dataset. It transforms raw data from two source schemas (`raw.jaffle_shop`, `raw.stripe`) into curated analytics tables.

## Common Commands

```bash
dbt run                          # Run all models
dbt run --select staging         # Run only staging layer models
dbt run --select curated         # Run only curated layer models
dbt run --select stg_customers   # Run a single model
dbt test                         # Run all tests
dbt build                        # Run + test all models
dbt compile                      # Compile SQL without executing
dbt clean                        # Remove target/ and dbt_packages/
dbt docs generate && dbt docs serve  # Generate and serve docs
```

## Architecture

Two-layer model structure under `models/`:

**`staging/`** — materialized as **views**. One model per source table, light renaming/casting only. Sources defined in `staging/sources.yml` pointing to `raw` database.
- `stg_customers` ← `raw.jaffle_shop.customers`
- `stg_orders` ← `raw.jaffle_shop.orders`
- `stg_payments` ← `raw.stripe.payment`

**`curated/`** — materialized as **tables**. Business logic joins staging models using `{{ ref() }}`.
- `customers` — joins `stg_customers` + `stg_orders` for customer order history
- `orders` — joins `stg_orders` + `stg_payments` for order amounts

## Snowflake Setup

Requires a Snowflake profile named `default`. Raw source tables must be pre-loaded — see README.md for the setup SQL (warehouse `transforming`, databases `raw` and `analytics`).

## Key Conventions

- Use `{{ source('source_name', 'table_name') }}` in staging models to reference raw tables
- Use `{{ ref('model_name') }}` everywhere else to reference other dbt models
- Staging models should only rename/cast — no business logic
- Curated models use CTEs with a final `select * from final` pattern
