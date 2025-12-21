-- ============================================
-- Лабораторная работа №4: Транзакции и аномалии
-- Часть 3: Демонстрация аномалий параллельного доступа
-- ============================================

-- ============================================
-- ПОДГОТОВКА: Создание тестовой таблицы
-- ============================================
DROP TABLE IF EXISTS test_accounts;
CREATE TABLE test_accounts (
    account_id SERIAL PRIMARY KEY,
    account_name VARCHAR(50) NOT NULL,
    balance DECIMAL(10,2) NOT NULL DEFAULT 0,
    status VARCHAR(20) NOT NULL DEFAULT 'active'
);

INSERT INTO test_accounts (account_name, balance, status) VALUES
    ('Иванов И.И.', 10000.00, 'active'),
    ('Петров П.П.', 5000.00, 'active'),
    ('Сидоров С.С.', 7500.00, 'active');

-- ============================================
-- АНОМАЛИЯ 1: DIRTY READ (Грязное чтение)
-- ============================================
/*
Dirty Read - транзакция читает данные, которые были изменены
другой транзакцией, но ещё не зафиксированы.

PostgreSQL НЕ допускает Dirty Read даже на уровне READ UNCOMMITTED,
поэтому демонстрируем на примере, как это МОГЛО БЫ выглядеть.
*/

-- Терминал 1 (T1): Начинаем транзакцию и изменяем данные
BEGIN;
SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED;
UPDATE test_accounts SET balance = balance - 1000 WHERE account_id = 1;
-- НЕ делаем COMMIT, данные не зафиксированы
SELECT * FROM test_accounts WHERE account_id = 1;
-- balance = 9000 (изменено, но не зафиксировано)

-- Терминал 2 (T2): Пытаемся прочитать данные
BEGIN;
SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED;
SELECT * FROM test_accounts WHERE account_id = 1;
-- В PostgreSQL: balance = 10000 (видим старое значение)
-- В других СУБД с настоящим READ UNCOMMITTED: balance = 9000 (Dirty Read!)
COMMIT;

-- Терминал 1: Откатываем транзакцию
ROLLBACK;
-- Если бы T2 увидела 9000 и использовала это значение - это была бы ошибка

/*
ВЫВОД: PostgreSQL защищает от Dirty Read на всех уровнях изоляции.
READ UNCOMMITTED в PostgreSQL работает как READ COMMITTED.
*/


-- ============================================
-- АНОМАЛИЯ 2: NON-REPEATABLE READ (Неповторяющееся чтение)
-- ============================================
/*
Non-repeatable Read - повторный запрос в одной транзакции
возвращает разные результаты, потому что другая транзакция
изменила и зафиксировала данные между запросами.
*/

-- Сброс данных
UPDATE test_accounts SET balance = 10000 WHERE account_id = 1;

-- ===== ДЕМОНСТРАЦИЯ АНОМАЛИИ (READ COMMITTED) =====

-- Терминал 1 (T1): Читаем баланс дважды
BEGIN;
SET TRANSACTION ISOLATION LEVEL READ COMMITTED;

-- Первое чтение
SELECT balance FROM test_accounts WHERE account_id = 1;
-- Результат: 10000

-- [В этот момент T2 изменяет данные]

-- Терминал 2 (T2): Изменяем и фиксируем
BEGIN;
UPDATE test_accounts SET balance = 8000 WHERE account_id = 1;
COMMIT;

-- Терминал 1 (T1): Второе чтение
SELECT balance FROM test_accounts WHERE account_id = 1;
-- Результат: 8000 (ДРУГОЕ ЗНАЧЕНИЕ! - Non-repeatable Read)
COMMIT;

/*
ПРОБЛЕМА: T1 видит разные значения баланса в рамках одной транзакции.
Это может привести к некорректным вычислениям или решениям.
*/

-- ===== РЕШЕНИЕ: REPEATABLE READ =====

