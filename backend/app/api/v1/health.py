from pathlib import Path

from fastapi import APIRouter, status
from fastapi.responses import JSONResponse

from app.core.config import settings
from app.schemas.common import HealthResponse

router = APIRouter(tags=["health"])


@router.get("/health", response_model=HealthResponse)
def health_check() -> HealthResponse:
    """Liveness endpoint reporting honest integration status."""
    return HealthResponse(
        status="ok",
        service="repairlens-backend",
        version=settings.app_version,
        integrations={
            "supabase": "configured" if settings.supabase_configured else "not_connected",
            "cpp_engine": "configured" if settings.engine_configured else "not_connected",
            "ai_gemini": "configured" if settings.ai_configured else "not_enabled",
        },
    )


@router.get("/ready")
def readiness_check() -> JSONResponse:
    """Readiness probe verifying C++ engine binary and Supabase configuration."""
    engine_ok = bool(settings.diagnostic_engine_path and Path(settings.diagnostic_engine_path).is_file())
    supabase_ok = settings.supabase_configured
    ready = engine_ok and supabase_ok
    return JSONResponse(
        status_code=status.HTTP_200_OK if ready else status.HTTP_503_SERVICE_UNAVAILABLE,
        content={
            "ready": ready,
            "checks": {
                "cpp_engine_binary": engine_ok,
                "supabase_configured": supabase_ok,
                "ai_gemini_configured": settings.ai_configured,
            },
        },
    )
