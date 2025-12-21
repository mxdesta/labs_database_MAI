-- ============================================
-- Файл: 04_functions.sql - Функции (скалярные и табличные)
-- ============================================

-- ============================================
-- СКАЛЯРНАЯ ФУНКЦИЯ: Генерация кода бронирования
-- ============================================
CREATE OR REPLACE FUNCTION generate_booking_ref()
RETURNS CHAR(6) AS $$
DECLARE
    chars TEXT := 'ABCDEFGHIJKLMNOPQRSTUVWXYZ0123456789';
    result TEXT := '';
    i INTEGER;
BEGIN
    FOR i IN 1..6 LOOP
        result := result || substr(chars, floor(random() * length(chars) + 1)::INTEGER, 1);
    END LOOP;
    RETURN result;
END;
$$ LANGUAGE plpgsql;

-- ============================================
-- СКАЛЯРНАЯ ФУНКЦИЯ: Генерация номера билета
-- ============================================
CREATE OR REPLACE FUNCTION generate_ticket_number(p_flight_id INTEGER)
RETURNS VARCHAR(20) AS $$
DECLARE
    flight_num VARCHAR(10);
BEGIN
    SELECT flight_number INTO flight_num FROM flights WHERE flight_id = p_flight_id;
    RETURN 'TKT-' || COALESCE(flight_num, 'XXX') || '-' || 
           TO_CHAR(CURRENT_TIMESTAMP, 'YYYYMMDDHH24MISS') || 
           LPAD(floor(random() * 1000)::TEXT, 3, '0');
END;
$$ LANGUAGE plpgsql;

-- ============================================
-- СКАЛЯРНАЯ ФУНКЦИЯ: Расчёт цены билета с учётом класса и лояльности
-- ============================================
CREATE OR REPLACE FUNCTION calculate_ticket_price(
    p_base_price DECIMAL,
    p_class VARCHAR,
    p_loyalty_status VARCHAR DEFAULT 'standard'
)
RETURNS DECIMAL AS $$
DECLARE
    class_multiplier DECIMAL;
    loyalty_discount DECIMAL;
BEGIN
    -- Множитель класса
    class_multiplier := CASE p_class
        WHEN 'economy' THEN 1.0
        WHEN 'business' THEN 2.5
        ELSE 1.0
    END;
    
    -- Скидка по программе лояльности
    loyalty_discount := CASE p_loyalty_status
        WHEN 'standard' THEN 0
        WHEN 'silver' THEN 0.05
        WHEN 'gold' THEN 0.10
        WHEN 'platinum' THEN 0.15
        ELSE 0
    END;
    
    RETURN ROUND(p_base_price * class_multiplier * (1 - loyalty_discount), 2);
END;
$$ LANGUAGE plpgsql;

-- ============================================
-- СКАЛЯРНАЯ ФУНКЦИЯ: Расчёт бонусных миль за перелёт
-- ============================================
CREATE OR REPLACE FUNCTION calculate_bonus_miles(
    p_departure_airport_id INTEGER,
    p_arrival_airport_id INTEGER,
    p_class VARCHAR
)
RETURNS INTEGER AS $$
DECLARE
    distance_km INTEGER;
    class_multiplier DECIMAL;
BEGIN
    -- Примерный расчёт расстояния (упрощённо)
    SELECT COALESCE(
        ROUND(
            111.32 * SQRT(
                POWER(dep.latitude - arr.latitude, 2) + 
                POWER((dep.longitude - arr.longitude) * COS(RADIANS((dep.latitude + arr.latitude) / 2)), 2)
            )
        )::INTEGER,
        500
    ) INTO distance_km
    FROM airports dep, airports arr
    WHERE dep.airport_id = p_departure_airport_id 
      AND arr.airport_id = p_arrival_airport_id;
    
    class_multiplier := CASE p_class
        WHEN 'economy' THEN 1.0
        WHEN 'business' THEN 1.5
        ELSE 1.0
    END;
    
    RETURN ROUND(COALESCE(distance_km, 500) * class_multiplier);
END;
$$ LANGUAGE plpgsql;

-- ============================================
-- СКАЛЯРНАЯ ФУНКЦИЯ: Проверка доступности мест
-- ============================================
CREATE OR REPLACE FUNCTION check_seat_availability(
    p_flight_id INTEGER,
    p_class VARCHAR
)
RETURNS BOOLEAN AS $$
DECLARE
    seats_available INTEGER;
BEGIN
    IF p_class = 'economy' THEN
        SELECT available_economy INTO seats_available FROM flights WHERE flight_id = p_flight_id;
    ELSE
        SELECT available_business INTO seats_available FROM flights WHERE flight_id = p_flight_id;
    END IF;
    
    RETURN COALESCE(seats_available, 0) > 0;
END;
$$ LANGUAGE plpgsql;


-- ============================================
-- ТАБЛИЧНАЯ ФУНКЦИЯ: Поиск рейсов по маршруту и дате
-- ============================================
CREATE OR REPLACE FUNCTION search_flights(
    p_departure_code CHAR(3),
    p_arrival_code CHAR(3),
    p_date DATE,
    p_class VARCHAR DEFAULT 'economy'
)
RETURNS TABLE (
    flight_id INTEGER,
    flight_number VARCHAR,
    aircraft_model VARCHAR,
    departure_time TIMESTAMP,
    arrival_time TIMESTAMP,
    duration_hours NUMERIC,
    price DECIMAL,
    available_seats INTEGER,
    status VARCHAR
) AS $$
BEGIN
    RETURN QUERY
    SELECT 
        f.flight_id,
        f.flight_number,
        ac.model,
        f.scheduled_departure,
        f.scheduled_arrival,
        ROUND(EXTRACT(EPOCH FROM (f.scheduled_arrival - f.scheduled_departure))/3600, 2),
        CASE WHEN p_class = 'economy' THEN f.base_price ELSE f.business_price END,
        CASE WHEN p_class = 'economy' THEN f.available_economy ELSE f.available_business END,
        f.status
    FROM flights f
    JOIN aircrafts ac ON f.aircraft_id = ac.aircraft_id
    JOIN airports dep ON f.departure_airport_id = dep.airport_id
    JOIN airports arr ON f.arrival_airport_id = arr.airport_id
    WHERE dep.airport_code = p_departure_code
      AND arr.airport_code = p_arrival_code
      AND DATE(f.scheduled_departure) = p_date
      AND f.status IN ('scheduled', 'delayed')
      AND CASE WHEN p_class = 'economy' THEN f.available_economy > 0 ELSE f.available_business > 0 END
    ORDER BY f.scheduled_departure;
