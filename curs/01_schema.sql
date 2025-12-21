-- ============================================
-- Курсовая работа: Информационная система авиакомпании
-- Файл: 01_schema.sql - Создание структуры БД
-- СУБД: PostgreSQL 14+
-- ============================================

-- Удаление существующих таблиц
DROP TABLE IF EXISTS ticket_services CASCADE;
DROP TABLE IF EXISTS tickets CASCADE;
DROP TABLE IF EXISTS bookings CASCADE;
DROP TABLE IF EXISTS flight_crew CASCADE;
DROP TABLE IF EXISTS flights CASCADE;
DROP TABLE IF EXISTS aircrafts CASCADE;
DROP TABLE IF EXISTS airports CASCADE;
DROP TABLE IF EXISTS passengers CASCADE;
DROP TABLE IF EXISTS employees CASCADE;
DROP TABLE IF EXISTS services CASCADE;
DROP TABLE IF EXISTS audit_log CASCADE;
DROP TABLE IF EXISTS load_errors CASCADE;

-- ============================================
-- Таблица 1: airports (Аэропорты)
-- ============================================
CREATE TABLE airports (
    airport_id SERIAL PRIMARY KEY,
    airport_code CHAR(3) NOT NULL UNIQUE,
    airport_name VARCHAR(100) NOT NULL,
    city VARCHAR(50) NOT NULL,
    country VARCHAR(50) NOT NULL DEFAULT 'Россия',
    timezone VARCHAR(50) NOT NULL DEFAULT 'Europe/Moscow',
    latitude DECIMAL(9,6),
    longitude DECIMAL(9,6),
    is_active BOOLEAN NOT NULL DEFAULT TRUE,
    created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    
    CONSTRAINT chk_airport_code CHECK (airport_code ~ '^[A-Z]{3}$'),
    CONSTRAINT chk_latitude CHECK (latitude IS NULL OR (latitude >= -90 AND latitude <= 90)),
    CONSTRAINT chk_longitude CHECK (longitude IS NULL OR (longitude >= -180 AND longitude <= 180))
);

COMMENT ON TABLE airports IS 'Справочник аэропортов';

-- ============================================
-- Таблица 2: aircrafts (Самолёты)
-- ============================================
CREATE TABLE aircrafts (
    aircraft_id SERIAL PRIMARY KEY,
    registration_number VARCHAR(10) NOT NULL UNIQUE,
    model VARCHAR(50) NOT NULL,
    manufacturer VARCHAR(50) NOT NULL,
    year_manufactured INTEGER NOT NULL,
    total_seats INTEGER NOT NULL,
    business_seats INTEGER NOT NULL DEFAULT 0,
    economy_seats INTEGER NOT NULL,
    range_km INTEGER NOT NULL,
    status VARCHAR(20) NOT NULL DEFAULT 'active',
    last_maintenance_date DATE,
    next_maintenance_date DATE,
    created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    
    CONSTRAINT chk_total_seats CHECK (total_seats > 0 AND total_seats <= 1000),
    CONSTRAINT chk_seats_sum CHECK (business_seats + economy_seats = total_seats),
    CONSTRAINT chk_range CHECK (range_km > 0),
    CONSTRAINT chk_year CHECK (year_manufactured >= 1950 AND year_manufactured <= EXTRACT(YEAR FROM CURRENT_DATE)),
    CONSTRAINT chk_aircraft_status CHECK (status IN ('active', 'maintenance', 'retired'))
);

COMMENT ON TABLE aircrafts IS 'Справочник самолётов авиакомпании';

-- ============================================
-- Таблица 3: employees (Сотрудники)
-- ============================================
CREATE TABLE employees (
    employee_id SERIAL PRIMARY KEY,
    employee_number VARCHAR(10) NOT NULL UNIQUE,
    first_name VARCHAR(50) NOT NULL,
    last_name VARCHAR(50) NOT NULL,
    position VARCHAR(50) NOT NULL,
    department VARCHAR(50) NOT NULL,
    hire_date DATE NOT NULL,
    birth_date DATE NOT NULL,
    email VARCHAR(100) NOT NULL UNIQUE,
    phone VARCHAR(20),
    salary DECIMAL(10,2) NOT NULL,
    is_active BOOLEAN NOT NULL DEFAULT TRUE,
    created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    
    CONSTRAINT chk_emp_position CHECK (position IN ('pilot', 'copilot', 'flight_attendant', 'purser', 'ground_staff', 'manager')),
    CONSTRAINT chk_emp_department CHECK (department IN ('flight_ops', 'cabin_crew', 'ground_ops', 'management', 'maintenance')),
    CONSTRAINT chk_emp_birth CHECK (birth_date < CURRENT_DATE - INTERVAL '18 years'),
    CONSTRAINT chk_emp_hire CHECK (hire_date <= CURRENT_DATE),
    CONSTRAINT chk_emp_salary CHECK (salary > 0),
    CONSTRAINT chk_emp_email CHECK (email ~ '^[A-Za-z0-9._%+-]+@[A-Za-z0-9.-]+\.[A-Za-z]{2,}$')
);

