-- ============================================
-- Файл: 07_batch_load.sql - Батчевая загрузка данных с логированием ошибок
-- ============================================

-- ============================================
-- ПРОЦЕДУРА: Батчевая загрузка пассажиров
-- ============================================
CREATE OR REPLACE PROCEDURE batch_load_passengers(
    p_batch_id UUID DEFAULT gen_random_uuid(),
    p_source_table VARCHAR DEFAULT 'tmp_passengers_load'
)
LANGUAGE plpgsql AS $$
DECLARE
    rec RECORD;
    success_count INTEGER := 0;
    error_count INTEGER := 0;
    row_num INTEGER := 0;
BEGIN
    RAISE NOTICE 'Начало загрузки пассажиров. Batch ID: %', p_batch_id;
    
    FOR rec IN EXECUTE format('SELECT * FROM %I', p_source_table) LOOP
        row_num := row_num + 1;
        BEGIN
            INSERT INTO passengers (first_name, last_name, passport_number, birth_date, nationality, email, phone)
            VALUES (rec.first_name, rec.last_name, rec.passport_number, rec.birth_date, 
                    COALESCE(rec.nationality, 'Россия'), rec.email, rec.phone);
            
            success_count := success_count + 1;
        EXCEPTION WHEN OTHERS THEN
            INSERT INTO load_errors (batch_id, source_table, row_number, error_code, error_message, error_data)
            VALUES (
                p_batch_id,
                'passengers',
                row_num,
                SQLSTATE,
                SQLERRM,
                jsonb_build_object(
                    'first_name', rec.first_name,
                    'last_name', rec.last_name,
                    'passport_number', rec.passport_number
                )
            );
            error_count := error_count + 1;
        END;
    END LOOP;
    
    RAISE NOTICE 'Загрузка завершена. Успешно: %, Ошибок: %', success_count, error_count;
END;
$$;

COMMENT ON PROCEDURE batch_load_passengers IS 'Батчевая загрузка пассажиров с логированием ошибок';

-- ============================================
-- ПРОЦЕДУРА: Батчевая загрузка рейсов
-- ============================================
CREATE OR REPLACE PROCEDURE batch_load_flights(
    p_batch_id UUID DEFAULT gen_random_uuid(),
    p_source_table VARCHAR DEFAULT 'tmp_flights_load'
)
LANGUAGE plpgsql AS $$
DECLARE
    rec RECORD;
    v_departure_id INTEGER;
    v_arrival_id INTEGER;
    v_aircraft_id INTEGER;
    v_economy_seats INTEGER;
    v_business_seats INTEGER;
    success_count INTEGER := 0;
    error_count INTEGER := 0;
    row_num INTEGER := 0;
BEGIN
    RAISE NOTICE 'Начало загрузки рейсов. Batch ID: %', p_batch_id;
    
    FOR rec IN EXECUTE format('SELECT * FROM %I', p_source_table) LOOP
        row_num := row_num + 1;
        BEGIN
            -- Получаем ID аэропортов
            SELECT airport_id INTO v_departure_id 
            FROM airports WHERE airport_code = rec.departure_code;
            
            SELECT airport_id INTO v_arrival_id 
            FROM airports WHERE airport_code = rec.arrival_code;
            
            -- Получаем ID и места самолёта
            SELECT aircraft_id, economy_seats, business_seats 
            INTO v_aircraft_id, v_economy_seats, v_business_seats
            FROM aircrafts WHERE registration_number = rec.aircraft_reg
            LIMIT 1;
            
            IF v_departure_id IS NULL THEN
                RAISE EXCEPTION 'Аэропорт вылета не найден: %', rec.departure_code;
            END IF;
            
            IF v_arrival_id IS NULL THEN
                RAISE EXCEPTION 'Аэропорт прилёта не найден: %', rec.arrival_code;
            END IF;
            
            IF v_aircraft_id IS NULL THEN
                RAISE EXCEPTION 'Самолёт не найден: %', rec.aircraft_reg;
            END IF;
            
            INSERT INTO flights (flight_number, aircraft_id, departure_airport_id, arrival_airport_id,
                                scheduled_departure, scheduled_arrival, base_price, business_price,
                                available_economy, available_business)
            VALUES (
                rec.flight_number, 
                v_aircraft_id, 
                v_departure_id, 
                v_arrival_id,
                rec.scheduled_departure, 
                rec.scheduled_arrival, 
                rec.base_price,
                rec.base_price * 2.5,
                v_economy_seats,
                v_business_seats
            );
            
            success_count := success_count + 1;
        EXCEPTION WHEN OTHERS THEN
            INSERT INTO load_errors (batch_id, source_table, row_number, error_code, error_message, error_data)
            VALUES (
                p_batch_id,
                'flights',
                row_num,
                SQLSTATE,
                SQLERRM,
                jsonb_build_object(
                    'flight_number', rec.flight_number,
                    'departure_code', rec.departure_code,
                    'arrival_code', rec.arrival_code,
                    'aircraft_reg', rec.aircraft_reg
                )
            );
            error_count := error_count + 1;
        END;
    END LOOP;
    
    RAISE NOTICE 'Загрузка завершена. Успешно: %, Ошибок: %', success_count, error_count;
