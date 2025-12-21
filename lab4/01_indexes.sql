-- ============================================
-- Лабораторная работа №4: Индексы
-- Часть 1: Создание и тестирование индексов
-- ============================================

-- ============================================
-- 1.1 Поиск по диапазону значений (B-tree индекс)
-- ============================================

-- Запрос БЕЗ индекса: поиск рейсов в диапазоне дат
EXPLAIN ANALYZE
SELECT flight_id, flight_number, scheduled_departure, status, base_price
FROM flights
WHERE scheduled_departure BETWEEN '2025-01-01' AND '2025-03-31';

-- Создание B-tree индекса для поиска по диапазону дат
CREATE INDEX idx_flights_scheduled_departure ON flights(scheduled_departure);

-- Запрос ПОСЛЕ создания индекса
EXPLAIN ANALYZE
SELECT flight_id, flight_number, scheduled_departure, status, base_price
FROM flights
WHERE scheduled_departure BETWEEN '2025-01-01' AND '2025-03-31';

-- ============================================
-- 1.2 Поиск по диапазону цен
-- ============================================

-- Запрос БЕЗ индекса
EXPLAIN ANALYZE
SELECT ticket_id, ticket_number, price, class
FROM tickets
WHERE price BETWEEN 5000 AND 15000;

-- Создание индекса на цену билета
CREATE INDEX idx_tickets_price ON tickets(price);

-- Запрос ПОСЛЕ создания индекса
EXPLAIN ANALYZE
SELECT ticket_id, ticket_number, price, class
FROM tickets
WHERE price BETWEEN 5000 AND 15000;

-- ============================================
-- 1.3 Фильтрация и сортировка по текстовым полям
-- ============================================

-- Запрос БЕЗ индекса: поиск сотрудников по должности с сортировкой
EXPLAIN ANALYZE
SELECT employee_id, first_name, last_name, position, department, salary
FROM employees
WHERE position = 'pilot'
ORDER BY last_name;

-- Составной индекс для фильтрации и сортировки
CREATE INDEX idx_employees_position_lastname ON employees(position, last_name);

-- Запрос ПОСЛЕ создания индекса
EXPLAIN ANALYZE
SELECT employee_id, first_name, last_name, position, department, salary
FROM employees
WHERE position = 'pilot'
ORDER BY last_name;


-- ============================================
-- 1.4 Поиск по подстроке с LIKE (pg_trgm)
-- ============================================

-- Включение расширения для триграммных индексов
CREATE EXTENSION IF NOT EXISTS pg_trgm;

-- Запрос БЕЗ индекса: поиск пассажиров по части фамилии
EXPLAIN ANALYZE
SELECT passenger_id, first_name, last_name, email
FROM passengers
WHERE last_name LIKE '%иванов%';

-- Создание GIN индекса с триграммами для поиска по подстроке
CREATE INDEX idx_passengers_lastname_trgm ON passengers USING GIN (last_name gin_trgm_ops);

-- Запрос ПОСЛЕ создания индекса
EXPLAIN ANALYZE
SELECT passenger_id, first_name, last_name, email
FROM passengers
WHERE last_name LIKE '%иванов%';

-- ============================================
-- 1.5 Поиск по подстроке в названии аэропорта
-- ============================================

-- Запрос БЕЗ индекса
EXPLAIN ANALYZE
SELECT airport_id, airport_code, airport_name, city
FROM airports
WHERE airport_name ILIKE '%международный%';

-- GIN индекс для регистронезависимого поиска
CREATE INDEX idx_airports_name_trgm ON airports USING GIN (airport_name gin_trgm_ops);

-- Запрос ПОСЛЕ создания индекса
EXPLAIN ANALYZE
SELECT airport_id, airport_code, airport_name, city
FROM airports
WHERE airport_name ILIKE '%международный%';

-- ============================================
-- 1.6 Индекс для статусов (частичный индекс)
-- ============================================

-- Запрос БЕЗ индекса: поиск активных рейсов
EXPLAIN ANALYZE
SELECT flight_id, flight_number, status, scheduled_departure
FROM flights
WHERE status IN ('scheduled', 'boarding', 'delayed');

-- Частичный индекс только для активных статусов
CREATE INDEX idx_flights_active_status ON flights(status)
WHERE status IN ('scheduled', 'boarding', 'delayed');

-- Запрос ПОСЛЕ создания индекса
EXPLAIN ANALYZE
SELECT flight_id, flight_number, status, scheduled_departure
FROM flights
WHERE status IN ('scheduled', 'boarding', 'delayed');

-- ============================================
-- 1.7 Индекс для внешних ключей (ускорение JOIN)
-- ============================================

-- Запрос БЕЗ индекса
EXPLAIN ANALYZE
SELECT t.ticket_id, t.ticket_number, b.booking_ref
FROM tickets t
JOIN bookings b ON t.booking_id = b.booking_id
WHERE b.payment_status = 'paid';

-- Индекс на внешний ключ
CREATE INDEX idx_tickets_booking_id ON tickets(booking_id);
CREATE INDEX idx_bookings_payment_status ON bookings(payment_status);

-- Запрос ПОСЛЕ создания индекса
EXPLAIN ANALYZE
SELECT t.ticket_id, t.ticket_number, b.booking_ref
FROM tickets t
JOIN bookings b ON t.booking_id = b.booking_id
WHERE b.payment_status = 'paid';

-- ============================================
-- 1.8 Составной индекс для сложных условий
-- ============================================

-- Запрос БЕЗ индекса
EXPLAIN ANALYZE
SELECT flight_id, flight_number, departure_airport_id, scheduled_departure
FROM flights
WHERE departure_airport_id = 1 AND scheduled_departure > '2025-01-01'
ORDER BY scheduled_departure;

-- Составной индекс
CREATE INDEX idx_flights_departure_airport_date ON flights(departure_airport_id, scheduled_departure);

-- Запрос ПОСЛЕ создания индекса
EXPLAIN ANALYZE
SELECT flight_id, flight_number, departure_airport_id, scheduled_departure
FROM flights
WHERE departure_airport_id = 1 AND scheduled_departure > '2025-01-01'
ORDER BY scheduled_departure;

-- ============================================
-- Удаление индексов для повторного тестирования
-- ============================================
-- DROP INDEX IF EXISTS idx_flights_scheduled_departure;
-- DROP INDEX IF EXISTS idx_tickets_price;
-- DROP INDEX IF EXISTS idx_employees_position_lastname;
-- DROP INDEX IF EXISTS idx_passengers_lastname_trgm;
-- DROP INDEX IF EXISTS idx_airports_name_trgm;
-- DROP INDEX IF EXISTS idx_flights_active_status;
-- DROP INDEX IF EXISTS idx_tickets_booking_id;
-- DROP INDEX IF EXISTS idx_bookings_payment_status;
-- DROP INDEX IF EXISTS idx_flights_departure_airport_date;
