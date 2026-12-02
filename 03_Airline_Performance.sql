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
