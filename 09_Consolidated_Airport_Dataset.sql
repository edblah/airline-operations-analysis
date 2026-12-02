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
