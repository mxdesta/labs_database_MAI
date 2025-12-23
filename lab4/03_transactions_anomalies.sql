--------------------------------------------------
-- FIX: синхронизация sequence (устраняет duplicate key)
--------------------------------------------------

SELECT setval(
    pg_get_serial_sequence('transactions', 'transaction_id'),
    COALESCE((SELECT MAX(transaction_id) FROM Transactions), 1)
);

--------------------------------------------------
-- Dirty Read (теоретически)
--------------------------------------------------

-- T1 (окно 1)
BEGIN;
UPDATE Accounts
SET balance = balance - 100
WHERE account_id = 1;
-- без COMMIT

-- T2 (окно 2)
SELECT balance FROM Accounts WHERE account_id = 1;

ROLLBACK;


--------------------------------------------------
-- Non-repeatable Read
--------------------------------------------------

-- T1 (окно 1)
BEGIN ISOLATION LEVEL READ COMMITTED;
SELECT balance FROM Accounts WHERE account_id = 1;
COMMIT;

-- T2 (окно 2)
UPDATE Accounts
SET balance = balance + 50
WHERE account_id = 1;

-- T1 (окно 1)
BEGIN ISOLATION LEVEL READ COMMITTED;
SELECT balance FROM Accounts WHERE account_id = 1;
COMMIT;


--------------------------------------------------
-- Phantom Read
--------------------------------------------------

-- T1 (окно 1)
BEGIN ISOLATION LEVEL READ COMMITTED;
SELECT * FROM Transactions WHERE amount > 1000;
COMMIT;

-- T2 (окно 2)
INSERT INTO Transactions (account_id, amount, description)
VALUES (1, 1500, 'phantom read test');

-- T1 (окно 1)
BEGIN ISOLATION LEVEL READ COMMITTED;
SELECT * FROM Transactions WHERE amount > 1000;
COMMIT;
