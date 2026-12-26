# Nusa Penida E-Retribution Backend (FastAPI + SQLAlchemy)

Covers Core, Payment (Midtrans Snap), and Admin Backend use cases:
- **Auth:** `POST /api/auth/login` (salted PBKDF2 password hashing)
- **UC-13 (Midtrans Payment Gateway):**
  - `POST /api/payments/create` — creates pending ticket & Midtrans Snap token/redirect URL
  - `GET /api/payments/{order_id}/status` — polls live Midtrans status & syncs ticket status (`pending` → `valid`)
  - `POST /api/payments/midtrans-webhook` — official Midtrans notification webhook (SHA-512 signature verified)
  - `GET /api/tickets/{ticket_code}/receipt.pdf` — official PDF receipt download
- **UC-16:** `GET /api/admin/summary`
- **UC-17:** `GET /api/admin/reports/export?format=xlsx` and `?format=pdf`
- **UC-18:** `GET / POST /api/admin/historical-uploads` (CSV upload & row storage)
- **UC-20:** `GET /api/rates`, `PUT /api/admin/rates`
- **UC-21:** `GET /api/destinations`, `POST / PUT / DELETE /api/admin/destinations`
- **UC-23:** `GET / POST / PATCH / DELETE /api/admin/users`
- **UC-24:** `GET /api/admin/tickets`, `POST /api/admin/tickets/{ticket_code}/refund`

## Configure Midtrans Sandbox Keys
1. Create `backend/.env` with your Midtrans Sandbox keys.
2. Sign in to https://dashboard.sandbox.midtrans.com → **Settings → Access Keys** and paste:
   ```env
   MIDTRANS_SERVER_KEY=SB-Mid-server-xxxxxxxxxxxxxxxx
   MIDTRANS_CLIENT_KEY=SB-Mid-client-xxxxxxxxxxxxxxxx
   MIDTRANS_IS_PRODUCTION=false
   ```
3. *(Optional)* If `MIDTRANS_SERVER_KEY` is left blank, the backend automatically serves a built-in **Midtrans Sandbox Simulator UI** at `/api/payments/sandbox-ui/{order_id}` so the full checkout → WebView → confirmation flow works immediately.

## Run locally (Windows PowerShell)
```powershell
cd backend
python -m venv .venv
.\.venv\Scripts\Activate.ps1
pip install -r requirements.txt
uvicorn app.main:app --reload --host 0.0.0.0 --port 8000
```

- **Swagger UI:** http://127.0.0.1:8000/docs
- **Android Emulator base URL:** `http://10.0.2.2:8000`
