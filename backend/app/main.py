import csv
import html
import io
import json
import math
import re
import secrets
from contextlib import asynccontextmanager
from datetime import datetime, timedelta, timezone
from typing import Any, Literal

from fastapi import Depends, FastAPI, File, HTTPException, Query, Request, UploadFile
from fastapi.middleware.cors import CORSMiddleware
from fastapi.responses import HTMLResponse, StreamingResponse
from openpyxl import Workbook
from reportlab.lib.pagesizes import A4
from reportlab.pdfgen import canvas
from sqlalchemy.orm import Session

from .database import Base, SessionLocal, engine, get_db
from .midtrans_client import (
    create_snap_transaction,
    fetch_midtrans_status,
    get_midtrans_config,
    map_midtrans_status_to_ticket_status,
    verify_webhook_signature,
)
from .models import (
    Destination,
    HistoricalUpload,
    HistoricalVisitRow,
    PaymentTransaction,
    RetributionRate,
    ScanLog,
    Ticket,
    User,
    hash_password,
    verify_password,
)
from .schemas import (
    DestinationCreate,
    DestinationOut,
    DestinationUpdate,
    ExecutiveSummaryOut,
    ForecastPointOut,
    ForecastRequest,
    ForecastResponseOut,
    HistoricalUploadOut,
    HistoricalVisitRowOut,
    LoginRequest,
    LoginResponse,
    OfficerScanLogsOut,
    PaymentCreateRequest,
    PaymentSessionOut,
    PaymentStatusOut,
    QrValidateRequest,
    QrValidateResponse,
    RefundRequest,
    RetributionRateOut,
    RetributionRateUpdate,
    ScanLogOut,
    TicketOut,
    UserCreate,
    UserOut,
    UserRoleUpdate,
    UserStatusUpdate,
)
from .seed import seed_database


@asynccontextmanager
async def lifespan(_: FastAPI):
    Base.metadata.create_all(bind=engine)
    db = SessionLocal()
    try:
        seed_database(db)
    finally:
        db.close()
    yield


app = FastAPI(
    title="Nusa Penida E-Retribution & Tourism API",
    description=(
        "FastAPI + SQLAlchemy backend for Dinas Pariwisata Kabupaten Klungkung. "
        "Active scope: Auth, UC-13 Midtrans Snap Payment Gateway & Webhooks, "
        "UC-16 Summary, UC-17 Reports (PDF/Excel), UC-18 Historical CSV Upload, "
        "UC-20 Retribution Rates, UC-21 Destinations, UC-23 Users & Roles, UC-24 Refunds."
    ),
    version="0.2.0",
    lifespan=lifespan,
)

app.add_middleware(
    CORSMiddleware,
    allow_origins=["*"],
    allow_credentials=True,
    allow_methods=["*"],
    allow_headers=["*"],
)


@app.get("/health", tags=["System"])
def health_check():
    return {"status": "ok", "service": "nusa-penida-eretribution-api"}


# ---------------------------------------------------------------------------
# Auth (Shared Login)
# ---------------------------------------------------------------------------
@app.post("/api/auth/login", response_model=LoginResponse, tags=["Auth"])
def login(payload: LoginRequest, db: Session = Depends(get_db)):
    user = db.query(User).filter(User.email == payload.email.strip().lower()).first()
    if not user or not verify_password(payload.password, user.password_hash):
        raise HTTPException(status_code=401, detail="Invalid email or password.")
    if not user.active:
        raise HTTPException(status_code=403, detail="Account is suspended.")
    return LoginResponse(message="Login successful", user=UserOut.model_validate(user))


# ---------------------------------------------------------------------------
# UC-16: Executive Summary Dashboard
# ---------------------------------------------------------------------------
@app.get("/api/admin/summary", response_model=ExecutiveSummaryOut, tags=["UC-16 & UC-17 · Summary & Reports"])
def get_executive_summary(db: Session = Depends(get_db)):
    tickets = db.query(Ticket).order_by(Ticket.id.desc()).all()
    settled = [t for t in tickets if t.status in {"valid", "used"}]
    total_revenue = sum(t.total_paid for t in settled)
    total_visitors = sum(t.adults + t.children for t in settled)
    active = sum(1 for t in tickets if t.status == "valid")
    used = sum(1 for t in tickets if t.status == "used")
    refunded = sum(1 for t in tickets if t.status == "refunded")
    foreign_cnt = sum(1 for t in settled if t.category == "foreign")
    foreign_pct = round((foreign_cnt / len(settled)) * 100) if settled else 0
    return ExecutiveSummaryOut(
        total_revenue_idr=total_revenue,
        total_visitors=total_visitors,
        total_tickets=len(tickets),
        active_tickets=active,
        used_tickets=used,
        refunded_tickets=refunded,
        foreign_share_percent=foreign_pct,
        domestic_share_percent=100 - foreign_pct if settled else 0,
        recent_transactions=[TicketOut.model_validate(t) for t in tickets[:10]],
    )