COMMENT ON TABLE employees IS 'Сотрудники авиакомпании';

-- ============================================
-- Таблица 4: passengers (Пассажиры)
-- ============================================
CREATE TABLE passengers (
    passenger_id SERIAL PRIMARY KEY,
    first_name VARCHAR(50) NOT NULL,
    last_name VARCHAR(50) NOT NULL,
    passport_number VARCHAR(20) NOT NULL UNIQUE,
    passport_expires DATE,
    nationality VARCHAR(50) NOT NULL DEFAULT 'Россия',
    birth_date DATE NOT NULL,
    gender CHAR(1),
    email VARCHAR(100),
    phone VARCHAR(20),
    bonus_miles INTEGER NOT NULL DEFAULT 0,
    loyalty_status VARCHAR(20) NOT NULL DEFAULT 'standard',
    created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    
    CONSTRAINT chk_pass_birth CHECK (birth_date < CURRENT_DATE),
    CONSTRAINT chk_pass_gender CHECK (gender IS NULL OR gender IN ('M', 'F')),
    CONSTRAINT chk_pass_email CHECK (email IS NULL OR email ~ '^[A-Za-z0-9._%+-]+@[A-Za-z0-9.-]+\.[A-Za-z]{2,}$'),
    CONSTRAINT chk_pass_miles CHECK (bonus_miles >= 0),
    CONSTRAINT chk_pass_loyalty CHECK (loyalty_status IN ('standard', 'silver', 'gold', 'platinum'))
);

COMMENT ON TABLE passengers IS 'Данные пассажиров';

-- ============================================
-- Таблица 5: services (Дополнительные услуги)
-- ============================================
CREATE TABLE services (
    service_id SERIAL PRIMARY KEY,
    service_code VARCHAR(10) NOT NULL UNIQUE,
    service_name VARCHAR(100) NOT NULL,
    description TEXT,
    category VARCHAR(30) NOT NULL,
    price DECIMAL(10,2) NOT NULL,
    is_active BOOLEAN NOT NULL DEFAULT TRUE,
    created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    
    CONSTRAINT chk_svc_category CHECK (category IN ('baggage', 'meal', 'seat', 'insurance', 'lounge', 'other')),
    CONSTRAINT chk_svc_price CHECK (price >= 0)
);

COMMENT ON TABLE services IS 'Справочник дополнительных услуг';


-- ============================================
-- Таблица 6: flights (Рейсы)
-- ============================================
CREATE TABLE flights (
    flight_id SERIAL PRIMARY KEY,
    flight_number VARCHAR(10) NOT NULL,
    aircraft_id INTEGER NOT NULL REFERENCES aircrafts(aircraft_id) ON UPDATE CASCADE,
    departure_airport_id INTEGER NOT NULL REFERENCES airports(airport_id) ON UPDATE CASCADE,
    arrival_airport_id INTEGER NOT NULL REFERENCES airports(airport_id) ON UPDATE CASCADE,
    scheduled_departure TIMESTAMP NOT NULL,
    scheduled_arrival TIMESTAMP NOT NULL,
    actual_departure TIMESTAMP,
    actual_arrival TIMESTAMP,
    status VARCHAR(20) NOT NULL DEFAULT 'scheduled',
    base_price DECIMAL(10,2) NOT NULL,
    business_price DECIMAL(10,2) NOT NULL,
    available_economy INTEGER NOT NULL,
    available_business INTEGER NOT NULL,
    gate VARCHAR(5),
    created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    
    CONSTRAINT chk_different_airports CHECK (departure_airport_id != arrival_airport_id),
    CONSTRAINT chk_arrival_after_departure CHECK (scheduled_arrival > scheduled_departure),
    CONSTRAINT chk_flight_status CHECK (status IN ('scheduled', 'boarding', 'departed', 'arrived', 'cancelled', 'delayed')),
    CONSTRAINT chk_base_price CHECK (base_price > 0),
    CONSTRAINT chk_business_price CHECK (business_price > base_price),
    CONSTRAINT chk_available_economy CHECK (available_economy >= 0),
    CONSTRAINT chk_available_business CHECK (available_business >= 0)
);

COMMENT ON TABLE flights IS 'Расписание рейсов';

-- ============================================
-- Таблица 7: flight_crew (Экипаж рейса) - связь N:M
-- ============================================
CREATE TABLE flight_crew (
    flight_crew_id SERIAL PRIMARY KEY,
    flight_id INTEGER NOT NULL REFERENCES flights(flight_id) ON DELETE CASCADE ON UPDATE CASCADE,
    employee_id INTEGER NOT NULL REFERENCES employees(employee_id) ON UPDATE CASCADE,
    role VARCHAR(30) NOT NULL,
    is_captain BOOLEAN NOT NULL DEFAULT FALSE,
    created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    
    CONSTRAINT chk_crew_role CHECK (role IN ('pilot', 'copilot', 'flight_attendant', 'purser')),
    CONSTRAINT uq_flight_employee UNIQUE (flight_id, employee_id)
);

