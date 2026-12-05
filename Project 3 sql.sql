create database ridehailing_db;
use ridehailing_db;
CREATE TABLE trips (
    trip_id VARCHAR(20),
    driver_id VARCHAR(20),
    rider_id VARCHAR(20),
    pickup_zone VARCHAR(50),
    dropoff_zone VARCHAR(50),
    trip_date DATE,
    trip_hour INT,
    trip_day_of_week VARCHAR(20),
    car_type VARCHAR(20),
    distance_km DECIMAL(10,2),
    duration_minutes INT,
    fare_ngn DECIMAL(10,2),
    surge_multiplier DECIMAL(4,2),
    payment_method VARCHAR(20),
    driver_rating DECIMAL(3,1),
    trip_status VARCHAR(20),
    cancellation_reason VARCHAR(100)
);
LOAD DATA INFILE 'C:/ProgramData/MySQL/MySQL Server 8.0/Uploads/ridehailing_trips.csv'
INTO TABLE trips
FIELDS TERMINATED BY ','
IGNORE 1 ROWS;
# Total Trips, Total Revenue, Avg Fare Per Car Type
SELECT
    car_type,
    COUNT(*) AS total_trips,
    SUM(fare_ngn) AS total_revenue,
    ROUND(AVG(fare_ngn), 2) AS avg_fare
FROM trips
GROUP BY car_type;
# Cancellation Rate Per Pickup Zone
SELECT
    pickup_zone,
    ROUND(
        100 * SUM(CASE WHEN trip_status = 'Cancelled' THEN 1 ELSE 0 END)
        / COUNT(*),
        2
    ) AS cancellation_rate_pct
FROM trips
GROUP BY pickup_zone
ORDER BY cancellation_rate_pct DESC;
# Busiest Hours
SELECT
    trip_hour,
    COUNT(*) AS trip_count
FROM trips
GROUP BY trip_hour
ORDER BY trip_count DESC;
# Driver Performance Table
SELECT
    driver_id,
    SUM(CASE WHEN trip_status = 'Completed' THEN 1 ELSE 0 END) AS completed_trips,
    ROUND(AVG(driver_rating), 2) AS avg_rating,
    SUM(fare_ngn) AS total_revenue
FROM trips
GROUP BY driver_id
ORDER BY total_revenue DESC;
# Top 10 Drivers by total Revenue This Year
SELECT
    driver_id,
    SUM(fare_ngn) AS total_revenue
FROM trips
WHERE YEAR(trip_date) = YEAR(CURDATE())
GROUP BY driver_id
ORDER BY total_revenue DESC
LIMIT 10;
# Most Popular Pickup - Dropoff Combinations
SELECT
    pickup_zone,
    dropoff_zone,
    COUNT(*) AS trip_count
FROM trips
GROUP BY pickup_zone, dropoff_zone
ORDER BY trip_count DESC
LIMIT 10;
# Surge Pricing Impact
SELECT
    CASE
        WHEN surge_multiplier > 1 THEN 'With Surge'
        ELSE 'No Surge'
    END AS surge_status,
    ROUND(AVG(fare_ngn), 2) AS avg_fare
FROM trips
GROUP BY surge_status;
# Weekly Revenue Trend
SELECT
    YEAR(trip_date) AS year,
    WEEK(trip_date) AS week_no,
    SUM(fare_ngn) AS weekly_revenue
FROM trips
GROUP BY YEAR(trip_date), WEEK(trip_date)
ORDER BY year, week_no;
# Loyal Riders(10+ Completed Trips)
SELECT
    rider_id,
    COUNT(*) AS completed_trips
FROM trips
WHERE trip_status = 'Completed'
GROUP BY rider_id
HAVING COUNT(*) >= 10
ORDER BY completed_trips DESC;
# Rolling 7-Day Average Trip Count
WITH daily_trips AS (
    SELECT
        trip_date,
        COUNT(*) AS trip_count
    FROM trips
    GROUP BY trip_date
)
SELECT
    trip_date,
    trip_count,
    ROUND(
        AVG(trip_count) OVER (
            ORDER BY trip_date
            ROWS BETWEEN 6 PRECEDING AND CURRENT ROW
        ),
        2
    ) AS rolling_7day_avg
FROM daily_trips
ORDER BY trip_date;
describe trips;