END;
$$ LANGUAGE plpgsql;

-- ============================================
-- ТАБЛИЧНАЯ ФУНКЦИЯ: История бронирований пассажира
-- ============================================
CREATE OR REPLACE FUNCTION get_passenger_bookings(p_passport VARCHAR)
RETURNS TABLE (
    booking_ref CHAR(6),
    booking_date TIMESTAMP,
    flight_number VARCHAR,
    departure_city VARCHAR,
    arrival_city VARCHAR,
    departure_time TIMESTAMP,
    seat_number VARCHAR,
    ticket_class VARCHAR,
    price DECIMAL,
    booking_status VARCHAR,
    is_checked_in BOOLEAN
) AS $$
BEGIN
    RETURN QUERY
    SELECT 
        b.booking_ref,
        b.booking_date,
        f.flight_number,
        dep.city,
        arr.city,
        f.scheduled_departure,
        t.seat_number,
        t.class,
        t.price,
        b.status,
        t.is_checked_in
    FROM passengers p
    JOIN bookings b ON p.passenger_id = b.passenger_id
    JOIN tickets t ON b.booking_id = t.booking_id
    JOIN flights f ON t.flight_id = f.flight_id
    JOIN airports dep ON f.departure_airport_id = dep.airport_id
    JOIN airports arr ON f.arrival_airport_id = arr.airport_id
    WHERE p.passport_number = p_passport
    ORDER BY b.booking_date DESC;
END;
$$ LANGUAGE plpgsql;

-- ============================================
-- ТАБЛИЧНАЯ ФУНКЦИЯ: Отчёт по рейсам за период
-- ============================================
CREATE OR REPLACE FUNCTION get_flights_report(
    p_start_date DATE,
    p_end_date DATE
)
RETURNS TABLE (
    flight_number VARCHAR,
    departure_city VARCHAR,
    arrival_city VARCHAR,
    flight_date DATE,
    total_seats INTEGER,
    booked_seats BIGINT,
    occupancy_percent NUMERIC,
    ticket_revenue DECIMAL,
    services_revenue DECIMAL,
    total_revenue DECIMAL
) AS $$
BEGIN
    RETURN QUERY
    SELECT 
        f.flight_number,
        dep.city,
        arr.city,
        DATE(f.scheduled_departure),
        ac.total_seats,
        COUNT(t.ticket_id),
        ROUND(COUNT(t.ticket_id)::DECIMAL / ac.total_seats * 100, 2),
        COALESCE(SUM(t.price), 0),
        COALESCE(SUM(ts.svc_total), 0),
        COALESCE(SUM(t.price), 0) + COALESCE(SUM(ts.svc_total), 0)
    FROM flights f
    JOIN aircrafts ac ON f.aircraft_id = ac.aircraft_id
    JOIN airports dep ON f.departure_airport_id = dep.airport_id
    JOIN airports arr ON f.arrival_airport_id = arr.airport_id
    LEFT JOIN tickets t ON f.flight_id = t.flight_id
    LEFT JOIN (
        SELECT ticket_id, SUM(price * quantity) AS svc_total
        FROM ticket_services GROUP BY ticket_id
    ) ts ON t.ticket_id = ts.ticket_id
    WHERE DATE(f.scheduled_departure) BETWEEN p_start_date AND p_end_date
    GROUP BY f.flight_id, f.flight_number, dep.city, arr.city, f.scheduled_departure, ac.total_seats
    ORDER BY f.scheduled_departure;
END;
$$ LANGUAGE plpgsql;

-- ============================================
-- ТАБЛИЧНАЯ ФУНКЦИЯ: Топ пассажиров по выручке
-- ============================================
CREATE OR REPLACE FUNCTION get_top_passengers(p_limit INTEGER DEFAULT 10)
RETURNS TABLE (
    passenger_id INTEGER,
    passenger_name TEXT,
    passport_number VARCHAR,
    loyalty_status VARCHAR,
    total_bookings BIGINT,
    total_flights BIGINT,
    total_spent DECIMAL,
    bonus_miles INTEGER
) AS $$
BEGIN
    RETURN QUERY
    SELECT 
        p.passenger_id,
        p.first_name || ' ' || p.last_name,
        p.passport_number,
        p.loyalty_status,
        COUNT(DISTINCT b.booking_id),
        COUNT(t.ticket_id),
        COALESCE(SUM(t.price), 0),
        p.bonus_miles
    FROM passengers p
    LEFT JOIN bookings b ON p.passenger_id = b.passenger_id AND b.status != 'cancelled'
    LEFT JOIN tickets t ON b.booking_id = t.booking_id
    GROUP BY p.passenger_id, p.first_name, p.last_name, p.passport_number, p.loyalty_status, p.bonus_miles
    ORDER BY COALESCE(SUM(t.price), 0) DESC
    LIMIT p_limit;
END;
$$ LANGUAGE plpgsql;
