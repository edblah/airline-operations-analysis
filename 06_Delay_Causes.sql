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
