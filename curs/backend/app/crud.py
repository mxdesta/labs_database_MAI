from sqlalchemy.orm import Session
from sqlalchemy import text
from sqlalchemy.exc import IntegrityError
from typing import List, Optional
from uuid import uuid4
from . import models, schemas


class DeleteError(Exception):
    """Ошибка при удалении записи из-за связанных данных"""
    pass


class ConcurrentUpdateError(Exception):
    """Ошибка при конкурентном обновлении записи"""
    pass


# ============================================
# Airports CRUD
# ============================================
def get_airports(db: Session, skip: int = 0, limit: int = 100) -> List[models.Airport]:
    return db.query(models.Airport).offset(skip).limit(limit).all()


def get_airport(db: Session, airport_id: int) -> Optional[models.Airport]:
    return db.query(models.Airport).filter(models.Airport.airport_id == airport_id).first()


def get_airport_by_code(db: Session, code: str) -> Optional[models.Airport]:
    return db.query(models.Airport).filter(models.Airport.airport_code == code).first()


def create_airport(db: Session, airport: schemas.AirportCreate) -> models.Airport:
    db_airport = models.Airport(**airport.model_dump())
    db.add(db_airport)
    db.commit()
    db.refresh(db_airport)
    return db_airport


def update_airport(db: Session, airport_id: int, airport: schemas.AirportUpdate) -> Optional[models.Airport]:
    db_airport = get_airport(db, airport_id)
    if db_airport:
        # Оптимистичная блокировка
        if airport.updated_at and db_airport.updated_at != airport.updated_at:
            raise ConcurrentUpdateError("Запись была изменена другим пользователем")
        update_data = airport.model_dump(exclude_unset=True, exclude={"updated_at"})
        for key, value in update_data.items():
            setattr(db_airport, key, value)
        db.commit()
        db.refresh(db_airport)
    return db_airport


def delete_airport(db: Session, airport_id: int) -> bool:
    db_airport = get_airport(db, airport_id)
    if db_airport:
        try:
            db.delete(db_airport)
            db.commit()
            return True
        except IntegrityError:
            db.rollback()
            raise DeleteError("Невозможно удалить аэропорт: он используется в рейсах")
    return False


# ============================================
# Passengers CRUD
# ============================================
def get_passengers(db: Session, skip: int = 0, limit: int = 100) -> List[models.Passenger]:
    return db.query(models.Passenger).offset(skip).limit(limit).all()


def get_passenger(db: Session, passenger_id: int) -> Optional[models.Passenger]:
    return db.query(models.Passenger).filter(models.Passenger.passenger_id == passenger_id).first()


def get_passenger_by_passport(db: Session, passport: str) -> Optional[models.Passenger]:
    return db.query(models.Passenger).filter(models.Passenger.passport_number == passport).first()


def create_passenger(db: Session, passenger: schemas.PassengerCreate) -> models.Passenger:
    db_passenger = models.Passenger(**passenger.model_dump())
    db.add(db_passenger)
    db.commit()
    db.refresh(db_passenger)
    return db_passenger


def update_passenger(db: Session, passenger_id: int, passenger: schemas.PassengerUpdate) -> Optional[models.Passenger]:
    db_passenger = get_passenger(db, passenger_id)
    if db_passenger:
        # Оптимистичная блокировка
        if passenger.updated_at and db_passenger.updated_at != passenger.updated_at:
            raise ConcurrentUpdateError("Запись была изменена другим пользователем")
        update_data = passenger.model_dump(exclude_unset=True, exclude={"updated_at"})
        for key, value in update_data.items():
            setattr(db_passenger, key, value)
        db.commit()
        db.refresh(db_passenger)
    return db_passenger


def delete_passenger(db: Session, passenger_id: int) -> bool:
    db_passenger = get_passenger(db, passenger_id)
    if db_passenger:
        try:
            db.delete(db_passenger)
            db.commit()
            return True
        except IntegrityError:
            db.rollback()
            raise DeleteError("Невозможно удалить пассажира: есть связанные бронирования или билеты")
    return False


