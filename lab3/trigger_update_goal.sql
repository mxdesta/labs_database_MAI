CREATE OR REPLACE FUNCTION trg_update_goal()
RETURNS TRIGGER
LANGUAGE plpgsql
AS '
DECLARE
    v_category_type VARCHAR(10);
BEGIN
    -- должны рассматривать только доходы по сути
    SELECT type
    INTO v_category_type
    FROM Categories
    WHERE category_id = NEW.category_id;

    IF v_category_type = ''income'' THEN
        UPDATE Goals
        SET current_amount = current_amount + NEW.amount
        WHERE goal_id = (
            SELECT goal_id
            FROM Goals
            WHERE user_id = (
                SELECT user_id
                FROM Accounts
                WHERE account_id = NEW.account_id
            )
            ORDER BY deadline
            LIMIT 1
        );
    END IF;

    RETURN NEW;
END;
';

CREATE TRIGGER update_goal_after_transaction
AFTER INSERT ON Transactions
FOR EACH ROW
EXECUTE FUNCTION trg_update_goal();
