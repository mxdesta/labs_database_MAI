-- ============================================
-- Файл: 09_test_data.sql - Тестовые данные
-- Генерация реалистичных данных для БД
-- ============================================

-- ============================================
-- Аэропорты (50+ записей)
-- ============================================
INSERT INTO airports (airport_code, airport_name, city, country, timezone, latitude, longitude) VALUES
('SVO', 'Шереметьево', 'Москва', 'Россия', 'Europe/Moscow', 55.972599, 37.414600),
('DME', 'Домодедово', 'Москва', 'Россия', 'Europe/Moscow', 55.408800, 37.906100),
('VKO', 'Внуково', 'Москва', 'Россия', 'Europe/Moscow', 55.591500, 37.261500),
('LED', 'Пулково', 'Санкт-Петербург', 'Россия', 'Europe/Moscow', 59.800300, 30.262500),
('AER', 'Сочи', 'Сочи', 'Россия', 'Europe/Moscow', 43.449900, 39.956600),
('KZN', 'Казань', 'Казань', 'Россия', 'Europe/Moscow', 55.606200, 49.278700),
('SVX', 'Кольцово', 'Екатеринбург', 'Россия', 'Asia/Yekaterinburg', 56.743100, 60.802700),
('OVB', 'Толмачёво', 'Новосибирск', 'Россия', 'Asia/Novosibirsk', 55.012600, 82.650700),
('VVO', 'Кневичи', 'Владивосток', 'Россия', 'Asia/Vladivostok', 43.398900, 132.148300),
('KRR', 'Пашковский', 'Краснодар', 'Россия', 'Europe/Moscow', 45.034700, 39.170500),
('ROV', 'Платов', 'Ростов-на-Дону', 'Россия', 'Europe/Moscow', 47.493800, 39.924700),
('UFA', 'Уфа', 'Уфа', 'Россия', 'Asia/Yekaterinburg', 54.557500, 55.874400),
('KGD', 'Храброво', 'Калининград', 'Россия', 'Europe/Kaliningrad', 54.890000, 20.592500),
('GOJ', 'Стригино', 'Нижний Новгород', 'Россия', 'Europe/Moscow', 56.230100, 43.784000),
('KUF', 'Курумоч', 'Самара', 'Россия', 'Europe/Samara', 53.504800, 50.164300),
('CEK', 'Баландино', 'Челябинск', 'Россия', 'Asia/Yekaterinburg', 55.305800, 61.503300),
('PEE', 'Большое Савино', 'Пермь', 'Россия', 'Asia/Yekaterinburg', 57.914500, 56.021200),
('VOG', 'Гумрак', 'Волгоград', 'Россия', 'Europe/Volgograd', 48.782500, 44.345000),
('MRV', 'Минеральные Воды', 'Минеральные Воды', 'Россия', 'Europe/Moscow', 44.225100, 43.081900),
('TJM', 'Рощино', 'Тюмень', 'Россия', 'Asia/Yekaterinburg', 57.189600, 65.324400),
('IKT', 'Иркутск', 'Иркутск', 'Россия', 'Asia/Irkutsk', 52.268000, 104.388900),
('KHV', 'Хабаровск', 'Хабаровск', 'Россия', 'Asia/Vladivostok', 48.528000, 135.188300),
('OMS', 'Омск', 'Омск', 'Россия', 'Asia/Omsk', 54.967000, 73.310500),
('TOF', 'Богашёво', 'Томск', 'Россия', 'Asia/Tomsk', 56.380300, 85.208300),
('BAX', 'Барнаул', 'Барнаул', 'Россия', 'Asia/Barnaul', 53.363800, 83.538500);

