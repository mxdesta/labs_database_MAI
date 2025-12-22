from fastapi import FastAPI, Depends, HTTPException, Query
from sqlalchemy.orm import Session
from typing import List, Optional
from datetime import date

from .config import get_settings
from .database import get_db
from . import crud, schemas
from .crud import DeleteError, ConcurrentUpdateError

settings = get_settings()

app = FastAPI(
    title=settings.API_TITLE,
    version=settings.API_VERSION,
    description=settings.API_DESCRIPTION,
    docs_url="/docs",
    redoc_url="/redoc"
)


# ============================================
# Airports Endpoints
# ============================================
@app.get("/api/airports", response_model=List[schemas.AirportResponse], tags=["Airports"])
def list_airports(skip: int = 0, limit: int = 100, db: Session = Depends(get_db)):
    """Получить список всех аэропортов"""
    return crud.get_airports(db, skip=skip, limit=limit)


@app.get("/api/airports/{airport_id}", response_model=schemas.AirportResponse, tags=["Airports"])
def get_airport(airport_id: int, db: Session = Depends(get_db)):
    """Получить аэропорт по ID"""
    airport = crud.get_airport(db, airport_id)
    if not airport:
        raise HTTPException(status_code=404, detail="Аэропорт не найден")
    return airport


@app.post("/api/airports", response_model=schemas.AirportResponse, status_code=201, tags=["Airports"])
def create_airport(airport: schemas.AirportCreate, db: Session = Depends(get_db)):
    """Создать новый аэропорт"""
    existing = crud.get_airport_by_code(db, airport.airport_code)
    if existing:
        raise HTTPException(status_code=400, detail="Аэропорт с таким кодом уже существует")
    return crud.create_airport(db, airport)


@app.put("/api/airports/{airport_id}", response_model=schemas.AirportResponse, tags=["Airports"])
def update_airport(airport_id: int, airport: schemas.AirportUpdate, db: Session = Depends(get_db)):
    """Обновить данные аэропорта"""
    try:
        updated = crud.update_airport(db, airport_id, airport)
        if not updated:
            raise HTTPException(status_code=404, detail="Аэропорт не найден")
        return updated
    except ConcurrentUpdateError as e:
        raise HTTPException(status_code=409, detail=str(e))


@app.delete("/api/airports/{airport_id}", status_code=204, tags=["Airports"])
def delete_airport(airport_id: int, db: Session = Depends(get_db)):
    """Удалить аэропорт"""
    try:
        if not crud.delete_airport(db, airport_id):
            raise HTTPException(status_code=404, detail="Аэропорт не найден")
    except DeleteError as e:
        raise HTTPException(status_code=409, detail=str(e))


# ============================================
# Passengers Endpoints
# ============================================
@app.get("/api/passengers", response_model=List[schemas.PassengerResponse], tags=["Passengers"])
def list_passengers(skip: int = 0, limit: int = 100, db: Session = Depends(get_db)):
    """Получить список пассажиров"""
    return crud.get_passengers(db, skip=skip, limit=limit)


@app.get("/api/passengers/{passenger_id}", response_model=schemas.PassengerResponse, tags=["Passengers"])
def get_passenger(passenger_id: int, db: Session = Depends(get_db)):
    """Получить пассажира по ID"""
    passenger = crud.get_passenger(db, passenger_id)
    if not passenger:
        raise HTTPException(status_code=404, detail="Пассажир не найден")
    return passenger


@app.post("/api/passengers", response_model=schemas.PassengerResponse, status_code=201, tags=["Passengers"])
def create_passenger(passenger: schemas.PassengerCreate, db: Session = Depends(get_db)):
    """Создать нового пассажира"""
    existing = crud.get_passenger_by_passport(db, passenger.passport_number)
    if existing:
        raise HTTPException(status_code=400, detail="Пассажир с таким паспортом уже существует")
    return crud.create_passenger(db, passenger)


@app.put("/api/passengers/{passenger_id}", response_model=schemas.PassengerResponse, tags=["Passengers"])
def update_passenger(passenger_id: int, passenger: schemas.PassengerUpdate, db: Session = Depends(get_db)):
    """Обновить данные пассажира"""
    try:
        updated = crud.update_passenger(db, passenger_id, passenger)
        if not updated:
            raise HTTPException(status_code=404, detail="Пассажир не найден")
        return updated
    except ConcurrentUpdateError as e:
        raise HTTPException(status_code=409, detail=str(e))


