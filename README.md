# Rides ETL

A small ETL pipeline that loads ride data from a CSV file into PostgreSQL, cleans it, and builds a star schema for analysis. It is written in Python and plain SQL.

```
CSV file  ->  raw.rides  ->  staging.rides  ->  warehouse (facts and dimensions)
```

## Requirements

- Python 3.12
- PostgreSQL (tested on version 18)

## Setup

Run these commands from the project folder. They are for Windows PowerShell.

1. Create a virtual environment and install the packages:

   ```powershell
   python -m venv .venv
   .venv\Scripts\python.exe -m pip install -r requirements.txt
   ```

2. Create the database in `psql` or pgAdmin:

   ```sql
   CREATE DATABASE elt_demo;
   ```

3. Copy the example settings file, then put your own values in `.env`:

   ```powershell
   Copy-Item .env.example .env
   ```

   | Variable | Meaning | Example |
   |---|---|---|
   | `PG_HOST` | Database server | `localhost` |
   | `PG_PORT` | Database port | `5432` |
   | `PG_DATABASE` | Database name | `elt_demo` |
   | `PG_USER` | Database user | `postgres` |
   | `PG_PASSWORD` | Password for that user | |

   Git ignores `.env`, so your password is not committed.

## Run the pipeline

```powershell
.venv\Scripts\python.exe -m source.main
```

Run it from the project folder with `-m`, because the SQL and CSV paths are relative to that folder. The pipeline creates the schemas and tables it needs. A successful run logs `pipeline completed successfully.`

To check the result:

```sql
SELECT ride_status, COUNT(*)
FROM warehouse.fact_rides
GROUP BY ride_status;
```

On a new database, the included data gives 61 completed, 19 cancelled and 20 pending rides.

## How it works

| Step | File | What it does |
|---|---|---|
| Extract | `source/extract.py` | Reads the CSV and turns empty cells into `NULL` |
| Create schemas | `sql/00_schema.sql` | Creates `raw`, `staging` and `warehouse` |
| Load raw | `sql/01_create_raw_table.sql`, `sql/02_insert_raw.sql` | Recreates `raw.rides` and inserts every CSV row |
| Clean | `sql/04_creating_staging_table.sql`, `sql/05_raw_to_staging.sql` | Empties and refills `staging.rides` |
| Build warehouse | `sql/06_create_warehouse_table.sql`, `sql/07_staging_to_wharehouse.sql` | Adds new drivers, cities and dates, then inserts or updates rides |

`source/main.py` runs these steps in order. `sql/03_profiling_raw.sql` is a query for looking at the raw data by hand and is not part of the pipeline.

### Cleaning rules

- Keeps one row per `ride_id`, using the latest `requested_at`.
- Trims text, capitalises city names and lower-cases the ride status.
- Replaces a blank driver name with `Unknown`.
- Leaves out rows with no ride ID or request time, a missing or negative fare, a rating outside 1 to 5, or a status other than `completed`, `cancelled` or `pending`.

### Warehouse tables

| Table | Contents |
|---|---|
| `warehouse.fact_rides` | One row per ride: fare, rating, status, request time and keys to the dimensions |
| `warehouse.dim_driver` | Drivers |
| `warehouse.dim_city` | Cities, used for both pickup and dropoff |
| `warehouse.dim_date` | Ride dates with day, month, year and weekday |

`fact_rides` includes cancelled and pending rides. Filter on `ride_status = 'completed'` when you calculate revenue.

## Input data

The pipeline reads `data/raw/ridesss.csv`, which must have these columns in this order:

```
ride_id,driver_name,pickup_city,dropoff_city,fare_amount,rating,ride_status,requested_at
```

To load a different file, pass its path to `run_pipeline()`:

```powershell
.venv\Scripts\python.exe -c "from source.main import run_pipeline; run_pipeline('data/raw/my_rides.csv')"
```

`data/raw/rides.csv` is a separate retail sales dataset and does not work with this pipeline.

## Running it again

You can rerun the pipeline safely with an updated CSV. Existing rides are updated and new ones are added.

## Known limitations

- `raw.rides` is dropped before the new rows load, so an empty or invalid CSV leaves it empty.
- A single value of the wrong type, such as text in `fare_amount`, stops the load.
- A blank pickup or dropoff city stops the load at the staging step.
- Rides removed from the CSV stay in `warehouse.fact_rides`.