-- Сброс данных
UPDATE test_accounts SET balance = 10000 WHERE account_id = 1;

-- Терминал 1 (T1): Используем REPEATABLE READ
BEGIN;
SET TRANSACTION ISOLATION LEVEL REPEATABLE READ;

-- Первое чтение
SELECT balance FROM test_accounts WHERE account_id = 1;
-- Результат: 10000

-- Терминал 2 (T2): Изменяем и фиксируем
BEGIN;
UPDATE test_accounts SET balance = 8000 WHERE account_id = 1;
COMMIT;

-- Терминал 1 (T1): Второе чтение
SELECT balance FROM test_accounts WHERE account_id = 1;
-- Результат: 10000 (ТО ЖЕ ЗНАЧЕНИЕ! - аномалия устранена)
COMMIT;

/*
ВЫВОД: REPEATABLE READ гарантирует, что все чтения в транзакции
видят один и тот же снимок данных (snapshot).
*/

-- ============================================
-- АНОМАЛИЯ 3: PHANTOM READ (Фантомное чтение)
-- ============================================
/*
Phantom Read - при повторном выполнении запроса с условием
появляются новые строки, которых не было при первом запросе.
*/

-- Сброс данных
DELETE FROM test_accounts WHERE account_id > 3;

-- ===== ДЕМОНСТРАЦИЯ АНОМАЛИИ (READ COMMITTED) =====

-- Терминал 1 (T1): Считаем количество активных счетов
BEGIN;
SET TRANSACTION ISOLATION LEVEL READ COMMITTED;

-- Первый подсчёт
SELECT COUNT(*) FROM test_accounts WHERE status = 'active';
-- Результат: 3

-- [В этот момент T2 добавляет новую запись]

-- Терминал 2 (T2): Добавляем новый счёт
BEGIN;
INSERT INTO test_accounts (account_name, balance, status) 
VALUES ('Козлов К.К.', 3000.00, 'active');
COMMIT;

-- Терминал 1 (T1): Повторный подсчёт
SELECT COUNT(*) FROM test_accounts WHERE status = 'active';
-- Результат: 4 (ПОЯВИЛАСЬ НОВАЯ СТРОКА! - Phantom Read)
COMMIT;

/*
ПРОБЛЕМА: T1 видит "фантомную" строку, которой не было при первом запросе.
Это может нарушить целостность бизнес-логики.
*/

-- ===== РЕШЕНИЕ: SERIALIZABLE =====

-- Сброс данных
DELETE FROM test_accounts WHERE account_id > 3;

-- Терминал 1 (T1): Используем SERIALIZABLE
BEGIN;
SET TRANSACTION ISOLATION LEVEL SERIALIZABLE;

-- Первый подсчёт
SELECT COUNT(*) FROM test_accounts WHERE status = 'active';
-- Результат: 3

-- Терминал 2 (T2): Пытаемся добавить новый счёт
BEGIN;
SET TRANSACTION ISOLATION LEVEL SERIALIZABLE;
INSERT INTO test_accounts (account_name, balance, status) 
VALUES ('Козлов К.К.', 3000.00, 'active');
COMMIT;  -- Может завершиться успешно

-- Терминал 1 (T1): Повторный подсчёт
SELECT COUNT(*) FROM test_accounts WHERE status = 'active';
-- Результат: 3 (ТО ЖЕ КОЛИЧЕСТВО! - фантом не виден)
COMMIT;

/*
ВЫВОД: SERIALIZABLE обеспечивает полную изоляцию транзакций.
Транзакции выполняются так, как будто они идут последовательно.
*/


-- ============================================
-- ДОПОЛНИТЕЛЬНЫЙ СЦЕНАРИЙ: LOST UPDATE (Потерянное обновление)
-- ============================================
/*
Lost Update - две транзакции читают одно значение,
затем обе его обновляют, и одно из обновлений теряется.
*/

-- Сброс данных
UPDATE test_accounts SET balance = 10000 WHERE account_id = 1;

