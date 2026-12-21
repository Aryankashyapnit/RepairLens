from fastapi import APIRouter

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
