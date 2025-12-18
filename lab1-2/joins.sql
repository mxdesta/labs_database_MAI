-- Транзакции с категориями и аккаунтами
SELECT t.transaction_id, t.amount, c.name AS category, a.name AS account
FROM Transactions t
JOIN Categories c USING(category_id)
JOIN Accounts a ON t.account_id = a.account_id;

-- Пользователи и их счета
SELECT u.name, a.account_id, a.name AS account_name, a.balance
FROM Users u
LEFT JOIN Accounts a USING(user_id);

-- Цели и общая сумма по пользователю
SELECT u.name, g.name AS goal, g.target_amount, g.current_amount
FROM Users u
JOIN Goals g USING(user_id);
