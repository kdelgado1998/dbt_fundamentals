# Jaffle Shop | dbt & BigQuery Analytics Engineering Project

A hands-on analytics engineering portfolio project built with **dbt Core, Google BigQuery and SQL**, based on the public Jaffle Shop tutorial dataset. The project explores the transformation layer of an ELT pipeline: modular SQL, data modeling, reusable Jinja macros, data quality, dimensional modeling, incremental loading, historical tracking, analytical queries, warehouse optimization and continuous integration.

The repository extends the tutorial with independently developed training exercises. It is a learning project, not a production-ready deployment.

## Project at a glance

| Component                   |     Current inventory |
| --------------------------- | --------------------: |
| dbt models                  |                    20 |
| Declared source tables      |                     2 |
| Generic data tests          |                    27 |
| Singular data tests         |                     2 |
| Total data tests            |                    29 |
| Custom macros               |                     3 |
| Snapshots                   |                     1 |
| Analyses                    |                     2 |
| GitHub Actions CI workflows | 1 functional workflow |

**Development stack:** Python 3.11.9, dbt Core 1.12.8, dbt-bigquery 1.12.4, BigQuery Sandbox, VS Code, PowerShell, Git and GitHub Actions. Versions and counts reflect the latest recorded development runs. The README covers work through Day 19 of the roadmap; the final project and Tableau dashboard have not yet been completed.

## Repository structure

The Git repository root is the training directory (`dbt_training` locally), while the dbt project lives in the `jaffle_shop/` subdirectory. GitHub Actions workflows must live at the repository root.

```text
repository-root/
├── .github/
│   └── workflows/
│       └── dbt-ci.yml
└── jaffle_shop/
    ├── models/
    │   ├── example/
    │   │   └── schema.yml
    │   ├── staging/
    │   │   ├── _sources.yml
    │   │   ├── schema.yml
    │   │   ├── customers.sql
    │   │   ├── stg_customers.sql
    │   │   └── stg_orders.sql
    │   ├── intermediate/        # 10 transformation and Jinja exercises
    │   └── marts/
    │       ├── check_orders_date.sql
    │       ├── customer_order_summary.sql
    │       ├── dim_customers.sql
    │       ├── dim_date.sql
    │       ├── fct_orders.sql
    │       ├── fct_orders_incremental.sql
    │       ├── fct_orders_partitioned.sql
    │       └── schema.yml
    ├── macros/
    │   ├── clean_text.sql
    │   ├── clean_text_advanced.sql
    │   └── generate_surrogate_key.sql
    ├── snapshots/
    │   └── orders_snapshot.yml
    ├── tests/
    │   ├── assert_orders_not_before_2018.sql
    │   └── assert_partitioned_orders_match.sql
    ├── analyses/
    │   ├── monthly_orders.sql
    │   └── customer_quarterly_orders.sql
    ├── seeds/                   # No populated seeds demonstrated yet
    ├── dbt_project.yml
    └── .gitignore
```

Staging and intermediate models default to views, and marts default to tables. Explicit model configurations override these defaults where applicable. The structure above summarizes the training files; generated artifacts, local credentials and virtual environments are intentionally omitted.

## Data sources and architecture

The declared source `jaffle_shop` points to the public BigQuery dataset `dbt-tutorial.jaffle_shop`.

| Source table | Purpose                                           | Staging model   |
| ------------ | ------------------------------------------------- | --------------- |
| `customers`  | Customer IDs and names                            | `stg_customers` |
| `orders`     | Order IDs, customer IDs, order dates and statuses | `stg_orders`    |

Sources use `source()` and model dependencies use `ref()`, enabling dbt to establish the DAG. The following simplified lineage omits test nodes and some early training models.

