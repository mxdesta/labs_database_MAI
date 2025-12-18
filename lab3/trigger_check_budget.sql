CREATE OR REPLACE FUNCTION trg_check_budget()
RETURNS TRIGGER
LANGUAGE plpgsql
AS '
DECLARE
    spent NUMERIC;
    limit_val NUMERIC;
    uid INT;
BEGIN
    SELECT user_id
    INTO uid
    FROM Accounts
    WHERE account_id = NEW.account_id;

    SELECT limit_amount
    INTO limit_val
    FROM Budgets
    WHERE user_id = uid
      AND category_id = NEW.category_id
      AND CURRENT_DATE BETWEEN period_start AND period_end;

    IF limit_val IS NOT NULL THEN
        SELECT COALESCE(SUM(amount), 0)
        INTO spent
        FROM Transactions
        WHERE category_id = NEW.category_id;

        IF spent + NEW.amount > limit_val THEN
            RAISE EXCEPTION ''Превышен лимит бюджета'';
        END IF;
    END IF;

    RETURN NEW;
END;
';

CREATE TRIGGER check_budget_before_insert
BEFORE INSERT ON Transactions
FOR EACH ROW
EXECUTE FUNCTION trg_check_budget();

--Можно добавить много транзакций, чтоб превысить бюдже, что логично
--через процедуру add_transaction