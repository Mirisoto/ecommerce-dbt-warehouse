# E-Commerce Data Warehouse (dbt + DuckDB + Docker)

![dbt Warehouse CI](https://github.com/Mirisoto/ecommerce-dbt-warehouse/actions/workflows/ci.yml/badge.svg)

An end-to-end **Analytics Engineering / ELT pipeline** built with **Python, dbt, DuckDB, and Docker**, implementing a **Medallion Architecture (Bronze → Silver → Gold)** and a **Star Schema** validated by 25 automated data quality tests and CI/CD via GitHub Actions.

---

## Architecture

```text
Raw Synthetic CSVs (Bronze)
  └── customers, products, orders, order_items (145k+ rows)
        │
        ▼  dbt staging (Views - Silver)
  ├── stg_customers      (city standardization & trimming)
  ├── stg_products       (typed prices & clean categories)
  ├── stg_orders         (deduplicated via ROW_NUMBER() window function)
  └── stg_order_items    (calculated line_total)
        │
        ▼  dbt marts (Tables - Gold Star Schema)
  ├── fct_orders         (order-grain fact table: delivery_days, order_total, items_count)
  ├── dim_customers      (enriched with order history & delivered Lifetime Value)
  └── dim_products       (enriched with total_units_sold & total_revenue)
```

---

## Tech Stack

- **Data Generation:** Python (`scripts/generate_bronze_data.py`)
- **Transformation & Modeling:** dbt Core (`dbt-duckdb`)
- **Analytical Engine:** DuckDB
- **Containerization:** Docker
- **CI/CD:** GitHub Actions (builds the Docker image and runs the full ELT pipeline + tests on every push to `main`)

---

## Data Quality & Testing (25 Automated Tests)

Every pipeline run is validated with `dbt test`:
- **Generic tests (24):** `unique`, `not_null`, `accepted_values` (order statuses), and `relationships` (referential integrity across staging and mart models).
- **Custom singular business logic test (1):** `assert_positive_order_metrics.sql` ensures no order has a negative total amount or negative delivery duration.

---

## Project Structure

```text
ecommerce-dbt-warehouse/
├── .github/workflows/ci.yml          # GitHub Actions CI pipeline
├── Dockerfile                        # Full containerized ELT pipeline
├── requirements.txt                  # Python & dbt dependencies
├── scripts/
│   └── generate_bronze_data.py       # Synthetic raw e-commerce data generator
└── ecommerce_dw/
    ├── dbt_project.yml               # Materialization config (staging=view, marts=table)
    ├── profiles.yml                  # DuckDB connection profile
    ├── models/
    │   ├── staging/                  # Silver layer (SQL views + schema.yml)
    │   └── marts/                    # Gold layer Star Schema (SQL tables + schema.yml)
    └── tests/
        └── assert_positive_order_metrics.sql
```

---

## How to Run

### Option 1: Run with Docker (Recommended)
```bash
docker build -t ecommerce-dbt-warehouse .
docker run --rm ecommerce-dbt-warehouse
```

### Option 2: Run Locally
```bash
# 1. Create and activate virtual environment
python -m venv venv
source venv/bin/activate  # On Windows: .\venv\Scripts\Activate.ps1

# 2. Install dependencies
pip install -r requirements.txt

# 3. Generate Bronze raw data
python scripts/generate_bronze_data.py

# 4. Run dbt models and data quality tests
cd ecommerce_dw
dbt run --profiles-dir .
dbt test --profiles-dir .
```