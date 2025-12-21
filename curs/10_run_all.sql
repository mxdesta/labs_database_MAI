-- ============================================
-- Файл: 10_run_all.sql - Скрипт запуска всех файлов
-- ============================================

-- Запуск в PostgreSQL:
-- psql -U postgres -d airline_db -f 10_run_all.sql

\echo '============================================'
\echo 'Инициализация базы данных авиакомпании'
\echo '============================================'

\echo ''
\echo '>>> 1. Создание структуры БД...'
\i 01_schema.sql

\echo ''
\echo '>>> 2. Создание индексов...'
\i 02_indexes.sql

\echo ''
\echo '>>> 3. Создание представлений...'
\i 03_views.sql

\echo ''
\echo '>>> 4. Создание функций...'
\i 04_functions.sql

\echo ''
\echo '>>> 5. Создание триггеров...'
\i 05_triggers.sql

\echo ''
\echo '>>> 6. Настройка аудита...'
\i 06_audit.sql

\echo ''
\echo '>>> 7. Процедуры батчевой загрузки...'
\i 07_batch_load.sql

\echo ''
\echo '>>> 8. Загрузка тестовых данных...'
\i 09_test_data.sql

\echo ''
\echo '============================================'
\echo 'База данных успешно создана!'
\echo '============================================'

-- Проверка созданных объектов
\echo ''
\echo '=== Таблицы ==='
SELECT tablename, 
       (SELECT COUNT(*) FROM information_schema.columns WHERE table_name = tablename) AS columns
FROM pg_tables 
WHERE schemaname = 'public' 
ORDER BY tablename;

\echo ''
\echo '=== Количество записей ==='
SELECT 'airports' AS table_name, COUNT(*) AS rows FROM airports
UNION ALL SELECT 'aircrafts', COUNT(*) FROM aircrafts
UNION ALL SELECT 'employees', COUNT(*) FROM employees
UNION ALL SELECT 'passengers', COUNT(*) FROM passengers
UNION ALL SELECT 'services', COUNT(*) FROM services
UNION ALL SELECT 'flights', COUNT(*) FROM flights
UNION ALL SELECT 'flight_crew', COUNT(*) FROM flight_crew
UNION ALL SELECT 'bookings', COUNT(*) FROM bookings
UNION ALL SELECT 'tickets', COUNT(*) FROM tickets
UNION ALL SELECT 'ticket_services', COUNT(*) FROM ticket_services
ORDER BY table_name;

\echo ''
\echo '=== Представления ==='
SELECT viewname FROM pg_views WHERE schemaname = 'public';

\echo ''
\echo '=== Функции ==='
SELECT routine_name, routine_type 
FROM information_schema.routines 
WHERE routine_schema = 'public'
ORDER BY routine_type, routine_name;

\echo ''
\echo '=== Триггеры ==='
SELECT tgname AS trigger_name, tgrelid::regclass AS table_name
FROM pg_trigger 
WHERE tgisinternal = false
ORDER BY tgrelid::regclass, tgname;

\echo ''
\echo '=== Индексы ==='
SELECT indexname, tablename
FROM pg_indexes
WHERE schemaname = 'public' AND indexname NOT LIKE '%_pkey'
ORDER BY tablename, indexname;
