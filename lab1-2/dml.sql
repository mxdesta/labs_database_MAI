-- Добавляем новый счёт пользователю №1
INSERT INTO Accounts (user_id, name, balance, account_type)
VALUES (1, 'Евросчет', 300.00, 'foreign');

-- Обновляем баланс на счёте
UPDATE Accounts
SET balance = balance + 5000
WHERE account_id = 1;

-- Пользователь накопил на цель
UPDATE Goals
SET current_amount = current_amount + 10000
WHERE goal_id = 1;

-- Удаляем транзакции с отрицательной суммой больше -5000
DELETE FROM Transactions
WHERE amount < -5000;

-- Удаляем бюджет с маленьким лимитом
DELETE FROM Budgets
WHERE limit_amount < 3000;
