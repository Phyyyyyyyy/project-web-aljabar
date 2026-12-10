import os
from urllib.parse import urlencode

import jwt
from fastapi import APIRouter, Depends, HTTPException
from fastapi.security import HTTPAuthorizationCredentials, HTTPBearer
from jwt.exceptions import InvalidTokenError
from sqlalchemy.orm import Session

from app.database import get_db
from app.models import User

router = APIRouter(prefix="/subscription", tags=["Subscription"])
bearer_scheme = HTTPBearer(auto_error=False)
jwt_secret_key = os.environ["JWT_SECRET_KEY"]
jwt_algorithm = "HS256"
whatsapp_number = "6287894663927"
package_price_idr = 100_000
package_duration_months = 2


def get_current_user(
    credentials: HTTPAuthorizationCredentials | None = Depends(bearer_scheme),
    db: Session = Depends(get_db),
) -> User:
    if credentials is None:
        raise HTTPException(
            status_code=401,
            detail="Bearer token diperlukan",
            headers={"WWW-Authenticate": "Bearer"},
        )

    try:
        payload = jwt.decode(
            credentials.credentials,
            jwt_secret_key,
            algorithms=[jwt_algorithm],
            options={"require": ["exp", "sub"]},
        )
        user_id = int(payload["sub"])
    except (InvalidTokenError, KeyError, TypeError, ValueError):
        raise HTTPException(
            status_code=401,
            detail="Token tidak valid atau kedaluwarsa",
            headers={"WWW-Authenticate": "Bearer"},
        ) from None

    user = db.get(User, user_id)
    if user is None:
        raise HTTPException(status_code=401, detail="Akun tidak ditemukan")
    return user


@router.get("/status")
def read_subscription_status(user: User = Depends(get_current_user)):
    return {"user_id": user.id, "plan": user.plan}


@router.get("/checkout")
def create_checkout_link(user: User = Depends(get_current_user)):
    message = (
        f"Halo kak, ini saya {user.name}. Saya sudah membeli "
        f"langganan Premium 2 bulan (Rp100.000). "
        "Saya akan mengirim foto bukti pembayaran di chat ini."
    )
    whatsapp_url = (
        f"https://wa.me/{whatsapp_number}?{urlencode({'text': message})}"
    )
    return {
        "package": {
            "name": "Premium",
            "price_idr": package_price_idr,
            "duration_months": package_duration_months,
        },
        "whatsapp_url": whatsapp_url,
        "instructions": "Kirim bukti pembayaran melalui chat WhatsApp. Premium aktif setelah verifikasi manual.",
    }