END;
$$;

COMMENT ON PROCEDURE batch_load_flights IS 'Батчевая загрузка рейсов с логированием ошибок';

-- ============================================
-- ФУНКЦИЯ: Получение ошибок загрузки по batch_id
-- ============================================
CREATE OR REPLACE FUNCTION get_batch_errors(p_batch_id UUID)
RETURNS TABLE (
    error_id INTEGER,
    source_table VARCHAR,
    row_number INTEGER,
    error_code VARCHAR,
    error_message TEXT,
    error_data JSONB,
    created_at TIMESTAMP
) AS $$
BEGIN
    RETURN QUERY
    SELECT 
        le.error_id, 
        le.source_table, 
        le.row_number,
        le.error_code,
        le.error_message, 
        le.error_data, 
        le.created_at
    FROM load_errors le
    WHERE le.batch_id = p_batch_id
    ORDER BY le.row_number;
END;
$$ LANGUAGE plpgsql;

COMMENT ON FUNCTION get_batch_errors IS 'Возвращает ошибки загрузки для указанного batch';

-- ============================================
-- ФУНКЦИЯ: Статистика загрузок
-- ============================================
CREATE OR REPLACE FUNCTION get_batch_statistics(p_days INTEGER DEFAULT 7)
RETURNS TABLE (
    batch_date DATE,
    source_table VARCHAR,
    total_errors BIGINT,
    unique_error_codes BIGINT
) AS $$
BEGIN
    RETURN QUERY
    SELECT 
        DATE(le.created_at),
        le.source_table,
        COUNT(*),
        COUNT(DISTINCT le.error_code)
    FROM load_errors le
    WHERE le.created_at >= CURRENT_DATE - p_days
    GROUP BY DATE(le.created_at), le.source_table
    ORDER BY DATE(le.created_at) DESC;
END;
$$ LANGUAGE plpgsql;

-- ============================================
-- VIEW: Последние ошибки загрузки
-- ============================================
CREATE OR REPLACE VIEW v_recent_load_errors AS
SELECT 
    error_id,
    batch_id,
    source_table,
    row_number,
    error_code,
    error_message,
    error_data,
    created_at
FROM load_errors
ORDER BY created_at DESC
LIMIT 100;

COMMENT ON VIEW v_recent_load_errors IS 'Последние 100 ошибок загрузки';

-- ============================================
-- Пример создания временных таблиц для загрузки
-- ============================================
/*
-- Временная таблица для загрузки пассажиров
CREATE TEMP TABLE tmp_passengers_load (
    first_name VARCHAR(50),
    last_name VARCHAR(50),
    passport_number VARCHAR(20),
    birth_date DATE,
    nationality VARCHAR(50),
    email VARCHAR(100),
    phone VARCHAR(20)
);

-- Загрузка данных из CSV
COPY tmp_passengers_load FROM '/path/to/passengers.csv' WITH CSV HEADER;

-- Запуск батчевой загрузки
CALL batch_load_passengers();

-- Проверка ошибок
SELECT * FROM v_recent_load_errors;
*/