-- ===== ДЕМОНСТРАЦИЯ АНОМАЛИИ =====

-- Терминал 1 (T1): Читаем баланс
BEGIN;
SET TRANSACTION ISOLATION LEVEL READ COMMITTED;
SELECT balance FROM test_accounts WHERE account_id = 1;
-- Результат: 10000
-- T1 решает добавить 500

-- Терминал 2 (T2): Тоже читаем баланс
BEGIN;
SET TRANSACTION ISOLATION LEVEL READ COMMITTED;
SELECT balance FROM test_accounts WHERE account_id = 1;
-- Результат: 10000
-- T2 решает добавить 300

-- Терминал 1 (T1): Обновляем (10000 + 500)
UPDATE test_accounts SET balance = 10500 WHERE account_id = 1;
COMMIT;

-- Терминал 2 (T2): Обновляем (10000 + 300)
UPDATE test_accounts SET balance = 10300 WHERE account_id = 1;
COMMIT;

-- Итоговый баланс: 10300
-- ОЖИДАЛОСЬ: 10000 + 500 + 300 = 10800
-- ПОТЕРЯНО: 500 (обновление T1)

-- ===== РЕШЕНИЕ 1: Использование атомарных операций =====

UPDATE test_accounts SET balance = 10000 WHERE account_id = 1;

-- Терминал 1 (T1):
BEGIN;
UPDATE test_accounts SET balance = balance + 500 WHERE account_id = 1;
COMMIT;

-- Терминал 2 (T2):
BEGIN;
UPDATE test_accounts SET balance = balance + 300 WHERE account_id = 1;
COMMIT;

-- Итоговый баланс: 10800 (корректно!)

-- ===== РЕШЕНИЕ 2: SELECT FOR UPDATE (блокировка строки) =====

UPDATE test_accounts SET balance = 10000 WHERE account_id = 1;

-- Терминал 1 (T1):
BEGIN;
SELECT balance FROM test_accounts WHERE account_id = 1 FOR UPDATE;
-- Строка заблокирована, T2 будет ждать
UPDATE test_accounts SET balance = 10500 WHERE account_id = 1;
COMMIT;

-- Терминал 2 (T2):
BEGIN;
SELECT balance FROM test_accounts WHERE account_id = 1 FOR UPDATE;
-- Ждёт, пока T1 не завершится
-- После разблокировки видит balance = 10500
UPDATE test_accounts SET balance = 10800 WHERE account_id = 1;
COMMIT;

-- Итоговый баланс: 10800 (корректно!)

-- ============================================
-- СВОДНАЯ ТАБЛИЦА УРОВНЕЙ ИЗОЛЯЦИИ
-- ============================================
/*
+-------------------+------------+------------------+--------------+
| Уровень изоляции  | Dirty Read | Non-repeatable   | Phantom Read |
|                   |            | Read             |              |
+-------------------+------------+------------------+--------------+
| READ UNCOMMITTED  | Нет*       | Да               | Да           |
| READ COMMITTED    | Нет        | Да               | Да           |
| REPEATABLE READ   | Нет        | Нет              | Нет**        |
| SERIALIZABLE      | Нет        | Нет              | Нет          |
+-------------------+------------+------------------+--------------+

* В PostgreSQL READ UNCOMMITTED = READ COMMITTED
** PostgreSQL защищает от Phantom Read уже на REPEATABLE READ

РЕКОМЕНДАЦИИ:
1. READ COMMITTED (по умолчанию) - подходит для большинства задач
2. REPEATABLE READ - для отчётов и аналитики
3. SERIALIZABLE - для критичных финансовых операций
4. Используйте SELECT FOR UPDATE для явной блокировки строк
5. Предпочитайте атомарные операции (balance = balance + X)
*/

-- ============================================
-- ОЧИСТКА
-- ============================================
-- DROP TABLE IF EXISTS test_accounts;
