import os
import pandas as pd
import snowflake.connector
from snowflake.connector.pandas_tools import write_pandas


def get_snowflake_conn(schema: str):
    return snowflake.connector.connect(
        account=os.environ["SNOWFLAKE_ACCOUNT"],
        user=os.environ["SNOWFLAKE_USER"],
        password=os.environ["SNOWFLAKE_PASSWORD"],
        role=os.environ["SNOWFLAKE_ROLE"],
        warehouse=os.environ["SNOWFLAKE_WAREHOUSE"],
        database=os.environ["SNOWFLAKE_DATABASE"],
        schema=schema,
    )


def setup_bronze_schema():
    """Create BRONZE schema and raw table in Snowflake if not exists."""
    conn = get_snowflake_conn("PUBLIC")
    cur = conn.cursor()

    cur.execute("CREATE SCHEMA IF NOT EXISTS BRONZE")
    cur.execute("""
        CREATE TABLE IF NOT EXISTS BRONZE.RAW_BOOKINGS (
            DATE                            VARCHAR,
            TIME                            VARCHAR,
            BOOKING_ID                      VARCHAR,
            BOOKING_STATUS                  VARCHAR,
            CUSTOMER_ID                     VARCHAR,
            VEHICLE_TYPE                    VARCHAR,
            PICKUP_LOCATION                 VARCHAR,
            DROP_LOCATION                   VARCHAR,
            AVG_VTAT                        VARCHAR,
            AVG_CTAT                        VARCHAR,
            CANCELLED_RIDES_BY_CUSTOMER     VARCHAR,
            REASON_FOR_CANCELLING_BY_CUSTOMER VARCHAR,
            CANCELLED_RIDES_BY_DRIVER       VARCHAR,
            DRIVER_CANCELLATION_REASON      VARCHAR,
            INCOMPLETE_RIDES                VARCHAR,
            INCOMPLETE_RIDES_REASON         VARCHAR,
            BOOKING_VALUE                   VARCHAR,
            RIDE_DISTANCE                   VARCHAR,
            DRIVER_RATINGS                  VARCHAR,
            CUSTOMER_RATING                 VARCHAR,
            PAYMENT_METHOD                  VARCHAR,
            _LOADED_AT                      TIMESTAMP DEFAULT CURRENT_TIMESTAMP()
        )
    """)

    cur.close()
    conn.close()
    print("BRONZE schema and table ready")


def extract_and_load(csv_path: str):
    """Read CSV and load into Snowflake BRONZE layer as-is (no transformation)."""
    print(f"Reading CSV: {csv_path}")
    df = pd.read_csv(csv_path)

    # Normalize column names to match Snowflake table
    df.columns = (
        df.columns
        .str.strip()
        .str.upper()
        .str.replace(" ", "_")
        .str.replace("/", "_")
        .str.replace(r"[^A-Z0-9_]", "", regex=True)
    )

    # Drop _LOADED_AT if somehow present (Snowflake default handles it)
    if "_LOADED_AT" in df.columns:
        df.drop(columns=["_LOADED_AT"], inplace=True)

    print(f"Rows to load: {len(df)}")

    conn = get_snowflake_conn("BRONZE")

    # Truncate before reload (full refresh — safe for practice)
    cur = conn.cursor()
    cur.execute("TRUNCATE TABLE BRONZE.RAW_BOOKINGS")
    cur.close()

    success, nchunks, nrows, _ = write_pandas(
        conn=conn,
        df=df,
        table_name="RAW_BOOKINGS",
        schema="BRONZE",
        database=os.environ["SNOWFLAKE_DATABASE"],
        auto_create_table=False,
        overwrite=False,
    )

    conn.close()

    if success:
        print(f"Loaded {nrows} rows into BRONZE.RAW_BOOKINGS")
    else:
        raise Exception("write_pandas failed")


if __name__ == "__main__":
    setup_bronze_schema()
    extract_and_load("/opt/airflow/data/ola_bookings.csv")