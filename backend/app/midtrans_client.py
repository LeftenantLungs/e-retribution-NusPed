import base64
import hashlib
import os
from dataclasses import dataclass
from pathlib import Path
from typing import Any

import httpx
from dotenv import load_dotenv

# Load backend/.env if present (never overwrite already-exported env vars)
_BACKEND_DIR = Path(__file__).resolve().parent.parent
load_dotenv(_BACKEND_DIR / ".env")


@dataclass(frozen=True)
class MidtransConfig:
    server_key: str
    client_key: str
    is_production: bool
    public_base_url: str

    @property
    def is_configured(self) -> bool:
        return bool(self.server_key.strip())

    @property
    def snap_url(self) -> str:
        return (
            "https://app.midtrans.com/snap/v1/transactions"
            if self.is_production
            else "https://app.sandbox.midtrans.com/snap/v1/transactions"
        )

    @property
    def core_api_base(self) -> str:
        return (
            "https://api.midtrans.com/v2"
            if self.is_production
            else "https://api.sandbox.midtrans.com/v2"
        )

    @property
    def mode_label(self) -> str:
        if not self.is_configured:
            return "simulator"
        return "production" if self.is_production else "sandbox"


def get_midtrans_config() -> MidtransConfig:
    # Reload backend/.env on demand so key updates apply immediately without manual restart
    load_dotenv(_BACKEND_DIR / ".env", override=True)
    server_key = (os.getenv("MIDTRANS_SERVER_KEY") or "").strip()
    client_key = (os.getenv("MIDTRANS_CLIENT_KEY") or "").strip()
    is_prod = (os.getenv("MIDTRANS_IS_PRODUCTION") or "false").strip().lower() in {
        "1",
        "true",
        "yes",
    }
    public_base = (os.getenv("PUBLIC_BASE_URL") or "http://10.0.2.2:8000").rstrip("/")
    return MidtransConfig(
        server_key=server_key,
        client_key=client_key,
        is_production=is_prod,
        public_base_url=public_base,
    )


def _auth_header(server_key: str) -> str:
    raw = f"{server_key}:".encode("utf-8")
    return f"Basic {base64.b64encode(raw).decode('ascii')}"


def map_enabled_payments(selected_method: str) -> list[str]:
    m = selected_method.lower()
    if "qris" in m:
        return ["other_qris", "gopay", "shopeepay"]
    if "virtual" in m or "va" in m:
        return ["bca_va", "bni_va", "bri_va", "echannel", "permata_va", "cimb_va"]
    if "card" in m or "credit" in m:
        return ["credit_card"]
    if "wallet" in m:
        return ["gopay", "shopeepay", "dana"]
    return ["other_qris", "gopay", "bca_va", "bni_va", "bri_va", "credit_card"]


def verify_webhook_signature(
    *,
    order_id: str,
    status_code: str,
    gross_amount: str,
    signature_key: str,
    server_key: str,
) -> bool:
    """Verify Midtrans SHA-512 signature: SHA512(order_id + status_code + gross_amount + server_key)."""
    if not server_key:
        return False
    expected = hashlib.sha512(
        f"{order_id}{status_code}{gross_amount}{server_key}".encode("utf-8")
    ).hexdigest()
    return expected.lower() == (signature_key or "").strip().lower()


def map_midtrans_status_to_ticket_status(
    transaction_status: str, fraud_status: str | None = None
) -> str:
    ts = (transaction_status or "").lower()
    fs = (fraud_status or "").lower()
    if ts == "capture":
        return "pending" if fs == "challenge" else "valid"
    if ts == "settlement":
        return "valid"
    if ts in {"refund", "partial_refund"}:
        return "refunded"
    if ts in {"deny", "cancel", "expire", "failure"}:
        return "cancelled"
    return "pending"


async def create_snap_transaction(
    *,
    cfg: MidtransConfig,
    order_id: str,
    gross_amount: int,
    item_details: list[dict[str, Any]],
    customer_name: str,
    customer_email: str,
    payment_method: str,
    finish_url: str,
) -> dict[str, Any]:
    """Call Midtrans Snap API to obtain snap token & redirect URL."""
    payload: dict[str, Any] = {
        "transaction_details": {
            "order_id": order_id,
            "gross_amount": gross_amount,
        },
        "item_details": item_details,
        "customer_details": {
            "first_name": customer_name,
            "email": customer_email,
        },
        "enabled_payments": map_enabled_payments(payment_method),
        "callbacks": {
            "finish": finish_url,
        },
    }

    async with httpx.AsyncClient(timeout=20.0) as client:
        resp = await client.post(
            cfg.snap_url,
            json=payload,
            headers={
                "Accept": "application/json",
                "Content-Type": "application/json",
                "Authorization": _auth_header(cfg.server_key),
            },
        )

    if resp.status_code >= 400:
        detail = resp.text
        try:
            err_json = resp.json()
            msgs = err_json.get("error_messages")
            if msgs:
                detail = "; ".join(str(x) for x in msgs)
        except Exception:
            pass
        raise RuntimeError(f"Midtrans Snap error ({resp.status_code}): {detail}")

    return resp.json()


async def fetch_midtrans_status(
    *, cfg: MidtransConfig, order_id: str
) -> dict[str, Any]:
    """Query Midtrans Core Status API GET /v2/{order_id}/status."""
    async with httpx.AsyncClient(timeout=15.0) as client:
        resp = await client.get(
            f"{cfg.core_api_base}/{order_id}/status",
            headers={
                "Accept": "application/json",
                "Authorization": _auth_header(cfg.server_key),
            },
        )
    if resp.status_code >= 400:
        raise RuntimeError(
            f"Midtrans status check error ({resp.status_code}): {resp.text}"
        )
    return resp.json()
