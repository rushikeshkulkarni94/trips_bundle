CREATE OR REFRESH MATERIALIZED VIEW bronze_trips AS
SELECT * FROM samples.nyctaxi.trips;

CREATE OR REFRESH MATERIALIZED VIEW silver_trips (
  CONSTRAINT valid_fare EXPECT (fare_amount > 0) ON VIOLATION DROP ROW
) AS
SELECT tpep_pickup_datetime, pickup_zip, trip_distance, fare_amount
FROM bronze_trips;

CREATE OR REFRESH MATERIALIZED VIEW gold_daily_trips AS
SELECT date(tpep_pickup_datetime) AS trip_date,
       count(*) AS trips,
       round(sum(fare_amount), 2) AS total_fare
FROM silver_trips
GROUP BY date(tpep_pickup_datetime);