```mermaid
flowchart LR
    C[Source customers] --> SC[stg_customers]
    O[Source orders] --> SO[stg_orders]
    SC --> DC[dim_customers]
    SC --> CL[int_customers_clean]
    SC --> J[int_customers_orders]
    SO --> J
    J --> CS[customer_order_summary]
    J --> CD[check_orders_date]
    SO --> A[Order analysis exercises]
    SO --> F[fct_orders]
    DC --> F
    F --> P[fct_orders_partitioned]
    D[dim_date] --> M[monthly_orders]
    F --> M
    D --> Q[customer_quarterly_orders]
    DC --> Q
    F --> Q
    O --> I[fct_orders_incremental]
    O --> S[orders_snapshot]
    H[customers sample data] --> HS[customers_sumary]
    L[Jinja status list] --> SL[int_order_status_labels]
```

The incremental fact and snapshot use the raw orders source directly. The calendar dimension generates dates independently, and the sample-data branch is retained as a separate training exercise; it no longer supplies `dim_customers`.

## Model inventory

### Staging (3 models)

| Model           | Purpose                                                                            |
| --------------- | ---------------------------------------------------------------------------------- |
| `customers`     | Three hard-coded sample customers from early exercises.                            |
| `stg_customers` | Reads public customer data; exposes the natural ID and concatenated customer name. |
| `stg_orders`    | Reads public orders and standardizes IDs as `order_id` and `customer_id`.          |

### Intermediate (10 models)

| Model                         | Purpose                                                                                     |
| ----------------------------- | ------------------------------------------------------------------------------------------- |
| `customers_sumary`            | Selects IDs and names from the sample customers model; original filename spelling retained. |
| `int_customers_clean`         | Standardizes customer names using the advanced text-cleaning macro.                         |
| `int_customers_orders`        | Joins staging customers and orders with CTEs and a left join.                               |
| `int_orders_by_month`         | Aggregates orders by calendar month using `DATE_TRUNC()`.                                   |
| `int_orders_by_status`        | Demonstrates Jinja conditional filters for completed or shipped orders.                     |
| `int_orders_days_since_start` | Calculates days since January 1, 2018, within a fixed retrospective date filter.            |
| `int_orders_previous_date`    | Uses `LAG()` to obtain the previous order date per customer.                                |
| `int_orders_ranked`           | Uses `ROW_NUMBER()` to assign sequential order numbers per customer.                        |
| `int_order_status_labels`     | Generates status labels using a Jinja loop and `UNION ALL`.                                 |
| `int_shipped_orders`          | Uses a Jinja variable to filter shipped orders.                                             |

### Marts (7 models)

| Model                    | Grain / purpose                                                                                                                     |
| ------------------------ | ----------------------------------------------------------------------------------------------------------------------------------- |
| `check_orders_date`      | One aggregate row with earliest/latest order dates and total orders.                                                                |
| `customer_order_summary` | One row per qualifying customer; includes order counts and first/last order dates, with a 2018 date filter and more than one order. |
| `dim_customers`          | One row per public-source customer; natural ID, SHA-256 surrogate key and name.                                                     |
| `dim_date`               | One row per calendar day in 2018; calendar attributes for analysis.                                                                 |
| `fct_orders`             | One row per order; connects customers and order dates to an additive order-count measure.                                           |
| `fct_orders_incremental` | One intended row per source order ID; demonstrates incremental MERGE and a seven-day lookback.                                      |
| `fct_orders_partitioned` | One row per order copied from `fct_orders`, with daily simulated partition dates and clustering.                                    |

## Dimensional modeling

The analytical mart uses a star schema: `fct_orders` contains order events and measures, while dimensions supply customer and calendar attributes.

```mermaid
erDiagram
    DIM_CUSTOMERS ||--o{ FCT_ORDERS : customer_key
    DIM_DATE ||--o{ FCT_ORDERS : order_date
    DIM_CUSTOMERS {
        string customer_key PK
        int customer_id
        string customer_name
    }
    DIM_DATE {
        date calendar_date PK
        int year
        int quarter
        int month
        int day
        int day_of_week
        string month_name
        string day_name
        boolean is_weekend
    }
    FCT_ORDERS {
        int order_id PK
        int customer_id
        string customer_key FK
        date order_date FK
        string status
        int order_count
    }
```

