---clean,validate

CREATE TABLE IF NOT EXISTS staging.rides(
	ride_id INTEGER PRIMARY KEY,
	driver_name VARCHAR(50) NOT NULL,
	pickup_city VARCHAR(50) NOT NULL,
	dropoff_city VARCHAR(50) NOT NULL,
	fare_amount NUMERIC NOT NULL,
	rating NUMERIC,
	ride_status TEXT NOT NULL,
	requested_at TIMESTAMP NOT NULL,
	ride_date DATE NOT NULL
);


