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
