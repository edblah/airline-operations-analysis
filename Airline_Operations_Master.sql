-- MASTER SCRIPT: Airline Operations & Delay Analysis
-- Contains the categorized SQL queries in execution order.
-- Run individual sections as needed; some queries scan the full flights table.

-- Airline Operations & Delay Analysis
-- 01 - Data Validation

-- 1. Total flight records
SELECT COUNT(*) AS total_flights
FROM flights;

-- 2. Inspect the structure and sample records
SELECT *
FROM flights
LIMIT 10;

-- 3. Check missing departure and arrival delay values
SELECT
    COUNT(*) AS total_flights,
    COUNT(departure_delay) AS recorded_departure_delays,
    COUNT(*) FILTER (WHERE departure_delay IS NULL) AS missing_departure_delays,
    COUNT(arrival_delay) AS recorded_arrival_delays,
    COUNT(*) FILTER (WHERE arrival_delay IS NULL) AS missing_arrival_delays
FROM flights;

-- 4. Quantify missing delay data as percentages
SELECT
    COUNT(*) AS total_flights,
    ROUND(
        100.0 * COUNT(*) FILTER (WHERE departure_delay IS NULL) / COUNT(*),
        2
    ) AS missing_departure_pct,
    ROUND(
        100.0 * COUNT(*) FILTER (WHERE arrival_delay IS NULL) / COUNT(*),
        2
    ) AS missing_arrival_pct
FROM flights;

-- 5. Count cancellations and diversions
SELECT
    COUNT(*) AS total_flights,
    SUM(cancelled) AS cancelled_flights,
    SUM(diverted) AS diverted_flights
FROM flights;

-- 6. Check consistency of cancellation and diversion flags
SELECT
    cancelled,
    diverted,
    COUNT(*) AS flight_count
FROM flights
GROUP BY cancelled, diverted
ORDER BY cancelled, diverted;

-- Airline Operations & Delay Analysis
-- 02 - Overall Flight Delay Analysis

-- 1. Overall flight delay performance
SELECT
    COUNT(*) AS total_flights,
    COUNT(departure_delay) FILTER (WHERE cancelled = 0) AS flights_with_departure_data,
    ROUND(AVG(departure_delay) FILTER (WHERE cancelled = 0), 2) AS avg_departure_delay,
    COUNT(arrival_delay) FILTER (WHERE cancelled = 0) AS flights_with_arrival_data,
    ROUND(AVG(arrival_delay) FILTER (WHERE cancelled = 0), 2) AS avg_arrival_delay
FROM flights;

-- 2. Distribution of departure delays
SELECT
    COUNT(*) AS total_flights,
    COUNT(*) FILTER (WHERE departure_delay <= 0) AS on_time_or_early_departures,
    COUNT(*) FILTER (WHERE departure_delay > 0) AS delayed_departures,
    ROUND(
        100.0 * COUNT(*) FILTER (WHERE departure_delay <= 0) / COUNT(departure_delay),
        2
    ) AS on_time_or_early_pct,
    ROUND(
        100.0 * COUNT(*) FILTER (WHERE departure_delay > 0) / COUNT(departure_delay),
        2
    ) AS delayed_departure_pct
FROM flights
WHERE cancelled = 0;

-- 3. Departure delay severity: 15 minutes or more
SELECT
    COUNT(*) AS total_flights,
    COUNT(*) FILTER (WHERE departure_delay >= 15) AS delays_15_minutes_or_more,
    COUNT(*) FILTER (WHERE departure_delay < 15) AS delays_under_15_minutes,
    ROUND(
        100.0 * COUNT(*) FILTER (WHERE departure_delay >= 15) / COUNT(departure_delay),
        2
    ) AS delay_15_minutes_or_more_pct
FROM flights
WHERE cancelled = 0;

-- 4. Compare departure and arrival delay frequency
SELECT
    COUNT(*) AS total_flights,
    COUNT(*) FILTER (WHERE departure_delay >= 15) AS delayed_departures_15_plus,
    COUNT(*) FILTER (WHERE arrival_delay >= 15) AS delayed_arrivals_15_plus,
    ROUND(
        100.0 * COUNT(*) FILTER (WHERE departure_delay >= 15) / COUNT(departure_delay),
        2
    ) AS departure_delay_pct,
    ROUND(
        100.0 * COUNT(*) FILTER (WHERE arrival_delay >= 15) / COUNT(arrival_delay),
        2
    ) AS arrival_delay_pct
FROM flights
WHERE cancelled = 0;

