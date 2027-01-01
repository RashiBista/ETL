INSERT INTO raw.rides(
	ride_id,
	driver_name,
	pickup_city, 
	dropoff_city,
	fare_amount,
	rating, 
	ride_status,
	requested_at
)
VALUES %s