-- ============================================
-- Самолёты (30+ записей)
-- ============================================
INSERT INTO aircrafts (registration_number, model, manufacturer, year_manufactured, total_seats, business_seats, economy_seats, range_km, status) VALUES
('RA-89001', 'SSJ-100', 'Sukhoi', 2019, 98, 12, 86, 4578, 'active'),
('RA-89002', 'SSJ-100', 'Sukhoi', 2019, 98, 12, 86, 4578, 'active'),
('RA-89003', 'SSJ-100', 'Sukhoi', 2020, 98, 12, 86, 4578, 'active'),
('RA-89004', 'SSJ-100', 'Sukhoi', 2020, 98, 12, 86, 4578, 'maintenance'),
('RA-73001', 'Boeing 737-800', 'Boeing', 2015, 189, 20, 169, 5765, 'active'),
('RA-73002', 'Boeing 737-800', 'Boeing', 2016, 189, 20, 169, 5765, 'active'),
('RA-73003', 'Boeing 737-800', 'Boeing', 2017, 189, 20, 169, 5765, 'active'),
('RA-73004', 'Boeing 737-800', 'Boeing', 2018, 189, 20, 169, 5765, 'active'),
('RA-73005', 'Boeing 737-800', 'Boeing', 2019, 189, 20, 169, 5765, 'active'),
('VP-BKA', 'Airbus A320', 'Airbus', 2018, 180, 20, 160, 6100, 'active'),
('VP-BKB', 'Airbus A320', 'Airbus', 2019, 180, 20, 160, 6100, 'active'),
('VP-BKC', 'Airbus A320', 'Airbus', 2019, 180, 20, 160, 6100, 'active'),
('VP-BKD', 'Airbus A320', 'Airbus', 2020, 180, 20, 160, 6100, 'active'),
('VP-BLA', 'Airbus A321', 'Airbus', 2017, 220, 28, 192, 5950, 'active'),
('VP-BLB', 'Airbus A321', 'Airbus', 2018, 220, 28, 192, 5950, 'active'),
('VP-BLC', 'Airbus A321', 'Airbus', 2019, 220, 28, 192, 5950, 'active'),
('VP-BWA', 'Boeing 777-300ER', 'Boeing', 2014, 402, 42, 360, 13650, 'active'),
('VP-BWB', 'Boeing 777-300ER', 'Boeing', 2015, 402, 42, 360, 13650, 'active'),
('VP-BWC', 'Boeing 777-300ER', 'Boeing', 2016, 402, 42, 360, 13650, 'active'),
('VP-BXA', 'Airbus A350-900', 'Airbus', 2020, 316, 36, 280, 15000, 'active');

-- ============================================
-- Услуги (15+ записей)
-- ============================================
INSERT INTO services (service_code, service_name, description, category, price) VALUES
('BAG23', 'Багаж 23 кг', 'Дополнительное место багажа до 23 кг', 'baggage', 2500.00),
('BAG32', 'Багаж 32 кг', 'Дополнительное место багажа до 32 кг', 'baggage', 4000.00),
('MEAL1', 'Горячее питание', 'Горячее блюдо на выбор', 'meal', 800.00),
('MEAL2', 'Премиум питание', 'Расширенное меню с напитками', 'meal', 1500.00),
('SEAT1', 'Выбор места', 'Выбор места в салоне', 'seat', 500.00),
('SEAT2', 'Место у окна', 'Гарантированное место у окна', 'seat', 800.00),
('SEAT3', 'Место с доп. пространством', 'Место у аварийного выхода', 'seat', 1500.00),
('INS1', 'Страховка базовая', 'Базовая страховка от невылета', 'insurance', 500.00),
('INS2', 'Страховка расширенная', 'Расширенная страховка', 'insurance', 1200.00),
('LNG1', 'Бизнес-зал', 'Доступ в бизнес-зал', 'lounge', 3000.00),
('PET1', 'Перевозка животного', 'Перевозка животного в салоне', 'other', 5000.00),
('WIFI', 'Wi-Fi на борту', 'Доступ к интернету во время полёта', 'other', 1000.00),
('PRIO', 'Приоритетная посадка', 'Приоритетная посадка на борт', 'other', 700.00),
('BABY', 'Детская люлька', 'Люлька для младенца', 'other', 0.00),
('WCHR', 'Инвалидная коляска', 'Помощь с инвалидной коляской', 'other', 0.00);


