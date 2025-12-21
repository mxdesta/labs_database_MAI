-- ============================================
-- Лабораторная работа №4: Анализ производительности
-- Часть 2: EXPLAIN ANALYZE для сложных запросов
-- ============================================

-- ============================================
-- 2.1 Запрос средней сложности: JOIN + фильтрация
-- Получить все билеты с информацией о рейсе и пассажире
-- ============================================

-- БЕЗ индексов (удалить индексы перед тестом)
-- DROP INDEX IF EXISTS idx_tickets_flight_id;
-- DROP INDEX IF EXISTS idx_tickets_passenger_id;

EXPLAIN ANALYZE
SELECT 
    t.ticket_number,
    t.class,
    t.price,
    p.first_name || ' ' || p.last_name AS passenger_name,
    f.flight_number,
    f.scheduled_departure
FROM tickets t
JOIN passengers p ON t.passenger_id = p.passenger_id
JOIN flights f ON t.flight_id = f.flight_id
WHERE t.class = 'business';

-- Создание индексов
CREATE INDEX IF NOT EXISTS idx_tickets_flight_id ON tickets(flight_id);
CREATE INDEX IF NOT EXISTS idx_tickets_passenger_id ON tickets(passenger_id);
CREATE INDEX IF NOT EXISTS idx_tickets_class ON tickets(class);

-- ПОСЛЕ создания индексов
EXPLAIN ANALYZE
SELECT 
    t.ticket_number,
    t.class,
    t.price,
    p.first_name || ' ' || p.last_name AS passenger_name,
    f.flight_number,
    f.scheduled_departure
FROM tickets t
JOIN passengers p ON t.passenger_id = p.passenger_id
JOIN flights f ON t.flight_id = f.flight_id
WHERE t.class = 'business';

/*
ОЖИДАЕМЫЕ ИЗМЕНЕНИЯ:
- До: Seq Scan на tickets, Hash Join
- После: Index Scan на idx_tickets_class, Nested Loop с Index Scan
*/

-- ============================================
-- 2.2 Запрос высокой сложности: множественные JOIN + агрегация
-- Статистика продаж по аэропортам
-- ============================================

EXPLAIN ANALYZE
SELECT 
    a.airport_name,
    a.city,
    COUNT(t.ticket_id) AS tickets_sold,
    SUM(t.price) AS total_revenue,
    AVG(t.price) AS avg_ticket_price
FROM airports a
JOIN flights f ON a.airport_id = f.departure_airport_id
JOIN tickets t ON f.flight_id = t.flight_id
JOIN bookings b ON t.booking_id = b.booking_id
WHERE b.payment_status = 'paid'
  AND f.scheduled_departure >= '2025-01-01'
GROUP BY a.airport_id, a.airport_name, a.city
ORDER BY total_revenue DESC;

-- Создание индексов для оптимизации
CREATE INDEX IF NOT EXISTS idx_flights_departure_airport ON flights(departure_airport_id);
CREATE INDEX IF NOT EXISTS idx_bookings_payment_status ON bookings(payment_status);
CREATE INDEX IF NOT EXISTS idx_flights_scheduled_departure ON flights(scheduled_departure);

-- ПОСЛЕ создания индексов
EXPLAIN ANALYZE
SELECT 
    a.airport_name,
    a.city,
    COUNT(t.ticket_id) AS tickets_sold,
    SUM(t.price) AS total_revenue,
    AVG(t.price) AS avg_ticket_price
FROM airports a
JOIN flights f ON a.airport_id = f.departure_airport_id
JOIN tickets t ON f.flight_id = t.flight_id
JOIN bookings b ON t.booking_id = b.booking_id
WHERE b.payment_status = 'paid'
  AND f.scheduled_departure >= '2025-01-01'
GROUP BY a.airport_id, a.airport_name, a.city
ORDER BY total_revenue DESC;


/*
ОЖИДАЕМЫЕ ИЗМЕНЕНИЯ:
- До: Seq Scan на всех таблицах, Hash Join
- После: Index Scan, Bitmap Index Scan, возможно Merge Join
*/

-- ============================================
-- 2.3 Запрос с подзапросом и сортировкой
-- Найти пассажиров с наибольшим количеством бронирований
-- ============================================

EXPLAIN ANALYZE
SELECT 
    p.passenger_id,
    p.first_name,
    p.last_name,
    p.loyalty_status,
    booking_stats.total_bookings,
    booking_stats.total_spent
FROM passengers p
JOIN (
    SELECT 
        passenger_id,
        COUNT(*) AS total_bookings,
        SUM(total_amount) AS total_spent
    FROM bookings
    WHERE status = 'completed'
    GROUP BY passenger_id
) booking_stats ON p.passenger_id = booking_stats.passenger_id
WHERE booking_stats.total_bookings > 1
ORDER BY booking_stats.total_spent DESC
LIMIT 20;

