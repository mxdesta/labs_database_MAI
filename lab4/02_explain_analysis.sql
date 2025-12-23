--------------------------------------------------
-- Запрос 1: JOIN + фильтрация
--------------------------------------------------

EXPLAIN ANALYZE
SELECT u.name, a.name, a.balance
FROM Users u
JOIN Accounts a ON u.user_id = a.user_id
WHERE a.balance > 1000;

CREATE INDEX IF NOT EXISTS idx_accounts_user_balance
ON Accounts(user_id, balance);

EXPLAIN ANALYZE
SELECT u.name, a.name, a.balance
FROM Users u
JOIN Accounts a ON u.user_id = a.user_id
WHERE a.balance > 1000;


--------------------------------------------------
-- Запрос 2: Агрегация + GROUP BY
--------------------------------------------------

EXPLAIN ANALYZE
SELECT c.name, SUM(t.amount)
FROM Transactions t
JOIN Categories c ON t.category_id = c.category_id
GROUP BY c.name;

CREATE INDEX IF NOT EXISTS idx_transactions_category
ON Transactions(category_id);

EXPLAIN ANALYZE
SELECT c.name, SUM(t.amount)
FROM Transactions t
JOIN Categories c ON t.category_id = c.category_id
GROUP BY c.name;


--------------------------------------------------
-- Запрос 3: JOIN + сортировка
--------------------------------------------------

EXPLAIN ANALYZE
SELECT u.name, t.amount, t.date
FROM Users u
JOIN Accounts a ON u.user_id = a.user_id
JOIN Transactions t ON a.account_id = t.account_id
ORDER BY t.date DESC;

CREATE INDEX IF NOT EXISTS idx_transactions_date_desc
ON Transactions(date DESC);

EXPLAIN ANALYZE
SELECT u.name, t.amount, t.date
FROM Users u
JOIN Accounts a ON u.user_id = a.user_id
JOIN Transactions t ON a.account_id = t.account_id
ORDER BY t.date DESC;
