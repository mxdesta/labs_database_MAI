--------------------------------------------------
-- 1. Поиск по диапазону значений (date)
--------------------------------------------------

EXPLAIN ANALYZE
SELECT *
FROM Transactions
WHERE date BETWEEN '2024-01-01' AND '2024-06-01';

CREATE INDEX IF NOT EXISTS idx_transactions_date
ON Transactions(date);

EXPLAIN ANALYZE
SELECT *
FROM Transactions
WHERE date BETWEEN '2024-01-01' AND '2024-06-01';


--------------------------------------------------
-- 2. Фильтрация и сортировка по тексту
--------------------------------------------------

EXPLAIN ANALYZE
SELECT name, balance
FROM Accounts
WHERE account_type = 'savings'
ORDER BY balance DESC;

CREATE INDEX IF NOT EXISTS idx_accounts_type_balance
ON Accounts(account_type, balance DESC);

EXPLAIN ANALYZE
SELECT name, balance
FROM Accounts
WHERE account_type = 'savings'
ORDER BY balance DESC;


--------------------------------------------------
-- 3. Поиск по подстроке LIKE
--------------------------------------------------

EXPLAIN ANALYZE
SELECT *
FROM Transactions
WHERE description LIKE '%shop%';

CREATE EXTENSION IF NOT EXISTS pg_trgm;

CREATE INDEX IF NOT EXISTS idx_transactions_description_trgm
ON Transactions
USING GIN (description gin_trgm_ops);

EXPLAIN ANALYZE
SELECT *
FROM Transactions
WHERE description LIKE '%shop%';