| Model           | Grain        | Observed rows |
| --------------- | ------------ | ------------: |
| `dim_customers` | Customer     |           100 |
| `dim_date`      | Calendar day |           365 |
| `fct_orders`    | Order        |            99 |

The customer surrogate key is generated deterministically using SHA-256. `fct_orders` obtains the key through a left join on the natural customer ID. `order_count` is set to 1 for every order and can be summed across dimensions. A logical foreign-key relationship connects fact `order_date` to dimension `calendar_date`. The date dimension is not a direct SQL dependency of the fact model; the relationship is validated by a test. Logical keys in the diagram are not claims of physically enforced constraints in BigQuery.

## Data quality and documentation

The project declares **29 data tests: 27 generic and 2 singular**. The tests cover uniqueness, nullability, accepted values, referential integrity and custom rules.

| Model / test                      | Validation                                                                                                                                                                                           |  Count |
| --------------------------------- | ---------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------- | -----: |
| `customers`                       | `id`: unique and not null                                                                                                                                                                            |      2 |
| `stg_orders`                      | `order_id`: unique/not null; `customer_id`: not null and relationship to `stg_customers.id`; `order_date`: not null; `status`: accepted values                                                       |      6 |
| `dim_customers`                   | `customer_key` and `customer_id`: unique/not null; `customer_name`: not null                                                                                                                         |      5 |
| `dim_date`                        | `calendar_date`: unique and not null                                                                                                                                                                 |      2 |
| `fct_orders`                      | `order_id`: unique/not null; `customer_key`: not null and relationship to `dim_customers`; `customer_id`: not null; `order_date`: not null and relationship to `dim_date`; `status`: accepted values |      8 |
| `fct_orders_partitioned`          | `order_id`: unique/not null; `customer_key` and `partition_date`: not null                                                                                                                           |      4 |
| `assert_orders_not_before_2018`   | Rejects orders dated before January 1, 2018                                                                                                                                                          |      1 |
| `assert_partitioned_orders_match` | Checks that the original and partitioned fact tables have equal row counts                                                                                                                           |      1 |
| **Total**                         |                                                                                                                                                                                                      | **29** |

Accepted order statuses: `placed`, `shipped`, `completed`, `return_pending`, `returned`.

Singular tests return rows that violate a business rule. The reconciliation test compares aggregate counts using two CTEs and a `CROSS JOIN`; equal counts do not prove that all individual values are identical. The partitioned fact's additional generic tests strengthen the checks without claiming full content equivalence.

**Recorded results:** all 25 tests passed after removing the temporary debugging model and its tests. Subsequently, all five tests selected for `fct_orders_partitioned` passed (four new generic tests plus the existing reconciliation test). The latest project inventory is 29 tests; a single full run of all 29 has not been recorded.

Model and column descriptions are maintained in YAML. Source descriptions, dbt Docs, the lineage graph and compilation artifacts have been exercised. Debugging exercises covered compilation errors, database errors, test failures, severity settings (`error`, `warn`), tolerance thresholds (`error_if`, `warn_if`), `--store-failures` and logs. Temporary failing models were removed. Tests validate the declared rules, not every possible data-quality issue.

## Reusable SQL with Jinja and macros

| Macro                                            | Behavior                                                                                              |
| ------------------------------------------------ | ----------------------------------------------------------------------------------------------------- |
| `clean_text(column_name)`                        | Generates `LOWER(column_name)`.                                                                       |
| `clean_text_advanced(column_name, convert=true)` | Applies `TRIM()` and optionally `LOWER()`; lowercase conversion defaults to true.                     |
| `generate_surrogate_key(column_name)`            | Generates `TO_HEX(SHA256(CAST(column_name AS STRING)))`; the calling model supplies the column alias. |