@app.delete("/api/passengers/{passenger_id}", status_code=204, tags=["Passengers"])
def delete_passenger(passenger_id: int, db: Session = Depends(get_db)):
    """Удалить пассажира"""
    try:
        if not crud.delete_passenger(db, passenger_id):
            raise HTTPException(status_code=404, detail="Пассажир не найден")
    except DeleteError as e:
        raise HTTPException(status_code=409, detail=str(e))


# ============================================
# Flights Endpoints
# ============================================
@app.get("/api/flights", response_model=List[schemas.FlightResponse], tags=["Flights"])
def list_flights(skip: int = 0, limit: int = 100, db: Session = Depends(get_db)):
    """Получить список рейсов"""
    return crud.get_flights(db, skip=skip, limit=limit)


@app.get("/api/flights/search", tags=["Flights"])
def search_flights(
    departure: str = Query(..., min_length=3, max_length=3, description="Код аэропорта вылета"),
    arrival: str = Query(..., min_length=3, max_length=3, description="Код аэропорта прилёта"),
    date: str = Query(..., description="Дата вылета (YYYY-MM-DD)"),
    ticket_class: str = Query("economy", description="Класс билета"),
    db: Session = Depends(get_db)
):
    """Поиск рейсов по маршруту и дате"""
    results = crud.search_flights(db, departure.upper(), arrival.upper(), date, ticket_class)
    return [dict(row._mapping) for row in results]


@app.get("/api/flights/{flight_id}", response_model=schemas.FlightResponse, tags=["Flights"])
def get_flight(flight_id: int, db: Session = Depends(get_db)):
    """Получить рейс по ID"""
    flight = crud.get_flight(db, flight_id)
    if not flight:
        raise HTTPException(status_code=404, detail="Рейс не найден")
    return flight


@app.post("/api/flights", response_model=schemas.FlightResponse, status_code=201, tags=["Flights"])
def create_flight(flight: schemas.FlightCreate, db: Session = Depends(get_db)):
    """Создать новый рейс"""
    return crud.create_flight(db, flight)


@app.put("/api/flights/{flight_id}", response_model=schemas.FlightResponse, tags=["Flights"])
def update_flight(flight_id: int, flight: schemas.FlightUpdate, db: Session = Depends(get_db)):
    """Обновить данные рейса"""
    try:
        updated = crud.update_flight(db, flight_id, flight)
        if not updated:
            raise HTTPException(status_code=404, detail="Рейс не найден")
        return updated
    except ConcurrentUpdateError as e:
        raise HTTPException(status_code=409, detail=str(e))


@app.delete("/api/flights/{flight_id}", status_code=204, tags=["Flights"])
def delete_flight(flight_id: int, db: Session = Depends(get_db)):
    """Удалить рейс"""
    try:
        if not crud.delete_flight(db, flight_id):
            raise HTTPException(status_code=404, detail="Рейс не найден")
    except DeleteError as e:
        raise HTTPException(status_code=409, detail=str(e))


# ============================================
# Bookings Endpoints
# ============================================
@app.get("/api/bookings", response_model=List[schemas.BookingResponse], tags=["Bookings"])
def list_bookings(skip: int = 0, limit: int = 100, db: Session = Depends(get_db)):
    """Получить список бронирований"""
    return crud.get_bookings(db, skip=skip, limit=limit)


@app.get("/api/bookings/{booking_id}", response_model=schemas.BookingResponse, tags=["Bookings"])
def get_booking(booking_id: int, db: Session = Depends(get_db)):
    """Получить бронирование по ID"""
    booking = crud.get_booking(db, booking_id)
    if not booking:
        raise HTTPException(status_code=404, detail="Бронирование не найдено")
    return booking


@app.get("/api/bookings/ref/{booking_ref}", response_model=schemas.BookingResponse, tags=["Bookings"])
def get_booking_by_ref(booking_ref: str, db: Session = Depends(get_db)):
    """Получить бронирование по коду"""
    booking = crud.get_booking_by_ref(db, booking_ref.upper())
    if not booking:
        raise HTTPException(status_code=404, detail="Бронирование не найдено")
    return booking


