import hashlib
import os
from datetime import datetime, timezone
from sqlalchemy import BigInteger, Boolean, DateTime, ForeignKey, Integer, String, Text
from sqlalchemy.orm import Mapped, mapped_column, relationship

from .database import Base


def utc_now() -> datetime:
    return datetime.now(timezone.utc)


def hash_password(password: str, salt: bytes | None = None) -> str:
    salt_bytes = salt or os.urandom(16)
    dk = hashlib.pbkdf2_hmac("sha256", password.encode("utf-8"), salt_bytes, 100_000)
    return f"{salt_bytes.hex()}${dk.hex()}"


def verify_password(password: str, stored_hash: str) -> bool:
    try:
        salt_hex, dk_hex = stored_hash.split("$", 1)
        expected = hash_password(password, bytes.fromhex(salt_hex))
        return expected == stored_hash
    except ValueError:
        return False


class User(Base):
    __tablename__ = "users"

    id: Mapped[int] = mapped_column(Integer, primary_key=True, index=True)
    name: Mapped[str] = mapped_column(String(120), nullable=False)
    email: Mapped[str] = mapped_column(String(160), unique=True, index=True, nullable=False)
    password_hash: Mapped[str] = mapped_column(String(256), nullable=False)
    role: Mapped[str] = mapped_column(String(20), nullable=False, default="tourist")  # admin | officer | tourist
    location_or_origin: Mapped[str] = mapped_column(String(120), nullable=False, default="Indonesia")
    active: Mapped[bool] = mapped_column(Boolean, default=True, nullable=False)
    created_at: Mapped[datetime] = mapped_column(DateTime(timezone=True), default=utc_now)


class RetributionRate(Base):
    __tablename__ = "retribution_rates"

    id: Mapped[int] = mapped_column(Integer, primary_key=True, index=True)
    domestic_adult: Mapped[int] = mapped_column(Integer, nullable=False, default=15000)
    domestic_child: Mapped[int] = mapped_column(Integer, nullable=False, default=10000)
    foreign_adult: Mapped[int] = mapped_column(Integer, nullable=False, default=25000)
    foreign_child: Mapped[int] = mapped_column(Integer, nullable=False, default=15000)
    service_fee: Mapped[int] = mapped_column(Integer, nullable=False, default=2000)
    policy_note: Mapped[str] = mapped_column(String(200), nullable=False, default="OGOD Policy · Jul 2026")
    updated_at: Mapped[datetime] = mapped_column(DateTime(timezone=True), default=utc_now, onupdate=utc_now)


class Destination(Base):
    __tablename__ = "destinations"

    id: Mapped[int] = mapped_column(Integer, primary_key=True, index=True)
    slug: Mapped[str] = mapped_column(String(80), unique=True, index=True, nullable=False)
    name: Mapped[str] = mapped_column(String(120), nullable=False)
    region: Mapped[str] = mapped_column(String(60), nullable=False)
    location_detail: Mapped[str] = mapped_column(String(160), nullable=False)
    category: Mapped[str] = mapped_column(String(40), nullable=False)
    best_time: Mapped[str] = mapped_column(String(80), nullable=False)
    safety_tip: Mapped[str] = mapped_column(String(240), nullable=False)
    description: Mapped[str] = mapped_column(Text, nullable=False)
    image_asset: Mapped[str] = mapped_column(String(160), nullable=False, default="assets/images/diamond_beach.jpg")
    featured: Mapped[bool] = mapped_column(Boolean, default=False, nullable=False)
    created_at: Mapped[datetime] = mapped_column(DateTime(timezone=True), default=utc_now)


class Ticket(Base):
    __tablename__ = "tickets"

    id: Mapped[int] = mapped_column(Integer, primary_key=True, index=True)
    ticket_code: Mapped[str] = mapped_column(String(40), unique=True, index=True, nullable=False)
    visit_date: Mapped[str] = mapped_column(String(40), nullable=False)
    lead_visitor: Mapped[str] = mapped_column(String(120), nullable=False)
    nationality: Mapped[str] = mapped_column(String(80), nullable=False)
    category: Mapped[str] = mapped_column(String(20), nullable=False)  # domestic | foreign
    adults: Mapped[int] = mapped_column(Integer, nullable=False, default=1)
    children: Mapped[int] = mapped_column(Integer, nullable=False, default=0)
    total_paid: Mapped[int] = mapped_column(Integer, nullable=False)
    payment_method: Mapped[str] = mapped_column(String(60), nullable=False, default="QRIS · Midtrans")
    status: Mapped[str] = mapped_column(String(20), nullable=False, default="valid")  # valid | used | refunded
    note: Mapped[str | None] = mapped_column(String(200), nullable=True)
    updated_at: Mapped[datetime] = mapped_column(DateTime(timezone=True), default=utc_now, onupdate=utc_now)


