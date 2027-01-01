--STEP:1 POPULATING DIM_DRIVER
INSERT INTO warehouse.dim_driver (driver_name)
SELECT DISTINCT driver_name
FROM staging.rides
ON CONFLICT (driver_name) DO NOTHING;

---SETP:2 POPULATING DIM_CITY

INSERT INTO warehouse.dim_city (city_name)
SELECT DISTINCT pickup_city FROM staging.rides
UNION
SELECT DISTINCT dropoff_city FROM staging.rides
ON CONFLICT(city_name) DO NOTHING;

---STEP 3: POPULATING DIM_DATE
INSERT INTO warehouse.dim_date(date_key, day, month, year, weekday)
SELECT DISTINCT
	ride_date,
	EXTRACT(DAY FROM ride_date)::INTEGER,
	EXTRACT(MONTH FROM ride_date)::INTEGER,
	EXTRACT(YEAR FROM ride_date)::INTEGER,
	TO_CHAR(ride_date, 'FMDay')
FROM staging.rides
ON CONFLICT(date_key) DO NOTHING;

--STEP 4 POPULATING FACT_RIDES
---JOIN

INSERT INTO warehouse.fact_rides(
	ride_id,
	driver_key,
	pickup_city_key,
	dropoff_city_key,
	date_key,
	fare_amount,
	rating,
	ride_status,
	requested_at
)
SELECT 
	r.ride_id,
	d.driver_key,
	pc.city_key,
	dc.city_key,
	r.ride_date,
	r.fare_amount,
	r.rating,
	r.ride_status,
	r.requested_at
FROM staging.rides r
JOIN warehouse.dim_driver d ON r.driver_name = d.driver_name
JOIN warehouse.dim_city pc ON r.pickup_city = pc.city_name
JOIN warehouse.dim_city dc ON r.dropoff_city = dc.city_name
ON CONFLICT(ride_id) DO UPDATE SET
	driver_key = EXCLUDED.driver_key,
	pickup_city_key = EXCLUDED.pickup_city_key,
	dropoff_city_key = EXCLUDED.dropoff_city_key,
	date_key = EXCLUDED.date_key,
	fare_amount = EXCLUDED.fare_amount,
	rating = EXCLUDED.rating,
	ride_status = EXCLUDED.ride_status,
	requested_at = EXCLUDED.requested_at;
	