@app.post("/api/bookings", response_model=schemas.BookingResponse, status_code=201, tags=["Bookings"])
def create_booking(booking: schemas.BookingCreate, db: Session = Depends(get_db)):
    """Создать новое бронирование с билетами (транзакция)"""
    try:
        return crud.create_booking(db, booking)
    except Exception as e:
        raise HTTPException(status_code=400, detail=str(e))


@app.put("/api/bookings/{booking_id}", response_model=schemas.BookingResponse, tags=["Bookings"])
def update_booking(booking_id: int, booking: schemas.BookingUpdate, db: Session = Depends(get_db)):
    """Обновить статус бронирования"""
    try:
        updated = crud.update_booking(db, booking_id, booking)
        if not updated:
            raise HTTPException(status_code=404, detail="Бронирование не найдено")
        return updated
    except ConcurrentUpdateError as e:
        raise HTTPException(status_code=409, detail=str(e))


@app.delete("/api/bookings/{booking_id}", status_code=204, tags=["Bookings"])
def delete_booking(booking_id: int, db: Session = Depends(get_db)):
    """Удалить бронирование"""
    try:
        if not crud.delete_booking(db, booking_id):
            raise HTTPException(status_code=404, detail="Бронирование не найдено")
    except DeleteError as e:
        raise HTTPException(status_code=409, detail=str(e))


# ============================================
# Batch Import Endpoint
# ============================================
@app.post("/api/batch-import/passengers", response_model=schemas.BatchImportResult, tags=["Batch Import"])
def batch_import_passengers(data: schemas.BatchImportRequest, db: Session = Depends(get_db)):
    """Массовая загрузка пассажиров с логированием ошибок"""
    return crud.batch_import_passengers(db, data.passengers)


# ============================================
# Reports Endpoints
# ============================================
@app.get("/api/reports/flights", tags=["Reports"])
def flights_report(
    start_date: str = Query(..., description="Начало периода (YYYY-MM-DD)"),
    end_date: str = Query(..., description="Конец периода (YYYY-MM-DD)"),
    db: Session = Depends(get_db)
):
    """Отчёт по рейсам за период"""
    results = crud.get_flights_report(db, start_date, end_date)
    return [dict(row._mapping) for row in results]


@app.get("/api/reports/routes", tags=["Reports"])
def route_revenue_report(db: Session = Depends(get_db)):
    """Выручка по направлениям"""
    results = crud.get_route_revenue(db)
    return [dict(row._mapping) for row in results]


@app.get("/api/reports/top-passengers", tags=["Reports"])
def top_passengers_report(limit: int = Query(10, ge=1, le=100), db: Session = Depends(get_db)):
    """Топ пассажиров по выручке"""
    results = crud.get_top_passengers(db, limit)
    return [dict(row._mapping) for row in results]


# ============================================
# Health Check
# ============================================
@app.get("/health", tags=["System"])
def health_check():
    """Проверка работоспособности API"""
    return {"status": "ok", "version": settings.API_VERSION}


# ============================================
# Audit Log Endpoints
# ============================================
@app.get("/api/audit-log", response_model=List[schemas.AuditLogResponse], tags=["Audit Log"])
def list_audit_logs(
    skip: int = 0,
    limit: int = Query(100, le=500),
    table_name: Optional[str] = Query(None, description="Фильтр по таблице (airports, passengers, flights, bookings)"),
    operation: Optional[str] = Query(None, description="Фильтр по операции (INSERT, UPDATE, DELETE)"),
    db: Session = Depends(get_db)
):
    """Получить журнал аудита изменений"""
    return crud.get_audit_logs(db, skip=skip, limit=limit, table_name=table_name, operation=operation)


@app.get("/api/audit-log/{log_id}", response_model=schemas.AuditLogResponse, tags=["Audit Log"])
def get_audit_log(log_id: int, db: Session = Depends(get_db)):
    """Получить запись аудита по ID"""
    log = crud.get_audit_log(db, log_id)
    if not log:
        raise HTTPException(status_code=404, detail="Запись аудита не найдена")
    return log
