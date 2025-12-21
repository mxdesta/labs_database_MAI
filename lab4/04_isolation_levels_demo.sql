-- ============================================
-- Лабораторная работа №4: Уровни изоляции
-- Часть 4: Практическая демонстрация уровней изоляции
-- ============================================

-- ============================================
-- ПОДГОТОВКА ТЕСТОВЫХ ДАННЫХ
-- ============================================
DROP TABLE IF EXISTS flight_seats;
CREATE TABLE flight_seats (
    seat_id SERIAL PRIMARY KEY,
    flight_id INTEGER NOT NULL,
    seat_number VARCHAR(4) NOT NULL,
    is_available BOOLEAN NOT NULL DEFAULT TRUE,
    passenger_name VARCHAR(100),
    booked_at TIMESTAMP,
    UNIQUE(flight_id, seat_number)
);

-- Создаём места на рейс
INSERT INTO flight_seats (flight_id, seat_number, is_available)
SELECT 1, seat, TRUE
FROM (
    SELECT chr(65 + (n/6)) || ((n % 6) + 1)::text AS seat
    FROM generate_series(0, 29) n
) seats;

-- ============================================
-- ДЕМОНСТРАЦИЯ 1: READ COMMITTED
-- Сценарий: Два пользователя бронируют одно место
-- ============================================

/*
READ COMMITTED - каждый запрос видит только зафиксированные данные
на момент начала ЗАПРОСА (не транзакции).
*/

-- Терминал 1 (Пользователь А):
BEGIN;
SET TRANSACTION ISOLATION LEVEL READ COMMITTED;

-- Проверяем доступность места A1
SELECT seat_id, seat_number, is_available 
FROM flight_seats 
WHERE flight_id = 1 AND seat_number = 'A1';
-- is_available = TRUE

-- Терминал 2 (Пользователь Б):
BEGIN;
SET TRANSACTION ISOLATION LEVEL READ COMMITTED;

-- Тоже проверяем место A1
SELECT seat_id, seat_number, is_available 
FROM flight_seats 
WHERE flight_id = 1 AND seat_number = 'A1';
-- is_available = TRUE (оба видят свободное место!)

-- Терминал 1: Бронируем место
UPDATE flight_seats 
SET is_available = FALSE, 
    passenger_name = 'Пользователь А',
    booked_at = CURRENT_TIMESTAMP
WHERE flight_id = 1 AND seat_number = 'A1' AND is_available = TRUE;
COMMIT;

-- Терминал 2: Тоже пытаемся забронировать
UPDATE flight_seats 
SET is_available = FALSE, 
    passenger_name = 'Пользователь Б',
    booked_at = CURRENT_TIMESTAMP
WHERE flight_id = 1 AND seat_number = 'A1' AND is_available = TRUE;
-- 0 rows affected (место уже занято!)
COMMIT;

-- РЕЗУЛЬТАТ: Пользователь А успешно забронировал, Б - нет
-- Условие is_available = TRUE защитило от двойного бронирования

-- ============================================
-- ДЕМОНСТРАЦИЯ 2: REPEATABLE READ
-- Сценарий: Формирование отчёта о свободных местах
-- ============================================

-- Сброс данных
UPDATE flight_seats SET is_available = TRUE, passenger_name = NULL, booked_at = NULL;

/*
REPEATABLE READ - транзакция видит снимок данных на момент
начала ТРАНЗАКЦИИ. Все запросы видят одни и те же данные.
*/

-- Терминал 1 (Отчёт):
BEGIN;
SET TRANSACTION ISOLATION LEVEL REPEATABLE READ;

-- Первый подсчёт свободных мест
SELECT COUNT(*) AS available_seats 
FROM flight_seats 
WHERE flight_id = 1 AND is_available = TRUE;
-- Результат: 30

-- Терминал 2 (Бронирование):
BEGIN;
UPDATE flight_seats 
SET is_available = FALSE, passenger_name = 'Клиент'
WHERE flight_id = 1 AND seat_number IN ('A1', 'A2', 'A3');
COMMIT;

-- Терминал 1: Повторный подсчёт
SELECT COUNT(*) AS available_seats 
FROM flight_seats 
WHERE flight_id = 1 AND is_available = TRUE;
-- Результат: 30 (всё ещё видим старый снимок!)

-- Детальный список
SELECT seat_number, is_available 
FROM flight_seats 
WHERE flight_id = 1 
ORDER BY seat_number
LIMIT 5;
-- A1, A2, A3 показаны как свободные (в снимке транзакции)

COMMIT;

-- После COMMIT видим актуальные данные
SELECT COUNT(*) AS available_seats 
FROM flight_seats 
WHERE flight_id = 1 AND is_available = TRUE;
-- Результат: 27


-- ============================================
-- ДЕМОНСТРАЦИЯ 3: SERIALIZABLE
-- Сценарий: Проверка и бронирование с гарантией консистентности
-- ============================================

-- Сброс данных
UPDATE flight_seats SET is_available = TRUE, passenger_name = NULL, booked_at = NULL;