# ---------------------------------------------------------------------------
# UC-17: Export Reports (PDF / Excel)
# ---------------------------------------------------------------------------
@app.get("/api/admin/reports/export", tags=["UC-16 & UC-17 · Summary & Reports"])
def export_report(
    format: Literal["xlsx", "pdf"] = Query("xlsx"),
    db: Session = Depends(get_db),
):
    tickets = db.query(Ticket).order_by(Ticket.id.desc()).all()
    non_refunded = [t for t in tickets if t.status != "refunded"]
    total_revenue = sum(t.total_paid for t in non_refunded)
    total_visitors = sum(t.adults + t.children for t in non_refunded)

    if format == "xlsx":
        wb = Workbook()
        ws = wb.active
        ws.title = "Retribution Report"
        ws.append([
            "Ticket Code", "Visit Date", "Lead Visitor", "Nationality",
            "Category", "Adults", "Children", "Total Paid (IDR)", "Payment Method", "Status"
        ])
        for t in tickets:
            ws.append([
                t.ticket_code, t.visit_date, t.lead_visitor, t.nationality,
                t.category, t.adults, t.children, t.total_paid, t.payment_method, t.status,
            ])
        ws.append([])
        ws.append(["SUMMARY", "", "", "", "", "", "Total Visitors", total_visitors, "Net Revenue (IDR)", total_revenue])

        buf = io.BytesIO()
        wb.save(buf)
        buf.seek(0)
        return StreamingResponse(
            buf,
            media_type="application/vnd.openxmlformats-officedocument.spreadsheetml.sheet",
            headers={"Content-Disposition": 'attachment; filename="nusa_penida_retribution_report.xlsx"'},
        )

    # PDF export via ReportLab
    buf = io.BytesIO()
    c = canvas.Canvas(buf, pagesize=A4)
    _, height = A4
    y = height - 50
    c.setFont("Helvetica-Bold", 15)
    c.drawString(50, y, "Dinas Pariwisata Kabupaten Klungkung")
    y -= 20
    c.setFont("Helvetica", 11)
    c.drawString(50, y, "Nusa Penida E-Retribution Official Summary Report")
    y -= 28
    c.setFont("Helvetica-Bold", 10)
    c.drawString(50, y, f"Net Revenue: IDR {total_revenue:,}   |   Total Visitors: {total_visitors}   |   Records: {len(tickets)}")
    y -= 24
    c.setFont("Helvetica-Bold", 9)
    c.drawString(50, y, "Ticket Code")
    c.drawString(160, y, "Date")
    c.drawString(235, y, "Visitor")
    c.drawString(360, y, "Category")
    c.drawString(430, y, "Amount (IDR)")
    c.drawString(515, y, "Status")
    y -= 14
    c.setFont("Helvetica", 9)
    for t in tickets:
        if y < 60:
            c.showPage()
            y = height - 50
            c.setFont("Helvetica", 9)
        c.drawString(50, y, t.ticket_code)
        c.drawString(160, y, t.visit_date)
        c.drawString(235, y, t.lead_visitor[:22])
        c.drawString(360, y, t.category)
        c.drawString(430, y, f"{t.total_paid:,}")
        c.drawString(515, y, t.status.upper())
        y -= 15
    c.save()
    buf.seek(0)
    return StreamingResponse(
        buf,
        media_type="application/pdf",
        headers={"Content-Disposition": 'attachment; filename="nusa_penida_retribution_report.pdf"'},
    )


# ---------------------------------------------------------------------------
# UC-18: Upload Historical Visitor Data (CSV)
# ---------------------------------------------------------------------------
@app.get("/api/admin/historical-uploads", response_model=list[HistoricalUploadOut], tags=["UC-18 · Historical Data"])
def list_historical_uploads(db: Session = Depends(get_db)):
    return db.query(HistoricalUpload).order_by(HistoricalUpload.id.desc()).all()


@app.post("/api/admin/historical-uploads", response_model=HistoricalUploadOut, status_code=201, tags=["UC-18 · Historical Data"])
async def upload_historical_csv(file: UploadFile = File(...), db: Session = Depends(get_db)):
    if not file.filename or not file.filename.lower().endswith(".csv"):
        raise HTTPException(status_code=400, detail="Only .csv files are supported.")
    raw = (await file.read()).decode("utf-8-sig")
    reader = csv.DictReader(io.StringIO(raw))
    parsed_rows = []
    for row in reader:
        ym = (row.get("year_month") or "").strip()
        if not ym:
            continue
        dom = int(row.get("domestic_visitors") or 0)
        for_ = int(row.get("foreign_visitors") or 0)
        tot = int(row.get("total_visitors") or (dom + for_))
        rev = int(row.get("revenue_idr") or 0)
        cov = str(row.get("covid_period") or "").strip().lower() in {"1", "true", "yes"}
        parsed_rows.append((ym, dom, for_, tot, rev, cov))

    if not parsed_rows:
        raise HTTPException(
            status_code=400,
            detail="CSV must contain year_month and total_visitors (or domestic_visitors + foreign_visitors).",
        )

    date_range = f"{parsed_rows[0][0]} to {parsed_rows[-1][0]}"
    upload = HistoricalUpload(
        file_name=file.filename,
        row_count=len(parsed_rows),
        date_range=date_range,
    )
    db.add(upload)
    db.flush()
    for ym, dom, for_, tot, rev, cov in parsed_rows:
        db.add(
            HistoricalVisitRow(
                upload_id=upload.id,
                year_month=ym,
                domestic_visitors=dom,
                foreign_visitors=for_,
                total_visitors=tot,
                revenue_idr=rev,
                covid_period=cov,
            )
        )
    db.commit()
    db.refresh(upload)
    return upload


@app.get(
    "/api/admin/historical-uploads/{upload_id}/rows",
    response_model=list[HistoricalVisitRowOut],
    tags=["UC-18 · Historical Data"],
)
def get_historical_rows(upload_id: int, db: Session = Depends(get_db)):
    upload = db.query(HistoricalUpload).filter(HistoricalUpload.id == upload_id).first()
    if not upload:
        raise HTTPException(status_code=404, detail="Upload not found.")
    return db.query(HistoricalVisitRow).filter(HistoricalVisitRow.upload_id == upload_id).all()


# ---------------------------------------------------------------------------
# UC-20: Manage Retribution Rates
# ---------------------------------------------------------------------------
@app.get("/api/rates", response_model=RetributionRateOut, tags=["UC-20 · Retribution Rates"])
def get_rates(db: Session = Depends(get_db)):
    rate = db.query(RetributionRate).first()
    if not rate:
        raise HTTPException(status_code=404, detail="Rates not configured.")
    return rate


@app.put("/api/admin/rates", response_model=RetributionRateOut, tags=["UC-20 · Retribution Rates"])
def update_rates(payload: RetributionRateUpdate, db: Session = Depends(get_db)):
    rate = db.query(RetributionRate).first()
    if not rate:
        rate = RetributionRate()
        db.add(rate)
    rate.domestic_adult = payload.domestic_adult
    rate.domestic_child = payload.domestic_child
    rate.foreign_adult = payload.foreign_adult
    rate.foreign_child = payload.foreign_child
    rate.service_fee = payload.service_fee
    rate.policy_note = payload.policy_note
    db.commit()
    db.refresh(rate)
    return rate


# ---------------------------------------------------------------------------
# UC-21: Manage Tourist Destinations
# ---------------------------------------------------------------------------
@app.get("/api/destinations", response_model=list[DestinationOut], tags=["UC-21 · Destinations"])
def list_destinations(db: Session = Depends(get_db)):
    return db.query(Destination).order_by(Destination.id.desc()).all()


@app.post("/api/admin/destinations", response_model=DestinationOut, status_code=201, tags=["UC-21 · Destinations"])
def create_destination(payload: DestinationCreate, db: Session = Depends(get_db)):
    base_slug = re.sub(r"[^a-z0-9]+", "-", payload.name.lower()).strip("-") or "place"
    slug = base_slug
    idx = 1
    while db.query(Destination).filter(Destination.slug == slug).first():
        idx += 1
        slug = f"{base_slug}-{idx}"
    dest = Destination(slug=slug, **payload.model_dump())
    db.add(dest)
    db.commit()
    db.refresh(dest)
    return dest


