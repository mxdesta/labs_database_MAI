-- ============================================
-- Файл: 03_views.sql - Представления (VIEW)
-- ============================================

-- ============================================
-- VIEW 1: Полное расписание рейсов
-- ============================================
CREATE OR REPLACE VIEW v_flight_schedule AS
SELECT 
    f.flight_id,
    f.flight_number,
    ac.model AS aircraft_model,
    ac.registration_number,
    dep.airport_code AS departure_code,
    dep.airport_name AS departure_airport,
    dep.city AS departure_city,
    arr.airport_code AS arrival_code,
    arr.airport_name AS arrival_airport,
    arr.city AS arrival_city,
    f.scheduled_departure,
    f.scheduled_arrival,
    f.actual_departure,
    f.actual_arrival,
    f.status,
    f.base_price AS economy_price,
    f.business_price,
    f.available_economy,
    f.available_business,
    f.gate,
    ROUND(EXTRACT(EPOCH FROM (f.scheduled_arrival - f.scheduled_departure))/3600, 2) AS flight_duration_hours
FROM flights f
JOIN aircrafts ac ON f.aircraft_id = ac.aircraft_id
JOIN airports dep ON f.departure_airport_id = dep.airport_id
JOIN airports arr ON f.arrival_airport_id = arr.airport_id;

COMMENT ON VIEW v_flight_schedule IS 'Полное расписание рейсов с информацией об аэропортах и самолётах';

-- ============================================
-- VIEW 2: Детали бронирований с пассажирами
-- ============================================
CREATE OR REPLACE VIEW v_booking_details AS
SELECT 
    b.booking_id,
    b.booking_ref,
    p.passenger_id,
    p.first_name || ' ' || p.last_name AS passenger_name,
    p.passport_number,
    p.loyalty_status,
    b.contact_email,
    b.contact_phone,
    b.booking_date,
    b.total_amount,
    b.payment_status,
    b.status AS booking_status,
    COUNT(t.ticket_id) AS tickets_count,
    STRING_AGG(DISTINCT f.flight_number, ', ') AS flight_numbers
FROM bookings b
JOIN passengers p ON b.passenger_id = p.passenger_id
LEFT JOIN tickets t ON b.booking_id = t.booking_id
LEFT JOIN flights f ON t.flight_id = f.flight_id
GROUP BY b.booking_id, b.booking_ref, p.passenger_id, p.first_name, p.last_name, 
         p.passport_number, p.loyalty_status, b.contact_email, b.contact_phone,
         b.booking_date, b.total_amount, b.payment_status, b.status;

COMMENT ON VIEW v_booking_details IS 'Детали бронирований с информацией о пассажирах';

-- ============================================
-- VIEW 3: Статистика заполняемости рейсов
-- ============================================
CREATE OR REPLACE VIEW v_flight_occupancy AS
SELECT 
    f.flight_id,
    f.flight_number,
    f.scheduled_departure::DATE AS flight_date,
    ac.total_seats,
    ac.economy_seats,
    ac.business_seats,
    f.available_economy,
    f.available_business,
    (ac.economy_seats - f.available_economy) AS booked_economy,
    (ac.business_seats - f.available_business) AS booked_business,
    (ac.total_seats - f.available_economy - f.available_business) AS total_booked,
    ROUND(((ac.total_seats - f.available_economy - f.available_business)::DECIMAL / ac.total_seats) * 100, 2) AS occupancy_percent,
    f.status
FROM flights f
JOIN aircrafts ac ON f.aircraft_id = ac.aircraft_id;

COMMENT ON VIEW v_flight_occupancy IS 'Статистика заполняемости рейсов';

-- ============================================
-- VIEW 4: Выручка по направлениям (агрегация)
-- ============================================
CREATE OR REPLACE VIEW v_route_revenue AS
SELECT 
    dep.city AS departure_city,
    arr.city AS arrival_city,
    COUNT(DISTINCT f.flight_id) AS total_flights,
    COUNT(t.ticket_id) AS tickets_sold,
    COALESCE(SUM(t.price), 0) AS ticket_revenue,
    COALESCE(SUM(ts.total_services), 0) AS services_revenue,
    COALESCE(SUM(t.price), 0) + COALESCE(SUM(ts.total_services), 0) AS total_revenue,
    ROUND(AVG(t.price), 2) AS avg_ticket_price
FROM flights f
JOIN airports dep ON f.departure_airport_id = dep.airport_id
JOIN airports arr ON f.arrival_airport_id = arr.airport_id
LEFT JOIN tickets t ON f.flight_id = t.flight_id
LEFT JOIN (
    SELECT ticket_id, SUM(price * quantity) AS total_services
    FROM ticket_services
    GROUP BY ticket_id
) ts ON t.ticket_id = ts.ticket_id
GROUP BY dep.city, arr.city;

COMMENT ON VIEW v_route_revenue IS 'Выручка по направлениям';

-- ============================================
-- VIEW 5: Экипаж рейсов
-- ============================================
CREATE OR REPLACE VIEW v_flight_crew_details AS
SELECT 
    f.flight_id,
    f.flight_number,
    f.scheduled_departure,
    e.employee_id,
    e.employee_number,
    e.first_name || ' ' || e.last_name AS employee_name,
    fc.role,
    fc.is_captain,
    e.position,
    e.department
FROM flight_crew fc
JOIN flights f ON fc.flight_id = f.flight_id
JOIN employees e ON fc.employee_id = e.employee_id
ORDER BY f.scheduled_departure, fc.is_captain DESC, fc.role;

COMMENT ON VIEW v_flight_crew_details IS 'Детальная информация об экипаже рейсов';

-- ============================================
-- VIEW 6: Аналитика по пассажирам
-- ============================================
CREATE OR REPLACE VIEW v_passenger_analytics AS
SELECT 
    p.passenger_id,
    p.first_name || ' ' || p.last_name AS passenger_name,
    p.loyalty_status,
    p.bonus_miles,
    COUNT(DISTINCT b.booking_id) AS total_bookings,
    COUNT(t.ticket_id) AS total_flights,
    COALESCE(SUM(t.price), 0) AS total_spent,
    MIN(b.booking_date) AS first_booking,
    MAX(b.booking_date) AS last_booking,
    ROUND(AVG(t.price), 2) AS avg_ticket_price
FROM passengers p
LEFT JOIN bookings b ON p.passenger_id = b.passenger_id AND b.status != 'cancelled'
LEFT JOIN tickets t ON b.booking_id = t.booking_id
GROUP BY p.passenger_id, p.first_name, p.last_name, p.loyalty_status, p.bonus_miles;

COMMENT ON VIEW v_passenger_analytics IS 'Аналитика по пассажирам';
