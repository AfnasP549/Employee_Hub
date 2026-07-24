from fastapi import FastAPI
from fastapi.middleware.cors import CORSMiddleware

from app.config import settings
from app.routers import auth, employees

app = FastAPI(
    title="Employee Hub API",
    description=(
        "REST API for Employee Hub. "
        "Provides JWT-based authentication and CRUD operations for employees. "
        "The **green-flag** business rule (`flag_green`) is computed server-side: "
        "`tenure_years > 5 AND status == active`."
    ),
    version="1.0.0",
    docs_url="/docs",
    redoc_url="/redoc",
)

# ---------------------------------------------------------------------------
# CORS — allow Flutter web dev server and any explicitly configured origins
# ---------------------------------------------------------------------------
app.add_middleware(
    CORSMiddleware,
    allow_origins=settings.CORS_ORIGINS,
    allow_credentials=True,
    allow_methods=["*"],
    allow_headers=["*"],
)

# ---------------------------------------------------------------------------
# Routers
# ---------------------------------------------------------------------------
app.include_router(auth.router)
app.include_router(employees.router)


@app.get("/", tags=["health"])
def health_check():
    return {"status": "ok", "message": "Employee Hub API is running"}
