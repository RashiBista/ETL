import logging
import sys
import os
from datetime import datetime

from source.extract import read_csv
from source.load import get_connection, load_to_raw, run_sql_file


logger = logging.getLogger(__name__)

def run_pipeline(source_file:str="data/raw/ridesss.csv" ) ->None:
    logger.info("="*55)
    logger.info(f"Starting ETL pipeline at {datetime.now().strftime('%Y-%m-%d %H:%M:%S')}")

    conn = get_connection()
    try:
        # step1: Extract
        rows = read_csv(source_file)
        logger.info(f"Extracted {len(rows)} rows from {source_file}")


        run_sql_file(conn, "sql/00_schema.sql")
        run_sql_file(conn, "sql/01_create_raw_table.sql")
        load_to_raw(rows, conn)


        run_sql_file(conn, "sql/04_creating_staging_table.sql")
        run_sql_file(conn, "sql/05_raw_to_staging.sql")


        run_sql_file(conn, "sql/06_create_warehouse_table.sql")
        run_sql_file(conn, "sql/07_staging_to_wharehouse.sql")

        logger.info("pipeline completed successfully.")
    except Exception as e:
        conn.rollback()
        logger.error(f"Error occurred while running pipeline: {e}")
        raise
    finally:
        conn.close()
        logger.info(f"Database connection closed.")
        logger.info("="*55)


if __name__ == "__main__":
    logging.basicConfig(level=logging.INFO, format="%(asctime)s %(levelname)s %(name)s: %(message)s")
    run_pipeline()