@app.put("/api/admin/destinations/{dest_id}", response_model=DestinationOut, tags=["UC-21 · Destinations"])
def update_destination(dest_id: int, payload: DestinationUpdate, db: Session = Depends(get_db)):
    dest = db.query(Destination).filter(Destination.id == dest_id).first()
    if not dest:
        raise HTTPException(status_code=404, detail="Destination not found.")
    for field, value in payload.model_dump(exclude_unset=True).items():
        setattr(dest, field, value)
    db.commit()
    db.refresh(dest)
    return dest


@app.delete("/api/admin/destinations/{dest_id}", tags=["UC-21 · Destinations"])
def delete_destination(dest_id: int, db: Session = Depends(get_db)):
    dest = db.query(Destination).filter(Destination.id == dest_id).first()
    if not dest:
        raise HTTPException(status_code=404, detail="Destination not found.")
    db.delete(dest)
    db.commit()
    return {"deleted": True, "id": dest_id}


# ---------------------------------------------------------------------------
# UC-23: Manage Users & Roles
# ---------------------------------------------------------------------------
@app.get("/api/admin/users", response_model=list[UserOut], tags=["UC-23 · Users & Roles"])
def list_users(role: str | None = None, db: Session = Depends(get_db)):
    q = db.query(User)
    if role:
        q = q.filter(User.role == role.lower())
    return q.order_by(User.id.desc()).all()


@app.post("/api/admin/users", response_model=UserOut, status_code=201, tags=["UC-23 · Users & Roles"])
def create_user(payload: UserCreate, db: Session = Depends(get_db)):
    email = payload.email.strip().lower()
    if db.query(User).filter(User.email == email).first():
        raise HTTPException(status_code=409, detail="Email already registered.")
    user = User(
        name=payload.name.strip(),
        email=email,
        password_hash=hash_password(payload.password),
        role=payload.role,
        location_or_origin=payload.location_or_origin.strip(),
    )
    db.add(user)
    db.commit()
    db.refresh(user)
    return user


@app.patch("/api/admin/users/{user_id}/role", response_model=UserOut, tags=["UC-23 · Users & Roles"])
def update_user_role(user_id: int, payload: UserRoleUpdate, db: Session = Depends(get_db)):
    user = db.query(User).filter(User.id == user_id).first()
    if not user:
        raise HTTPException(status_code=404, detail="User not found.")
    user.role = payload.role
    db.commit()
    db.refresh(user)
    return user


@app.patch("/api/admin/users/{user_id}/status", response_model=UserOut, tags=["UC-23 · Users & Roles"])
def update_user_status(user_id: int, payload: UserStatusUpdate, db: Session = Depends(get_db)):
    user = db.query(User).filter(User.id == user_id).first()
    if not user:
        raise HTTPException(status_code=404, detail="User not found.")
    user.active = payload.active
    db.commit()
    db.refresh(user)
    return user


@app.delete("/api/admin/users/{user_id}", tags=["UC-23 · Users & Roles"])
def delete_user(user_id: int, db: Session = Depends(get_db)):
    user = db.query(User).filter(User.id == user_id).first()
    if not user:
        raise HTTPException(status_code=404, detail="User not found.")
    db.delete(user)
    db.commit()
    return {"deleted": True, "id": user_id}


# ---------------------------------------------------------------------------
# UC-24: Manage / Process Ticket Refunds
# ---------------------------------------------------------------------------
@app.get("/api/admin/tickets", response_model=list[TicketOut], tags=["UC-24 · Refunds & Tickets"])
def list_tickets(status: str | None = None, db: Session = Depends(get_db)):
    q = db.query(Ticket)
    if status:
        q = q.filter(Ticket.status == status.lower())
    return q.order_by(Ticket.id.desc()).all()


@app.post("/api/admin/tickets/{ticket_code}/refund", response_model=TicketOut, tags=["UC-24 · Refunds & Tickets"])
def refund_ticket(ticket_code: str, payload: RefundRequest, db: Session = Depends(get_db)):
    ticket = db.query(Ticket).filter(Ticket.ticket_code == ticket_code).first()
    if not ticket:
        raise HTTPException(status_code=404, detail="Ticket not found.")
    if ticket.status == "refunded":
        raise HTTPException(status_code=400, detail="Ticket is already refunded.")
    if ticket.status == "used":
        raise HTTPException(status_code=400, detail="Used tickets cannot be refunded.")
    ticket.status = "refunded"
    ticket.note = payload.reason
    db.commit()
    db.refresh(ticket)
    return ticket


# ---------------------------------------------------------------------------
# UC-13: Midtrans Snap Payment Gateway, Status Polling, Webhook & PDF Receipt
# ---------------------------------------------------------------------------
def _generate_ticket_code(db: Session) -> str:
    now = datetime.now(timezone.utc)
    prefix = f"NP-{now.strftime('%y%m%d')}"
    for _ in range(10):
        suffix = f"{secrets.randbelow(9000) + 1000}"
        code = f"{prefix}-{suffix}"
        if not db.query(Ticket).filter(Ticket.ticket_code == code).first():
            return code
    return f"{prefix}-{secrets.token_hex(2).upper()}"


def _apply_payment_transition(
    *,
    db: Session,
    tx: PaymentTransaction,
    ticket: Ticket,
    transaction_status: str,
    fraud_status: str | None = None,
    payment_type: str | None = None,
    midtrans_transaction_id: str | None = None,
    raw_payload: dict[str, Any] | None = None,
) -> None:
    tx.midtrans_status = (transaction_status or "pending").lower()
    if payment_type:
        tx.payment_type = payment_type
    if midtrans_transaction_id:
        tx.midtrans_transaction_id = midtrans_transaction_id
    if raw_payload is not None:
        tx.raw_notification = json.dumps(raw_payload)

    new_ticket_status = map_midtrans_status_to_ticket_status(
        tx.midtrans_status, fraud_status
    )
    if new_ticket_status == "valid":
        ticket.status = "valid"
        ticket.note = f"Paid via Midtrans ({payment_type or tx.payment_method})"
        if tx.paid_at is None:
            tx.paid_at = datetime.now(timezone.utc)
    elif new_ticket_status in {"refunded", "cancelled"}:
        ticket.status = new_ticket_status
        ticket.note = f"Midtrans status: {tx.midtrans_status}"
    else:
        ticket.status = "pending"

    db.commit()
    db.refresh(tx)
    db.refresh(ticket)


