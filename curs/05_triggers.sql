-- ============================================
-- Файл: 05_triggers.sql - Триггеры
-- ============================================

-- ============================================
-- ТРИГГЕР: Обновление updated_at при изменении записи
-- ============================================
CREATE OR REPLACE FUNCTION trg_update_timestamp()
RETURNS TRIGGER AS $$
BEGIN
    NEW.updated_at = CURRENT_TIMESTAMP;
    RETURN NEW;
END;
$$ LANGUAGE plpgsql;

-- Применяем ко всем таблицам с updated_at
CREATE TRIGGER trg_airports_updated BEFORE UPDATE ON airports FOR EACH ROW EXECUTE FUNCTION trg_update_timestamp();
CREATE TRIGGER trg_aircrafts_updated BEFORE UPDATE ON aircrafts FOR EACH ROW EXECUTE FUNCTION trg_update_timestamp();
CREATE TRIGGER trg_employees_updated BEFORE UPDATE ON employees FOR EACH ROW EXECUTE FUNCTION trg_update_timestamp();
CREATE TRIGGER trg_passengers_updated BEFORE UPDATE ON passengers FOR EACH ROW EXECUTE FUNCTION trg_update_timestamp();
CREATE TRIGGER trg_services_updated BEFORE UPDATE ON services FOR EACH ROW EXECUTE FUNCTION trg_update_timestamp();
CREATE TRIGGER trg_flights_updated BEFORE UPDATE ON flights FOR EACH ROW EXECUTE FUNCTION trg_update_timestamp();
CREATE TRIGGER trg_bookings_updated BEFORE UPDATE ON bookings FOR EACH ROW EXECUTE FUNCTION trg_update_timestamp();
CREATE TRIGGER trg_tickets_updated BEFORE UPDATE ON tickets FOR EACH ROW EXECUTE FUNCTION trg_update_timestamp();

-- ============================================
-- ТРИГГЕР: Автоматическое обновление доступных мест
-- ============================================
CREATE OR REPLACE FUNCTION trg_update_available_seats()
RETURNS TRIGGER AS $$
BEGIN
    IF TG_OP = 'INSERT' THEN
        IF NEW.class = 'economy' THEN
            UPDATE flights SET available_economy = available_economy - 1 WHERE flight_id = NEW.flight_id;
        ELSE
            UPDATE flights SET available_business = available_business - 1 WHERE flight_id = NEW.flight_id;
        END IF;
        RETURN NEW;
    ELSIF TG_OP = 'DELETE' THEN
        IF OLD.class = 'economy' THEN
            UPDATE flights SET available_economy = available_economy + 1 WHERE flight_id = OLD.flight_id;
        ELSE
            UPDATE flights SET available_business = available_business + 1 WHERE flight_id = OLD.flight_id;
        END IF;
        RETURN OLD;
    ELSIF TG_OP = 'UPDATE' AND OLD.flight_id != NEW.flight_id THEN
        -- Возвращаем место на старый рейс
        IF OLD.class = 'economy' THEN
            UPDATE flights SET available_economy = available_economy + 1 WHERE flight_id = OLD.flight_id;
        ELSE
            UPDATE flights SET available_business = available_business + 1 WHERE flight_id = OLD.flight_id;
        END IF;
        -- Забираем место на новом рейсе
        IF NEW.class = 'economy' THEN
            UPDATE flights SET available_economy = available_economy - 1 WHERE flight_id = NEW.flight_id;
        ELSE
            UPDATE flights SET available_business = available_business - 1 WHERE flight_id = NEW.flight_id;
        END IF;
        RETURN NEW;
    END IF;
    RETURN NEW;
END;
$$ LANGUAGE plpgsql;

CREATE TRIGGER trg_tickets_seats
AFTER INSERT OR DELETE OR UPDATE OF flight_id ON tickets
FOR EACH ROW EXECUTE FUNCTION trg_update_available_seats();

-- ============================================
-- ТРИГГЕР: Проверка доступности мест перед вставкой билета
-- ============================================
CREATE OR REPLACE FUNCTION trg_check_seats_before_insert()
RETURNS TRIGGER AS $$
DECLARE
    seats_available INTEGER;
    flight_status VARCHAR;
