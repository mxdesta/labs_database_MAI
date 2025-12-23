--------------------------------------------------
-- READ COMMITTED (по умолчанию)
--------------------------------------------------

BEGIN ISOLATION LEVEL READ COMMITTED;
SELECT balance FROM Accounts WHERE account_id = 1;
COMMIT;


--------------------------------------------------
-- REPEATABLE READ
--------------------------------------------------

BEGIN ISOLATION LEVEL REPEATABLE READ;
SELECT balance FROM Accounts WHERE account_id = 1;
SELECT balance FROM Accounts WHERE account_id = 1;
COMMIT;


--------------------------------------------------
-- SERIALIZABLE
--------------------------------------------------

BEGIN ISOLATION LEVEL SERIALIZABLE;
SELECT * FROM Transactions WHERE amount > 1000;
SELECT * FROM Transactions WHERE amount > 1000;
COMMIT;