@app.post(
    "/api/payments/create",
    response_model=PaymentSessionOut,
    status_code=201,
    tags=["UC-13 · Midtrans Payment"],
)
async def create_payment_session(
    payload: PaymentCreateRequest,
    request: Request,
    db: Session = Depends(get_db),
):
    rate = db.query(RetributionRate).first()
    if not rate:
        raise HTTPException(status_code=500, detail="Retribution rates not configured.")

    adult_price = rate.domestic_adult if payload.category == "domestic" else rate.foreign_adult
    child_price = rate.domestic_child if payload.category == "domestic" else rate.foreign_child
    service_fee = rate.service_fee

    adult_subtotal = payload.adults * adult_price
    child_subtotal = payload.children * child_price
    gross_amount = adult_subtotal + child_subtotal + service_fee

    ticket_code = _generate_ticket_code(db)
    order_id = f"{ticket_code}-{secrets.token_hex(2).upper()}"

    ticket = Ticket(
        ticket_code=ticket_code,
        visit_date=payload.visit_date,
        lead_visitor=payload.lead_visitor.strip(),
        nationality=payload.nationality.strip(),
        category=payload.category,
        adults=payload.adults,
        children=payload.children,
        total_paid=gross_amount,
        payment_method=f"{payload.payment_method} · Midtrans",
        status="pending",
        note=f"Awaiting Midtrans payment ({order_id})",
    )
    db.add(ticket)
    db.flush()

    item_details: list[dict[str, Any]] = [
        {
            "id": f"retrib-{payload.category}-adult",
            "price": adult_price,
            "quantity": payload.adults,
            "name": f"Nusa Penida Pass ({payload.category.title()} Adult)",
        }
    ]
    if payload.children > 0:
        item_details.append(
            {
                "id": f"retrib-{payload.category}-child",
                "price": child_price,
                "quantity": payload.children,
                "name": f"Nusa Penida Pass ({payload.category.title()} Child)",
            }
        )
    if service_fee > 0:
        item_details.append(
            {
                "id": "service-fee",
                "price": service_fee,
                "quantity": 1,
                "name": "Payment Gateway Service Fee",
            }
        )

    cfg = get_midtrans_config()
    base_url = str(request.base_url).rstrip("/")
    finish_url = f"{base_url}/api/payments/callback/finish?order_id={order_id}"

    if cfg.is_configured:
        try:
            snap = await create_snap_transaction(
                cfg=cfg,
                order_id=order_id,
                gross_amount=gross_amount,
                item_details=item_details,
                customer_name=payload.lead_visitor.strip(),
                customer_email=payload.email.strip(),
                payment_method=payload.payment_method,
                finish_url=finish_url,
            )
            snap_token = str(snap.get("token") or "")
            redirect_url = str(snap.get("redirect_url") or "")
            if not redirect_url:
                raise RuntimeError("Midtrans Snap response missing redirect_url")
        except Exception as exc:
            db.rollback()
            raise HTTPException(status_code=502, detail=str(exc)) from exc
    else:
        snap_token = f"sim-{secrets.token_hex(12)}"
        redirect_url = f"{base_url}/api/payments/sandbox-ui/{order_id}"

    tx = PaymentTransaction(
        order_id=order_id,
        ticket_code=ticket_code,
        customer_email=payload.email.strip(),
        gross_amount=gross_amount,
        payment_method=payload.payment_method,
        midtrans_status="pending",
        snap_token=snap_token,
        redirect_url=redirect_url,
        mode=cfg.mode_label,
    )
    db.add(tx)
    db.commit()
    db.refresh(tx)
    db.refresh(ticket)

    return PaymentSessionOut(
        order_id=tx.order_id,
        ticket_code=tx.ticket_code,
        gross_amount=tx.gross_amount,
        payment_method=tx.payment_method,
        midtrans_status=tx.midtrans_status,
        ticket_status=ticket.status,
        snap_token=tx.snap_token,
        redirect_url=tx.redirect_url,
        mode=tx.mode,
        ticket=TicketOut.model_validate(ticket),
    )


@app.get(
    "/api/payments/{order_id}/status",
    response_model=PaymentStatusOut,
    tags=["UC-13 · Midtrans Payment"],
)
async def get_payment_status(order_id: str, db: Session = Depends(get_db)):
    tx = db.query(PaymentTransaction).filter(PaymentTransaction.order_id == order_id).first()
    if not tx:
        raise HTTPException(status_code=404, detail="Payment order not found.")
    ticket = db.query(Ticket).filter(Ticket.ticket_code == tx.ticket_code).first()
    if not ticket:
        raise HTTPException(status_code=404, detail="Ticket not found.")

    cfg = get_midtrans_config()
    if cfg.is_configured and tx.mode != "simulator" and tx.midtrans_status == "pending":
        try:
            remote = await fetch_midtrans_status(cfg=cfg, order_id=order_id)
            remote_status = str(remote.get("transaction_status") or "pending")
            if remote_status.lower() != "pending":
                _apply_payment_transition(
                    db=db,
                    tx=tx,
                    ticket=ticket,
                    transaction_status=remote_status,
                    fraud_status=remote.get("fraud_status"),
                    payment_type=remote.get("payment_type"),
                    midtrans_transaction_id=remote.get("transaction_id"),
                    raw_payload=remote,
                )
        except Exception:
            # Keep local state if Midtrans returns 404 (not yet opened by customer)
            pass

    return PaymentStatusOut(
        order_id=tx.order_id,
        ticket_code=tx.ticket_code,
        gross_amount=tx.gross_amount,
        payment_method=tx.payment_method,
        payment_type=tx.payment_type,
        midtrans_status=tx.midtrans_status,
        ticket_status=ticket.status,
        mode=tx.mode,
        paid_at=tx.paid_at,
        ticket=TicketOut.model_validate(ticket),
    )


