# Jaffle Shop | dbt & BigQuery Training Project

A hands-on analytics engineering project built with **dbt Core, BigQuery and SQL**, based on the public Jaffle Shop tutorial dataset. This repository documents my practical learning of the ELT transformation layer: source modeling, SQL transformations, data quality, documentation, reusable Jinja logic, incremental processing and historical change tracking.

The project extends the original tutorial with independently developed exercises and analytical models. It is a learning and portfolio project, not a production-ready implementation.

## Project at a glance

| Component | Current inventory |
| --- | ---: |
| dbt models | 17 |
| Declared source tables | 2 |
| Data tests | 9 |
| Custom macros | 2 |
| Snapshots | 1 |

**Development stack:** Python 3.11.9, dbt Core 1.12.8, dbt-bigquery 1.12.4, Google BigQuery (Sandbox), VS Code and PowerShell. Versions reflect the recorded development environment.

## Architecture

The project organizes transformations into staging, intermediate and marts layers. It also includes a separate sample-data branch used for early modeling exercises.

```mermaid
flowchart LR
    C["Source: customers"] --> SC["stg_customers"]
    O["Source: orders"] --> SO["stg_orders"]
    SC --> J["int_customers_orders"]
    SO --> J
    J --> CS["customer_order_summary"]
    J --> D["check_orders_date"]
    SC --> CL["int_customers_clean"]
    SO --> A["Order analysis models"]
    O --> F["fct_orders_incremental"]
    O --> SS["orders_snapshot"]
    S["customers (sample data)"] --> SU["customers_sumary"] --> DIM["dim_customers"]
    L["Jinja list"] --> SL["int_order_status_labels"]
```

The order analysis branch includes monthly aggregation, date differences, window functions and status filters. The incremental model and snapshot read directly from the declared orders source, rather than through staging.

## Project structure

```text
jaffle_shop/
├── models/
│   ├── example/
│   │   └── schema.yml
│   ├── staging/
│   │   ├── _sources.yml
│   │   ├── schema.yml
│   │   ├── customers.sql
│   │   ├── stg_customers.sql
│   │   └── stg_orders.sql
│   ├── intermediate/            # 10 transformation and Jinja models
│   └── marts/
│       ├── check_orders_date.sql
│       ├── customer_order_summary.sql
│       ├── dim_customers.sql
│       └── fct_orders_incremental.sql
├── macros/
│   ├── clean_text.sql
│   └── clean_text_advanced.sql
├── snapshots/
│   └── orders_snapshot.yml
├── tests/
│   └── assert_orders_not_before_2018.sql
├── analyses/                    # Reserved for ad hoc analyses
├── seeds/                       # Reserved for static seed data
├── dbt_project.yml
└── .gitignore
```

The default materializations in `dbt_project.yml` are **views** for staging and intermediate models and **tables** for marts. The orders incremental model overrides the marts default.

## Data sources

The source `jaffle_shop` points to the public BigQuery dataset `dbt-tutorial.jaffle_shop`.

| Source table | Purpose | Staging model |
| --- | --- | --- |
| `customers` | Customer IDs and names | `stg_customers` |
| `orders` | Order IDs, customer IDs, order dates and statuses | `stg_orders` |

Sources are declared in `models/staging/_sources.yml`. Source access uses `source()`, and model dependencies use `ref()`, enabling dbt to build the dependency graph.

## Model inventory

### Staging — views

| Model | Purpose |
| --- | --- |
| `customers` | Three hard-coded sample customers used in early exercises. |
| `stg_customers` | Reads public customer data and concatenates first and last names. |
| `stg_orders` | Reads public orders and standardizes IDs as `order_id` and `customer_id`. |

### Intermediate — views

| Model | Purpose |
| --- | --- |
| `customers_sumary` | Selects IDs and names from the sample customers model; retains its original filename spelling. |
| `int_customers_clean` | Standardizes customer names with the advanced text-cleaning macro. |
| `int_customers_orders` | Joins staging customers and orders using CTEs and a left join. |
| `int_orders_by_month` | Counts orders by calendar month using `DATE_TRUNC()`. |
| `int_orders_by_status` | Demonstrates Jinja conditionals for completed or shipped orders. |
| `int_orders_days_since_start` | Calculates days since January 1, 2018, for orders within a fixed retrospective date filter. |
| `int_orders_previous_date` | Calculates the previous order date per customer using `LAG()`. |
| `int_orders_ranked` | Assigns sequential order numbers per customer using `ROW_NUMBER()`. |
| `int_order_status_labels` | Generates three status label rows using a Jinja loop and `UNION ALL`. |
| `int_shipped_orders` | Demonstrates a Jinja variable for filtering shipped orders. |

