# Nusa Penida E-Retribution Backend (FastAPI + SQLAlchemy)

Covers FYP1 Admin & Core Backend use cases:
- **Auth:** `POST /api/auth/login` (salted PBKDF2 password hashing)
- **UC-16:** `GET /api/admin/summary`
- **UC-17:** `GET /api/admin/reports/export?format=xlsx` and `?format=pdf`
- **UC-18:** `GET / POST /api/admin/historical-uploads` (CSV upload & row storage)
- **UC-20:** `GET /api/rates`, `PUT /api/admin/rates`
- **UC-21:** `GET /api/destinations`, `POST / PUT / DELETE /api/admin/destinations`
- **UC-23:** `GET / POST / PATCH / DELETE /api/admin/users`
- **UC-24:** `GET /api/admin/tickets`, `POST /api/admin/tickets/{ticket_code}/refund`

*(Paused for FYP2: UC-13 Midtrans Payment Gateway, UC-14/15/22 QR Scanning, UC-19 SARIMA Forecasting.)*

## Run locally (Windows PowerShell)
```powershell
cd d:\FPP\backend
python -m venv .venv
.\.venv\Scripts\Activate.ps1
pip install -r requirements.txt
uvicorn app.main:app --reload --host 0.0.0.0 --port 8000
```

Then open interactive Swagger docs in your browser:
- **Swagger UI:** http://127.0.0.1:8000/docs
- **Android Emulator base URL:** `http://10.0.2.2:8000`

## Switching to PostgreSQL in FYP2
Set the `DATABASE_URL` environment variable before starting `uvicorn`, e.g.:
```powershell
$env:DATABASE_URL = "postgresql+psycopg2://user:pass@localhost:5432/nusa_penida"
```