@app.post("/api/payments/midtrans-webhook", tags=["UC-13 · Midtrans Payment"])
async def midtrans_webhook(request: Request, db: Session = Depends(get_db)):
    """Official Midtrans HTTP notification webhook with SHA-512 signature check."""
    body: dict[str, Any] = await request.json()
    order_id = str(body.get("order_id") or "")
    status_code = str(body.get("status_code") or "")
    gross_amount = str(body.get("gross_amount") or "")
    signature_key = str(body.get("signature_key") or "")
    transaction_status = str(body.get("transaction_status") or "")

    tx = db.query(PaymentTransaction).filter(PaymentTransaction.order_id == order_id).first()
    if not tx:
        raise HTTPException(status_code=404, detail="Order not found.")
    ticket = db.query(Ticket).filter(Ticket.ticket_code == tx.ticket_code).first()
    if not ticket:
        raise HTTPException(status_code=404, detail="Ticket not found.")

    cfg = get_midtrans_config()
    if cfg.is_configured and tx.mode != "simulator":
        ok = verify_webhook_signature(
            order_id=order_id,
            status_code=status_code,
            gross_amount=gross_amount,
            signature_key=signature_key,
            server_key=cfg.server_key,
        )
        if not ok:
            raise HTTPException(status_code=401, detail="Invalid Midtrans signature_key.")

    _apply_payment_transition(
        db=db,
        tx=tx,
        ticket=ticket,
        transaction_status=transaction_status,
        fraud_status=body.get("fraud_status"),
        payment_type=body.get("payment_type"),
        midtrans_transaction_id=body.get("transaction_id"),
        raw_payload=body,
    )
    return {
        "received": True,
        "order_id": tx.order_id,
        "midtrans_status": tx.midtrans_status,
        "ticket_status": ticket.status,
    }


@app.get(
    "/api/payments/callback/finish",
    response_class=HTMLResponse,
    tags=["UC-13 · Midtrans Payment"],
)
def midtrans_finish_page(order_id: str = "", transaction_status: str = ""):
    safe_order = html.escape(order_id)
    safe_status = html.escape(transaction_status or "processed")
    return HTMLResponse(
        f"""<!doctype html>
<html><head><meta name="viewport" content="width=device-width,initial-scale=1">
<style>
body{{font-family:-apple-system,Segoe UI,Roboto,sans-serif;background:#0B1A22;color:#fff;display:flex;align-items:center;justify-content:center;min-height:100vh;margin:0;padding:24px;}}
.card{{background:#fff;color:#0F1D27;border-radius:20px;padding:28px;max-width:360px;width:100%;text-align:center;}}
.badge{{display:inline-block;background:#E8F5EC;color:#166534;padding:6px 14px;border-radius:999px;font-weight:700;font-size:12px;margin-bottom:12px;}}
h2{{margin:0 0 8px;font-size:20px;}}
p{{margin:0;color:#475569;font-size:13px;line-height:1.5;}}
</style></head>
<body><div class="card">
<div class="badge">MIDTRANS CALLBACK · {safe_status.upper()}</div>
<h2>Verifying Payment...</h2>
<p>Order <b>{safe_order}</b> has finished checkout. Returning you to your Nusa Penida digital pass.</p>
</div></body></html>"""
    )


@app.get(
    "/api/payments/sandbox-ui/{order_id}",
    response_class=HTMLResponse,
    tags=["UC-13 · Midtrans Payment"],
)
def midtrans_sandbox_simulator_ui(order_id: str, db: Session = Depends(get_db)):
    """Interactive Midtrans Snap Sandbox Simulator page used when MIDTRANS_SERVER_KEY is not set."""
    tx = db.query(PaymentTransaction).filter(PaymentTransaction.order_id == order_id).first()
    if not tx:
        raise HTTPException(status_code=404, detail="Payment order not found.")
    ticket = db.query(Ticket).filter(Ticket.ticket_code == tx.ticket_code).first()
    lead = html.escape(ticket.lead_visitor if ticket else "Visitor")
    method = html.escape(tx.payment_method)
    amount_str = f"Rp {tx.gross_amount:,}"
    va_num = "8801" + re.sub(r"[^0-9]", "", tx.ticket_code)[-8:].ljust(10, "4")

    return HTMLResponse(
        f"""<!doctype html>
<html>
<head>
<meta name="viewport" content="width=device-width,initial-scale=1">
<title>Midtrans Snap Sandbox</title>
<style>
  *{{box-sizing:border-box;font-family:-apple-system,Segoe UI,Roboto,sans-serif;}}
  body{{margin:0;background:#F7F9FB;color:#0F1D27;}}
  .top{{background:#0F2D3D;color:#fff;padding:18px 20px;}}
  .top small{{color:#94B4C1;letter-spacing:.8px;font-size:10px;font-weight:700;text-transform:uppercase;}}
  .top h1{{margin:4px 0 0;font-size:18px;}}
  .amt{{font-size:24px;font-weight:800;margin-top:8px;}}
  .wrap{{padding:18px 18px 28px;max-width:420px;margin:0 auto;}}
  .notice{{background:#E6F0F4;border:1px solid #CFE0E8;border-radius:14px;padding:12px 14px;font-size:12px;color:#1D5B72;margin-bottom:16px;line-height:1.45;}}
  .card{{background:#fff;border:1px solid #E2E8F0;border-radius:18px;padding:18px;margin-bottom:16px;}}
  .row{{display:flex;justify-content:space-between;font-size:13px;padding:7px 0;border-bottom:1px solid #EEF2F5;}}
  .row:last-child{{border-bottom:none;}}
  .muted{{color:#64748B;}}
  .qr{{width:168px;height:168px;margin:14px auto;background:#fff;border:2px solid #0F2D3D;border-radius:14px;display:flex;align-items:center;justify-content:center;flex-direction:column;font-weight:700;color:#0F2D3D;font-size:12px;}}
  .va{{background:#F7F9FB;border:1px dashed #CBD5E1;border-radius:12px;padding:12px;text-align:center;font-size:17px;font-weight:800;letter-spacing:1.4px;color:#0F2D3D;margin:10px 0;}}
  .btn{{display:block;width:100%;border:none;border-radius:25px;padding:14px;font-size:14px;font-weight:700;cursor:pointer;margin-bottom:10px;}}
  .btn-pay{{background:#166534;color:#fff;}}
  .btn-cancel{{background:#fff;color:#991B1B;border:1px solid #E2E8F0;}}
</style>
</head>
<body>
  <div class="top">
    <small>MIDTRANS SNAP · SANDBOX SIMULATOR</small>
    <h1>Dinas Pariwisata Klungkung</h1>
    <div class="amt">{amount_str}</div>
  </div>
  <div class="wrap">
    <div class="notice">
      <b>Sandbox Simulator Mode:</b> Set <code>MIDTRANS_SERVER_KEY</code> in <code>backend/.env</code> to connect your live Midtrans Sandbox account.
    </div>
    <div class="card">
      <div class="row"><span class="muted">Order ID</span><b>{html.escape(tx.order_id)}</b></div>
      <div class="row"><span class="muted">Ticket Code</span><b>{html.escape(tx.ticket_code)}</b></div>
      <div class="row"><span class="muted">Visitor</span><b>{lead}</b></div>
      <div class="row"><span class="muted">Method</span><b>{method}</b></div>
      <div class="qr">
        <div style="font-size:11px;letter-spacing:1.2px;margin-bottom:6px;">QRIS · MIDTRANS</div>
        <div style="width:110px;height:110px;background:repeating-conic-gradient(#0F1D27 0% 25%,#fff 0% 50%) 50%/22px 22px;border-radius:6px;"></div>
      </div>
      <div class="va">VA {va_num}</div>
    </div>
    <form method="post" action="/api/payments/sandbox-ui/{html.escape(tx.order_id)}/complete?result=settlement">
      <button class="btn btn-pay" type="submit">Simulate Successful Payment ({amount_str})</button>
    </form>
    <form method="post" action="/api/payments/sandbox-ui/{html.escape(tx.order_id)}/complete?result=cancel">
      <button class="btn btn-cancel" type="submit">Simulate Cancel / Failed</button>
    </form>
  </div>
</body>
</html>"""
    )


