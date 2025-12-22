from sqlalchemy import Column, Integer, String, Boolean, DateTime, Date, Numeric, ForeignKey, Text, CheckConstraint
from sqlalchemy.orm import relationship
from sqlalchemy.sql import func
from .database import Base


class Airport(Base):
    __tablename__ = "airports"
    
    airport_id = Column(Integer, primary_key=True, index=True)
    airport_code = Column(String(3), unique=True, nullable=False)
    airport_name = Column(String(100), nullable=False)
    city = Column(String(50), nullable=False)
    country = Column(String(50), nullable=False, default="Россия")
    timezone = Column(String(50), nullable=False, default="Europe/Moscow")
    latitude = Column(Numeric(9, 6))
    longitude = Column(Numeric(9, 6))
    is_active = Column(Boolean, nullable=False, default=True)
    created_at = Column(DateTime, nullable=False, server_default=func.now())
    updated_at = Column(DateTime, nullable=False, server_default=func.now())


class Aircraft(Base):
    __tablename__ = "aircrafts"
    
    aircraft_id = Column(Integer, primary_key=True, index=True)
    registration_number = Column(String(10), unique=True, nullable=False)
    model = Column(String(50), nullable=False)
    manufacturer = Column(String(50), nullable=False)
    year_manufactured = Column(Integer, nullable=False)
    total_seats = Column(Integer, nullable=False)
    business_seats = Column(Integer, nullable=False, default=0)
    economy_seats = Column(Integer, nullable=False)
    range_km = Column(Integer, nullable=False)
    status = Column(String(20), nullable=False, default="active")
    created_at = Column(DateTime, nullable=False, server_default=func.now())
    updated_at = Column(DateTime, nullable=False, server_default=func.now())
    
    flights = relationship("Flight", back_populates="aircraft")


class Employee(Base):
    __tablename__ = "employees"
    
    employee_id = Column(Integer, primary_key=True, index=True)
    employee_number = Column(String(10), unique=True, nullable=False)
    first_name = Column(String(50), nullable=False)
    last_name = Column(String(50), nullable=False)
    position = Column(String(50), nullable=False)
    department = Column(String(50), nullable=False)
    hire_date = Column(Date, nullable=False)
    birth_date = Column(Date, nullable=False)
    email = Column(String(100), unique=True, nullable=False)
    phone = Column(String(20))
    salary = Column(Numeric(10, 2), nullable=False)
    is_active = Column(Boolean, nullable=False, default=True)
    created_at = Column(DateTime, nullable=False, server_default=func.now())
    updated_at = Column(DateTime, nullable=False, server_default=func.now())


class Passenger(Base):
    __tablename__ = "passengers"
    
    passenger_id = Column(Integer, primary_key=True, index=True)
    first_name = Column(String(50), nullable=False)
    last_name = Column(String(50), nullable=False)
    passport_number = Column(String(20), unique=True, nullable=False)
    passport_expires = Column(Date)
    nationality = Column(String(50), nullable=False, default="Россия")
    birth_date = Column(Date, nullable=False)
    gender = Column(String(1))
    email = Column(String(100))
    phone = Column(String(20))
    bonus_miles = Column(Integer, nullable=False, default=0)
    loyalty_status = Column(String(20), nullable=False, default="standard")
    created_at = Column(DateTime, nullable=False, server_default=func.now())
    updated_at = Column(DateTime, nullable=False, server_default=func.now())
    
    bookings = relationship("Booking", back_populates="passenger")


class Service(Base):
    __tablename__ = "services"
    
    service_id = Column(Integer, primary_key=True, index=True)
    service_code = Column(String(10), unique=True, nullable=False)
    service_name = Column(String(100), nullable=False)
    description = Column(Text)
    category = Column(String(30), nullable=False)
    price = Column(Numeric(10, 2), nullable=False)
    is_active = Column(Boolean, nullable=False, default=True)
    created_at = Column(DateTime, nullable=False, server_default=func.now())
    updated_at = Column(DateTime, nullable=False, server_default=func.now())