### Marts — tables (except the incremental model)

| Model | Grain / purpose |
| --- | --- |
| `check_orders_date` | One aggregate row: earliest order date, latest order date and total orders across the joined dataset. |
| `customer_order_summary` | One row per qualifying customer: total orders, first and last order dates; filters orders from January 1, 2018 and customers with more than one order. |
| `dim_customers` | One row per sample customer, derived from `customers_sumary`; not a full public-source customer dimension. |
| `fct_orders_incremental` | One intended row per source order ID; demonstrates incremental order loading and updates. |

## Data quality and documentation

The repository currently declares **eight generic data tests and one singular data test**:

| Model | Column | Validation |
| --- | --- | --- |
| `customers` | `id` | Unique, not null |
| `stg_orders` | `order_id` | Unique, not null |
| `stg_orders` | `customer_id` | Not null; relationship to `stg_customers.id` |
| `stg_orders` | `order_date` | Not null |
| `stg_orders` | `status` | Accepted values: placed, shipped, completed, return_pending, returned |
| `stg_orders` | Business rule | Singular test rejects orders dated before January 1, 2018 |

The singular test is defined in `tests/assert_orders_not_before_2018.sql`. Model and column descriptions are maintained in YAML, and source descriptions are defined in the source configuration. dbt Docs provides a browsable catalog and lineage graph.

Tests validate the declared rules, not every possible data-quality issue. Additional uniqueness and not-null tests on the public-source customer key and incremental fact key are planned.

## Reusable SQL with Jinja and macros

This project uses Jinja expressions, variables, conditionals and loops to generate reusable SQL.

| Macro | Behavior |
| --- | --- |
| `clean_text(column_name)` | Generates `LOWER(column_name)`. |
| `clean_text_advanced(column_name, convert=true)` | Always applies `TRIM()`; optionally applies `LOWER()` with a default of true. |

Example from `int_customers_clean`:

```sql
select
    id,
    name,
    {{ clean_text_advanced('name') }} as cleaned_name
from {{ ref('stg_customers') }}
```

The status-label exercise demonstrates `loop.last` to generate separators only between SELECT statements. `dbt compile` was used to inspect the generated SQL independently of materialization.

## Incremental processing

`fct_orders_incremental` demonstrates a BigQuery incremental model with an ID-based merge strategy.

```sql
{{ config(
    materialized='incremental',
    unique_key='id',
    incremental_strategy='merge'
) }}

select id, user_id, order_date, status
from {{ source('jaffle_shop', 'orders') }}

{% if is_incremental() %}
where order_date >= (
    select date_sub(
        coalesce(max(order_date), DATE '1900-01-01'),
        interval 7 day
    )
    from {{ this }}
)
{% endif %}
```

- The initial build or full refresh reads the complete source.
- Subsequent incremental runs are designed to reprocess records from seven days before the maximum stored order date, including the cutoff date.
- `COALESCE()` supplies a fallback when the target has no non-null order dates.
- The ID-based merge is designed to update matching orders and insert new ones, assuming unique, non-null source keys.
- The lookback helps capture delayed records within its window, but it cannot reliably capture older changes or late arrivals outside it. An ingestion or modification timestamp would be preferable when available.

**Observed validation:** a full refresh successfully created 99 rows. The generated MERGE statement was inspected, but execution of that statement was blocked by BigQuery Sandbox's DML restriction. The final lookback/fallback implementation is present in the repository; end-to-end incremental updates have not been validated.

## Historical tracking with snapshots

`snapshots/orders_snapshot.yml` configures a dbt snapshot using the SCD Type 2 approach:

```yaml
snapshots:
  - name: orders_snapshot
    relation: source('jaffle_shop', 'orders')
    description: "Tracks historical changes in order status"
    config:
      unique_key: id
      strategy: check
      check_cols: ['status']
```

The snapshot is designed to preserve previous versions when an order's status changes between executions. dbt supplies historical metadata such as `dbt_scd_id`, `dbt_updated_at`, `dbt_valid_from` and `dbt_valid_to`. A null validity end identifies the current version under the configured defaults.

**Observed validation:** the first snapshot execution succeeded and created 99 rows. Subsequent historical updates have not been verified in the Sandbox environment. The timestamp strategy was studied conceptually but is not configured in this repository.

## Getting started

