import os
from datetime import datetime, timedelta, timezone
from pathlib import Path

import jwt
from dotenv import load_dotenv
from fastapi.security import HTTPAuthorizationCredentials, HTTPBearer
from jwt.exceptions import InvalidTokenError

from fastapi import APIRouter, Depends, HTTPException, status
from pwdlib import PasswordHash
from pydantic import BaseModel, EmailStr, Field
from sqlalchemy import select
from sqlalchemy.exc import IntegrityError
from sqlalchemy.orm import Session

from app.database import get_db
from app.models import User

router = APIRouter()
password_hash = PasswordHash.recommended()

load_dotenv(Path(__file__).resolve().parent.parent / ".env")

JWT_SECRET_KEY = os.environ["JWT_SECRET_KEY"]
JWT_ALGORITHM = "HS256"
TOKEN_EXPIRE_MINUTES = 10
bearer_scheme = HTTPBearer(auto_error=False)

class RegisterRequest(BaseModel):
    name: str = Field(
        min_length=1, max_length=100
    )
    email: EmailStr
    password: str = Field(min_length=8, max_length=128)
    
class LoginRequest(BaseModel):
    email: EmailStr
    password: str = Field(min_length=1, max_length=128)

def create_access_token(user_id: int) -> str:
    expires_at = datetime.now(timezone.utc) + timedelta(
        minutes=TOKEN_EXPIRE_MINUTES
    )
    payload = {
        "sub": str(user_id),
        "exp": expires_at,
    }
    return jwt.encode(
        payload,
        JWT_SECRET_KEY,
        algorithm=JWT_ALGORITHM,
    )

@router.get("/health")
def health_check():
    return {"status": "ok"}

@router.post("/auth/register", status_code=status.HTTP_201_CREATED)
def register_user(
    payload: RegisterRequest,
    db: Session = Depends(get_db)
):
    name = payload.name.strip()
    if not name:
        raise HTTPException(
            status_code=422,
            detail="nama ngga boleh kosong loh ya"
        )
        
    email = str(payload.email).lower()
    existing_user = db.scalar(
        select(User).where(User.email == email)
    )
    if existing_user is not None:
        raise HTTPException(
            status_code=409,
            detail="email udah gunain, cari yang lain aja deh"
        )
    
    user = User(
        name=name,
        email=email,
        password_hash=password_hash.hash(payload.password),
    )
    db.add(user)
    
    try:
        db.commit()
    except IntegrityError as exc:
        db.rollback()
        constraint_name = getattr(
            getattr(exc.orig, "diag", None),
            "constraint_name",
            None,
        )
        if constraint_name == "users_email_key":
            raise HTTPException(
                status_code=409,
                detail="email udah ada, ganti email nya"
            ) from exc
        raise

    db.refresh(user)
    return{
        "id": user.id,
        "name": user.name,
        "email": user.email,
        "plan": user.plan,
    }
    
@router.post("/auth/login", status_code=status.HTTP_200_OK)
def login_user(
    payload: LoginRequest,
    db: Session = Depends(get_db)
):
    email = str(payload.email).lower()
    user = db.scalar(select(User).where(User.email == email))
    
    if user is None or not password_hash.verify(
        payload.password,
        user.password_hash,
    ):
        raise HTTPException(
            status_code=401,
            detail="email atau kata sandi salah"
        )
        
    return{
        "access_token": create_access_token(user.id),
        "token_type" : "bearer",
        "user": {
            "id": user.id,
            "name": user.name,
            "email": user.email,
            "plan": user.plan,
        }
    }
    
def get_user_sekarang(
    credentials: HTTPAuthorizationCredentials | None = Depends(bearer_scheme),
    db: Session = Depends(get_db)
) -> User:
    if credentials is None :
        raise HTTPException(
            status_code=401,
            detail="butuh token cepat nih",
            headers={"WWW-Authenticate": "Bearer"},
        )
        
    try:
        payload = jwt.decode(
            credentials.credentials,
            JWT_SECRET_KEY,
            algorithms=[JWT_ALGORITHM],
            options={"require": ["exp", "sub"]}
        )
        user_id = int(payload["sub"])
        
    except (InvalidTokenError, KeyError, TypeError, ValueError):
        raise HTTPException(
            status_code=401,
            detail="token udah abis nihhhh",
            headers={"WWW-Authenticate": "Bearer"},
        ) from None
        
    user= db.get(User, user_id)
    if user is None:
        raise HTTPException(status_code=401, detail="akun kamu kok ngga ada?")
    
    return user

@router.get("/auth/me")
def read_user_sekarang(
    user_sekarang: User = Depends(get_user_sekarang)
):
    return{
        "id": user_sekarang.id,
        "name": user_sekarang.name,
        "email": user_sekarang.email,
        "plan": user_sekarang.plan,
    }