-- Airline Operations & Delay Analysis
-- 03 - Airline Performance

-- 1. Departure delay performance by airline
SELECT
    f.airline,
    a.airline_name,
    COUNT(*) AS total_flights,
    ROUND(AVG(f.departure_delay), 2) AS avg_departure_delay,
    COUNT(*) FILTER (
        WHERE f.departure_delay >= 15
    ) AS delayed_15_minutes_or_more,
    ROUND(
        100.0 * COUNT(*) FILTER (
            WHERE f.departure_delay >= 15
        ) / COUNT(f.departure_delay),
        2
    ) AS delay_15_minutes_or_more_pct
FROM flights f
JOIN airlines a
    ON f.airline = a.airline
WHERE f.cancelled = 0
GROUP BY f.airline, a.airline_name
ORDER BY avg_departure_delay DESC;

-- 2. Arrival delay performance by airline
SELECT
    f.airline,
    a.airline_name,
    COUNT(*) AS total_flights,
    ROUND(AVG(f.arrival_delay), 2) AS avg_arrival_delay,
    COUNT(*) FILTER (
        WHERE f.arrival_delay >= 15
    ) AS delayed_15_minutes_or_more,
    ROUND(
        100.0 * COUNT(*) FILTER (
            WHERE f.arrival_delay >= 15
        ) / COUNT(f.arrival_delay),
        2
    ) AS delay_15_minutes_or_more_pct
FROM flights f
JOIN airlines a
    ON f.airline = a.airline
WHERE f.cancelled = 0
GROUP BY f.airline, a.airline_name
ORDER BY avg_arrival_delay DESC;

-- Airline Operations & Delay Analysis
-- 04 - Airport Performance

-- 1. Airports ranked by average departure delay (top 40)
SELECT
    f.origin_airport,
    a.airport_name,
    a.city,
    a.state,
    COUNT(*) AS total_flights,
    ROUND(AVG(f.departure_delay), 2) AS avg_departure_delay,
    COUNT(*) FILTER (
        WHERE f.departure_delay >= 15
    ) AS delayed_15_minutes_or_more,
    ROUND(
        100.0 * COUNT(*) FILTER (
            WHERE f.departure_delay >= 15
        ) / COUNT(f.departure_delay),
        2
    ) AS delay_15_minutes_or_more_pct
FROM flights f
JOIN airports a
    ON f.origin_airport = a.airport
WHERE f.cancelled = 0
GROUP BY f.origin_airport, a.airport_name, a.city, a.state
ORDER BY avg_departure_delay DESC
LIMIT 40;

-- 2. Airport performance by flight volume (minimum 5,000 records)
SELECT
    f.origin_airport,
    a.airport_name,
    a.city,
    a.state,
    a.latitude,
    a.longitude,
    COUNT(*) AS total_flights,
    ROUND(AVG(f.departure_delay), 2) AS avg_departure_delay,
    COUNT(*) FILTER (
        WHERE f.departure_delay >= 15
    ) AS delayed_15_minutes_or_more,
    ROUND(
        100.0 * COUNT(*) FILTER (
            WHERE f.departure_delay >= 15
        ) / COUNT(f.departure_delay),
        2
    ) AS delay_15_minutes_or_more_pct
FROM flights f
JOIN airports a
    ON f.origin_airport = a.airport
WHERE f.cancelled = 0
GROUP BY
    f.origin_airport, a.airport_name, a.city, a.state,
    a.latitude, a.longitude
HAVING COUNT(*) >= 5000
ORDER BY avg_departure_delay DESC
LIMIT 40;

-- 3. Airports handling the most flights (top 40)
SELECT
    f.origin_airport,
    a.airport_name,
    a.city,
    a.state,
    a.latitude,
    a.longitude,
    COUNT(*) AS total_flights,
    ROUND(AVG(f.departure_delay), 2) AS avg_departure_delay,
    ROUND(
        100.0 * COUNT(*) FILTER (
            WHERE f.departure_delay >= 15
        ) / COUNT(f.departure_delay),
        2
    ) AS delay_15_minutes_or_more_pct
FROM flights f
JOIN airports a
    ON f.origin_airport = a.airport
WHERE f.cancelled = 0
GROUP BY
    f.origin_airport, a.airport_name, a.city, a.state,
    a.latitude, a.longitude
ORDER BY total_flights DESC
LIMIT 40;

