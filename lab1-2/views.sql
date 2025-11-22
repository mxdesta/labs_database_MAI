-- Сводка расходов по категориям
CREATE VIEW expense_summary AS
SELECT c.name AS category, SUM(t.amount) AS total_expense
FROM Categories c
JOIN Transactions t ON c.category_id = t.category_id
WHERE t.amount < 0
GROUP BY c.name;

-- Балансы пользователей
CREATE VIEW user_balance AS
SELECT u.user_id, u.name, SUM(a.balance) AS total_balance
FROM Users u
JOIN Accounts a ON u.user_id = a.user_id
GROUP BY u.user_id, u.name;

-- Детальная история транзакций
CREATE VIEW transaction_details AS
SELECT t.transaction_id, t.amount, t.date,
       u.name AS user_name, a.name AS account_name, c.name AS category_name
FROM Transactions t
JOIN Accounts a ON t.account_id = a.account_id
JOIN Users u ON a.user_id = u.user_id
LEFT JOIN Categories c ON t.category_id = c.category_id;
