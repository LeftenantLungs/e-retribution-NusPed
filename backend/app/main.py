import csv
import io
import math
import re
from contextlib import asynccontextmanager
from typing import Literal

from fastapi import Depends, FastAPI, File, HTTPException, Query, UploadFile
from fastapi.middleware.cors import CORSMiddleware
from fastapi.responses import StreamingResponse
from openpyxl import Workbook
from reportlab.lib.pagesizes import A4
from reportlab.pdfgen import canvas
from sqlalchemy.orm import Session

from .database import Base, SessionLocal, engine, get_db
from .models import (
    Destination,
    HistoricalUpload,
    HistoricalVisitRow,
    RetributionRate,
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
    RefundRequest,
    RetributionRateOut,
    RetributionRateUpdate,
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
        "FYP1 active scope: Auth, UC-16 Summary, UC-17 Reports (PDF/Excel), "
        "UC-18 Historical CSV Upload, UC-20 Retribution Rates, UC-21 Destinations, "
        "UC-23 Users & Roles, UC-24 Refunds. "
        "(UC-13 Payment Gateway, UC-14/15/22 QR Scanning, UC-19 SARIMA scheduled for FYP2.)"
    ),
    version="0.1.0",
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
    non_refunded = [t for t in tickets if t.status != "refunded"]
    total_revenue = sum(t.total_paid for t in non_refunded)
    total_visitors = sum(t.adults + t.children for t in non_refunded)
    active = sum(1 for t in tickets if t.status == "valid")
    used = sum(1 for t in tickets if t.status == "used")
    refunded = sum(1 for t in tickets if t.status == "refunded")
    foreign_cnt = sum(1 for t in non_refunded if t.category == "foreign")
    foreign_pct = round((foreign_cnt / len(non_refunded)) * 100) if non_refunded else 0
    return ExecutiveSummaryOut(
        total_revenue_idr=total_revenue,
        total_visitors=total_visitors,
        total_tickets=len(tickets),
        active_tickets=active,
        used_tickets=used,
        refunded_tickets=refunded,
        foreign_share_percent=foreign_pct,
        domestic_share_percent=100 - foreign_pct if non_refunded else 0,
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
