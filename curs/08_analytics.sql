-- ============================================
-- Файл: 08_analytics.sql - Аналитические запросы с EXPLAIN ANALYZE
-- Демонстрация оптимизации запросов
-- ============================================

-- ============================================
-- ЗАПРОС 1: Топ-10 самых популярных направлений
-- Использует индексы: idx_tickets_flight, idx_flights_departure_airport, idx_flights_arrival_airport
-- ============================================
EXPLAIN ANALYZE
SELECT 
    dep.city AS departure_city,
    arr.city AS arrival_city,
    COUNT(t.ticket_id) AS tickets_sold,
    SUM(t.price) AS total_revenue,
    ROUND(AVG(t.price), 2) AS avg_ticket_price
FROM tickets t
JOIN flights f ON t.flight_id = f.flight_id
JOIN airports dep ON f.departure_airport_id = dep.airport_id
JOIN airports arr ON f.arrival_airport_id = arr.airport_id
WHERE t.created_at >= CURRENT_DATE - INTERVAL '30 days'
GROUP BY dep.city, arr.city
ORDER BY tickets_sold DESC
LIMIT 10;

-- ============================================
-- ЗАПРОС 2: Средняя заполняемость рейсов по месяцам
-- Использует индекс: idx_flights_scheduled_departure
-- ============================================
EXPLAIN ANALYZE
SELECT 
    DATE_TRUNC('month', f.scheduled_departure) AS month,
    COUNT(f.flight_id) AS total_flights,
    ROUND(AVG(ac.total_seats - f.available_economy - f.available_business), 1) AS avg_passengers,
    ROUND(AVG((ac.total_seats - f.available_economy - f.available_business)::DECIMAL / ac.total_seats * 100), 2) AS avg_occupancy_percent
FROM flights f
JOIN aircrafts ac ON f.aircraft_id = ac.aircraft_id
WHERE f.status IN ('arrived', 'departed', 'scheduled')
GROUP BY DATE_TRUNC('month', f.scheduled_departure)
ORDER BY month DESC;

-- ============================================
-- ЗАПРОС 3: Выручка по классам обслуживания
-- Использует индекс на tickets
-- ============================================
EXPLAIN ANALYZE
SELECT 
    t.class,
    COUNT(t.ticket_id) AS tickets_count,
    SUM(t.price) AS total_revenue,
    ROUND(AVG(t.price), 2) AS avg_price,
    ROUND(COUNT(t.ticket_id)::DECIMAL / (SELECT COUNT(*) FROM tickets) * 100, 2) AS percentage
FROM tickets t
JOIN bookings b ON t.booking_id = b.booking_id
WHERE b.status != 'cancelled'
GROUP BY t.class
ORDER BY total_revenue DESC;

-- ============================================
-- ЗАПРОС 4: Топ-10 пассажиров по сумме покупок
-- Использует индексы: idx_bookings_passenger, idx_tickets_booking
-- ============================================
EXPLAIN ANALYZE
SELECT 
    p.passenger_id,
    p.first_name || ' ' || p.last_name AS passenger_name,
    p.loyalty_status,
    COUNT(DISTINCT b.booking_id) AS bookings_count,
    COUNT(t.ticket_id) AS tickets_count,
    SUM(t.price) AS total_spent,
    p.bonus_miles
FROM passengers p
JOIN bookings b ON p.passenger_id = b.passenger_id
JOIN tickets t ON b.booking_id = t.booking_id
WHERE b.status != 'cancelled'
GROUP BY p.passenger_id, p.first_name, p.last_name, p.loyalty_status, p.bonus_miles
ORDER BY total_spent DESC
LIMIT 10;

-- ============================================
-- ЗАПРОС 5: Анализ задержек рейсов по аэропортам
-- Использует индексы: idx_flights_status, idx_flights_departure_airport
-- ============================================
EXPLAIN ANALYZE
SELECT 
    a.airport_code,
    a.city AS departure_city,
    COUNT(*) AS total_flights,
    COUNT(*) FILTER (WHERE f.status = 'delayed') AS delayed_flights,
    ROUND(COUNT(*) FILTER (WHERE f.status = 'delayed')::DECIMAL / NULLIF(COUNT(*), 0) * 100, 2) AS delay_percentage,
    ROUND(AVG(EXTRACT(EPOCH FROM (f.actual_departure - f.scheduled_departure))/60) 
        FILTER (WHERE f.actual_departure IS NOT NULL AND f.actual_departure > f.scheduled_departure), 1) AS avg_delay_minutes
FROM flights f
JOIN airports a ON f.departure_airport_id = a.airport_id
WHERE f.scheduled_departure >= CURRENT_DATE - INTERVAL '90 days'
GROUP BY a.airport_id, a.airport_code, a.city
HAVING COUNT(*) >= 5
ORDER BY delay_percentage DESC NULLS LAST;