-- ============================================
-- Сотрудники (100+ записей)
-- ============================================
INSERT INTO employees (employee_number, first_name, last_name, position, department, hire_date, birth_date, email, phone, salary) VALUES
('EMP001', 'Александр', 'Петров', 'pilot', 'flight_ops', '2015-03-15', '1980-05-20', 'petrov@airline.ru', '+79161234501', 250000.00),
('EMP002', 'Сергей', 'Иванов', 'pilot', 'flight_ops', '2016-06-01', '1982-08-12', 'ivanov@airline.ru', '+79161234502', 250000.00),
('EMP003', 'Дмитрий', 'Сидоров', 'copilot', 'flight_ops', '2018-01-10', '1988-03-25', 'sidorov@airline.ru', '+79161234503', 180000.00),
('EMP004', 'Михаил', 'Козлов', 'copilot', 'flight_ops', '2019-04-20', '1990-11-08', 'kozlov@airline.ru', '+79161234504', 180000.00),
('EMP005', 'Анна', 'Морозова', 'flight_attendant', 'cabin_crew', '2017-09-01', '1992-07-15', 'morozova@airline.ru', '+79161234505', 85000.00),
('EMP006', 'Елена', 'Волкова', 'flight_attendant', 'cabin_crew', '2018-02-15', '1994-01-22', 'volkova@airline.ru', '+79161234506', 85000.00),
('EMP007', 'Ольга', 'Соколова', 'flight_attendant', 'cabin_crew', '2019-05-10', '1995-09-30', 'sokolova@airline.ru', '+79161234507', 80000.00),
('EMP008', 'Мария', 'Новикова', 'flight_attendant', 'cabin_crew', '2020-01-20', '1996-04-18', 'novikova@airline.ru', '+79161234508', 75000.00),
('EMP009', 'Татьяна', 'Федорова', 'purser', 'cabin_crew', '2014-08-01', '1985-12-05', 'fedorova@airline.ru', '+79161234509', 120000.00),
('EMP010', 'Наталья', 'Михайлова', 'purser', 'cabin_crew', '2015-11-15', '1987-06-28', 'mikhailova@airline.ru', '+79161234510', 120000.00),
('EMP011', 'Андрей', 'Кузнецов', 'pilot', 'flight_ops', '2014-02-01', '1978-09-14', 'kuznetsov@airline.ru', '+79161234511', 280000.00),
('EMP012', 'Владимир', 'Попов', 'pilot', 'flight_ops', '2013-07-20', '1975-04-03', 'popov@airline.ru', '+79161234512', 300000.00),
('EMP013', 'Игорь', 'Васильев', 'copilot', 'flight_ops', '2020-03-01', '1991-02-17', 'vasiliev@airline.ru', '+79161234513', 170000.00),
('EMP014', 'Павел', 'Николаев', 'copilot', 'flight_ops', '2021-01-15', '1993-10-25', 'nikolaev@airline.ru', '+79161234514', 160000.00),
('EMP015', 'Виктор', 'Смирнов', 'ground_staff', 'ground_ops', '2016-04-10', '1984-07-08', 'smirnov@airline.ru', '+79161234515', 65000.00),
('EMP016', 'Роман', 'Орлов', 'ground_staff', 'ground_ops', '2017-08-25', '1986-11-19', 'orlov@airline.ru', '+79161234516', 65000.00),
('EMP017', 'Евгений', 'Лебедев', 'manager', 'management', '2012-01-10', '1976-03-12', 'lebedev@airline.ru', '+79161234517', 200000.00),
('EMP018', 'Алексей', 'Семенов', 'manager', 'management', '2013-05-20', '1979-08-24', 'semenov@airline.ru', '+79161234518', 180000.00),
('EMP019', 'Константин', 'Егоров', 'ground_staff', 'maintenance', '2015-09-15', '1983-01-30', 'egorov@airline.ru', '+79161234519', 90000.00),
('EMP020', 'Денис', 'Павлов', 'ground_staff', 'maintenance', '2016-12-01', '1985-06-07', 'pavlov@airline.ru', '+79161234520', 90000.00);

