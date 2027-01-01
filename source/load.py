import logging 
import os

import psycopg2 as pg
from dotenv import load_dotenv
from psycopg2.extras import execute_values

load_dotenv()

logger = logging.getLogger(__name__)

def get_connection():
    conn = pg.connect(
        host=os.getenv("PG_HOST","localhost"),
        port=os.getenv("PG_PORT","5432"),
        database=os.getenv("PG_DATABASE"),
        user=os.getenv("PG_USER"),
        password=os.getenv("PG_PASSWORD")
    )
    return conn

def load_to_raw(rows, conn)->int:
    #insert csv into raw.rides
    with open("sql/02_insert_raw.sql", "r") as f:
        insert_sql = f.read()
    values = [tuple(row) for row in rows]
    cur = conn.cursor()
    execute_values(cur, insert_sql, values )
    conn.commit()
    cur.close()

    logger.info(f"Inserted {len(rows)} rows into raw.rides")
    return len(values)

def run_sql_file(conn, file_path:str)->None:
    #read sql file and execute it
    logger.info(f"Executing SQL file: {file_path}")
    with open(file_path, "r") as f:
        sql = f.read()
    cur = conn.cursor()
    cur.execute(sql)
    conn.commit()
    cur.close()
    logger.info(f"Finished executing SQL file: {file_path}")