-- 4. Highest departure delay rates among busy airports (minimum 50,000 records)
SELECT
    f.origin_airport,
    a.airport_name,
    a.city,
    a.state,
    COUNT(*) AS total_flights,
    ROUND(AVG(f.departure_delay), 2) AS avg_departure_delay,
    COUNT(*) FILTER (
        WHERE f.departure_delay >= 15
    ) AS delayed_15_minutes_or_more,
    ROUND(
        100.0 * COUNT(*) FILTER (
            WHERE f.departure_delay >= 15
        ) / COUNT(f.departure_delay),
        2
    ) AS delay_15_minutes_or_more_pct
FROM flights f
JOIN airports a
    ON f.origin_airport = a.airport
WHERE f.cancelled = 0
GROUP BY f.origin_airport, a.airport_name, a.city, a.state
HAVING COUNT(*) >= 50000
ORDER BY delay_15_minutes_or_more_pct DESC;

-- 5. Diversion rates by airport (minimum 50,000 flight records)
SELECT
    f.origin_airport,
    a.airport_name,
    a.city,
    a.state,
    a.latitude,
    a.longitude,
    COUNT(*) AS total_flights,
    COUNT(*) FILTER (WHERE f.diverted = 1) AS diverted_flights,
    ROUND(
        100.0 * COUNT(*) FILTER (WHERE f.diverted = 1) / COUNT(*),
        2
    ) AS diversion_rate_pct
FROM flights f
JOIN airports a
    ON f.origin_airport = a.airport
GROUP BY
    f.origin_airport, a.airport_name, a.city, a.state,
    a.latitude, a.longitude
HAVING COUNT(*) >= 50000
ORDER BY diversion_rate_pct DESC
LIMIT 40;

-- Airline Operations & Delay Analysis
-- 05 - Route Performance Analysis

SELECT
    f.origin_airport,
    origin.airport_name AS origin_name,
    origin.city AS origin_city,
    origin.state AS origin_state,
    f.destination_airport,
    destination.airport_name AS destination_name,
    destination.city AS destination_city,
    destination.state AS destination_state,
    COUNT(*) AS total_flights,
    ROUND(AVG(f.departure_delay), 2) AS avg_departure_delay,
    ROUND(AVG(f.arrival_delay), 2) AS avg_arrival_delay,
    COUNT(*) FILTER (
        WHERE f.departure_delay >= 15
    ) AS delayed_15_minutes_or_more,
    ROUND(
        100.0 * COUNT(*) FILTER (
            WHERE f.departure_delay >= 15
        ) / COUNT(f.departure_delay),
        2
    ) AS delay_15_minutes_or_more_pct
FROM flights f
JOIN airports origin
    ON f.origin_airport = origin.airport
JOIN airports destination
    ON f.destination_airport = destination.airport
WHERE f.cancelled = 0
GROUP BY
    f.origin_airport, origin.airport_name, origin.city, origin.state,
    f.destination_airport, destination.airport_name,
    destination.city, destination.state
HAVING COUNT(*) >= 1000
ORDER BY avg_departure_delay DESC
LIMIT 40;

-- Airline Operations & Delay Analysis
-- 06 - Delay Causes

SELECT
    COUNT(*) AS total_flights,
    ROUND(AVG(air_system_delay), 2) AS avg_air_system_delay,
    ROUND(AVG(security_delay), 2) AS avg_security_delay,
    ROUND(AVG(airline_delay), 2) AS avg_airline_delay,
    ROUND(AVG(late_aircraft_delay), 2) AS avg_late_aircraft_delay,
    ROUND(AVG(weather_delay), 2) AS avg_weather_delay
FROM flights
WHERE cancelled = 0;

-- Airline Operations & Delay Analysis
-- 07 - Cancellations and Diversions

-- 1. Cancellation reasons and their share of all cancellations
SELECT
    cancellation_reason,
    COUNT(*) AS cancelled_flights,
    ROUND(
        100.0 * COUNT(*) / SUM(COUNT(*)) OVER (),
        2
    ) AS cancellation_reason_pct
FROM flights
WHERE cancelled = 1
GROUP BY cancellation_reason
ORDER BY cancelled_flights DESC;

-- 2. Overall diversion overview
SELECT
    COUNT(*) AS total_flights,
    COUNT(*) FILTER (WHERE diverted = 1) AS diverted_flights,
    ROUND(
        100.0 * COUNT(*) FILTER (WHERE diverted = 1) / COUNT(*),
        2
    ) AS diversion_rate_pct,
    COUNT(*) FILTER (WHERE diverted = 0) AS non_diverted_flights