-- Генерация дополнительных сотрудников
DO $$
DECLARE
    i INTEGER;
    positions TEXT[] := ARRAY['pilot', 'copilot', 'flight_attendant', 'ground_staff'];
    departments TEXT[] := ARRAY['flight_ops', 'cabin_crew', 'ground_ops', 'maintenance'];
    first_names TEXT[] := ARRAY['Иван', 'Петр', 'Николай', 'Артем', 'Максим', 'Кирилл', 'Антон', 'Олег', 'Юрий', 'Борис'];
    last_names TEXT[] := ARRAY['Белов', 'Черных', 'Зайцев', 'Медведев', 'Волков', 'Лисицын', 'Орлов', 'Соловьев', 'Воробьев', 'Голубев'];
BEGIN
    FOR i IN 21..100 LOOP
        INSERT INTO employees (employee_number, first_name, last_name, position, department, hire_date, birth_date, email, phone, salary)
        VALUES (
            'EMP' || LPAD(i::TEXT, 3, '0'),
            first_names[1 + (i % 10)],
            last_names[1 + (i % 10)],
            positions[1 + (i % 4)],
            departments[1 + (i % 4)],
            '2015-01-01'::DATE + (random() * 3000)::INTEGER,
            '1970-01-01'::DATE + (random() * 12000)::INTEGER,
            'emp' || i || '@airline.ru',
            '+7916' || LPAD((1000000 + i * 1000)::TEXT, 7, '0'),
            50000 + (random() * 200000)::INTEGER
        );
    END LOOP;
END $$;


-- ============================================
-- Пассажиры (1000 записей)
-- ============================================
DO $$
DECLARE
    i INTEGER;
    first_names_m TEXT[] := ARRAY['Александр', 'Сергей', 'Дмитрий', 'Андрей', 'Михаил', 'Иван', 'Максим', 'Артем', 'Никита', 'Евгений', 'Владимир', 'Алексей', 'Павел', 'Роман', 'Денис', 'Кирилл', 'Игорь', 'Олег', 'Виктор', 'Николай'];
    first_names_f TEXT[] := ARRAY['Анна', 'Мария', 'Елена', 'Ольга', 'Наталья', 'Татьяна', 'Екатерина', 'Светлана', 'Ирина', 'Юлия', 'Дарья', 'Алина', 'Виктория', 'Полина', 'Ксения', 'Валерия', 'Анастасия', 'Марина', 'Людмила', 'Галина'];
    last_names TEXT[] := ARRAY['Иванов', 'Петров', 'Сидоров', 'Козлов', 'Новиков', 'Морозов', 'Волков', 'Соколов', 'Федоров', 'Михайлов', 'Кузнецов', 'Попов', 'Васильев', 'Николаев', 'Смирнов', 'Орлов', 'Лебедев', 'Семенов', 'Егоров', 'Павлов'];
    gender CHAR(1);
    fname TEXT;
    lname TEXT;
    loyalty TEXT[] := ARRAY['standard', 'standard', 'standard', 'standard', 'silver', 'silver', 'gold', 'platinum'];
BEGIN
    FOR i IN 1..1000 LOOP
        IF random() > 0.5 THEN
            gender := 'M';
            fname := first_names_m[1 + (i % 20)];
            lname := last_names[1 + (i % 20)];
        ELSE
            gender := 'F';
            fname := first_names_f[1 + (i % 20)];
            lname := last_names[1 + (i % 20)] || 'а';
        END IF;
        
        INSERT INTO passengers (first_name, last_name, passport_number, passport_expires, nationality, birth_date, gender, email, phone, bonus_miles, loyalty_status)
        VALUES (
            fname,
            lname,
            '45' || LPAD((10000000 + i)::TEXT, 8, '0'),
            CURRENT_DATE + (365 * (1 + (random() * 9)::INTEGER)),
            'Россия',
            '1950-01-01'::DATE + (random() * 25000)::INTEGER,
            gender,
            'passenger' || i || '@mail.ru',
            '+7' || (900 + (random() * 99)::INTEGER) || LPAD((1000000 + random() * 8999999)::INTEGER::TEXT, 7, '0'),
            (random() * 100000)::INTEGER,
            loyalty[1 + (random() * 7)::INTEGER]
        );
    END LOOP;