@app.post(
    "/api/payments/sandbox-ui/{order_id}/complete",
    response_class=HTMLResponse,
    tags=["UC-13 · Midtrans Payment"],
)
def complete_sandbox_simulator(
    order_id: str,
    result: Literal["settlement", "cancel", "expire"] = Query("settlement"),
    db: Session = Depends(get_db),
):
    tx = db.query(PaymentTransaction).filter(PaymentTransaction.order_id == order_id).first()
    if not tx:
        raise HTTPException(status_code=404, detail="Payment order not found.")
    ticket = db.query(Ticket).filter(Ticket.ticket_code == tx.ticket_code).first()
    if not ticket:
        raise HTTPException(status_code=404, detail="Ticket not found.")

    _apply_payment_transition(
        db=db,
        tx=tx,
        ticket=ticket,
        transaction_status=result,
        payment_type="qris" if "qris" in tx.payment_method.lower() else "bank_transfer",
        midtrans_transaction_id=f"sim-tx-{secrets.token_hex(6)}",
        raw_payload={"order_id": order_id, "transaction_status": result, "simulated": True},
    )
    status_code = "200" if result == "settlement" else "202"
    return HTMLResponse(
        f"""<!doctype html><html><head>
<meta http-equiv="refresh" content="0;url=/api/payments/callback/finish?order_id={html.escape(order_id)}&status_code={status_code}&transaction_status={result}">
</head><body>Redirecting...</body></html>"""
    )


@app.get("/api/tickets/{ticket_code}/receipt.pdf", tags=["UC-13 · Midtrans Payment"])
def download_ticket_receipt_pdf(ticket_code: str, db: Session = Depends(get_db)):
    ticket = db.query(Ticket).filter(Ticket.ticket_code == ticket_code).first()
    if not ticket:
        raise HTTPException(status_code=404, detail="Ticket not found.")

    buf = io.BytesIO()
    c = canvas.Canvas(buf, pagesize=A4)
    _, height = A4
    y = height - 60
    c.setFont("Helvetica-Bold", 16)
    c.drawString(50, y, "DINAS PARIWISATA KABUPATEN KLUNGKUNG")
    y -= 20
    c.setFont("Helvetica", 11)
    c.drawString(50, y, "Official Nusa Penida E-Retribution Digital Receipt")
    y -= 34

    fields = [
        ("Booking Reference", ticket.ticket_code),
        ("Visit Date", ticket.visit_date),
        ("Lead Visitor", f"{ticket.lead_visitor} ({ticket.nationality})"),
        ("Visitor Category", ticket.category.title()),
        ("Group Size", f"{ticket.adults} Adult(s), {ticket.children} Child(ren)"),
        ("Payment Method", ticket.payment_method),
        ("Total Paid", f"IDR {ticket.total_paid:,}"),
        ("Status", ticket.status.upper()),
    ]
    for label, value in fields:
        c.setFont("Helvetica-Bold", 10)
        c.drawString(50, y, f"{label}:")
        c.setFont("Helvetica", 10)
        c.drawString(190, y, value)
        y -= 22

    y -= 16
    c.setFont("Helvetica-Oblique", 9)
    c.drawString(50, y, "Present your QR digital pass to the port officer upon arrival in Nusa Penida.")
    c.save()
    buf.seek(0)
    return StreamingResponse(
        buf,
        media_type="application/pdf",
        headers={"Content-Disposition": f'attachment; filename="{ticket.ticket_code}_receipt.pdf"'},
    )


# ---------------------------------------------------------------------------
# UC-19: Visitor Forecasting (Linear Regression Baseline on Official Data)
# ---------------------------------------------------------------------------
_MONTH_NAMES = ["Jan", "Feb", "Mar", "Apr", "May", "Jun", "Jul", "Aug", "Sep", "Oct", "Nov", "Dec"]


