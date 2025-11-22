
-- Сумма расходов пользователя 1
SELECT SUM(amount) AS total_expenses
FROM Transactions
WHERE amount < 0 AND account_id IN (
    SELECT account_id FROM Accounts WHERE user_id = 1
);

-- Средняя сумма транзакций по категориям
SELECT category_id, AVG(amount) AS avg_amount
FROM Transactions
GROUP BY category_id;

-- Количество транзакций у каждого пользователя
SELECT u.user_id, u.name, COUNT(t.transaction_id) AS total_transactions
FROM Users u
LEFT JOIN Accounts a ON u.user_id = a.user_id
LEFT JOIN Transactions t ON a.account_id = t.account_id
GROUP BY u.user_id, u.name;

-- Минимальная и максимальная транзакция
SELECT MIN(amount) AS min_amount, MAX(amount) AS max_amount
FROM Transactions;

-- Категории с расходами > 5000
SELECT c.name, SUM(t.amount) AS total
FROM Categories c
JOIN Transactions t ON c.category_id = t.category_id
WHERE t.amount < 0
GROUP BY c.name
HAVING SUM(t.amount) < -5000;
