-- Insert users
INSERT INTO Users (user_id, name, email, password_hash, currency)
VALUES 
(1, 'Ivan Petrov', 'ivan.petrov@example.com', 'hash123', 'RUB'),
(2, 'Anna Smirnova', 'anna.smirnova@example.com', 'hash456', 'USD');

-- Insert accounts
INSERT INTO Accounts (account_id, user_id, name, balance, account_type)
VALUES
(1, 1, 'Main Account', 55000.00, 'debit'),
(2, 1, 'Cash', 12000.00, 'cash'),
(3, 2, 'Credit Card', 2300.00, 'credit'),
(4, 2, 'Savings', 10500.00, 'savings');

-- Insert categories
INSERT INTO Categories (category_id, user_id, name, type)
VALUES
(1, 1, 'Salary', 'income'),
(2, 1, 'Food', 'expense'),
(3, 1, 'Transport', 'expense'),
(4, 1, 'Entertainment', 'expense'),
(5, 1, 'Investments', 'income'),
(6, 2, 'Freelance', 'income'),
(7, 2, 'Rent', 'expense'),
(8, 2, 'Travel', 'expense'),
(9, 2, 'Education', 'expense'),
(10, 2, 'Gifts', 'expense');

-- Insert transactions
INSERT INTO Transactions (transaction_id, account_id, category_id, amount, date, description)
VALUES
(1, 1, 1, 80000.00, '2025-10-01', 'October salary'),
(2, 1, 2, -2500.00, '2025-10-02', 'Groceries'),
(3, 2, 3, -600.00, '2025-10-03', 'Taxi ride'),
(4, 2, 4, -1500.00, '2025-10-05', 'Cinema and cafe'),
(5, 1, 5, 3000.00, '2025-10-10', 'Investment dividends'),
(6, 3, 6, 4500.00, '2025-10-01', 'Upwork project payment'),
(7, 3, 7, -1500.00, '2025-10-02', 'Apartment rent'),
(8, 4, 9, -200.00, '2025-10-03', 'Online course'),
(9, 3, 8, -600.00, '2025-10-06', 'Trip to Saint Petersburg'),
(10, 4, 10, -300.00, '2025-10-07', 'Gift for friend');

-- Insert goals
INSERT INTO Goals (goal_id, user_id, name, target_amount, current_amount, deadline)
VALUES
(1, 1, 'Buy a Laptop', 90000.00, 20000.00, '2026-01-15'),
(2, 1, 'Trip to Japan', 250000.00, 50000.00, '2026-08-01'),
(3, 2, 'Change Phone', 70000.00, 15000.00, '2026-03-01');

-- Insert budgets
INSERT INTO Budgets (budget_id, user_id, category_id, limit_amount, period_start, period_end)
VALUES
(1, 1, 2, 15000.00, '2025-10-01', '2025-10-31'),
(2, 1, 3, 5000.00, '2025-10-01', '2025-10-31'),
(3, 2, 8, 8000.00, '2025-10-01', '2025-10-31'),
(4, 2, 7, 20000.00, '2025-10-01', '2025-10-31');