Example from the customer dimension:

```sql
select
    {{ generate_surrogate_key('id') }} as customer_key,
    id as customer_id,
    name as customer_name
from {{ ref('stg_customers') }}
```

Jinja variables, conditionals and loops also generate SQL for status-filter exercises. `loop.last` prevents an unwanted trailing `UNION ALL`. Compilation is useful for inspecting generated SQL, but a successful parse or compile does not guarantee correct SQL execution or business calculations.

## Analytical queries

The two SQL analyses in `analyses/` reference the dimensional mart without creating additional tables or views through `dbt run`.

| Analysis                    | Grain / logic                                                                                                                                  | Observed result            |
| --------------------------- | ---------------------------------------------------------------------------------------------------------------------------------------------- | -------------------------- |
| `monthly_orders`            | One row per year/month, starting from `dim_date` with a `LEFT JOIN` to orders; `COALESCE(SUM(order_count), 0)` includes months without orders. | 12 months, 99 total orders |
| `customer_quarterly_orders` | One row per customer/year/quarter with at least one completed order; uses both dimensions and an inner join to facts.                          | 48 qualifying groups       |

Observed monthly order totals for 2018: January 29, February 27, March 35, April 8, and zero for May–December. These queries demonstrate preserving zero-activity calendar periods, filtering by order status and aggregating facts at a business-relevant grain. The compiled SQL was executed in BigQuery. The Tableau dashboard remains a planned deliverable.

## Incremental processing

`fct_orders_incremental` demonstrates BigQuery incremental materialization:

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

The first build or full refresh reads the entire source. Incremental runs are designed to merge matching IDs and insert new IDs, reprocessing the last seven days relative to the maximum stored order date. The fallback prevents an empty target's maximum date from setting the cutoff to null. The lookback cannot reliably capture updates or delayed records outside its window; a source modification or ingestion timestamp would be preferable when available.

**Observed status:** a full refresh created 99 rows. The generated MERGE SQL was inspected, but execution was blocked by BigQuery Sandbox's DML restriction. The end-to-end incremental update lifecycle is not verified.

## Historical change tracking

`orders_snapshot.yml` uses the check strategy to track changes in order status with `id` as the unique key (`check_cols: ['status']`, as documented in the supplied snapshot configuration). This implements the intended Slowly Changing Dimension Type 2 approach, using dbt metadata such as `dbt_scd_id`, `dbt_updated_at`, `dbt_valid_from` and `dbt_valid_to` to represent historical versions.

The first snapshot execution created 99 rows. Subsequent historical updates have not been runtime-validated in the Sandbox environment. The current-version convention is a null validity end under the default configuration. The timestamp strategy was studied but is not claimed as an implemented strategy here.

## BigQuery optimization

Optimization exercises covered column projection, filters, pre-aggregation before joins, partition pruning and block pruning. These techniques can reduce work on larger datasets; benefits depend on query patterns, data size and the optimizer.

The experimental `fct_orders_partitioned` model combines daily partitioning with clustering:

```sql
{{ config(
    materialized='table',
    partition_by={
        'field': 'partition_date',
        'data_type': 'date',
        'granularity': 'day'
    },
    cluster_by=['customer_id', 'status']
) }}
```

The first experiment partitioned by the original `order_date` at monthly granularity. Although the source contained 99 rows, the partitioned table had zero rows: metadata inspection confirmed `partition_expiration_days = 60`, and the 2018 partitions were already beyond BigQuery Sandbox's retention window.

To keep the exercise within Sandbox constraints, the model now preserves the original order date and adds a simulated recent partition date:

```sql
date_add(
    date_sub(current_date(), interval 12 day),
    interval extract(month from order_date) day
) as partition_date
```

