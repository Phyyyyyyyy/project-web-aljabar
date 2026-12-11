import importlib.util
import re
import sys
from pathlib import Path

from fastapi import FastAPI, Request
from fastapi.middleware.cors import CORSMiddleware
from fastapi.responses import JSONResponse
from sqlalchemy import text

ROOT_DIR = Path(__file__).resolve().parent
SERVICES_DIR = ROOT_DIR / "services"
LOGIN_SERVICE_DIR = SERVICES_DIR / "login-service"

if str(LOGIN_SERVICE_DIR) not in sys.path:
    sys.path.insert(0, str(LOGIN_SERVICE_DIR))

from app.database import engine  # noqa: E402
from app.routes import router as login_router  # noqa: E402


def _load_router(module_name: str, service_dir_name: str):
    routes_path = SERVICES_DIR / service_dir_name / "app" / "routes.py"
    spec = importlib.util.spec_from_file_location(module_name, routes_path)
    if spec is None or spec.loader is None:
        raise RuntimeError(f"Cannot load router from {routes_path}")
    module = importlib.util.module_from_spec(spec)
    spec.loader.exec_module(module)
    return module.router


profile_router = _load_router("profile_service_routes", "profile-service")
subscription_router = _load_router(
    "subscription_service_routes", "subscription-service"
)

app = FastAPI(title="DetMatrix Unified API")

app.add_middleware(
    CORSMiddleware,
    allow_origins=[
        "http://localhost",
        "http://localhost:8080",
        "http://127.0.0.1",
        "http://127.0.0.1:8080",
        "https://phyyyyyyyy.github.io",
    ],
    allow_origin_regex=(
        r"^http://(?:localhost|127\.0\.0\.1|"
        r"10(?:\.\d{1,3}){3}|"
        r"192\.168(?:\.\d{1,3}){2}|"
        r"172\.(?:1[6-9]|2\d|3[01])(?:\.\d{1,3}){2}"
        r"):8080$"
    ),
    allow_methods=["*"],
    allow_headers=["*"],
)


@app.get("/")
def root():
    return {"status": "ok", "service": "DetMatrix Unified API"}


@app.get("/health/db")
def health_db():
    try:
        with engine.connect() as conn:
            conn.execute(text("SELECT 1"))
        return {"status": "ok", "database": "connected"}
    except Exception as exc:
        raw = str(getattr(exc, "orig", exc))
        sanitized = re.sub(r"://[^@]+@", "://***@", raw)
        return JSONResponse(
            status_code=500,
            content={
                "status": "error",
                "error_type": type(exc).__name__,
                "detail": sanitized,
            },
        )


@app.exception_handler(Exception)
async def unhandled_exception_handler(request: Request, exc: Exception):
    return JSONResponse(
        status_code=500,
        content={"detail": f"Internal server error ({type(exc).__name__})"},
    )


app.include_router(login_router)
app.include_router(profile_router)
app.include_router(subscription_router)