BEGIN
    -- Проверяем статус рейса
    SELECT status INTO flight_status FROM flights WHERE flight_id = NEW.flight_id;
    IF flight_status NOT IN ('scheduled', 'delayed') THEN
        RAISE EXCEPTION 'Невозможно забронировать билет на рейс со статусом: %', flight_status;
    END IF;
    
    -- Проверяем наличие мест
    IF NEW.class = 'economy' THEN
        SELECT available_economy INTO seats_available FROM flights WHERE flight_id = NEW.flight_id;
    ELSE
        SELECT available_business INTO seats_available FROM flights WHERE flight_id = NEW.flight_id;
    END IF;
    
    IF seats_available <= 0 THEN
        RAISE EXCEPTION 'Нет доступных мест класса % на рейсе %', NEW.class, NEW.flight_id;
    END IF;
    
    RETURN NEW;
END;
$$ LANGUAGE plpgsql;

CREATE TRIGGER trg_check_seats
BEFORE INSERT ON tickets
FOR EACH ROW EXECUTE FUNCTION trg_check_seats_before_insert();

-- ============================================
-- ТРИГГЕР: Автоматическая генерация номера билета
-- ============================================
CREATE OR REPLACE FUNCTION trg_set_ticket_number()
RETURNS TRIGGER AS $$
BEGIN
    IF NEW.ticket_number IS NULL OR NEW.ticket_number = '' THEN
        NEW.ticket_number := generate_ticket_number(NEW.flight_id);
    END IF;
    RETURN NEW;
END;
$$ LANGUAGE plpgsql;

CREATE TRIGGER trg_ticket_number
BEFORE INSERT ON tickets
FOR EACH ROW EXECUTE FUNCTION trg_set_ticket_number();

-- ============================================
-- ТРИГГЕР: Начисление бонусных миль после регистрации на рейс
-- ============================================
CREATE OR REPLACE FUNCTION trg_add_bonus_miles()
RETURNS TRIGGER AS $$
DECLARE
    v_departure_id INTEGER;
    v_arrival_id INTEGER;
    v_miles INTEGER;
BEGIN
    IF NEW.is_checked_in = TRUE AND (OLD IS NULL OR OLD.is_checked_in = FALSE) THEN
        SELECT departure_airport_id, arrival_airport_id 
        INTO v_departure_id, v_arrival_id
        FROM flights WHERE flight_id = NEW.flight_id;
        
        v_miles := calculate_bonus_miles(v_departure_id, v_arrival_id, NEW.class);
        
        UPDATE passengers 
        SET bonus_miles = bonus_miles + v_miles
        WHERE passenger_id = NEW.passenger_id;
    END IF;
    RETURN NEW;
END;
$$ LANGUAGE plpgsql;

CREATE TRIGGER trg_bonus_miles
AFTER UPDATE OF is_checked_in ON tickets
FOR EACH ROW EXECUTE FUNCTION trg_add_bonus_miles();


-- ============================================
-- ТРИГГЕРЫ АУДИТА
-- ============================================

-- Универсальная функция аудита
CREATE OR REPLACE FUNCTION trg_audit_changes()
RETURNS TRIGGER AS $$
BEGIN
    IF TG_OP = 'INSERT' THEN
        INSERT INTO audit_log (table_name, operation, record_id, new_data)
        VALUES (TG_TABLE_NAME, 'INSERT', NEW.booking_id, to_jsonb(NEW));
        RETURN NEW;
    ELSIF TG_OP = 'UPDATE' THEN
        INSERT INTO audit_log (table_name, operation, record_id, old_data, new_data)
        VALUES (TG_TABLE_NAME, 'UPDATE', NEW.booking_id, to_jsonb(OLD), to_jsonb(NEW));
        RETURN NEW;
    ELSIF TG_OP = 'DELETE' THEN
        INSERT INTO audit_log (table_name, operation, record_id, old_data)
        VALUES (TG_TABLE_NAME, 'DELETE', OLD.booking_id, to_jsonb(OLD));
        RETURN OLD;
    END IF;
    RETURN NULL;
END;
$$ LANGUAGE plpgsql;

-- Аудит bookings
CREATE OR REPLACE FUNCTION trg_audit_bookings()
RETURNS TRIGGER AS $$
BEGIN
    IF TG_OP = 'INSERT' THEN
        INSERT INTO audit_log (table_name, operation, record_id, new_data)
        VALUES ('bookings', 'INSERT', NEW.booking_id, to_jsonb(NEW));
        RETURN NEW;
    ELSIF TG_OP = 'UPDATE' THEN
        INSERT INTO audit_log (table_name, operation, record_id, old_data, new_data)
        VALUES ('bookings', 'UPDATE', NEW.booking_id, to_jsonb(OLD), to_jsonb(NEW));
        RETURN NEW;
    ELSIF TG_OP = 'DELETE' THEN
        INSERT INTO audit_log (table_name, operation, record_id, old_data)
        VALUES ('bookings', 'DELETE', OLD.booking_id, to_jsonb(OLD));
        RETURN OLD;
    END IF;
    RETURN NULL;