# ============================================
# Flights CRUD
# ============================================
def get_flights(db: Session, skip: int = 0, limit: int = 100) -> List[models.Flight]:
    return db.query(models.Flight).offset(skip).limit(limit).all()


def get_flight(db: Session, flight_id: int) -> Optional[models.Flight]:
    return db.query(models.Flight).filter(models.Flight.flight_id == flight_id).first()


def create_flight(db: Session, flight: schemas.FlightCreate) -> models.Flight:
    db_flight = models.Flight(**flight.model_dump())
    db.add(db_flight)
    db.commit()
    db.refresh(db_flight)
    return db_flight


def update_flight(db: Session, flight_id: int, flight: schemas.FlightUpdate) -> Optional[models.Flight]:
    db_flight = get_flight(db, flight_id)
    if db_flight:
        # Оптимистичная блокировка
        if flight.updated_at and db_flight.updated_at != flight.updated_at:
            raise ConcurrentUpdateError("Запись была изменена другим пользователем")
        update_data = flight.model_dump(exclude_unset=True, exclude={"updated_at"})
        for key, value in update_data.items():
            setattr(db_flight, key, value)
        db.commit()
        db.refresh(db_flight)
    return db_flight


def delete_flight(db: Session, flight_id: int) -> bool:
    db_flight = get_flight(db, flight_id)
    if db_flight:
        try:
            db.delete(db_flight)
            db.commit()
            return True
        except IntegrityError:
            db.rollback()
            raise DeleteError("Невозможно удалить рейс: есть связанные билеты")
    return False


def search_flights(db: Session, departure_code: str, arrival_code: str, date: str, ticket_class: str = "economy"):
    """Поиск рейсов через SQL-функцию"""
    result = db.execute(
        text("SELECT * FROM search_flights(:dep, :arr, :dt, :cls)"),
        {"dep": departure_code, "arr": arrival_code, "dt": date, "cls": ticket_class}
    )
    return result.fetchall()


# ============================================
# Bookings CRUD
# ============================================
def get_bookings(db: Session, skip: int = 0, limit: int = 100) -> List[models.Booking]:
    return db.query(models.Booking).offset(skip).limit(limit).all()


def get_booking(db: Session, booking_id: int) -> Optional[models.Booking]:
    return db.query(models.Booking).filter(models.Booking.booking_id == booking_id).first()


def get_booking_by_ref(db: Session, booking_ref: str) -> Optional[models.Booking]:
    return db.query(models.Booking).filter(models.Booking.booking_ref == booking_ref).first()


def generate_booking_ref(db: Session) -> str:
    """Генерация уникального кода бронирования"""
    result = db.execute(text("SELECT generate_booking_ref()"))
    return result.scalar()


def create_booking(db: Session, booking: schemas.BookingCreate) -> models.Booking:
    """Создание бронирования с билетами (транзакция)"""
    booking_ref = generate_booking_ref(db)
    
    # Рассчитываем общую сумму
    total_amount = 0
    for ticket_data in booking.tickets:
        flight = get_flight(db, ticket_data.flight_id)
        if flight:
            price = float(flight.base_price) if ticket_data.ticket_class == "economy" else float(flight.business_price)
            total_amount += price
    
    # Создаём бронирование
    db_booking = models.Booking(
        booking_ref=booking_ref,
        passenger_id=booking.passenger_id,
        contact_email=booking.contact_email,
        contact_phone=booking.contact_phone,
        total_amount=total_amount
    )
    db.add(db_booking)
    db.flush()
    
    # Создаём билеты
    for ticket_data in booking.tickets:
        flight = get_flight(db, ticket_data.flight_id)
        price = float(flight.base_price) if ticket_data.ticket_class == "economy" else float(flight.business_price)
        
        db_ticket = models.Ticket(
            ticket_number="",  # Будет сгенерирован триггером
            booking_id=db_booking.booking_id,
            flight_id=ticket_data.flight_id,
            passenger_id=ticket_data.passenger_id,
            seat_number=ticket_data.seat_number,
            ticket_class=ticket_data.ticket_class,
            price=price,
            baggage_weight=ticket_data.baggage_weight
        )
        db.add(db_ticket)
    
    db.commit()
    db.refresh(db_booking)
    return db_booking


