# OLA Rides Data Pipeline — Project Documentation

![Pipeline](https://img.shields.io/badge/Pipeline-Medallion%20Architecture-blue)
![dbt](https://img.shields.io/badge/dbt-1.7.4-orange)
![Airflow](https://img.shields.io/badge/Airflow-2.8.1-green)
![Snowflake](https://img.shields.io/badge/Snowflake-Cloud%20DW-lightblue)
![Docker](https://img.shields.io/badge/Docker-Containerized-blue)

---

## Table of Contents

1. [Project Overview](#project-overview)
2. [Architecture](#architecture)
3. [Tech Stack](#tech-stack)
4. [Project Structure](#project-structure)
5. [Pipeline Layers](#pipeline-layers)
6. [Data Model — Star Schema](#data-model--star-schema)
7. [Snowflake Setup](#snowflake-setup)
8. [How to Run](#how-to-run)
9. [Issues Encountered & Solutions](#issues-encountered--solutions)
10. [DAG Overview](#dag-overview)
11. [Dataset](#dataset)

---

## Project Overview

An end-to-end data engineering pipeline built to process OLA ride booking data from raw CSV files into a clean, analytics-ready Star Schema in Snowflake, visualized in Power BI. The entire pipeline is orchestrated by Apache Airflow and containerized with Docker.

**Goal:** Practice real-world data engineering skills including ingestion, transformation, data modeling, orchestration, containerization, and visualization.

---

## Architecture

```
CSV File
   │
   ▼
Python (Extract & Load)
   │
   ▼
Snowflake — BRONZE (raw data)
   │
   ▼
dbt — SILVER (cleaned & typed)
   │
   ▼
dbt — GOLD (Star Schema)
   │
   ▼
Power BI Dashboard
```

Everything above is orchestrated by **Apache Airflow** and runs inside **Docker containers**.

---

## Tech Stack

| Tool | Version | Role |
|------|---------|------|
| Python | 3.11 | Extract & Load script |
| Apache Airflow | 2.8.1 | Orchestration |
| dbt-core | 1.7.4 | Transformations |
| dbt-snowflake | 1.7.4 | Snowflake adapter for dbt |
| Snowflake | Cloud | Data Warehouse |
| Docker | Latest | Containerization |
| Docker Compose | Latest | Multi-container management |
| Power BI | Desktop | Dashboard & Visualization |
| PostgreSQL | 15 | Airflow metadata database |

---

## Project Structure

```
ola_pipeline/
├── docker-compose.yml          # Multi-container Docker setup
├── Dockerfile                  # Custom Airflow image
├── requirements.txt            # Python dependencies
├── .env                        # Snowflake credentials (never commit!)
├── dags/
│   └── ola_pipeline_dag.py     # Airflow DAG definition
├── scripts/
│   └── extract_load.py         # CSV → Snowflake loader
├── data/
│   └── ola_bookings.csv        # Source dataset (150,000 rows)
└── dbt_project/
    ├── dbt_project.yml         # dbt project config
    ├── profiles.yml            # Snowflake connection config
    ├── packages.yml            # dbt-utils dependency
    └── models/
        ├── bronze/
        │   ├── sources.yml
        │   └── bronze_bookings.sql
        ├── silver/
        │   ├── schema.yml
        │   └── silver_bookings.sql
        └── gold/
            ├── schema.yml
            ├── fact_bookings.sql
            ├── dim_date.sql
            ├── dim_customer.sql
            ├── dim_vehicle.sql
            ├── dim_location.sql
            ├── dim_payment.sql
            └── dim_cancellation_reason.sql
```

---

## Pipeline Layers

### BRONZE — Raw Layer
- Data is loaded **as-is** from the CSV file using Python and `snowflake-connector-python`
- No transformations applied
- All columns stored as `VARCHAR` to preserve raw data integrity
- A `_LOADED_AT` timestamp is added automatically
- Exposed as a **view** on top of the raw table via dbt
- Table: `OLA_DB.BRONZE.RAW_BOOKINGS`

### SILVER — Cleaned Layer
- Casts all columns to proper types (`DATE`, `TIME`, `DECIMAL`, `BOOLEAN`)
- Handles nulls with `COALESCE` and `NULLIF`
- Removes duplicates using `ROW_NUMBER()` window function
- Strips whitespace and normalizes casing
- Materialized as a **table**
- Table: `OLA_DB.SILVER.SILVER_BOOKINGS`

### GOLD — Analytics Layer (Star Schema)
- Structured as a **Star Schema** optimized for Power BI
- One central Fact table surrounded by 6 Dimension tables
- Materialized as **tables**
- Schema: `OLA_DB.GOLD`

---

## Data Model — Star Schema

```
                    dim_date
                       │
       dim_vehicle ────┤
                       │
       dim_location ───┼──── fact_bookings ──── dim_customer
                       │
       dim_payment ────┤
                       │
  dim_cancellation_reason
```

### Fact Table

**`fact_bookings`** — one row per booking
- Foreign keys to all dimension tables
- Measures: `booking_value`, `ride_distance_km`, `avg_vtat_min`, `avg_ctat_min`, `driver_rating`, `customer_rating`
- Status flags: `is_cancelled_by_customer`, `is_cancelled_by_driver`, `is_incomplete`

### Dimension Tables

| Table | Description |
|-------|-------------|
| `dim_date` | Date attributes: day, week, month, quarter, year, is_weekend |
| `dim_customer` | Customer metrics: total bookings, avg rating, cancellation count |
| `dim_vehicle` | Vehicle type and category (Economy, Standard, Premium, etc.) |
| `dim_location` | All pickup and drop locations |
| `dim_payment` | Payment method and category (Digital vs Offline) |
| `dim_cancellation_reason` | All cancellation reasons by customer and driver |

---

## Snowflake Setup

The following objects were created in Snowflake before running the pipeline:

```sql
-- Warehouse
CREATE WAREHOUSE COMPUTE_WH
    WAREHOUSE_SIZE = 'X-SMALL'
    AUTO_SUSPEND = 60
    AUTO_RESUME = TRUE;

-- Database
CREATE DATABASE OLA_DB;

-- Schemas
CREATE SCHEMA OLA_DB.BRONZE;
CREATE SCHEMA OLA_DB.SILVER;
CREATE SCHEMA OLA_DB.GOLD;

-- Dedicated role and user for the pipeline
CREATE ROLE DBT_ROLE;
CREATE USER DBT_USER
    PASSWORD = '...'
    DEFAULT_ROLE = DBT_ROLE
    DEFAULT_WAREHOUSE = COMPUTE_WH;

-- Grants
GRANT ALL PRIVILEGES ON DATABASE OLA_DB TO ROLE DBT_ROLE;
GRANT ALL PRIVILEGES ON ALL SCHEMAS IN DATABASE OLA_DB TO ROLE DBT_ROLE;
GRANT CREATE SCHEMA ON DATABASE OLA_DB TO ROLE DBT_ROLE;
GRANT ROLE DBT_ROLE TO USER DBT_USER;
```

---

## How to Run

### Prerequisites
- Docker Desktop installed
- Snowflake account with objects created (see above)
- Power BI Desktop installed

### Steps

**1. Clone the project and place your CSV:**
```bash
cd ola_pipeline
# put ola_bookings.csv inside data/
```

**2. Fill in `.env`:**
```env
SNOWFLAKE_ACCOUNT=xxxxxxx.us-east-1
SNOWFLAKE_USER=DBT_USER
SNOWFLAKE_PASSWORD=your_password
SNOWFLAKE_ROLE=DBT_ROLE
SNOWFLAKE_WAREHOUSE=COMPUTE_WH
SNOWFLAKE_DATABASE=OLA_DB
```

**3. Build and start Docker:**
```bash
docker-compose up --build -d
```

**4. Open Airflow UI:**
```
http://localhost:8081
Username: admin
Password: admin
```

**5. Trigger the DAG:**
```
Toggle ON → ola_medallion_pipeline → Click ▶ Run
```

**6. Connect Power BI:**
```
Get Data → Snowflake
Server   → your_account.snowflakecomputing.com
Database → OLA_DB
Schema   → GOLD
```

---

## Issues Encountered & Solutions

### Issue 1 — `dbt deps` failing during Docker build
**Error:**
```
process did not complete successfully: exit code: 2
dbt deps --project-dir /opt/airflow/dbt_project
```
**Cause:** dbt tried to connect to Snowflake during the Docker image build, but credentials aren't available at build time.

**Solution:** Removed `dbt deps` from the `Dockerfile` and added it as the **first task in the Airflow DAG** (`t0_dbt_deps`) so it runs at pipeline execution time when credentials are available.

---

### Issue 2 — Port 8080 already allocated
**Error:**
```
Bind for 0.0.0.0:8080 failed: port is already allocated
```
**Cause:** Another service was already using port 8080 on the host machine.

**Solution:** Changed the port mapping in `docker-compose.yml` from `8080:8080` to `8081:8080`. Airflow UI is now accessible at `http://localhost:8081`.

---

### Issue 3 — `airflow-webserver` never started
**Cause:** The `airflow-init` service was failing silently because the `airflow users create` command was broken by incorrect line continuation in the `docker-compose.yml` `bash -c` command.

**Solution:** Rewrote the command on a **single line** inside `bash -c "..."` and added `condition: service_completed_successfully` to make webserver and scheduler wait for init to finish before starting.

---

### Issue 4 — Insufficient privileges on Snowflake
**Error:**
```
SQL access control error: Insufficient privileges to operate on database 'OLA_DB'
```
**Cause:** `DBT_ROLE` was missing key privileges on the database and schemas.

**Solution:** Ran the following in Snowflake as `ACCOUNTADMIN`:
```sql
GRANT ALL PRIVILEGES ON DATABASE OLA_DB TO ROLE DBT_ROLE;
GRANT ALL PRIVILEGES ON ALL SCHEMAS IN DATABASE OLA_DB TO ROLE DBT_ROLE;
GRANT ALL PRIVILEGES ON ALL TABLES IN DATABASE OLA_DB TO ROLE DBT_ROLE;
GRANT ALL PRIVILEGES ON FUTURE TABLES IN DATABASE OLA_DB TO ROLE DBT_ROLE;
GRANT ALL PRIVILEGES ON FUTURE VIEWS IN DATABASE OLA_DB TO ROLE DBT_ROLE;
GRANT CREATE SCHEMA ON DATABASE OLA_DB TO ROLE DBT_ROLE;
```

---

### Issue 5 — dbt tests failing on `booking_status`
**Error:**
```
Failure in test accepted_values_silver_bookings_booking_status
Got 4 results, configured to fail if != 0
```
**Cause:** The schema.yml test had hardcoded values `['SUCCESS', 'CANCELLED', 'INCOMPLETE']` but the real dataset contained different values.

**Solution:** Queried the actual distinct values from the bronze table:
```sql
SELECT DISTINCT BOOKING_STATUS FROM OLA_DB.BRONZE.RAW_BOOKINGS;
```
Updated the test to match real values:
```yaml
- accepted_values:
    values: ['Incomplete', 'Cancelled by Driver', 'Completed',
             'Cancelled by Customer', 'No Driver Found']
```

---

### Issue 6 — dbt tests failing on `booking_value` (47,590 nulls)
**Error:**
```
Failure in test not_null_fact_bookings_booking_value
Got 47590 results, configured to fail if != 0
```
**Cause:** The dataset has many rides with no booking value (cancelled/incomplete rides legitimately have no value).

**Solution:** 
- Wrapped the cast with `COALESCE(..., 0)` in `silver_bookings.sql` to default nulls to 0
- Changed the `not_null` test to `severity: warn` in schema.yml since nulls are valid business data

---

### Issue 7 — `BOOKING_STATUS` wrong casing in Silver
**Cause:** Silver model applied `UPPER()` to booking_status, but the accepted_values test used mixed-case values.

**Solution:** Changed `TRIM(UPPER(BOOKING_STATUS))` to `TRIM(BOOKING_STATUS)` to preserve original casing.

---

## DAG Overview

The Airflow DAG `ola_medallion_pipeline` runs daily and consists of 7 tasks in a linear chain:

```
dbt_deps
   │
setup_bronze_schema
   │
extract_and_load_to_bronze
   │
dbt_bronze_layer
   │
dbt_silver_layer
   │
dbt_gold_layer
   │
dbt_tests
```

| Task | Description |
|------|-------------|
| `dbt_deps` | Installs dbt packages (dbt-utils) |
| `setup_bronze_schema` | Creates BRONZE schema and RAW_BOOKINGS table in Snowflake |
| `extract_and_load_to_bronze` | Reads CSV, normalizes column names, loads 150k rows into Snowflake |
| `dbt_bronze_layer` | Runs dbt models tagged `bronze` |
| `dbt_silver_layer` | Runs dbt models tagged `silver` |
| `dbt_gold_layer` | Runs dbt models tagged `gold` (star schema) |
| `dbt_tests` | Runs all 20 dbt data quality tests |

---

## Dataset

**Source:** OLA Ride Bookings CSV (`ola_bookings.csv`)
**Rows:** 150,000

| Column | Description |
|--------|-------------|
| Date | Booking date |
| Time | Booking time |
| Booking ID | Unique booking identifier |
| Booking Status | Completed / Cancelled by Customer / Cancelled by Driver / Incomplete / No Driver Found |
| Customer ID | Unique customer identifier |
| Vehicle Type | Mini / Micro / Sedan / SUV / Auto / Bike / etc. |
| Pickup Location | Ride start location |
| Drop Location | Ride end location |
| Avg VTAT | Average Vehicle Time of Arrival (minutes) |
| Avg CTAT | Average Customer Time of Arrival (minutes) |
| Cancelled Rides by Customer | Flag (1/0) |
| Reason for Cancelling by Customer | Cancellation reason text |
| Cancelled Rides by Driver | Flag (1/0) |
| Driver Cancellation Reason | Cancellation reason text |
| Incomplete Rides | Flag (1/0) |
| Incomplete Rides Reason | Reason text |
| Booking Value | Fare amount |
| Ride Distance | Distance in km |
| Driver Ratings | Rating 0-5 |
| Customer Rating | Rating 0-5 |
| Payment Method | Cash / UPI / Card / Wallet / etc. |

---

*Documentation generated after project completion — built as a portfolio project to practice end-to-end data engineering.*
