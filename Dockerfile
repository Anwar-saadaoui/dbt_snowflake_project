FROM apache/airflow:2.8.1-python3.11

USER root
RUN apt-get update && apt-get install -y git && rm -rf /var/lib/apt/lists/*

USER airflow

COPY requirements.txt /requirements.txt
RUN pip install --no-cache-dir -r /requirements.txt

COPY dbt_project/ /opt/airflow/dbt_project/

ENV DBT_PROFILES_DIR=/opt/airflow/dbt_project