class HistoricalUpload(Base):
    __tablename__ = "historical_uploads"

    id: Mapped[int] = mapped_column(Integer, primary_key=True, index=True)
    file_name: Mapped[str] = mapped_column(String(160), nullable=False)
    row_count: Mapped[int] = mapped_column(Integer, nullable=False)
    date_range: Mapped[str] = mapped_column(String(120), nullable=False)
    uploaded_at: Mapped[datetime] = mapped_column(DateTime(timezone=True), default=utc_now)

    rows: Mapped[list["HistoricalVisitRow"]] = relationship(
        back_populates="upload", cascade="all, delete-orphan"
    )


class HistoricalVisitRow(Base):
    __tablename__ = "historical_visit_rows"

    id: Mapped[int] = mapped_column(Integer, primary_key=True, index=True)
    upload_id: Mapped[int] = mapped_column(ForeignKey("historical_uploads.id"), index=True, nullable=False)
    year_month: Mapped[str] = mapped_column(String(16), nullable=False)  # e.g. 2025-11
    domestic_visitors: Mapped[int] = mapped_column(Integer, nullable=False, default=0)
    foreign_visitors: Mapped[int] = mapped_column(Integer, nullable=False, default=0)
    total_visitors: Mapped[int] = mapped_column(Integer, nullable=False, default=0)
    revenue_idr: Mapped[int] = mapped_column(BigInteger, nullable=False, default=0)
    covid_period: Mapped[bool] = mapped_column(Boolean, default=False, nullable=False)

    upload: Mapped[HistoricalUpload] = relationship(back_populates="rows")


class PaymentTransaction(Base):
    __tablename__ = "payment_transactions"

    id: Mapped[int] = mapped_column(Integer, primary_key=True, index=True)
    order_id: Mapped[str] = mapped_column(String(64), unique=True, index=True, nullable=False)
    ticket_code: Mapped[str] = mapped_column(String(40), index=True, nullable=False)
    customer_email: Mapped[str] = mapped_column(String(160), nullable=False)
    gross_amount: Mapped[int] = mapped_column(Integer, nullable=False)
    payment_method: Mapped[str] = mapped_column(String(60), nullable=False)
    payment_type: Mapped[str | None] = mapped_column(String(40), nullable=True)
    midtrans_transaction_id: Mapped[str | None] = mapped_column(String(100), nullable=True)
    midtrans_status: Mapped[str] = mapped_column(String(30), nullable=False, default="pending")
    snap_token: Mapped[str] = mapped_column(String(160), nullable=False)
    redirect_url: Mapped[str] = mapped_column(String(500), nullable=False)
    mode: Mapped[str] = mapped_column(String(20), nullable=False, default="sandbox")
    raw_notification: Mapped[str | None] = mapped_column(Text, nullable=True)
    created_at: Mapped[datetime] = mapped_column(DateTime(timezone=True), default=utc_now)
    paid_at: Mapped[datetime | None] = mapped_column(DateTime(timezone=True), nullable=True)


class ScanLog(Base):
    """UC-14, UC-15, UC-16: Server-side checkpoint QR/manual verification log."""

    __tablename__ = "scan_logs"

    id: Mapped[int] = mapped_column(Integer, primary_key=True, index=True)
    ticket_code: Mapped[str] = mapped_column(String(40), index=True, nullable=False)
    visitor_name: Mapped[str] = mapped_column(String(120), nullable=False)
    category: Mapped[str] = mapped_column(String(30), nullable=False, default="Foreign")
    group_size: Mapped[str] = mapped_column(String(60), nullable=False, default="1 Adult")
    visitor_count: Mapped[int] = mapped_column(Integer, nullable=False, default=1)
    officer_name: Mapped[str] = mapped_column(String(120), nullable=False, default="Officer Wayan")
    checkpoint: Mapped[str] = mapped_column(String(120), nullable=False, default="Banjar Nyuh Port")
    method: Mapped[str] = mapped_column(String(20), nullable=False, default="qr_camera")  # qr_camera | manual_id
    status: Mapped[str] = mapped_column(String(20), nullable=False, default="valid")  # valid | used | invalid
    note: Mapped[str | None] = mapped_column(String(240), nullable=True)
    scanned_at: Mapped[datetime] = mapped_column(DateTime(timezone=True), default=utc_now)


