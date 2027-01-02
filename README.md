# dbt Training: Retail Sales Project

## Contents
1. What you will learn
2. What is dbt?
3. Data flow
4. Layers and tables
5. Core dbt concepts
6. Intermediate models
7. Macros
8. Dimension and fact tables
9. Snapshots and history
10. Tests
11. Running the project
12. Common errors
13. Exercises
14. Glossary

## 1. What you will learn
How raw retail data becomes reliable reporting tables, using dbt and Snowflake. You should know basic SQL: `select`, `join` and `group by`.

## 2. What is dbt?
dbt transforms data that is already in the warehouse. You write `select` statements, and dbt creates the views and tables, works out the build order, and runs tests. It does not load data from source systems.

## 3. Data flow

    raw -> staging -> intermediate -> core (dim, fct) -> reporting
                 \-> snapshots (history)

## 4. Layers and tables
Schema names start with your target schema, for example `DBT_JVARMA_STAGING`.

### Raw
Data as loaded: `raw_customers`, `raw_orders`, `raw_order_items`, `raw_payments`, `raw_products`, `raw_stores`.

### Staging (views)
One model per source. Clean and rename, with no business summaries.

| Model | One row per | Main columns |
|---|---|---|
| `stg_customers` | customer record | customer_id, first_name, last_name, email, city, state |
| `stg_orders` | order | order_id, customer_id, store_id, order_date, order_status |
| `stg_order_items` | order item | order_item_id, order_id, product_id, quantity, unit_price, discount_pct |
| `stg_payments` | payment | payment_id, order_id, payment_method, payment_amount, payment_status |
| `stg_products` | product | product_id, product_name, category, list_price, unit_cost |
| `stg_stores` | store | store_id, store_name, city, state, opened_date |

### Intermediate
`int_order_items_enriched` adds calculated values such as `net_amount` to order items. `int_order_totals` totals items to one row per order.

### Core: dimensions
| Model | Describes |
|---|---|
| `dim_customers` | customer, order history, lifetime value, segment |
| `dim_customers_history` | each version of a customer |
| `dim_products` | product, category, price, cost, margin |
| `dim_stores` | store and location |
| `dim_date` | calendar: year, quarter, month, day name |

### Core: facts
| Model | One row per | Measures |
|---|---|---|
| `fct_orders` | order | item_count, order_amount, cost_amount, profit_amount, paid_amount |
| `fct_order_items` | order item | quantity, net_amount, cost_amount, profit_amount |
| `fct_payments` | payment | payment_amount |
| `fct_daily_sales` | date and store | order_count, units_sold, revenue, profit |

### Reporting
`rpt_daily_sales`, `rpt_monthly_sales`, `rpt_quarterly_sales`, `rpt_last_30_days_sales`, `rpt_past_month_sales`, `rpt_past_quarter_sales`, `rpt_product_performance`.

## 5. Core dbt concepts
- **Model:** a `.sql` file containing one `select`.
- **ref():** `{{ ref('stg_orders') }}` points to a model and sets the build order.
- **Materialization:** how a model is built.

| Type | What happens | Use when |
|---|---|---|
| view | saved query | light transformations |
| table | data is stored | queried often |
| incremental | only new or changed rows are processed | large tables |
| ephemeral | inserted as a CTE, nothing created | small reusable steps |

## 6. Intermediate models
They keep joins and calculations in one place. Example:

    select
        order_id,
        count(*) as item_count,
        sum(quantity) as total_quantity,
        sum({{ net_amount('quantity', 'unit_price', 'discount_pct') }}) as order_amount
    from {{ ref('stg_order_items') }}
    group by order_id

## 7. Macros
A macro is reusable SQL written with Jinja, stored in `macros/`.

- `{{ ... }}` outputs a value.
- `{% ... %}` runs logic such as `if`.
- `{# ... #}` is a comment.

### as_of_date
Returns the report date: the latest order date, unless you pass a variable.

    dbt build --vars '{as_of_date: "2026-06-30"}'

### net_amount
The amount after discount: quantity x unit price x (1 - discount percent / 100). For 2 units at 1700 with 5% off, the result is 3230.

### Other macro files
Open each one and write down its inputs and output: `day_name`, `generate_schema_name`, `show_row_count`, `surrogate_key`, `utils`.

## 8. Dimension and fact tables
Facts record what happened. Dimensions describe who, what, where and when. Joining them on keys is called a star schema. **Grain** means what one row represents; decide it before writing a model.

    select p.category, sum(f.net_amount) as revenue
    from {{ ref('fct_order_items') }} f
    join {{ ref('dim_products') }} p on f.product_key = p.product_key
    group by p.category
    order by revenue desc

## 9. Snapshots and history
`snap_customers` and `snap_products` keep old values when records change. This is Slowly Changing Dimension Type 2. In `dim_customers_history`, `valid_from`, `valid_to` and `is_current` show which version applied when.

## 10. Tests
A test is a query that looks for bad rows. No rows means it passes.

| Test | Checks |
|---|---|
| unique | no duplicate values |
| not_null | no missing values |
| accepted_values | only listed values, for example prospect, new, repeat |
| relationships | the key exists in the parent table |

A test with severity `warn` reports the problem without stopping the build.

## 11. Running the project

| Command | Does |
|---|---|
| `dbt debug` | checks the connection |
| `dbt seed` | loads CSV seed files |
| `dbt snapshot` | records history |
| `dbt run` | builds models |
| `dbt test` | runs tests |
| `dbt build` | does seeds, snapshots, models and tests in dependency order |
| `dbt compile` | shows the final SQL |

Selecting models: `+model` includes parents, `model+` includes children.

## 12. Common errors
- **Model not found:** check the spelling inside `ref()`.
- **Macro is undefined:** check the macro name and that its file is in `macros/`.
- **Invalid identifier:** a column name or table alias is wrong. Compile and read the SQL.
- **YAML error:** check the indentation and use spaces, not tabs.

## 13. Exercises
1. Trace `fct_orders` back to its raw tables.
2. Compile `int_order_totals` and find the SQL produced by `net_amount`.
3. Run its tests. Which one warns, and why?
4. Find the revenue for each store.
5. Why is `values: [0]` wrong for `cancelled_returned_count`?
6. Override `as_of_date` and compare a report before and after.

## 14. Glossary
- **DAG:** the graph of model dependencies.
- **Jinja:** the templating language used in dbt.
- **Surrogate key:** a generated key, independent of the source system.
- **Lineage:** where data comes from and where it goes.