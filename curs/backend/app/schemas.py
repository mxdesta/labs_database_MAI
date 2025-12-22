from pydantic import BaseModel, EmailStr, Field
from datetime import datetime, date
from typing import Optional, List
from decimal import Decimal


# ============================================
# Airport Schemas
# ============================================
class AirportBase(BaseModel):
    airport_code: str = Field(..., min_length=3, max_length=3, pattern="^[A-Z]{3}$")
    airport_name: str = Field(..., max_length=100)
    city: str = Field(..., max_length=50)
    country: str = Field(default="Россия", max_length=50)
    timezone: str = Field(default="Europe/Moscow", max_length=50)
    latitude: Optional[Decimal] = None
    longitude: Optional[Decimal] = None
    is_active: bool = True


class AirportCreate(AirportBase):
    pass


class AirportUpdate(BaseModel):
    airport_name: Optional[str] = None
    city: Optional[str] = None
    country: Optional[str] = None
    timezone: Optional[str] = None
    is_active: Optional[bool] = None
    updated_at: Optional[datetime] = None  # Для оптимистичной блокировки


class AirportResponse(AirportBase):
    airport_id: int
    created_at: datetime
    updated_at: datetime
    
    class Config:
        from_attributes = True


# ============================================
# Passenger Schemas
# ============================================
class PassengerBase(BaseModel):
    first_name: str = Field(..., max_length=50)
    last_name: str = Field(..., max_length=50)
    passport_number: str = Field(..., max_length=20)
    passport_expires: Optional[date] = None
    nationality: str = Field(default="Россия", max_length=50)
    birth_date: date
    gender: Optional[str] = Field(None, pattern="^[MF]$")
    email: Optional[EmailStr] = None
    phone: Optional[str] = Field(None, max_length=20)


class PassengerCreate(PassengerBase):
    pass


class PassengerUpdate(BaseModel):
    first_name: Optional[str] = None
    last_name: Optional[str] = None
    passport_expires: Optional[date] = None
    email: Optional[EmailStr] = None
    phone: Optional[str] = None
    updated_at: Optional[datetime] = None  # Для оптимистичной блокировки


class PassengerResponse(PassengerBase):
    passenger_id: int
    bonus_miles: int
    loyalty_status: str
    created_at: datetime
    updated_at: datetime
    
    class Config:
        from_attributes = True


# ============================================
# Flight Schemas
# ============================================
class FlightBase(BaseModel):
    flight_number: str = Field(..., max_length=10)
    aircraft_id: int
    departure_airport_id: int
    arrival_airport_id: int
    scheduled_departure: datetime
    scheduled_arrival: datetime
    base_price: Decimal = Field(..., gt=0)
    business_price: Decimal = Field(..., gt=0)


class FlightCreate(FlightBase):
    available_economy: int
    available_business: int


class FlightUpdate(BaseModel):
    scheduled_departure: Optional[datetime] = None
    scheduled_arrival: Optional[datetime] = None
    status: Optional[str] = None
    gate: Optional[str] = None
    actual_departure: Optional[datetime] = None
    actual_arrival: Optional[datetime] = None
    updated_at: Optional[datetime] = None  # Для оптимистичной блокировки


class FlightResponse(FlightBase):
    flight_id: int
    status: str
    available_economy: int
    available_business: int
    gate: Optional[str]
    actual_departure: Optional[datetime]
    actual_arrival: Optional[datetime]
    created_at: datetime
    updated_at: datetime
    
    class Config:
        from_attributes = True


# ============================================
# Booking Schemas
# ============================================
class TicketCreate(BaseModel):
    flight_id: int
    passenger_id: int
    ticket_class: str = Field(default="economy", pattern="^(economy|business)$")
    seat_number: Optional[str] = None
    baggage_weight: int = Field(default=23, ge=0, le=50)


class BookingCreate(BaseModel):
    passenger_id: int
    contact_email: EmailStr
    contact_phone: Optional[str] = None
    tickets: List[TicketCreate]


class BookingUpdate(BaseModel):
    status: Optional[str] = None
    payment_status: Optional[str] = None
    updated_at: Optional[datetime] = None  # Для оптимистичной блокировки


class TicketResponse(BaseModel):
    ticket_id: int
    ticket_number: str
    flight_id: int
    passenger_id: int
    seat_number: Optional[str]
    ticket_class: str
    price: Decimal
    baggage_weight: int
    is_checked_in: bool
    boarding_pass_issued: bool
    
    class Config:
        from_attributes = True


class BookingResponse(BaseModel):
    booking_id: int
    booking_ref: str
    passenger_id: int
    contact_email: str
    contact_phone: Optional[str]
    booking_date: datetime
    total_amount: Decimal
    payment_status: str
    status: str
    tickets: List[TicketResponse] = []
    
    class Config:
        from_attributes = True


# ============================================
# Batch Import Schemas
# ============================================
class PassengerImport(BaseModel):
    first_name: str
    last_name: str
    passport_number: str
    birth_date: date
    nationality: Optional[str] = "Россия"
    email: Optional[str] = None
    phone: Optional[str] = None


class BatchImportRequest(BaseModel):
    passengers: List[PassengerImport]


class BatchImportResult(BaseModel):
    batch_id: str
    total_records: int
    successful: int
    failed: int
    errors: List[dict] = []


# ============================================
# Report Schemas
# ============================================
class FlightReportItem(BaseModel):
    flight_number: str
    departure_city: str
    arrival_city: str
    flight_date: date
    total_seats: int
    booked_seats: int
    occupancy_percent: Decimal
    ticket_revenue: Decimal
    services_revenue: Decimal
    total_revenue: Decimal


class RouteRevenueItem(BaseModel):
    departure_city: str
    arrival_city: str
    total_flights: int
    tickets_sold: int
    total_revenue: Decimal
    avg_ticket_price: Optional[Decimal]


# ============================================
# Audit Log Schemas
# ============================================
class AuditLogResponse(BaseModel):
    log_id: int
    table_name: str
    operation: str
    record_id: Optional[int]
    old_data: Optional[str]
    new_data: Optional[str]
    changed_by: Optional[str]
    changed_at: datetime
    client_ip: Optional[str]
    
    class Config:
        from_attributes = True