### Prerequisites

- Python and a virtual environment.
- dbt Core and the dbt-bigquery adapter.
- A Google Cloud project with BigQuery access, permissions to run jobs and create resources in the development dataset, and read access to the public source.
- BigQuery credentials configured locally; do not commit credentials to the repository.

### 1. Set up the environment (Windows / PowerShell)

From the project root:

```powershell
python -m venv .venv
.\.venv\Scripts\Activate.ps1
python -m pip install "dbt-core==1.12.8" "dbt-bigquery==1.12.4"
dbt --version
```

If a virtual environment already exists in a parent training directory, activate that environment instead. The versions above match the recorded development setup.

### 2. Configure the dbt profile

This project uses the `dbt_training` profile. A sample service-account configuration for `%USERPROFILE%\.dbt\profiles.yml` is shown below. Replace placeholders with local values.

```yaml
dbt_training:
  target: dev
  outputs:
    dev:
      type: bigquery
      method: service-account
      project: YOUR_GCP_PROJECT_ID
      dataset: dbt_dev
      keyfile: C:/path/to/your-service-account.json
      location: US
      threads: 4
```

Keep the service-account JSON outside version control. Set the location to match the source dataset. The source project is declared in `_sources.yml`; your development project is configured separately in the profile.

### 3. Validate and run

```powershell
dbt debug
dbt parse
dbt compile
```

For a Sandbox-compatible initial model build, first review the known issues below, then run:

```powershell
dbt run --exclude fct_orders_incremental
dbt run --select fct_orders_incremental --full-refresh
dbt test
```

To initialize the snapshot when it does not yet exist:

```powershell
dbt snapshot --select orders_snapshot
```

In a DML-enabled environment, the normal incremental command is:

```powershell
dbt run --select fct_orders_incremental
```

Avoid using full refresh routinely: it rebuilds the target and is not equivalent to an incremental merge. Do not replace a historical snapshot to work around update restrictions, as this can destroy history.

### 4. Explore documentation and lineage

```powershell
dbt docs generate
dbt docs serve
```

Open the local documentation at `http://localhost:8080` (or the address printed by dbt).

## Validation status and known limitations

| Area | Status |
| --- | --- |
| Project parsing and dbt connectivity | Successfully exercised during development |
| Staging tests and singular test | Successful executions recorded; no fresh full-project test run performed for this README |
| dbt documentation | Generated and viewed during development |
| Jinja variables, loops and macros | SQL compilation exercised |
| Incremental full refresh | Successful: 99 source orders |
| Incremental MERGE | Blocked by Sandbox billing/DML restriction; not runtime-validated |
| Snapshot initialization | Successful: 99 orders |
| Snapshot history updates | Not runtime-validated |

The uploaded project is a collection of training exercises and has a few remaining refinements:

- **Jinja whitespace:** `int_shipped_orders.sql` uses whitespace stripping immediately after a single-line SQL comment. This may concatenate the comment with the SELECT keyword. Remove the hyphens from the Jinja set delimiters (or move the comment) before a full build.
- The current `int_orders_by_status` condition handles only completed and shipped; other values can compile to an empty query.
- Order window functions sort by date only; add a unique tie-breaker such as `order_id` when deterministic results are needed for orders on the same date.
- Some models use fixed 2018 dates to match the tutorial dataset. They are examples, not rolling production date filters.
- BigQuery Sandbox supports the demonstrated table creation and SELECT queries, but blocks DML such as MERGE. Consequently, this project does not yet claim a fully verified incremental or snapshot-update lifecycle.
- No populated seeds, analyses, CI/CD workflow, dashboard or final dimensional mart implementation was included in the reviewed project archive.

## Next steps

- Build a public-source customer dimension and a consistent order fact table with explicit grains and key tests.
- Add deterministic ordering, broader tests, and documentation across all models.
- Validate incremental and historical snapshot updates in a DML-enabled development environment.
- Add automated checks and CI/CD with GitHub Actions.
- Develop an analytical reporting layer suitable for Tableau.

## Learning outcomes

This project demonstrates practical work with dbt project configuration, source and model references, modular SQL, joins and CTEs, aggregation and date functions, window functions, Jinja, custom macros, generic and singular tests, documentation, incremental loading design, and SCD Type 2 snapshot configuration.

**Author:** Keylor Delgado  
**Project status:** In development — dbt Developer learning roadmap, through Day 15 of 20.  
**Data attribution:** Built using the public Jaffle Shop tutorial dataset from dbt Labs.