END;
$$ LANGUAGE plpgsql;

CREATE TRIGGER trg_bookings_audit
AFTER INSERT OR UPDATE OR DELETE ON bookings
FOR EACH ROW EXECUTE FUNCTION trg_audit_bookings();

-- Аудит tickets
CREATE OR REPLACE FUNCTION trg_audit_tickets()
RETURNS TRIGGER AS $$
BEGIN
    IF TG_OP = 'INSERT' THEN
        INSERT INTO audit_log (table_name, operation, record_id, new_data)
        VALUES ('tickets', 'INSERT', NEW.ticket_id, to_jsonb(NEW));
        RETURN NEW;
    ELSIF TG_OP = 'UPDATE' THEN
        INSERT INTO audit_log (table_name, operation, record_id, old_data, new_data)
        VALUES ('tickets', 'UPDATE', NEW.ticket_id, to_jsonb(OLD), to_jsonb(NEW));
        RETURN NEW;
    ELSIF TG_OP = 'DELETE' THEN
        INSERT INTO audit_log (table_name, operation, record_id, old_data)
        VALUES ('tickets', 'DELETE', OLD.ticket_id, to_jsonb(OLD));
        RETURN OLD;
    END IF;
    RETURN NULL;
END;
$$ LANGUAGE plpgsql;

CREATE TRIGGER trg_tickets_audit
AFTER INSERT OR UPDATE OR DELETE ON tickets
FOR EACH ROW EXECUTE FUNCTION trg_audit_tickets();

-- Аудит flights
CREATE OR REPLACE FUNCTION trg_audit_flights()
RETURNS TRIGGER AS $$
BEGIN
    IF TG_OP = 'INSERT' THEN
        INSERT INTO audit_log (table_name, operation, record_id, new_data)
        VALUES ('flights', 'INSERT', NEW.flight_id, to_jsonb(NEW));
        RETURN NEW;
    ELSIF TG_OP = 'UPDATE' THEN
        INSERT INTO audit_log (table_name, operation, record_id, old_data, new_data)
        VALUES ('flights', 'UPDATE', NEW.flight_id, to_jsonb(OLD), to_jsonb(NEW));
        RETURN NEW;
    ELSIF TG_OP = 'DELETE' THEN
        INSERT INTO audit_log (table_name, operation, record_id, old_data)
        VALUES ('flights', 'DELETE', OLD.flight_id, to_jsonb(OLD));
        RETURN OLD;
    END IF;
    RETURN NULL;
END;
$$ LANGUAGE plpgsql;

CREATE TRIGGER trg_flights_audit
AFTER INSERT OR UPDATE OR DELETE ON flights
FOR EACH ROW EXECUTE FUNCTION trg_audit_flights();

-- Аудит passengers
CREATE OR REPLACE FUNCTION trg_audit_passengers()
RETURNS TRIGGER AS $$
BEGIN
    IF TG_OP = 'INSERT' THEN
        INSERT INTO audit_log (table_name, operation, record_id, new_data)
        VALUES ('passengers', 'INSERT', NEW.passenger_id, to_jsonb(NEW));
        RETURN NEW;
    ELSIF TG_OP = 'UPDATE' THEN
        INSERT INTO audit_log (table_name, operation, record_id, old_data, new_data)
        VALUES ('passengers', 'UPDATE', NEW.passenger_id, to_jsonb(OLD), to_jsonb(NEW));
        RETURN NEW;
    ELSIF TG_OP = 'DELETE' THEN
        INSERT INTO audit_log (table_name, operation, record_id, old_data)
        VALUES ('passengers', 'DELETE', OLD.passenger_id, to_jsonb(OLD));
        RETURN OLD;
    END IF;
    RETURN NULL;
END;
$$ LANGUAGE plpgsql;

CREATE TRIGGER trg_passengers_audit
AFTER INSERT OR UPDATE OR DELETE ON passengers
FOR EACH ROW EXECUTE FUNCTION trg_audit_passengers();