@app.post("/api/admin/forecast/run", response_model=ForecastResponseOut, tags=["UC-19 · Visitor Forecasting"])
def run_linear_regression_forecast(payload: ForecastRequest, db: Session = Depends(get_db)):
    latest_upload = db.query(HistoricalUpload).order_by(HistoricalUpload.id.desc()).first()
    if not latest_upload:
        raise HTTPException(status_code=404, detail="No historical dataset uploaded yet.")

    rows = (
        db.query(HistoricalVisitRow)
        .filter(HistoricalVisitRow.upload_id == latest_upload.id)
        .order_by(HistoricalVisitRow.year_month.asc())
        .all()
    )
    if len(rows) < 3:
        raise HTTPException(status_code=400, detail="At least 3 monthly records are required to run linear regression.")

    y = [max(r.total_visitors, 1) for r in rows]
    n = len(y)
    xs = list(range(1, n + 1))

    # Ordinary Least Squares (OLS) Linear Regression: y = a + b * t
    mx = sum(xs) / n
    my = sum(y) / n
    denom = sum((x - mx) ** 2 for x in xs)
    slope = sum((x - mx) * (yv - my) for x, yv in zip(xs, y)) / denom if denom else 0.0
    intercept = my - slope * mx
    trend_fitted = [max(intercept + slope * x, 1.0) for x in xs]

    # Optional multiplicative monthly seasonal index (captures High/Low seasons)
    if payload.use_seasonal_adjustment and n >= 12:
        ratios = [yv / fv for yv, fv in zip(y, trend_fitted)]
        month_idx = []
        for m_i in range(12):
            m_vals = [ratios[i] for i in range(m_i, n, 12)]
            month_idx.append(sum(m_vals) / len(m_vals))
        avg_idx = sum(month_idx) / 12.0
        month_idx = [v / avg_idx for v in month_idx]
        fitted = [trend_fitted[i] * month_idx[i % 12] for i in range(n)]
        model_name = "Seasonal Linear Regression (OLS Trend + Monthly Index)"
    else:
        month_idx = [1.0] * 12
        fitted = trend_fitted
        model_name = "Simple Linear Regression (OLS)"

    mae = round(sum(abs(yv - fv) for yv, fv in zip(y, fitted)) / n, 1)
    rmse = round(math.sqrt(sum((yv - fv) ** 2 for yv, fv in zip(y, fitted)) / n), 1)
    mape = round(sum(abs(yv - fv) / yv for yv, fv in zip(y, fitted)) / n * 100.0, 1)

    total_rev = sum(r.revenue_idr for r in rows if r.revenue_idr > 0)
    total_vis_with_rev = sum(r.total_visitors for r in rows if r.revenue_idr > 0)
    avg_rev_per_visitor = round(total_rev / total_vis_with_rev) if total_vis_with_rev > 0 else 25000

    # Parse last year_month (e.g. 2026-12) to project forward
    last_ym = rows[-1].year_month
    try:
        last_year, last_month = [int(p) for p in last_ym.split("-")[:2]]
    except ValueError:
        last_year, last_month = 2026, 12

    raw_preds: list[tuple[str, str, int, int]] = []
    for h in range(1, payload.horizon_months + 1):
        m_zero = (last_month - 1 + h) % 12
        yr = last_year + ((last_month - 1 + h) // 12)
        ym_str = f"{yr}-{m_zero + 1:02d}"
        m_label = f"{_MONTH_NAMES[m_zero]} {yr}"
        pred_v = max(0, round((intercept + slope * (n + h)) * month_idx[m_zero]))
        pred_r = pred_v * avg_rev_per_visitor
        raw_preds.append((ym_str, m_label, pred_v, pred_r))

    sorted_vals = sorted(p[2] for p in raw_preds)
    low_cut = sorted_vals[len(sorted_vals) // 3]
    high_cut = sorted_vals[(2 * len(sorted_vals)) // 3]

    predictions = [
        ForecastPointOut(
            year_month=ym,
            month_label=ml,
            predicted_visitors=pv,
            predicted_revenue_idr=pr,
            season="high" if pv >= high_cut else ("low" if pv <= low_cut else "mid"),
        )
        for ym, ml, pv, pr in raw_preds
    ]

    return ForecastResponseOut(
        model_name=model_name,
        dataset_used=latest_upload.file_name,
        data_points=n,
        horizon_months=payload.horizon_months,
        intercept=round(intercept, 1),
        slope_per_month=round(slope, 1),
        avg_revenue_per_visitor_idr=avg_rev_per_visitor,
        mae=mae,
        rmse=rmse,
        mape=mape,
        note=(
            "Baseline Linear Regression fitted on official Klungkung 2025-2026 data. "
            "Elevated MAPE reflects the Sep-Dec 2026 structural surge; SARIMA benchmarking planned for BIT305."
        ),
        predictions=predictions,
    )


# ---------------------------------------------------------------------------
# UC-09, UC-12, UC-13, UC-14, UC-15, UC-16 · Server-Side QR Validation & Logs
# ---------------------------------------------------------------------------
_WITA = timezone(timedelta(hours=8))


def _format_wita_hhmm(dt: datetime | None) -> str:
    if dt is None:
        return datetime.now(_WITA).strftime("%H:%M")
    if dt.tzinfo is None:
        dt = dt.replace(tzinfo=timezone.utc)
    return dt.astimezone(_WITA).strftime("%H:%M")


def _format_group_size(adults: int, children: int) -> str:
    parts = [f"{adults} Adult{'s' if adults != 1 else ''}"]
    if children > 0:
        parts.append(f"{children} Child{'ren' if children != 1 else ''}")
    return ", ".join(parts)


def _extract_ticket_code(raw: str) -> str:
    """Extract clean NP-YYMMDD-XXXX code from raw QR payload or manual entry."""
    cleaned = raw.strip().upper()
    if cleaned.startswith("NP-QR:"):
        cleaned = cleaned[len("NP-QR:"):].strip()
    m = re.search(r"NP-\d{6}-[A-Z0-9]{4,8}", cleaned)
    return m.group(0) if m else cleaned


def _to_scan_log_out(row: ScanLog) -> ScanLogOut:
    return ScanLogOut(
        id=row.id,
        ticket_code=row.ticket_code,
        visitor_name=row.visitor_name,
        category=row.category,
        group_size=row.group_size,
        visitor_count=row.visitor_count,
        officer_name=row.officer_name,
        checkpoint=row.checkpoint,
        method=row.method,
        status=row.status,  # type: ignore[arg-type]
        time_wita=_format_wita_hhmm(row.scanned_at),
        note=row.note,
        scanned_at=row.scanned_at,
    )


@app.get(
    "/api/tickets/{ticket_code}",
    response_model=TicketOut,
    tags=["UC-09 · Digital QR Ticket"],
)
def get_ticket_detail(ticket_code: str, db: Session = Depends(get_db)):
    code = _extract_ticket_code(ticket_code)
    ticket = db.query(Ticket).filter(Ticket.ticket_code == code).first()
    if not ticket:
        raise HTTPException(status_code=404, detail="Ticket not found.")
    return ticket


@app.post(
    "/api/officer/validate",
    response_model=QrValidateResponse,
    tags=["UC-12–16 · Officer QR Validation"],
)
def validate_officer_ticket(payload: QrValidateRequest, db: Session = Depends(get_db)):
    """Atomic single-use QR / Manual Ticket ID validation & anti-duplicate check (UC-14)."""
    code = _extract_ticket_code(payload.ticket_code)
    if not code:
        raise HTTPException(status_code=400, detail="Ticket code cannot be empty.")
    now_utc = datetime.now(timezone.utc)
    now_wita_str = now_utc.astimezone(_WITA).strftime("%H:%M WITA")

    ticket = db.query(Ticket).filter(Ticket.ticket_code == code).first()

    # Case 1: Not found or Refunded -> INVALID
    if not ticket or ticket.status == "refunded":
        reason = "Ticket refunded — entry denied" if ticket else "No matching booking found"
        log = ScanLog(
            ticket_code=code,
            visitor_name="Refunded Pass" if ticket else "Not in system",
            category="—",
            group_size="Entry denied",
            visitor_count=0,
            officer_name=payload.officer_name,
            checkpoint=payload.checkpoint,
            method=payload.method,
            status="invalid",
            note=f"{reason} · {payload.checkpoint} ({now_wita_str})",
            scanned_at=now_utc,
        )
        db.add(log)
        db.commit()
        db.refresh(log)
        return QrValidateResponse(
            status="invalid",
            ticket_code=code,
            visitor_label=log.visitor_name,
            group_size="Entry denied",
            visitor_count=0,
            timestamp_label=f"{payload.checkpoint} · {now_wita_str}",
            message=reason,
            checkpoint=payload.checkpoint,
            method=payload.method,
            log=_to_scan_log_out(log),
        )

    cat_label = "Domestic" if ticket.category == "domestic" else "Foreign"
    group_str = _format_group_size(ticket.adults, ticket.children)
    v_count = ticket.adults + ticket.children
    visitor_label = f"{ticket.lead_visitor} ({cat_label})"

    # Case 2: Already Used -> DUPLICATE REJECTED
    if ticket.status == "used":
        first_note = ticket.note or f"Previously scanned at {payload.checkpoint}"
        log = ScanLog(
            ticket_code=ticket.ticket_code,
            visitor_name=ticket.lead_visitor,
            category=cat_label,
            group_size=group_str,
            visitor_count=v_count,
            officer_name=payload.officer_name,
            checkpoint=payload.checkpoint,
            method=payload.method,
            status="used",
            note=f"Duplicate scan blocked ({now_wita_str}) · {first_note}",
            scanned_at=now_utc,
        )
        db.add(log)
        db.commit()
        db.refresh(log)
        return QrValidateResponse(
            status="used",
            ticket_code=ticket.ticket_code,
            visitor_label=visitor_label,
            group_size=group_str,
            visitor_count=v_count,
            timestamp_label=first_note,
            message="Duplicate scan detected. This single-use pass has already been checked in.",
            checkpoint=payload.checkpoint,
            method=payload.method,
            log=_to_scan_log_out(log),
        )

    # Case 3: Pending payment -> INVALID / Unpaid
    if ticket.status != "valid":
        log = ScanLog(
            ticket_code=ticket.ticket_code,
            visitor_name=ticket.lead_visitor,
            category=cat_label,
            group_size="Payment pending",
            visitor_count=0,
            officer_name=payload.officer_name,
            checkpoint=payload.checkpoint,
            method=payload.method,
            status="invalid",
            note=f"Ticket status is '{ticket.status}' — not paid",
            scanned_at=now_utc,
        )
        db.add(log)
        db.commit()
        db.refresh(log)
        return QrValidateResponse(
            status="invalid",
            ticket_code=ticket.ticket_code,
            visitor_label=f"Status: {ticket.status}",
            group_size="Entry denied",
            visitor_count=0,
            timestamp_label=f"{payload.checkpoint} · {now_wita_str}",
            message=f"Ticket is not active (status: {ticket.status}).",
            checkpoint=payload.checkpoint,
            method=payload.method,
            log=_to_scan_log_out(log),
        )

    # Case 4: VALID -> Atomically mark USED & record check-in log
    checkin_note = f"Checked in at {payload.checkpoint} · {payload.officer_name} ({now_wita_str})"
    ticket.status = "used"
    ticket.note = checkin_note
    ticket.updated_at = now_utc

    log = ScanLog(
        ticket_code=ticket.ticket_code,
        visitor_name=ticket.lead_visitor,
        category=cat_label,
        group_size=group_str,
        visitor_count=v_count,
        officer_name=payload.officer_name,
        checkpoint=payload.checkpoint,
        method=payload.method,
        status="valid",
        note=checkin_note,
        scanned_at=now_utc,
    )
    db.add(log)
    db.commit()
    db.refresh(log)

    return QrValidateResponse(
        status="valid",
        ticket_code=ticket.ticket_code,
        visitor_label=visitor_label,
        group_size=group_str,
        visitor_count=v_count,
        timestamp_label=f"{now_wita_str} · {payload.checkpoint}",
        message=f"{v_count} visitor{'s' if v_count != 1 else ''} successfully checked in.",
        checkpoint=payload.checkpoint,
        method=payload.method,
        log=_to_scan_log_out(log),
    )


@app.get(
    "/api/officer/scan-logs",
    response_model=OfficerScanLogsOut,
    tags=["UC-12–16 · Officer QR Validation"],
)
def list_officer_scan_logs(
    status: Literal["all", "valid", "used", "invalid"] = Query(default="all"),
    q: str = Query(default=""),
    db: Session = Depends(get_db),
):
    """Return shift KPI counters and chronological checkpoint scan records (UC-15, UC-16)."""
    all_logs = db.query(ScanLog).order_by(ScanLog.id.desc()).all()
    checked_in_count = sum(row.visitor_count for row in all_logs if row.status == "valid")
    already_used_count = sum(1 for row in all_logs if row.status == "used")
    invalid_count = sum(1 for row in all_logs if row.status == "invalid")

    filtered = all_logs
    if status != "all":
        filtered = [r for r in filtered if r.status == status]
    needle = q.strip().lower()
    if needle:
        filtered = [
            r for r in filtered
            if needle in r.ticket_code.lower() or needle in r.visitor_name.lower()
        ]

    return OfficerScanLogsOut(
        checked_in_count=checked_in_count,
        already_used_count=already_used_count,
        invalid_count=invalid_count,
        total_scans=len(all_logs),
        logs=[_to_scan_log_out(r) for r in filtered],
    )


@app.delete(
    "/api/officer/scan-logs",
    tags=["UC-12–16 · Officer QR Validation"],
)
def reset_officer_scan_logs(db: Session = Depends(get_db)):
    """Clear daily checkpoint scan logs and reset shift visitor counters to 0."""
    deleted = db.query(ScanLog).delete()
    db.commit()
    return {
        "status": "reset",
        "deleted_logs": deleted,
        "checked_in_count": 0,
        "already_used_count": 0,
        "invalid_count": 0,
    }

