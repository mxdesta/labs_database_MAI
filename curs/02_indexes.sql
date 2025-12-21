-- ============================================
-- Файл: 02_indexes.sql - Индексы для оптимизации
-- ============================================

-- ============================================
-- Индексы для таблицы flights
-- ============================================
CREATE INDEX idx_flights_departure_airport ON flights(departure_airport_id);
CREATE INDEX idx_flights_arrival_airport ON flights(arrival_airport_id);
CREATE INDEX idx_flights_scheduled_departure ON flights(scheduled_departure);
CREATE INDEX idx_flights_status ON flights(status);
CREATE INDEX idx_flights_aircraft ON flights(aircraft_id);

-- Составной индекс для поиска рейсов по маршруту и дате
CREATE INDEX idx_flights_route_date ON flights(departure_airport_id, arrival_airport_id, scheduled_departure);

-- Индекс для поиска активных рейсов
CREATE INDEX idx_flights_active ON flights(status, scheduled_departure) WHERE status IN ('scheduled', 'delayed');

-- ============================================
-- Индексы для таблицы bookings
-- ============================================
CREATE INDEX idx_bookings_passenger ON bookings(passenger_id);
CREATE INDEX idx_bookings_date ON bookings(booking_date);
CREATE INDEX idx_bookings_status ON bookings(status);
CREATE INDEX idx_bookings_payment ON bookings(payment_status);

-- ============================================
-- Индексы для таблицы tickets
-- ============================================
CREATE INDEX idx_tickets_booking ON tickets(booking_id);
CREATE INDEX idx_tickets_flight ON tickets(flight_id);
CREATE INDEX idx_tickets_passenger ON tickets(passenger_id);
CREATE INDEX idx_tickets_checkin ON tickets(is_checked_in) WHERE is_checked_in = FALSE;

-- ============================================
-- Индексы для таблицы passengers
-- ============================================
CREATE INDEX idx_passengers_passport ON passengers(passport_number);
CREATE INDEX idx_passengers_name ON passengers(last_name, first_name);
CREATE INDEX idx_passengers_loyalty ON passengers(loyalty_status);

-- ============================================
-- Индексы для таблицы employees
-- ============================================
CREATE INDEX idx_employees_position ON employees(position);
CREATE INDEX idx_employees_department ON employees(department);
CREATE INDEX idx_employees_active ON employees(is_active) WHERE is_active = TRUE;

-- ============================================
-- Индексы для таблицы flight_crew
-- ============================================
CREATE INDEX idx_flight_crew_flight ON flight_crew(flight_id);
CREATE INDEX idx_flight_crew_employee ON flight_crew(employee_id);

-- ============================================
-- Индексы для таблицы ticket_services
-- ============================================
CREATE INDEX idx_ticket_services_ticket ON ticket_services(ticket_id);
CREATE INDEX idx_ticket_services_service ON ticket_services(service_id);

-- ============================================
-- Индексы для таблицы airports
-- ============================================
CREATE INDEX idx_airports_city ON airports(city);
CREATE INDEX idx_airports_country ON airports(country);

-- ============================================
-- Индекс для журнала аудита
-- ============================================
CREATE INDEX idx_audit_table_date ON audit_log(table_name, changed_at);
CREATE INDEX idx_audit_record ON audit_log(table_name, record_id);

-- ============================================
-- Индекс для ошибок загрузки
-- ============================================
CREATE INDEX idx_load_errors_batch ON load_errors(batch_id);
CREATE INDEX idx_load_errors_date ON load_errors(created_at);