/*
SERIALIZABLE - транзакции выполняются так, как будто они
идут строго последовательно. При конфликте одна из транзакций
будет отменена с ошибкой serialization_failure.
*/

-- Терминал 1 (T1):
BEGIN;
SET TRANSACTION ISOLATION LEVEL SERIALIZABLE;

-- Проверяем, есть ли свободные места в ряду A
SELECT COUNT(*) FROM flight_seats 
WHERE flight_id = 1 AND seat_number LIKE 'A%' AND is_available = TRUE;
-- Результат: 6

-- Терминал 2 (T2):
BEGIN;
SET TRANSACTION ISOLATION LEVEL SERIALIZABLE;

-- Тоже проверяем ряд A
SELECT COUNT(*) FROM flight_seats 
WHERE flight_id = 1 AND seat_number LIKE 'A%' AND is_available = TRUE;
-- Результат: 6

-- Терминал 1: Бронируем место
UPDATE flight_seats 
SET is_available = FALSE, passenger_name = 'T1'
WHERE flight_id = 1 AND seat_number = 'A1';
COMMIT;  -- Успешно

-- Терминал 2: Тоже бронируем место
UPDATE flight_seats 
SET is_available = FALSE, passenger_name = 'T2'
WHERE flight_id = 1 AND seat_number = 'A2';
COMMIT;  
-- ERROR: could not serialize access due to read/write dependencies

/*
PostgreSQL обнаружил, что T2 приняла решение на основе данных,
которые были изменены T1. Для гарантии сериализуемости T2 отменена.

РЕШЕНИЕ: Повторить транзакцию T2
*/

-- ============================================
-- ДЕМОНСТРАЦИЯ 4: Deadlock (Взаимная блокировка)
-- ============================================

-- Сброс данных
UPDATE flight_seats SET is_available = TRUE, passenger_name = NULL, booked_at = NULL;

/*
Deadlock возникает, когда две транзакции ждут друг друга.
PostgreSQL автоматически обнаруживает и разрешает deadlock,
отменяя одну из транзакций.
*/

-- Терминал 1 (T1):
BEGIN;
UPDATE flight_seats SET passenger_name = 'T1-step1' WHERE seat_number = 'A1';
-- Заблокировали A1

-- Терминал 2 (T2):
BEGIN;
UPDATE flight_seats SET passenger_name = 'T2-step1' WHERE seat_number = 'B1';
-- Заблокировали B1

-- Терминал 1: Пытаемся заблокировать B1
UPDATE flight_seats SET passenger_name = 'T1-step2' WHERE seat_number = 'B1';
-- Ждём, пока T2 освободит B1...

-- Терминал 2: Пытаемся заблокировать A1
UPDATE flight_seats SET passenger_name = 'T2-step2' WHERE seat_number = 'A1';
-- DEADLOCK! PostgreSQL отменит одну из транзакций:
-- ERROR: deadlock detected

/*
РЕШЕНИЕ: 
1. Всегда блокировать ресурсы в одинаковом порядке
2. Использовать короткие транзакции
3. Использовать SELECT FOR UPDATE NOWAIT или SKIP LOCKED
*/

-- ============================================
-- ДЕМОНСТРАЦИЯ 5: SELECT FOR UPDATE SKIP LOCKED
-- Сценарий: Параллельная обработка очереди
-- ============================================

-- Создаём очередь задач
DROP TABLE IF EXISTS task_queue;
CREATE TABLE task_queue (
    task_id SERIAL PRIMARY KEY,
    task_data TEXT NOT NULL,
    status VARCHAR(20) NOT NULL DEFAULT 'pending',
    worker_id INTEGER,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    processed_at TIMESTAMP
);

INSERT INTO task_queue (task_data) VALUES 
    ('Задача 1'), ('Задача 2'), ('Задача 3'), 
    ('Задача 4'), ('Задача 5');

-- Воркер 1:
BEGIN;
SELECT task_id, task_data 
FROM task_queue 
WHERE status = 'pending'
ORDER BY task_id
LIMIT 1
FOR UPDATE SKIP LOCKED;
-- Получает задачу 1, блокирует её

-- Воркер 2 (параллельно):
BEGIN;
SELECT task_id, task_data 
FROM task_queue 
WHERE status = 'pending'
ORDER BY task_id
LIMIT 1
FOR UPDATE SKIP LOCKED;
-- Пропускает заблокированную задачу 1, получает задачу 2

-- Воркер 1: Обрабатывает и завершает
UPDATE task_queue SET status = 'completed', worker_id = 1, processed_at = NOW() 
WHERE task_id = 1;
COMMIT;

-- Воркер 2: Обрабатывает и завершает
UPDATE task_queue SET status = 'completed', worker_id = 2, processed_at = NOW() 
WHERE task_id = 2;
COMMIT;

/*
SKIP LOCKED позволяет воркерам работать параллельно без ожидания,
пропуская уже заблокированные строки.
*/

-- ============================================
-- ОЧИСТКА
-- ============================================
-- DROP TABLE IF EXISTS flight_seats;
-- DROP TABLE IF EXISTS task_queue;
