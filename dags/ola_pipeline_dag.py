import os
import subprocess
from datetime import datetime, timedelta

from airflow import DAG
from airflow.operators.python import PythonOperator

import sys
sys.path.insert(0, "/opt/airflow/scripts")
from extract_load import setup_bronze_schema, extract_and_load


DBT_DIR          = "/opt/airflow/dbt_project"
DBT_PROFILES_DIR = "/opt/airflow/dbt_project"
CSV_PATH         = "/opt/airflow/data/ola_bookings.csv"

default_args = {
    "owner": "airflow",
    "retries": 1,
    "retry_delay": timedelta(minutes=2),
    "email_on_failure": False,
}


# ─────────────────────────────────────────
# CALLABLES
# ─────────────────────────────────────────

def run_dbt_deps():
    cmd = [
        "dbt", "deps",
        "--project-dir", DBT_DIR,
        "--profiles-dir", DBT_PROFILES_DIR,
    ]
    result = subprocess.run(cmd, capture_output=True, text=True)
    print(result.stdout)
    if result.returncode != 0:
        print(result.stderr)
        raise Exception(f"dbt deps failed\n{result.stderr}")
    print("✅ dbt packages installed")


def run_setup():
    setup_bronze_schema()


def run_extract_load():
    extract_and_load(CSV_PATH)


def run_dbt_layer(layer: str):
    cmd = [
        "dbt", "run",
        "--project-dir", DBT_DIR,
        "--profiles-dir", DBT_PROFILES_DIR,
        "--select", f"tag:{layer}",
    ]
    print(f"▶ Running: {' '.join(cmd)}")
    result = subprocess.run(cmd, capture_output=True, text=True)
    print(result.stdout)
    if result.returncode != 0:
        print(result.stderr)
        raise Exception(f"dbt run failed for layer: {layer}\n{result.stderr}")
    print(f"✅ dbt {layer} layer done")


def run_dbt_tests():
    cmd = [
        "dbt", "test",
        "--project-dir", DBT_DIR,
        "--profiles-dir", DBT_PROFILES_DIR,
    ]
    result = subprocess.run(cmd, capture_output=True, text=True)
    print(result.stdout)
    if result.returncode != 0:
        print(result.stderr)
        raise Exception(f"dbt tests failed\n{result.stderr}")
    print("✅ All dbt tests passed")


# ─────────────────────────────────────────
# DAG
# ─────────────────────────────────────────

with DAG(
    dag_id="ola_medallion_pipeline",
    default_args=default_args,
    description="OLA Bookings: CSV → Snowflake (Bronze/Silver/Gold) → Power BI",
    schedule_interval="@daily",
    start_date=datetime(2024, 1, 1),
    catchup=False,
    tags=["ola", "dbt", "snowflake"],
) as dag:

    t0_dbt_deps = PythonOperator(
        task_id="dbt_deps",
        python_callable=run_dbt_deps,
    )

    t1_setup = PythonOperator(
        task_id="setup_bronze_schema",
        python_callable=run_setup,
    )

    t2_extract_load = PythonOperator(
        task_id="extract_and_load_to_bronze",
        python_callable=run_extract_load,
    )

    t3_dbt_bronze = PythonOperator(
        task_id="dbt_bronze_layer",
        python_callable=run_dbt_layer,
        op_kwargs={"layer": "bronze"},
    )

    t4_dbt_silver = PythonOperator(
        task_id="dbt_silver_layer",
        python_callable=run_dbt_layer,
        op_kwargs={"layer": "silver"},
    )

    t5_dbt_gold = PythonOperator(
        task_id="dbt_gold_layer",
        python_callable=run_dbt_layer,
        op_kwargs={"layer": "gold"},
    )

    t6_dbt_tests = PythonOperator(
        task_id="dbt_tests",
        python_callable=run_dbt_tests,
    )

    # ─── Pipeline chain ───
    t0_dbt_deps >> t1_setup >> t2_extract_load >> t3_dbt_bronze >> t4_dbt_silver >> t5_dbt_gold >> t6_dbt_tests