For this dataset, the four historical months map to four recent daily partitions. The reconstructed table contained 99 rows and the reconciliation test passed. Clustering uses `customer_id` first and `status` second. Filters on `partition_date` (not the original `order_date`) are required to demonstrate partition pruning with this configuration; clustering can prune blocks for suitable filters.

**Limitations:** the simulated partition dates depend on execution date and are a training workaround, not a production retention strategy. They will eventually expire, so the experimental table may require rebuilding. No quantitative performance or cost improvement is claimed for this 99-row dataset.

Mart tags were also introduced to practice selective execution (e.g., `dimension`, `daily`, `calendar`, `fact`, `critical`). Examples:

```powershell
dbt ls --select tag:dimension --resource-type model
dbt ls --select +fct_orders --resource-type model
dbt ls --select tag:daily --exclude tag:critical --resource-type model
```

## Continuous integration with GitHub Actions

The project uses Git, feature branches, Conventional Commits and Pull Requests. The working development branch is `updates`, with `main` as the primary branch. The CI exercise uses `feature/dbt-ci` and Pull Request #14 targeting `updates`.

The functional workflow lives at `.github/workflows/dbt-ci.yml`, **outside** the dbt project directory. It triggers on PR activity targeting `main` or `updates`. It uses a read-only repository token permission, an Ubuntu runner, Python 3.11, pinned dbt versions and a temporary placeholder BigQuery profile. The validation step runs:

```yaml
- name: Validate dbt project
  working-directory: jaffle_shop
  run: dbt parse
```

The workflow does not need live BigQuery credentials for parsing. It does not run warehouse-backed tests, build models, deploy to production or automatically enforce branch protection.

| CI execution | Observed result                                                                |
| ------------ | ------------------------------------------------------------------------------ |
| #1           | Failed because dbt was searching for `dbt_project.yml` at the repository root. |
| #2           | Failed as intended: the temporary model referenced `stg_orders_nonexistent`.   |
| #3           | Succeeded after removing the invalid reference; total duration 55 seconds.     |

The CI exercise verified automatic activation on a PR `synchronize` event, error detection, debugging of GitHub Actions logs and successful parsing after correction. The workflow's initial nested location and incorrect working directory were corrected. Required status checks, automated warehouse builds, separate CI/production datasets and continuous deployment are future improvements. The successful CI run is confirmed; the final merge of PR #14 has not yet been confirmed in the recorded training session.

## Getting started

### 1. Set up the environment (Windows / PowerShell)

From the repository root:

```powershell
python -m venv .venv
.\.venv\Scripts\Activate.ps1
python -m pip install "dbt-core==1.12.8" "dbt-bigquery==1.12.4"
cd jaffle_shop
dbt --version
```

Use an existing environment instead if one is already configured. Run dbt commands from `jaffle_shop/` or specify the project directory explicitly. The environment versions above match development and CI.

### 2. Configure BigQuery locally

Create a local `dbt_training` profile in `%USERPROFILE%\.dbt\profiles.yml`. This is an example service-account configuration; replace placeholders with your own values.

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

You need access to the public source dataset and permission to run queries and create development resources. Keep credentials outside the repository; do not commit service-account JSON files, local profiles, `.env` files, logs, virtual environments or generated `target/` artifacts. If a credential has already been committed, ignoring it does not remove it from Git history.

### 3. Validate and build the dimensional mart

```powershell
dbt debug
dbt parse
dbt compile --select fct_orders dim_date fct_orders_partitioned
dbt run --select +fct_orders dim_date fct_orders_partitioned
dbt test --select dim_customers dim_date fct_orders fct_orders_partitioned
```

The targeted selection avoids running the incremental MERGE or snapshot updates by accident. For a fresh project, review the legacy exercise limitations below before building the remaining models. After all test-dependent models exist, run `dbt test` to validate the entire test suite.

To exercise the initial incremental table and snapshot in Sandbox:

```powershell
dbt run --select fct_orders_incremental --full-refresh
dbt snapshot --select orders_snapshot
```

