CREATE OR REPLACE FUNCTION get_user_total_balance(
    IN p_user_id INT
)
RETURNS NUMERIC(12,2)
LANGUAGE plpgsql
AS '
DECLARE
    total_balance NUMERIC(12,2);
BEGIN
    SELECT COALESCE(SUM(balance), 0)
    INTO total_balance
    FROM Accounts
    WHERE user_id = p_user_id;

    RETURN total_balance;
END;
';