END $$;

-- ============================================
-- Рейсы (500+ записей на ближайшие 3 месяца)
-- ============================================
DO $$
DECLARE
    i INTEGER;
    dep_id INTEGER;
    arr_id INTEGER;
    aircraft INTEGER;
    dep_time TIMESTAMP;
    flight_hours DECIMAL;
    base_pr DECIMAL;
    ac_economy INTEGER;
    ac_business INTEGER;
BEGIN
    FOR i IN 1..600 LOOP
        -- Случайные аэропорты (не одинаковые)
        dep_id := 1 + (random() * 24)::INTEGER;
        arr_id := 1 + (random() * 24)::INTEGER;
        WHILE arr_id = dep_id LOOP
            arr_id := 1 + (random() * 24)::INTEGER;
        END LOOP;
        
        -- Случайный самолёт
        aircraft := 1 + (random() * 19)::INTEGER;
        
        -- Получаем количество мест
        SELECT economy_seats, business_seats INTO ac_economy, ac_business
        FROM aircrafts WHERE aircraft_id = aircraft;
        
        -- Время вылета в ближайшие 90 дней
        dep_time := CURRENT_TIMESTAMP + ((random() * 90)::INTEGER || ' days')::INTERVAL + 
                    ((random() * 23)::INTEGER || ' hours')::INTERVAL;
        
        -- Длительность полёта 1-10 часов
        flight_hours := 1 + (random() * 9);
        
        -- Базовая цена
        base_pr := 3000 + (random() * 25000);
        
        INSERT INTO flights (flight_number, aircraft_id, departure_airport_id, arrival_airport_id,
                            scheduled_departure, scheduled_arrival, base_price, business_price,
                            available_economy, available_business, status)
        VALUES (
            'SU' || LPAD((1000 + i)::TEXT, 4, '0'),
            aircraft,
            dep_id,
            arr_id,
            dep_time,
            dep_time + (flight_hours || ' hours')::INTERVAL,
            base_pr,
            base_pr * 2.5,
            ac_economy,
            ac_business,
            CASE 
                WHEN dep_time < CURRENT_TIMESTAMP THEN 'arrived'
                WHEN dep_time < CURRENT_TIMESTAMP + INTERVAL '2 hours' THEN 'boarding'
                ELSE 'scheduled'
            END
        );
    END LOOP;
END $$;


-- ============================================
-- Назначение экипажа на рейсы
-- ============================================
DO $$
DECLARE
    f RECORD;
    pilot_id INTEGER;
    copilot_id INTEGER;
    attendant_id INTEGER;
BEGIN
    FOR f IN SELECT flight_id FROM flights LIMIT 300 LOOP
        -- Назначаем пилота
        SELECT employee_id INTO pilot_id FROM employees 
        WHERE position = 'pilot' AND is_active = TRUE 
        ORDER BY random() LIMIT 1;
        
        INSERT INTO flight_crew (flight_id, employee_id, role, is_captain)
        VALUES (f.flight_id, pilot_id, 'pilot', TRUE)
        ON CONFLICT DO NOTHING;
        
        -- Назначаем второго пилота
        SELECT employee_id INTO copilot_id FROM employees 
        WHERE position = 'copilot' AND is_active = TRUE 
        ORDER BY random() LIMIT 1;
        
        INSERT INTO flight_crew (flight_id, employee_id, role, is_captain)
        VALUES (f.flight_id, copilot_id, 'copilot', FALSE)
        ON CONFLICT DO NOTHING;
        
        -- Назначаем 2-3 бортпроводника
        FOR attendant_id IN 
            SELECT employee_id FROM employees 
            WHERE position = 'flight_attendant' AND is_active = TRUE 
            ORDER BY random() LIMIT 2 + (random() * 2)::INTEGER
        LOOP
            INSERT INTO flight_crew (flight_id, employee_id, role, is_captain)
            VALUES (f.flight_id, attendant_id, 'flight_attendant', FALSE)
            ON CONFLICT DO NOTHING;
        END LOOP;
    END LOOP;
