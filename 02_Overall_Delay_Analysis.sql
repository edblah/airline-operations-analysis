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
