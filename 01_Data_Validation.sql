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
