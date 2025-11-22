-- ===========================================
-- JOIN запросы
-- ===========================================

-- 1. Транзакции с категориями и аккаунтами
SELECT t.transaction_id, t.amount, c.name AS category, a.name AS account
FROM Transactions t
JOIN Categories c ON t.category_id = c.category_id
JOIN Accounts a ON t.account_id = a.account_id;

-- 2. Пользователи и их счета
SELECT u.name, a.account_id, a.name AS account_name, a.balance
FROM Users u
LEFT JOIN Accounts a ON u.user_id = a.user_id;

-- 3. Цели и общая сумма по пользователю
SELECT u.name, g.name AS goal, g.target_amount, g.current_amount
FROM Users u
JOIN Goals g ON u.user_id = g.user_id;
