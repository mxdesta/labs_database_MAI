CREATE OR REPLACE PROCEDURE add_transaction(
    IN p_account_id INT,
    IN p_category_id INT,
    IN p_amount NUMERIC(12,2),
    IN p_description TEXT,
    OUT result_message TEXT
)
LANGUAGE plpgsql
AS '
DECLARE
    v_category_type VARCHAR(10);
BEGIN
    -- Проверка счёта
    IF NOT EXISTS (
        SELECT 1 FROM Accounts WHERE account_id = p_account_id
    ) THEN
        result_message := ''Ошибка: счёт не существует'';
        RETURN;
    END IF;

    -- Получение типа категории
    SELECT type
    INTO v_category_type
    FROM Categories
    WHERE category_id = p_category_id;

    IF v_category_type IS NULL THEN
        result_message := ''Ошибка: категория не существует'';
        RETURN;
    END IF;

    -- Добавление транзакции
    INSERT INTO Transactions(account_id, category_id, amount, description)
    VALUES (p_account_id, p_category_id, p_amount, p_description);

    -- Обновление баланса
    IF v_category_type = ''income'' THEN
        UPDATE Accounts
        SET balance = balance + p_amount
        WHERE account_id = p_account_id;
    ELSE
        UPDATE Accounts
        SET balance = balance - p_amount
        WHERE account_id = p_account_id;
    END IF;

    result_message := ''Транзакция успешно добавлена'';

EXCEPTION
    WHEN foreign_key_violation THEN
        result_message := ''Ошибка связей между таблицами'';
    WHEN OTHERS THEN
        result_message := ''Ошибка: '' || SQLERRM;
END;
';
