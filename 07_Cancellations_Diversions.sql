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