COMMENT ON TABLE flight_crew IS 'Назначение экипажа на рейсы (связь N:M)';

-- ============================================
-- Таблица 8: bookings (Бронирования)
-- ============================================
CREATE TABLE bookings (
    booking_id SERIAL PRIMARY KEY,
    booking_ref CHAR(6) NOT NULL UNIQUE,
    passenger_id INTEGER NOT NULL REFERENCES passengers(passenger_id) ON UPDATE CASCADE,
    contact_email VARCHAR(100) NOT NULL,
    contact_phone VARCHAR(20),
    booking_date TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    total_amount DECIMAL(10,2) NOT NULL,
    payment_status VARCHAR(20) NOT NULL DEFAULT 'pending',
    status VARCHAR(20) NOT NULL DEFAULT 'confirmed',
    created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    
    CONSTRAINT chk_booking_ref CHECK (booking_ref ~ '^[A-Z0-9]{6}$'),
    CONSTRAINT chk_total_amount CHECK (total_amount >= 0),
    CONSTRAINT chk_payment_status CHECK (payment_status IN ('pending', 'paid', 'refunded', 'failed')),
    CONSTRAINT chk_booking_status CHECK (status IN ('confirmed', 'cancelled', 'completed'))
);

COMMENT ON TABLE bookings IS 'Бронирования пассажиров';

-- ============================================
-- Таблица 9: tickets (Билеты)
-- ============================================
CREATE TABLE tickets (
    ticket_id SERIAL PRIMARY KEY,
    ticket_number VARCHAR(20) NOT NULL UNIQUE,
    booking_id INTEGER NOT NULL REFERENCES bookings(booking_id) ON DELETE CASCADE ON UPDATE CASCADE,
    flight_id INTEGER NOT NULL REFERENCES flights(flight_id) ON UPDATE CASCADE,
    passenger_id INTEGER NOT NULL REFERENCES passengers(passenger_id) ON UPDATE CASCADE,
    seat_number VARCHAR(4),
    class VARCHAR(20) NOT NULL DEFAULT 'economy',
    price DECIMAL(10,2) NOT NULL,
    baggage_weight INTEGER NOT NULL DEFAULT 23,
    is_checked_in BOOLEAN NOT NULL DEFAULT FALSE,
    boarding_pass_issued BOOLEAN NOT NULL DEFAULT FALSE,
    created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    
    CONSTRAINT chk_ticket_class CHECK (class IN ('economy', 'business')),
    CONSTRAINT chk_ticket_price CHECK (price > 0),
    CONSTRAINT chk_baggage CHECK (baggage_weight >= 0 AND baggage_weight <= 50),
    CONSTRAINT uq_flight_seat UNIQUE (flight_id, seat_number)
);

COMMENT ON TABLE tickets IS 'Билеты на рейсы';

-- ============================================
-- Таблица 10: ticket_services (Услуги к билетам) - связь N:M
-- ============================================
CREATE TABLE ticket_services (
    ticket_service_id SERIAL PRIMARY KEY,
    ticket_id INTEGER NOT NULL REFERENCES tickets(ticket_id) ON DELETE CASCADE ON UPDATE CASCADE,
    service_id INTEGER NOT NULL REFERENCES services(service_id) ON UPDATE CASCADE,
    quantity INTEGER NOT NULL DEFAULT 1,
    price DECIMAL(10,2) NOT NULL,
    created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    
    CONSTRAINT chk_ts_quantity CHECK (quantity > 0),
    CONSTRAINT chk_ts_price CHECK (price >= 0),
    CONSTRAINT uq_ticket_service UNIQUE (ticket_id, service_id)
);

COMMENT ON TABLE ticket_services IS 'Дополнительные услуги к билетам (связь N:M)';

-- ============================================
-- Таблица 11: audit_log (Журнал аудита)
-- ============================================
CREATE TABLE audit_log (
    log_id SERIAL PRIMARY KEY,
    table_name VARCHAR(50) NOT NULL,
    operation VARCHAR(10) NOT NULL,
    record_id INTEGER,
    old_data JSONB,
    new_data JSONB,
    changed_by VARCHAR(50) DEFAULT CURRENT_USER,
    changed_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    client_ip INET,
    
    CONSTRAINT chk_operation CHECK (operation IN ('INSERT', 'UPDATE', 'DELETE'))
);

COMMENT ON TABLE audit_log IS 'Журнал аудита изменений в БД';

-- ============================================
-- Таблица 12: load_errors (Логирование ошибок загрузки)
-- ============================================
CREATE TABLE load_errors (
    error_id SERIAL PRIMARY KEY,
    batch_id UUID NOT NULL,
    source_table VARCHAR(50) NOT NULL,
    row_number INTEGER,
    error_code VARCHAR(20),
    error_message TEXT NOT NULL,
    error_data JSONB,
    created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP
);

COMMENT ON TABLE load_errors IS 'Лог ошибок при батчевой загрузке данных';