-- Создание индексов
CREATE INDEX IF NOT EXISTS idx_bookings_passenger_id ON bookings(passenger_id);
CREATE INDEX IF NOT EXISTS idx_bookings_status ON bookings(status);

-- ПОСЛЕ создания индексов
EXPLAIN ANALYZE
SELECT 
    p.passenger_id,
    p.first_name,
    p.last_name,
    p.loyalty_status,
    booking_stats.total_bookings,
    booking_stats.total_spent
FROM passengers p
JOIN (
    SELECT 
        passenger_id,
        COUNT(*) AS total_bookings,
        SUM(total_amount) AS total_spent
    FROM bookings
    WHERE status = 'completed'
    GROUP BY passenger_id
) booking_stats ON p.passenger_id = booking_stats.passenger_id
WHERE booking_stats.total_bookings > 1
ORDER BY booking_stats.total_spent DESC
LIMIT 20;

-- ============================================
-- 2.4 Запрос с оконными функциями
-- Рейтинг рейсов по выручке в каждом месяце
-- ============================================

EXPLAIN ANALYZE
SELECT 
    flight_number,
    DATE_TRUNC('month', scheduled_departure) AS month,
    SUM(t.price) AS revenue,
    RANK() OVER (
        PARTITION BY DATE_TRUNC('month', f.scheduled_departure) 
        ORDER BY SUM(t.price) DESC
    ) AS revenue_rank
FROM flights f
JOIN tickets t ON f.flight_id = t.flight_id
WHERE f.status = 'arrived'
GROUP BY f.flight_id, f.flight_number, DATE_TRUNC('month', f.scheduled_departure)
ORDER BY month, revenue_rank;

-- Создание индексов
CREATE INDEX IF NOT EXISTS idx_flights_status ON flights(status);
CREATE INDEX IF NOT EXISTS idx_flights_departure_month ON flights(DATE_TRUNC('month', scheduled_departure));

-- ПОСЛЕ создания индексов
EXPLAIN ANALYZE
SELECT 
    flight_number,
    DATE_TRUNC('month', scheduled_departure) AS month,
    SUM(t.price) AS revenue,
    RANK() OVER (
        PARTITION BY DATE_TRUNC('month', f.scheduled_departure) 
        ORDER BY SUM(t.price) DESC
    ) AS revenue_rank
FROM flights f
JOIN tickets t ON f.flight_id = t.flight_id
WHERE f.status = 'arrived'
GROUP BY f.flight_id, f.flight_number, DATE_TRUNC('month', f.scheduled_departure)
ORDER BY month, revenue_rank;

-- ============================================
-- 2.5 Запрос с EXISTS и коррелированным подзапросом
-- Найти рейсы без проданных билетов
-- ============================================

EXPLAIN ANALYZE
SELECT f.flight_id, f.flight_number, f.scheduled_departure, f.status
FROM flights f
WHERE NOT EXISTS (
    SELECT 1 FROM tickets t WHERE t.flight_id = f.flight_id
)
AND f.scheduled_departure > CURRENT_DATE;

-- Индекс уже создан: idx_tickets_flight_id

-- ПОСЛЕ создания индекса
EXPLAIN ANALYZE
SELECT f.flight_id, f.flight_number, f.scheduled_departure, f.status
FROM flights f
WHERE NOT EXISTS (
    SELECT 1 FROM tickets t WHERE t.flight_id = f.flight_id
)
AND f.scheduled_departure > CURRENT_DATE;

/*
ОЖИДАЕМЫЕ ИЗМЕНЕНИЯ:
- До: Seq Scan + Hash Anti Join
- После: Index Scan + Nested Loop Anti Join
*/

-- ============================================
-- ВЫВОДЫ ПО АНАЛИЗУ ПРОИЗВОДИТЕЛЬНОСТИ
-- ============================================
/*
1. Seq Scan -> Index Scan: 
   Индексы позволяют избежать полного сканирования таблицы,
   особенно эффективно при высокой селективности условий.

2. Hash Join -> Nested Loop:
   При наличии индексов на ключах соединения PostgreSQL
   может использовать Nested Loop с Index Scan, что эффективнее
   для небольших результирующих наборов.

3. Bitmap Index Scan:
   Используется когда нужно получить много строк по индексу.
   Сначала строится битовая карта, затем читаются страницы.

4. Index Only Scan:
   Самый эффективный тип сканирования - данные читаются
   только из индекса без обращения к таблице.

5. Влияние на время выполнения:
   - Простые запросы: ускорение в 10-100 раз
   - Сложные запросы с JOIN: ускорение в 2-10 раз
   - Агрегация: зависит от объёма данных и селективности
*/
