from datetime import datetime
from typing import Literal
from pydantic import BaseModel, Field


# --- Auth ---
class LoginRequest(BaseModel):
    email: str
    password: str


class UserOut(BaseModel):
    id: int
    name: str
    email: str
    role: str
    location_or_origin: str
    active: bool

    model_config = {"from_attributes": True}


class LoginResponse(BaseModel):
    message: str
    user: UserOut


# --- UC-20: Retribution Rates ---
class RetributionRateOut(BaseModel):
    domestic_adult: int
    domestic_child: int
    foreign_adult: int
    foreign_child: int
    service_fee: int
    policy_note: str
    updated_at: datetime

    model_config = {"from_attributes": True}


class RetributionRateUpdate(BaseModel):
    domestic_adult: int = Field(ge=0)
    domestic_child: int = Field(ge=0)
    foreign_adult: int = Field(ge=0)
    foreign_child: int = Field(ge=0)
    service_fee: int = Field(ge=0)
    policy_note: str = "Updated via Admin Portal"


# --- UC-21: Destinations ---
class DestinationOut(BaseModel):
    id: int
    slug: str
    name: str
    region: str
    location_detail: str
    category: str
    best_time: str
    safety_tip: str
    description: str
    image_asset: str
    featured: bool

    model_config = {"from_attributes": True}


class DestinationCreate(BaseModel):
    name: str = Field(min_length=2, max_length=120)
    region: str = "EAST COAST"
    location_detail: str = "Nusa Penida, Klungkung"
    category: str = "Nature"
    best_time: str = "Best 07:00 - 10:00 AM"
    safety_tip: str = "Bring drinking water and grippy shoes."
    description: str = "Official tourist destination in Nusa Penida."
    image_asset: str = "assets/images/diamond_beach.jpg"
    featured: bool = False


class DestinationUpdate(BaseModel):
    name: str | None = None
    region: str | None = None
    location_detail: str | None = None
    category: str | None = None
    best_time: str | None = None
    safety_tip: str | None = None
    description: str | None = None
    featured: bool | None = None


# --- UC-23: Users & Roles ---
class UserCreate(BaseModel):
    name: str = Field(min_length=2, max_length=120)
    email: str = Field(min_length=5, max_length=160)
    password: str = Field(min_length=6, max_length=128)
    role: Literal["admin", "officer", "tourist"] = "officer"
    location_or_origin: str = "Klungkung Tourism Office"


class UserRoleUpdate(BaseModel):
    role: Literal["admin", "officer", "tourist"]


class UserStatusUpdate(BaseModel):
    active: bool


# --- UC-16 & UC-24: Tickets & Summary ---
class TicketOut(BaseModel):
    id: int
    ticket_code: str
    visit_date: str
    lead_visitor: str
    nationality: str
    category: str
    adults: int
    children: int
    total_paid: int
    payment_method: str
    status: str
    note: str | None

    model_config = {"from_attributes": True}


class RefundRequest(BaseModel):
    reason: str = "Refund approved via Admin Portal"


class ExecutiveSummaryOut(BaseModel):
    total_revenue_idr: int
    total_visitors: int
    total_tickets: int
    active_tickets: int
    used_tickets: int
    refunded_tickets: int
    foreign_share_percent: int
    domestic_share_percent: int
    recent_transactions: list[TicketOut]


# --- UC-18: Historical Uploads ---
class HistoricalUploadOut(BaseModel):
    id: int
    file_name: str
    row_count: int
    date_range: str
    uploaded_at: datetime

    model_config = {"from_attributes": True}


class HistoricalVisitRowOut(BaseModel):
    year_month: str
    domestic_visitors: int
    foreign_visitors: int
    total_visitors: int
    revenue_idr: int
    covid_period: bool

    model_config = {"from_attributes": True}


# --- UC-13: Midtrans Payment Gateway ---
class PaymentCreateRequest(BaseModel):
    visit_date: str = Field(min_length=4, max_length=40)
    category: Literal["domestic", "foreign"] = "foreign"
    adults: int = Field(ge=1, le=50)
    children: int = Field(ge=0, le=50)
    lead_visitor: str = Field(min_length=2, max_length=120)
    email: str = Field(min_length=5, max_length=160)
    nationality: str = Field(min_length=2, max_length=80)
    id_passport: str = Field(default="", max_length=60)
    payment_method: str = Field(default="QRIS (Instant)", max_length=60)


class PaymentSessionOut(BaseModel):
    order_id: str
    ticket_code: str
    gross_amount: int
    payment_method: str
    midtrans_status: str
    ticket_status: str
    snap_token: str
    redirect_url: str
    mode: str
    ticket: TicketOut


class PaymentStatusOut(BaseModel):
    order_id: str
    ticket_code: str
    gross_amount: int
    payment_method: str
    payment_type: str | None
    midtrans_status: str
    ticket_status: str
    mode: str
    paid_at: datetime | None
    ticket: TicketOut


# --- UC-19: Visitor Forecasting (Linear Regression Baseline) ---
class ForecastRequest(BaseModel):
    horizon_months: Literal[3, 6, 12] = 6
    use_seasonal_adjustment: bool = True


class ForecastPointOut(BaseModel):
    year_month: str
    month_label: str
    predicted_visitors: int
    predicted_revenue_idr: int
    season: Literal["low", "mid", "high"]


class ForecastResponseOut(BaseModel):
    model_name: str
    dataset_used: str
    data_points: int
    horizon_months: int
    intercept: float
    slope_per_month: float
    avg_revenue_per_visitor_idr: int
    mae: float
    rmse: float
    mape: float
    note: str
    predictions: list[ForecastPointOut]


# --- UC-12, UC-13, UC-14, UC-15, UC-16: Officer QR Validation & Scan Logs ---
class QrValidateRequest(BaseModel):
    ticket_code: str = Field(min_length=1, max_length=120)
    method: Literal["qr_camera", "manual_id"] = "qr_camera"
    officer_name: str = Field(default="Officer Wayan", max_length=120)
    checkpoint: str = Field(default="Banjar Nyuh Port", max_length=120)


class ScanLogOut(BaseModel):
    id: int
    ticket_code: str
    visitor_name: str
    category: str
    group_size: str
    visitor_count: int
    officer_name: str
    checkpoint: str
    method: str
    status: Literal["valid", "used", "invalid"]
    time_wita: str
    note: str | None = None
    scanned_at: datetime

    model_config = {"from_attributes": True}


class QrValidateResponse(BaseModel):
    status: Literal["valid", "used", "invalid"]
    ticket_code: str
    visitor_label: str
    group_size: str
    visitor_count: int
    timestamp_label: str
    message: str
    checkpoint: str
    method: str
    log: ScanLogOut


class OfficerScanLogsOut(BaseModel):
    checked_in_count: int
    already_used_count: int
    invalid_count: int
    total_scans: int
    logs: list[ScanLogOut]

