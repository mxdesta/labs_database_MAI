# Курсовая работа: Информационная система управления рейсами и бронированием авиабилетов

## Описание
База данных для авиакомпании, позволяющая хранить данные о рейсах, самолётах, аэропортах, пассажирах и бронированиях билетов. Система обеспечивает учёт доступных мест, регистрацию пассажиров на рейсы и управление расписанием полётов.

## Структура БД

### ER-диаграмма (упрощённая)

```
┌─────────────┐     ┌─────────────┐     ┌─────────────┐     ┌─────────────┐
│  airports   │     │  aircrafts  │     │  employees  │     │  services   │
│  (25 зап.)  │     │  (20 зап.)  │     │  (100 зап.) │     │  (15 зап.)  │
└──────┬──────┘     └──────┬──────┘     └──────┬──────┘     └──────┬──────┘
       │                   │                   │                   │
       │         ┌─────────┴─────────┐         │                   │
       │         │      flights      │         │                   │
       └────────►│    (600 зап.)     │◄────────┘                   │
                 └─────────┬─────────┘                             │
                           │                                       │
              ┌────────────┼────────────┐                          │
              │            │            │                          │
              ▼            │            ▼                          │
    ┌─────────────┐        │   ┌─────────────┐                     │
    │ flight_crew │        │   │ passengers  │                     │
    │  (N:M)      │        │   │ (1000 зап.) │                     │
    └─────────────┘        │   └──────┬──────┘                     │
                           │          │                            │
                           │   ┌──────┴──────┐                     │
                           │   │  bookings   │                     │
                           │   │ (5500 зап.) │                     │
                           │   └──────┬──────┘                     │
                           │          │                            │
                           │   ┌──────┴──────┐                     │
                           └──►│   tickets   │◄────────────────────┘
                               │ (5000+ зап.)│     ticket_services
                               └─────────────┘         (N:M)
```

### Таблицы (12 шт.)

| # | Таблица | Описание | Атрибутов | Записей |
|---|---------|----------|-----------|---------|
| 1 | airports | Аэропорты | 11 | 25 |
| 2 | aircrafts | Самолёты | 14 | 20 |
| 3 | employees | Сотрудники | 14 | 100 |
| 4 | passengers | Пассажиры | 14 | 1000 |
| 5 | services | Услуги | 9 | 15 |
| 6 | flights | Рейсы | 17 | 600 |
| 7 | flight_crew | Экипаж (N:M) | 6 | ~900 |
| 8 | bookings | Бронирования | 12 | 5500 |
| 9 | tickets | Билеты | 14 | 5000+ |
| 10 | ticket_services | Услуги к билетам (N:M) | 6 | 1500 |
| 11 | audit_log | Журнал аудита | 9 | динамически |
| 12 | load_errors | Ошибки загрузки | 8 | динамически |

### Связи
- **1:N**: airports→flights, aircrafts→flights, passengers→bookings, bookings→tickets, flights→tickets
- **N:M**: flights↔employees (через flight_crew), tickets↔services (через ticket_services)

## Структура проекта

```
db/curs/
├── 01_schema.sql          # Структура БД (12 таблиц, ограничения)
├── 02_indexes.sql         # Индексы (30+)
├── 03_views.sql           # Представления (6 VIEW)
├── 04_functions.sql       # Функции (4 скалярных + 4 табличных)
├── 05_triggers.sql        # Триггеры (15+, включая аудит)
├── 06_audit.sql           # Функции аудита
├── 07_batch_load.sql      # Батчевая загрузка
├── 08_analytics.sql       # Аналитика с EXPLAIN ANALYZE
├── 09_test_data.sql       # Тестовые данные
├── 10_run_all.sql         # Скрипт запуска
├── docker-compose.yml     # Docker конфигурация
├── backend/               # FastAPI backend
│   ├── Dockerfile
│   ├── requirements.txt
│   └── app/
│       ├── main.py        # API endpoints
│       ├── models.py      # SQLAlchemy модели
│       ├── schemas.py     # Pydantic схемы
│       ├── crud.py        # CRUD операции
│       ├── config.py      # Конфигурация
│       └── database.py    # Подключение к БД
└── README.md
```

## Быстрый старт

### Вариант 1: Docker (рекомендуется)

```bash
cd db/curs
docker-compose up -d
```

После запуска:
- PostgreSQL: `localhost:5432`
- API + Swagger: `http://localhost:8000/docs`

### Вариант 2: Ручная установка

```bash
# Создание БД
psql -U postgres -c "CREATE DATABASE airline_db;"

# Запуск всех скриптов
psql -U postgres -d airline_db -f 10_run_all.sql

# Запуск backend
cd backend
pip install -r requirements.txt
uvicorn app.main:app --reload
```

## API Endpoints

| Метод | Endpoint | Описание |
|-------|----------|----------|
| GET | /api/airports | Список аэропортов |
| POST | /api/airports | Создать аэропорт |
| GET | /api/passengers | Список пассажиров |
| POST | /api/passengers | Создать пассажира |
| GET | /api/flights | Список рейсов |
| GET | /api/flights/search | Поиск рейсов |
| POST | /api/bookings | Создать бронирование |
| POST | /api/batch-import/passengers | Массовая загрузка |
| GET | /api/reports/flights | Отчёт по рейсам |
| GET | /api/reports/routes | Выручка по направлениям |

Полная документация: `http://localhost:8000/docs`

## Выполненные требования

| Критерий | Баллы | Реализация |
|----------|-------|------------|
| Структура БД | 15 | 12 таблиц, связи 1:N и N:M, 5+ атрибутов |
| Ограничения | 10 | PK, FK, CHECK, NOT NULL, UNIQUE, CASCADE |
| CRUD + API | 20 | FastAPI + SQLAlchemy + Swagger |
| Триггеры и функции | 10 | 15+ триггеров, 8 функций |
| VIEW и аналитика | 10 | 6 представлений, 10 запросов |
| Журнал аудита | 5 | Полный аудит в JSONB |
| Оптимизация | 10 | 30+ индексов, EXPLAIN ANALYZE |
| Батчевая загрузка | 5 | Процедуры + логирование ошибок |
| Backend + Swagger | 10 | FastAPI + OpenAPI документация |
| Документация | 5 | README + комментарии |

## СУБД
PostgreSQL 14+