FROM flights;

-- 3. Airports with the most diverted flights (top 40)
SELECT
    f.origin_airport,
    a.airport_name,
    a.city,
    a.state,
    a.latitude,
    a.longitude,
    COUNT(*) AS diverted_flights
FROM flights f
JOIN airports a
    ON f.origin_airport = a.airport
WHERE f.diverted = 1
GROUP BY
    f.origin_airport, a.airport_name, a.city, a.state,
    a.latitude, a.longitude
ORDER BY diverted_flights DESC
LIMIT 40;

-- Airline Operations & Delay Analysis
-- 08 - Temporal Analysis

-- 1. Average departure delays by month
SELECT
    month,
    COUNT(*) AS total_flights,
    ROUND(AVG(departure_delay), 2) AS avg_departure_delay,
    COUNT(*) FILTER (
        WHERE departure_delay >= 15
    ) AS delayed_15_minutes_or_more,
    ROUND(
        100.0 * COUNT(*) FILTER (
            WHERE departure_delay >= 15
        ) / COUNT(departure_delay),
        2
    ) AS delay_15_minutes_or_more_pct
FROM flights
WHERE cancelled = 0
GROUP BY month
ORDER BY month;

-- 2. Departure delays by day of the week
SELECT
    day_of_week,
    COUNT(*) AS total_flights,
    ROUND(AVG(departure_delay), 2) AS avg_departure_delay,
    COUNT(*) FILTER (
        WHERE departure_delay >= 15
    ) AS delayed_15_minutes_or_more,
    ROUND(
        100.0 * COUNT(*) FILTER (
            WHERE departure_delay >= 15
        ) / COUNT(departure_delay),
        2
    ) AS delay_15_minutes_or_more_pct
FROM flights
WHERE cancelled = 0
GROUP BY day_of_week
ORDER BY day_of_week;

-- 3. Monthly and weekly delay patterns
WITH flight_performance AS (
    SELECT
        month,
        day_of_week,
        departure_delay,
        CASE
            WHEN departure_delay >= 15 THEN 1
            ELSE 0
        END AS delayed_15_plus
    FROM flights
    WHERE cancelled = 0
      AND departure_delay IS NOT NULL
)
SELECT
    month,
    day_of_week,
    COUNT(*) AS total_flights,
    ROUND(AVG(departure_delay), 2) AS avg_departure_delay,
    SUM(delayed_15_plus) AS delayed_15_minutes_or_more,
    ROUND(
        100.0 * SUM(delayed_15_plus) / COUNT(*),
        2
    ) AS delay_15_plus_pct
FROM flight_performance
GROUP BY month, day_of_week
ORDER BY month, day_of_week;

-- Airline Operations & Delay Analysis
-- 09 - Consolidated Airport Performance Dataset
-- One row per origin airport with at least 5,000 flight records.
-- Counts and rates for cancellations/diversions use all flight records.
-- Delay averages and the 15+ delay rate use available delay values.

SELECT
    f.origin_airport,
    a.airport_name,
    a.city,
    a.state,
    a.latitude,
    a.longitude,
    COUNT(*) AS total_flights,
    ROUND(AVG(f.departure_delay), 2) AS avg_departure_delay,
    ROUND(AVG(f.arrival_delay), 2) AS avg_arrival_delay,
    COUNT(*) FILTER (
        WHERE f.departure_delay >= 15
    ) AS delayed_15_minutes_or_more,
    ROUND(
        100.0 * COUNT(*) FILTER (
            WHERE f.departure_delay >= 15
        ) / COUNT(f.departure_delay),
        2
    ) AS delay_15_plus_pct,
    COUNT(*) FILTER (
        WHERE f.cancelled = 1
    ) AS cancelled_flights,
    ROUND(
        100.0 * COUNT(*) FILTER (
            WHERE f.cancelled = 1
        ) / COUNT(*),
        2
    ) AS cancellation_rate_pct,
    COUNT(*) FILTER (
        WHERE f.diverted = 1
    ) AS diverted_flights,
    ROUND(
        100.0 * COUNT(*) FILTER (
            WHERE f.diverted = 1
        ) / COUNT(*),
        2
    ) AS diversion_rate_pct
FROM flights f
JOIN airports a
    ON f.origin_airport = a.airport
GROUP BY
    f.origin_airport,
    a.airport_name,
    a.city,
    a.state,
    a.latitude,
    a.longitude
HAVING COUNT(*) >= 5000
ORDER BY total_flights DESC;
