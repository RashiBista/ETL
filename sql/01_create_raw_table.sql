DROP TABLE IF EXISTS raw.rides;
---full load-----
CREATE TABLE raw.rides(
	ride_id INTEGER,
	driver_name VaRCHAR(50),
	pickup_city VARCHAR(50),
	dropoff_city VARCHAR(50),
	fare_amount NUMERIC,
	rating NUMERIC,
	ride_status TEXT,
	requested_at TIMESTAMP
);

