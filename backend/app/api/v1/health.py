from fastapi import APIRouter

router = APIRouter(tags=["health"])


@router.get("/health")
def health_check() -> dict[str, str]:
    """Liveness endpoint for local verification and monitoring."""
    return {"status": "ok", "service": "repairlens-backend"}
