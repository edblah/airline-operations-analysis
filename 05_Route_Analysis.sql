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
