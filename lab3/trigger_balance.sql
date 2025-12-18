CREATE OR REPLACE FUNCTION trg_check_balance()
RETURNS TRIGGER
LANGUAGE plpgsql
AS '
BEGIN
    IF NEW.balance < 0 THEN
        RAISE EXCEPTION ''Ошибка: баланс не может быть отрицательным'';
    END IF;
    RETURN NEW;
END;
';

CREATE TRIGGER check_balance_before_update
BEFORE UPDATE ON Accounts
FOR EACH ROW
EXECUTE FUNCTION trg_check_balance();

--Пример, где триггер сработает

UPDATE Accounts
SET balance = -100
WHERE account_id = 1;
