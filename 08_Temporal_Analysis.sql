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