-- ============================================
-- ЗАПРОС 6: Использование самолётов (часы налёта)
-- Использует индекс: idx_flights_aircraft
-- ============================================
EXPLAIN ANALYZE
SELECT 
    ac.registration_number,
    ac.model,
    ac.manufacturer,
    COUNT(f.flight_id) AS total_flights,
    ROUND(SUM(EXTRACT(EPOCH FROM (f.scheduled_arrival - f.scheduled_departure))/3600), 1) AS total_flight_hours,
    ROUND(AVG(EXTRACT(EPOCH FROM (f.scheduled_arrival - f.scheduled_departure))/3600), 2) AS avg_flight_hours
FROM aircrafts ac
LEFT JOIN flights f ON ac.aircraft_id = f.aircraft_id
WHERE ac.status = 'active'
GROUP BY ac.aircraft_id, ac.registration_number, ac.model, ac.manufacturer
ORDER BY total_flight_hours DESC NULLS LAST;

-- ============================================
-- ЗАПРОС 7: Динамика бронирований по дням недели
-- Использует индекс: idx_bookings_date
-- ============================================
EXPLAIN ANALYZE
SELECT 
    TO_CHAR(b.booking_date, 'Day') AS day_of_week,
    EXTRACT(DOW FROM b.booking_date) AS day_number,
    COUNT(b.booking_id) AS bookings_count,
    SUM(b.total_amount) AS total_revenue,
    ROUND(AVG(b.total_amount), 2) AS avg_booking_amount
FROM bookings b
WHERE b.status != 'cancelled'
  AND b.booking_date >= CURRENT_DATE - INTERVAL '90 days'
GROUP BY TO_CHAR(b.booking_date, 'Day'), EXTRACT(DOW FROM b.booking_date)
ORDER BY day_number;

-- ============================================
-- ЗАПРОС 8: Выручка от дополнительных услуг
-- Использует индексы на ticket_services
-- ============================================
EXPLAIN ANALYZE
SELECT 
    s.category,
    s.service_name,
    COUNT(ts.ticket_service_id) AS times_purchased,
    SUM(ts.quantity) AS total_quantity,
    SUM(ts.price * ts.quantity) AS total_revenue,
    ROUND(AVG(ts.price), 2) AS avg_price
FROM ticket_services ts
JOIN services s ON ts.service_id = s.service_id
GROUP BY s.category, s.service_name
ORDER BY total_revenue DESC;

-- ============================================
-- ЗАПРОС 9: Сравнение производительности с индексом и без
-- ============================================

-- Запрос БЕЗ использования индекса (Seq Scan)
EXPLAIN ANALYZE
SELECT * FROM flights 
WHERE EXTRACT(MONTH FROM scheduled_departure) = 1;

-- Запрос С использованием индекса (Index Scan)
EXPLAIN ANALYZE
SELECT * FROM flights 
WHERE scheduled_departure >= '2025-01-01' AND scheduled_departure < '2025-02-01';

-- ============================================
-- ЗАПРОС 10: Сложный аналитический запрос с подзапросами
-- ============================================
EXPLAIN ANALYZE
WITH monthly_stats AS (
    SELECT 
        DATE_TRUNC('month', f.scheduled_departure) AS month,
        COUNT(DISTINCT f.flight_id) AS flights,
        COUNT(t.ticket_id) AS tickets,
        SUM(t.price) AS revenue
    FROM flights f
    LEFT JOIN tickets t ON f.flight_id = t.flight_id
    WHERE f.scheduled_departure >= CURRENT_DATE - INTERVAL '6 months'
    GROUP BY DATE_TRUNC('month', f.scheduled_departure)
),
services_stats AS (
    SELECT 
        DATE_TRUNC('month', ts.created_at) AS month,
        SUM(ts.price * ts.quantity) AS services_revenue
    FROM ticket_services ts
    WHERE ts.created_at >= CURRENT_DATE - INTERVAL '6 months'
    GROUP BY DATE_TRUNC('month', ts.created_at)
)
SELECT 
    ms.month,
    ms.flights,
    ms.tickets,
    ms.revenue AS ticket_revenue,
    COALESCE(ss.services_revenue, 0) AS services_revenue,
    ms.revenue + COALESCE(ss.services_revenue, 0) AS total_revenue,
    ROUND(ms.tickets::DECIMAL / NULLIF(ms.flights, 0), 1) AS avg_tickets_per_flight
FROM monthly_stats ms
LEFT JOIN services_stats ss ON ms.month = ss.month
ORDER BY ms.month DESC;