Initialize the snapshot only if it does not already exist. In a DML-enabled environment, the normal incremental command is `dbt run --select fct_orders_incremental`. Do not use full refresh as a routine substitute for incremental loading or recreate an existing snapshot to bypass DML restrictions.

### 4. Compile the analytical queries and explore lineage

```powershell
dbt compile --select monthly_orders customer_quarterly_orders
dbt docs generate
dbt docs serve
```

Run the compiled analyses from `target/compiled/jaffle_shop/analyses/` in the BigQuery SQL editor. Visit the local dbt Docs address printed by `dbt docs serve` to explore metadata and dependencies.

## Validation status and known limitations

| Area                                              | Recorded status                                                                         |
| ------------------------------------------------- | --------------------------------------------------------------------------------------- |
| Parsing and BigQuery connectivity                 | Successfully exercised                                                                  |
| Core dimensional mart                             | 100 customers, 365 dates, 99 orders materialized                                        |
| Data quality                                      | Full 25-test run passed, followed by five selected tests passing; 29 currently declared |
| Analytical SQL                                    | Both analyses executed successfully                                                     |
| Partitioned / clustered fact                      | 99 rows and passing count reconciliation after Sandbox workaround                       |
| Incremental full refresh                          | 99 rows created                                                                         |
| Incremental MERGE and subsequent snapshot updates | Not verified; Sandbox DML limitation                                                    |
| Snapshot initialization                           | 99 rows created                                                                         |
| Static CI                                         | Intentional failure detected and subsequent successful run observed                     |
| Full automated warehouse CI/CD                    | Not implemented                                                                         |
| Tableau dashboard                                 | Planned for the final project                                                           |

Additional considerations:

- Calendar and several legacy SQL exercises use fixed 2018 dates to match the source dataset. A production calendar should cover the actual fact date range and future reporting needs.
- Window functions ordering only by date may need a unique tie-breaker such as `order_id` for determinism.
- The earlier Jinja exercises intentionally use limited sample statuses; review unsupported conditional branches and whitespace control before relying on them in a full build. The previously observed comment/whitespace issue in `int_shipped_orders` was corrected during compilation exercises.
- Data-quality diagnostics and CI failure simulations used temporary models that should not remain in the final branch.
- A successful static CI check does not validate SQL syntax at the warehouse, table contents, performance or permissions. Production use requires authenticated builds and tests in an isolated environment.
- No populated seeds, production deployment or BI dashboard have been demonstrated yet.

## Next steps

- Complete PR integration, refresh documentation and finish the dbt + BigQuery + Tableau final project.
- Expand tests and documentation, including stronger content-level reconciliation of the partitioned fact.
- Validate incremental and snapshot updates in a DML-enabled development environment with appropriate retention settings.
- Extend CI to authenticated warehouse builds and tests using least-privilege credentials, isolated targets and required status checks; evaluate continuous delivery/deployment separately.
- Deepen dbt certification topics such as packages, seeds, source freshness, exposures, unit tests, model contracts, state selection and advanced incremental strategies.

## Learning outcomes

This project demonstrates dbt configuration, source and model dependencies, modular SQL, joins and CTEs, aggregation and date functions, window functions, Jinja and custom macros, generic and singular tests, data-quality debugging, documentation and DAGs, incremental design, SCD Type 2 snapshots, dimensional modeling, analytical SQL, BigQuery partitioning and clustering, data reconciliation, Git collaboration, and functional static continuous integration with GitHub Actions.

**Author:** Keylor Delgado  
**Project status:** In development — dbt Developer learning roadmap, through the successful CI exercise in Day 19 of 20.  
**Data attribution:** Built using the public Jaffle Shop tutorial dataset from dbt Labs.

_Documentation scope: updated from the previously supplied README, code excerpts, terminal results and screenshots recorded through December 28, 2026. The live repository was not independently audited for this revision._
