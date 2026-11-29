import logging
from contextlib import asynccontextmanager
from fastapi import FastAPI, Request, status
from fastapi.middleware.cors import CORSMiddleware
from fastapi.responses import JSONResponse
from fastapi.exceptions import RequestValidationError
from slowapi.errors import RateLimitExceeded
from slowapi.middleware import SlowAPIMiddleware
from starlette.exceptions import HTTPException as StarletteHTTPException

from app.core.config import settings
from app.core.database import engine, Base, SessionLocal
from app.core.limiter import limiter, custom_rate_limit_handler
from app.services.seed_service import seed_database
from app.routers import (
    auth, students, lms, quizzes, gamification, sync, ai_tutor, dashboards
)

# Setup logging
logging.basicConfig(
    level=logging.INFO,
    format="%(asctime)s - %(name)s - %(levelname)s - %(message)s"
)
logger = logging.getLogger("vidyatri")

@asynccontextmanager
async def lifespan(app: FastAPI):
    logger.info("Initializing VidyaTri database and schema...")
    Base.metadata.create_all(bind=engine)
    
    # Auto-seed core curriculum if database is empty
    db = SessionLocal()
    try:
        seed_database(db)
        logger.info("Database verified and seeded successfully.")
    except Exception as e:
        logger.warning(f"Seed step encountered: {e}")
    finally:
        db.close()
    yield
    logger.info("Shutting down VidyaTri API...")

app = FastAPI(
    title=settings.PROJECT_NAME,
    description="Production-grade, modular, offline-first educational platform backend for VidyaTri.",
    version="1.0.0",
    docs_url="/docs",
    redoc_url="/redoc",
    openapi_url=f"{settings.API_V1_PREFIX}/openapi.json",
    lifespan=lifespan
)

# Attach SlowAPI Rate Limiter
app.state.limiter = limiter
app.add_exception_handler(RateLimitExceeded, custom_rate_limit_handler)
app.add_middleware(SlowAPIMiddleware)

# CORS Middleware (supports web, emulators, local dev, LAN, production)
app.add_middleware(
    CORSMiddleware,
    allow_origins=settings.BACKEND_CORS_ORIGINS,
    allow_credentials=True,
    allow_methods=["*"],
    allow_headers=["*"],
)

# Global Centralized Exception Handling
@app.exception_handler(StarletteHTTPException)
async def custom_http_exception_handler(request: Request, exc: StarletteHTTPException):
    return JSONResponse(
        status_code=exc.status_code,
        content={"detail": exc.detail, "success": False, "status_code": exc.status_code}
    )

@app.exception_handler(RequestValidationError)
async def validation_exception_handler(request: Request, exc: RequestValidationError):
    return JSONResponse(
        status_code=status.HTTP_422_UNPROCESSABLE_ENTITY,
        content={
            "detail": "Request validation failed",
            "errors": exc.errors(),
            "success": False
        }
    )

@app.exception_handler(Exception)
async def generic_exception_handler(request: Request, exc: Exception):
    logger.error(f"Unhandled exception on {request.url.path}: {exc}", exc_info=True)
    return JSONResponse(
        status_code=status.HTTP_500_INTERNAL_SERVER_ERROR,
        content={"detail": "An internal server error occurred", "success": False}
    )

# Root Health & Status
@app.get("/", tags=["Health Check"])
def health_check():
    return {
        "app": settings.PROJECT_NAME,
        "status": "healthy",
        "version": "1.0.0",
        "docs_url": "/docs",
        "api_v1": settings.API_V1_PREFIX
    }

# Register Routers
app.include_router(auth.router, prefix=settings.API_V1_PREFIX)
app.include_router(students.router, prefix=settings.API_V1_PREFIX)
app.include_router(lms.router, prefix=settings.API_V1_PREFIX)
app.include_router(quizzes.router, prefix=settings.API_V1_PREFIX)
app.include_router(gamification.router, prefix=settings.API_V1_PREFIX)
app.include_router(sync.router, prefix=settings.API_V1_PREFIX)
app.include_router(ai_tutor.router, prefix=settings.API_V1_PREFIX)
app.include_router(dashboards.router, prefix=settings.API_V1_PREFIX)
