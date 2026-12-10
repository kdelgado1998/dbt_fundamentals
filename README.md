# Jaffle Shop — dbt Developer Training Project

## Overview

This repository is a hands-on learning project built with **dbt Core and Google BigQuery**.

Its purpose is to develop practical dbt development skills, including data modeling, SQL transformations, source management, model dependencies, materializations, testing, and incremental processing.

The project uses the Jaffle Shop sample dataset and additional custom models created for learning and experimentation.

## Tech Stack

- **dbt Core:** 1.12.8
- **dbt BigQuery adapter:** 1.12.4
- **Python:** 3.11.9
- **Data warehouse:** Google BigQuery
- **Development environment:** Visual Studio Code
- **Terminal:** PowerShell

## Project Architecture

The project follows a layered modeling approach:

```text
Raw Data (BigQuery)
       |
       v
   STAGING
   - customers
   - orders
       |
       v
 INTERMEDIATE
   - customers_sumary
       |
       v
     MARTS
   - dim_customers
   - fct_orders_incremental
```

The repository also contains introductory models and standalone exercises.

## Project Structure

```text
jaffle_shop/
│
├── analyses/
├── macros/
├── models/
│   ├── example/
│   │   ├── my_first_dbt_model.sql
│   │   ├── my_second_dbt_model.sql
│   │   └── schema.yml
│   │
│   ├── staging/
│   │   ├── customers.sql
│   │   ├── stg_customers.sql
│   │   ├── stg_orders.sql
│   │   └── sources.yml
│   │
│   ├── intermediate/
│   │   └── customers_sumary.sql
│   │
│   └── marts/
│       ├── dim_customers.sql
│       └── fct_orders_incremental.sql
│
├── seeds/
├── snapshots/
├── tests/
├── dbt_project.yml
└── README.md
```

## Models and Materializations

| Model | Layer | Materialization | Purpose |
|---|---|---|---|
| `my_first_dbt_model` | Example | Table | Introductory dbt model |
| `my_second_dbt_model` | Example | View | Introductory model dependency |
| `customers` | Staging | View | Custom sample customer data |
| `customers_sumary` | Intermediate | View | Customer transformation using `ref()` |
| `dim_customers` | Marts | Table | Customer dimension |
| `stg_customers` | Staging | Incremental | Incremental materialization exercise |
| `stg_orders` | Staging | View | Orders source transformation |
| `fct_orders_incremental` | Marts | Incremental | Incremental orders model using a merge strategy |

**Note:** Some models are intentionally configured for educational exercises. The incremental models are not necessarily production-ready implementations.

## Data Sources

The project declares external BigQuery sources in:

`models/staging/sources.yml`

Current source definitions:

- Source name: `jaffle_shop`
- Database (BigQuery project): `dbt-tutorial`
- Schema (BigQuery dataset): `jaffle_shop`
- Tables:
  - `customers`
  - `orders`

Sources are referenced using dbt's `source()` function.

Internal dbt model dependencies are defined using `ref()`.

## Materialization Configuration

The project uses folder-level defaults in `dbt_project.yml`:

- `staging`: View
- `intermediate`: View
- `marts`: Table

Individual models can override these defaults using `{{ config(...) }}`.

The project also includes incremental models to practice processing data incrementally.

## Setup and Configuration

### 1. Create and activate a Python virtual environment

```powershell
python -m venv .venv
.\.venv\Scripts\Activate.ps1
```

### 2. Install the BigQuery adapter

```powershell
python -m pip install dbt-bigquery
```

### 3. Configure the BigQuery connection

Create a `profiles.yml` file in:

```text
C:\Users\<YOUR_USER>\.dbt\profiles.yml
```

Example configuration:

```yaml
dbt_training:
  target: dev
  outputs:
    dev:
      type: bigquery
      method: service-account
      project: YOUR_GCP_PROJECT_ID
      dataset: dbt_dev
      keyfile: C:/Users/YOUR_USER/.dbt/YOUR_SERVICE_ACCOUNT_KEY.json
      threads: 4
      location: US
```

Make sure the Google Cloud service account has the required BigQuery permissions.

**Security:** Never commit service account JSON files, credentials, or private keys to GitHub. Keep them outside the repository and use `.gitignore` where appropriate.

### 4. Validate the connection

```powershell
dbt debug
```

### 5. Parse the project

```powershell
dbt parse
```

### 6. Run models

```powershell
dbt run
```

## Useful dbt Commands

| Command | Description |
|---|---|
| `dbt debug` | Validates project and connection settings |
| `dbt parse` | Validates project structure and configuration |
| `dbt compile` | Compiles SQL and Jinja without executing models |
| `dbt run` | Executes all models |
| `dbt run --select model_name` | Executes a specific model |
| `dbt run --select +model_name` | Executes a model and its upstream dbt dependencies |
| `dbt test` | Runs configured data tests |
| `dbt test --select model_name` | Tests a specific model |
| `dbt docs generate` | Generates project documentation |
| `dbt docs serve` | Serves the generated documentation locally |
| `dbt run --full-refresh --select model_name` | Rebuilds an incremental model from scratch |

## Testing

The project includes schema-based data tests such as:

- `unique`
- `not_null`

Tests are defined in YAML files and executed with:

```powershell
dbt test
```

## Learning Roadmap

This repository is being developed progressively, covering:

1. dbt fundamentals and project setup.
2. Python environments and dbt installation.
3. BigQuery connectivity and profile configuration.
4. dbt models and materializations.
5. Model dependencies with `ref()`.
6. External data sources with `source()`.
7. SQL transformations using CTEs, JOINs, UNION ALL, and aggregations.
8. Incremental models and Jinja.
9. Data quality testing and documentation.
10. Advanced modeling, macros, optimization, and project development.

## Current Project Status

The project currently contains introductory, staging, intermediate, and mart models.

It is an ongoing educational project focused on building practical experience with dbt Core, SQL, and BigQuery.

---

**Author:** Personal dbt Developer Training Project  
**Purpose:** Learning, experimentation, and practical data engineering skills.
