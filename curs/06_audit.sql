-- ============================================
-- Файл: 06_audit.sql - Журнал аудита (функции и процедуры)
-- ============================================

-- ============================================
-- ФУНКЦИЯ: Получение истории изменений записи
-- ============================================
CREATE OR REPLACE FUNCTION get_record_history(
    p_table_name VARCHAR,
    p_record_id INTEGER
)
RETURNS TABLE (
    log_id INTEGER,
    operation VARCHAR,
    old_data JSONB,
    new_data JSONB,
    changed_by VARCHAR,
    changed_at TIMESTAMP
) AS $$
BEGIN
    RETURN QUERY
    SELECT 
        al.log_id,
        al.operation,
        al.old_data,
        al.new_data,
        al.changed_by,
        al.changed_at
    FROM audit_log al
    WHERE al.table_name = p_table_name
      AND al.record_id = p_record_id
    ORDER BY al.changed_at DESC;
END;
$$ LANGUAGE plpgsql;

COMMENT ON FUNCTION get_record_history IS 'Возвращает историю изменений конкретной записи';

-- ============================================
-- ФУНКЦИЯ: Статистика аудита за период
-- ============================================
CREATE OR REPLACE FUNCTION get_audit_statistics(
    p_start_date TIMESTAMP,
    p_end_date TIMESTAMP
)
RETURNS TABLE (
    table_name VARCHAR,
    inserts BIGINT,
    updates BIGINT,
    deletes BIGINT,
    total_changes BIGINT
) AS $$
BEGIN
    RETURN QUERY
    SELECT 
        al.table_name::VARCHAR,
        COUNT(*) FILTER (WHERE al.operation = 'INSERT'),
        COUNT(*) FILTER (WHERE al.operation = 'UPDATE'),
        COUNT(*) FILTER (WHERE al.operation = 'DELETE'),
        COUNT(*)
    FROM audit_log al
    WHERE al.changed_at BETWEEN p_start_date AND p_end_date
    GROUP BY al.table_name
    ORDER BY COUNT(*) DESC;
END;
$$ LANGUAGE plpgsql;

COMMENT ON FUNCTION get_audit_statistics IS 'Статистика изменений в БД за период';

-- ============================================
-- ФУНКЦИЯ: Поиск изменений по пользователю
-- ============================================
CREATE OR REPLACE FUNCTION get_changes_by_user(
    p_username VARCHAR,
    p_limit INTEGER DEFAULT 100
)
RETURNS TABLE (
    log_id INTEGER,
    table_name VARCHAR,
    operation VARCHAR,
    record_id INTEGER,
    changed_at TIMESTAMP
) AS $$
BEGIN
    RETURN QUERY
    SELECT 
        al.log_id,
        al.table_name::VARCHAR,
        al.operation,
        al.record_id,
        al.changed_at
    FROM audit_log al
    WHERE al.changed_by = p_username
    ORDER BY al.changed_at DESC
    LIMIT p_limit;
END;
$$ LANGUAGE plpgsql;

-- ============================================
-- VIEW: Последние изменения в системе
-- ============================================
CREATE OR REPLACE VIEW v_recent_audit AS
SELECT 
    log_id,
    table_name,
    operation,
    record_id,
    changed_by,
    changed_at,
    CASE 
        WHEN new_data IS NOT NULL THEN new_data->>'booking_ref'
        ELSE old_data->>'booking_ref'
    END AS booking_ref,
    CASE 
        WHEN new_data IS NOT NULL THEN new_data->>'status'
        ELSE old_data->>'status'
    END AS record_status
FROM audit_log
ORDER BY changed_at DESC
LIMIT 100;

COMMENT ON VIEW v_recent_audit IS 'Последние 100 изменений в системе';

-- ============================================
-- VIEW: Сводка аудита по дням
-- ============================================
CREATE OR REPLACE VIEW v_audit_daily_summary AS
SELECT 
    DATE(changed_at) AS audit_date,
    table_name,
    COUNT(*) FILTER (WHERE operation = 'INSERT') AS inserts,
    COUNT(*) FILTER (WHERE operation = 'UPDATE') AS updates,
    COUNT(*) FILTER (WHERE operation = 'DELETE') AS deletes,
    COUNT(*) AS total
FROM audit_log
WHERE changed_at >= CURRENT_DATE - INTERVAL '30 days'
GROUP BY DATE(changed_at), table_name
ORDER BY audit_date DESC, total DESC;

COMMENT ON VIEW v_audit_daily_summary IS 'Сводка аудита по дням за последние 30 дней';

-- ============================================
-- ПРОЦЕДУРА: Очистка старых записей аудита
-- ============================================
CREATE OR REPLACE PROCEDURE cleanup_old_audit_logs(p_days_to_keep INTEGER DEFAULT 90)
LANGUAGE plpgsql AS $$
DECLARE
    deleted_count INTEGER;
BEGIN
    DELETE FROM audit_log
    WHERE changed_at < CURRENT_TIMESTAMP - (p_days_to_keep || ' days')::INTERVAL;
    
    GET DIAGNOSTICS deleted_count = ROW_COUNT;
    
    RAISE NOTICE 'Удалено % записей аудита старше % дней', deleted_count, p_days_to_keep;
END;
$$;

COMMENT ON PROCEDURE cleanup_old_audit_logs IS 'Удаляет записи аудита старше указанного количества дней';

-- ============================================
-- ПРОЦЕДУРА: Архивирование аудита
-- ============================================
CREATE OR REPLACE PROCEDURE archive_audit_logs(p_days_old INTEGER DEFAULT 30)
LANGUAGE plpgsql AS $$
DECLARE
    archive_table TEXT;
    archived_count INTEGER;
BEGIN
    archive_table := 'audit_log_archive_' || TO_CHAR(CURRENT_DATE, 'YYYYMM');
    
    -- Создаём архивную таблицу если не существует
    EXECUTE format('
        CREATE TABLE IF NOT EXISTS %I (LIKE audit_log INCLUDING ALL)', archive_table);
    
    -- Перемещаем старые записи
    EXECUTE format('
        WITH moved AS (
            DELETE FROM audit_log 
            WHERE changed_at < CURRENT_TIMESTAMP - INTERVAL ''%s days''
            RETURNING *
        )
        INSERT INTO %I SELECT * FROM moved', p_days_old, archive_table);
    
    GET DIAGNOSTICS archived_count = ROW_COUNT;
    RAISE NOTICE 'Архивировано % записей в таблицу %', archived_count, archive_table;
END;
$$;

COMMENT ON PROCEDURE archive_audit_logs IS 'Архивирует старые записи аудита в отдельную таблицу';