def update_booking(db: Session, booking_id: int, booking: schemas.BookingUpdate) -> Optional[models.Booking]:
    db_booking = get_booking(db, booking_id)
    if db_booking:
        # Оптимистичная блокировка
        if booking.updated_at and db_booking.updated_at != booking.updated_at:
            raise ConcurrentUpdateError("Запись была изменена другим пользователем")
        update_data = booking.model_dump(exclude_unset=True, exclude={"updated_at"})
        for key, value in update_data.items():
            setattr(db_booking, key, value)
        db.commit()
        db.refresh(db_booking)
    return db_booking


def delete_booking(db: Session, booking_id: int) -> bool:
    db_booking = get_booking(db, booking_id)
    if db_booking:
        try:
            db.delete(db_booking)
            db.commit()
            return True
        except IntegrityError:
            db.rollback()
            raise DeleteError("Невозможно удалить бронирование: ошибка целостности данных")
    return False


# ============================================
# Batch Import
# ============================================
def batch_import_passengers(db: Session, passengers: List[schemas.PassengerImport]) -> schemas.BatchImportResult:
    """Батчевая загрузка пассажиров с логированием ошибок"""
    batch_id = str(uuid4())
    successful = 0
    failed = 0
    errors = []
    
    for idx, passenger_data in enumerate(passengers):
        try:
            db_passenger = models.Passenger(**passenger_data.model_dump())
            db.add(db_passenger)
            db.flush()
            successful += 1
        except Exception as e:
            db.rollback()
            failed += 1
            error_info = {
                "row": idx + 1,
                "passport": passenger_data.passport_number,
                "error": str(e)
            }
            errors.append(error_info)
            
            # Логируем ошибку в БД
            db.execute(
                text("""
                    INSERT INTO load_errors (batch_id, source_table, row_number, error_message, error_data)
                    VALUES (:batch_id, 'passengers', :row_num, :error_msg, :error_data::jsonb)
                """),
                {
                    "batch_id": batch_id,
                    "row_num": idx + 1,
                    "error_msg": str(e),
                    "error_data": str({"passport": passenger_data.passport_number})
                }
            )
    
    db.commit()
    
    return schemas.BatchImportResult(
        batch_id=batch_id,
        total_records=len(passengers),
        successful=successful,
        failed=failed,
        errors=errors
    )


# ============================================
# Reports (чистый SQL)
# ============================================
def get_flights_report(db: Session, start_date: str, end_date: str):
    """Отчёт по рейсам через SQL-функцию"""
    result = db.execute(
        text("SELECT * FROM get_flights_report(:start_dt, :end_dt)"),
        {"start_dt": start_date, "end_dt": end_date}
    )
    return result.fetchall()


def get_route_revenue(db: Session):
    """Выручка по направлениям через VIEW"""
    result = db.execute(text("SELECT * FROM v_route_revenue ORDER BY total_revenue DESC"))
    return result.fetchall()


def get_top_passengers(db: Session, limit: int = 10):
    """Топ пассажиров через SQL-функцию"""
    result = db.execute(
        text("SELECT * FROM get_top_passengers(:lim)"),
        {"lim": limit}
    )
    return result.fetchall()


# ============================================
# Audit Log
# ============================================
def get_audit_logs(db: Session, skip: int = 0, limit: int = 100, table_name: str = None, operation: str = None) -> List[models.AuditLog]:
    """Получить записи журнала аудита с фильтрацией"""
    query = db.query(models.AuditLog)
    if table_name:
        query = query.filter(models.AuditLog.table_name == table_name)
    if operation:
        query = query.filter(models.AuditLog.operation == operation)
    return query.order_by(models.AuditLog.changed_at.desc()).offset(skip).limit(limit).all()


def get_audit_log(db: Session, log_id: int) -> Optional[models.AuditLog]:
    """Получить запись аудита по ID"""
    return db.query(models.AuditLog).filter(models.AuditLog.log_id == log_id).first()
