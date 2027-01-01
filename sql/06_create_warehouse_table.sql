CREATE TABLE IF NOT EXISTS warehouse.dim_driver(
	driver_key INTEGER GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
	driver_name VARCHAR(100) UNIQUE NOT NULL
);

--- DIM CITY
CREATE TABLE IF NOT EXISTS warehouse.dim_city(
	city_key INTEGER GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
	city_name VARCHAR(100) UNIQUE NOT NULL
);

---DIM DATE
CREATE TABLE IF NOT EXISTS warehouse.dim_date(
	date_key DATE PRIMARY KEY,
	day INTEGER,
	month INTEGER,
	year INTEGER,
	weekday VARCHAR(10)
);

--fact_rides
--fk reference the dimension tbl

CREATE TABLE IF NOT EXISTS warehouse.fact_rides(
	ride_id INTEGER PRIMARY KEY,
	driver_key INTEGER REFERENCES warehouse.dim_driver(driver_key),
	pickup_city_key INTEGER REFERENCES warehouse.dim_city(city_key),
	dropoff_city_key INTEGER REFERENCES warehouse.dim_city(city_key),
	date_key DATE REFERENCES warehouse.dim_date(date_key),
	fare_amount NUMERIC(10,2),
	rating NUMERIC(3,2),
	ride_status VARCHAR(10),
	requested_at TIMESTAMP
)