class Flight(Base):
    __tablename__ = "flights"
    
    flight_id = Column(Integer, primary_key=True, index=True)
    flight_number = Column(String(10), nullable=False)
    aircraft_id = Column(Integer, ForeignKey("aircrafts.aircraft_id"), nullable=False)
    departure_airport_id = Column(Integer, ForeignKey("airports.airport_id"), nullable=False)
    arrival_airport_id = Column(Integer, ForeignKey("airports.airport_id"), nullable=False)
    scheduled_departure = Column(DateTime, nullable=False)
    scheduled_arrival = Column(DateTime, nullable=False)
    actual_departure = Column(DateTime)
    actual_arrival = Column(DateTime)
    status = Column(String(20), nullable=False, default="scheduled")
    base_price = Column(Numeric(10, 2), nullable=False)
    business_price = Column(Numeric(10, 2), nullable=False)
    available_economy = Column(Integer, nullable=False)
    available_business = Column(Integer, nullable=False)
    gate = Column(String(5))
    created_at = Column(DateTime, nullable=False, server_default=func.now())
    updated_at = Column(DateTime, nullable=False, server_default=func.now())
    
    aircraft = relationship("Aircraft", back_populates="flights")
    departure_airport = relationship("Airport", foreign_keys=[departure_airport_id])
    arrival_airport = relationship("Airport", foreign_keys=[arrival_airport_id])
    tickets = relationship("Ticket", back_populates="flight")


class Booking(Base):
    __tablename__ = "bookings"
    
    booking_id = Column(Integer, primary_key=True, index=True)
    booking_ref = Column(String(6), unique=True, nullable=False)
    passenger_id = Column(Integer, ForeignKey("passengers.passenger_id"), nullable=False)
    contact_email = Column(String(100), nullable=False)
    contact_phone = Column(String(20))
    booking_date = Column(DateTime, nullable=False, server_default=func.now())
    total_amount = Column(Numeric(10, 2), nullable=False)
    payment_status = Column(String(20), nullable=False, default="pending")
    status = Column(String(20), nullable=False, default="confirmed")
    created_at = Column(DateTime, nullable=False, server_default=func.now())
    updated_at = Column(DateTime, nullable=False, server_default=func.now())
    
    passenger = relationship("Passenger", back_populates="bookings")
    tickets = relationship("Ticket", back_populates="booking", cascade="all, delete-orphan")


class Ticket(Base):
    __tablename__ = "tickets"
    
    ticket_id = Column(Integer, primary_key=True, index=True)
    ticket_number = Column(String(20), unique=True, nullable=False)
    booking_id = Column(Integer, ForeignKey("bookings.booking_id", ondelete="CASCADE"), nullable=False)
    flight_id = Column(Integer, ForeignKey("flights.flight_id"), nullable=False)
    passenger_id = Column(Integer, ForeignKey("passengers.passenger_id"), nullable=False)
    seat_number = Column(String(4))
    ticket_class = Column("class", String(20), nullable=False, default="economy")
    price = Column(Numeric(10, 2), nullable=False)
    baggage_weight = Column(Integer, nullable=False, default=23)
    is_checked_in = Column(Boolean, nullable=False, default=False)
    boarding_pass_issued = Column(Boolean, nullable=False, default=False)
    created_at = Column(DateTime, nullable=False, server_default=func.now())
    updated_at = Column(DateTime, nullable=False, server_default=func.now())
    
    booking = relationship("Booking", back_populates="tickets")
    flight = relationship("Flight", back_populates="tickets")


class AuditLog(Base):
    __tablename__ = "audit_log"
    
    log_id = Column(Integer, primary_key=True, index=True)
    table_name = Column(String(50), nullable=False)
    operation = Column(String(10), nullable=False)
    record_id = Column(Integer)
    old_data = Column(Text)  # JSONB в PostgreSQL
    new_data = Column(Text)  # JSONB в PostgreSQL
    changed_by = Column(String(50))
    changed_at = Column(DateTime, nullable=False, server_default=func.now())
    client_ip = Column(String(45))