END $$;

-- ============================================
-- Бронирования и билеты (5000+ записей)
-- ============================================
DO $$
DECLARE
    i INTEGER;
    pass_id INTEGER;
    fl_id INTEGER;
    book_id INTEGER;
    ticket_class VARCHAR(20);
    fl_price DECIMAL;
    booking_code CHAR(6);
    chars TEXT := 'ABCDEFGHIJKLMNOPQRSTUVWXYZ0123456789';
BEGIN
    FOR i IN 1..5500 LOOP
        -- Случайный пассажир
        pass_id := 1 + (random() * 999)::INTEGER;
        
        -- Случайный рейс со свободными местами
        SELECT flight_id INTO fl_id FROM flights 
        WHERE available_economy > 0 AND status = 'scheduled'
        ORDER BY random() LIMIT 1;
        
        IF fl_id IS NULL THEN
            CONTINUE;
        END IF;
        
        -- Генерируем код бронирования
        booking_code := '';
        FOR j IN 1..6 LOOP
            booking_code := booking_code || substr(chars, floor(random() * length(chars) + 1)::INTEGER, 1);
        END LOOP;
        
        -- Класс билета (90% эконом, 10% бизнес)
        IF random() > 0.9 THEN
            ticket_class := 'business';
            SELECT business_price INTO fl_price FROM flights WHERE flight_id = fl_id;
        ELSE
            ticket_class := 'economy';
            SELECT base_price INTO fl_price FROM flights WHERE flight_id = fl_id;
        END IF;
        
        -- Создаём бронирование
        BEGIN
            INSERT INTO bookings (booking_ref, passenger_id, contact_email, contact_phone, total_amount, payment_status, status)
            VALUES (
                booking_code,
                pass_id,
                'passenger' || pass_id || '@mail.ru',
                '+79001234567',
                fl_price,
                CASE WHEN random() > 0.1 THEN 'paid' ELSE 'pending' END,
                CASE WHEN random() > 0.05 THEN 'confirmed' ELSE 'cancelled' END
            )
            RETURNING booking_id INTO book_id;
            
            -- Создаём билет (триггер сгенерирует номер и обновит места)
            INSERT INTO tickets (ticket_number, booking_id, flight_id, passenger_id, class, price, baggage_weight, is_checked_in)
            VALUES (
                'TKT-' || booking_code || '-' || LPAD(i::TEXT, 6, '0'),
                book_id,
                fl_id,
                pass_id,
                ticket_class,
                fl_price,
                CASE WHEN random() > 0.7 THEN 32 ELSE 23 END,
                random() > 0.7
            );
        EXCEPTION WHEN OTHERS THEN
            -- Пропускаем ошибки (дубликаты и т.д.)
            NULL;
        END;
    END LOOP;
END $$;

-- ============================================
-- Дополнительные услуги к билетам
-- ============================================
DO $$
DECLARE
    t RECORD;
    svc_id INTEGER;
BEGIN
    -- Добавляем услуги к ~30% билетов
    FOR t IN SELECT ticket_id FROM tickets ORDER BY random() LIMIT 1500 LOOP
        -- Случайная услуга
        SELECT service_id INTO svc_id FROM services WHERE is_active = TRUE ORDER BY random() LIMIT 1;
        
        INSERT INTO ticket_services (ticket_id, service_id, quantity, price)
        SELECT t.ticket_id, svc_id, 1, price FROM services WHERE service_id = svc_id
        ON CONFLICT DO NOTHING;
    END LOOP;
END $$;

-- ============================================
-- Обновление статистики
-- ============================================
ANALYZE airports;
ANALYZE aircrafts;
ANALYZE employees;
ANALYZE passengers;
ANALYZE services;
ANALYZE flights;
ANALYZE flight_crew;
ANALYZE bookings;
ANALYZE tickets;
ANALYZE ticket_services;
