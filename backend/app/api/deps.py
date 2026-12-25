from fastapi import Depends, Header, Path

from app.core.config import settings
from app.core.errors import NotFoundError, UnauthorizedError
from app.core.security import verify_token
from app.repositories.session_repository import (
    InMemorySessionRepository,
    SessionRecord,
    SessionRepository,
)
from app.repositories.supabase_session_repository import SupabaseSessionRepository
from app.services.ai_service import AIService
from app.services.beta_auth_service import BetaAuthService
from app.services.diagnostic_service import DiagnosticService
from app.services.engine_bridge import (
    DiagnosticEngineBridge,
    SubprocessEngineBridge,
    UnavailableEngineBridge,
)

# Choose Supabase repository automatically when server-side credentials are configured.
_session_repo: SessionRepository = (
    SupabaseSessionRepository(
        supabase_url=settings.supabase_url,
        service_key=settings.supabase_service_key,
    )
    if settings.supabase_configured
    else InMemorySessionRepository()
)


_engine_bridge: DiagnosticEngineBridge = (
    SubprocessEngineBridge(settings.diagnostic_engine_path)
    if settings.diagnostic_engine_path
    else UnavailableEngineBridge()
)

_ai_service: AIService = AIService(
    provider=settings.ai_provider,
    api_key=settings.ai_api_key,
    model=settings.gemini_model,
)

_beta_auth_service: BetaAuthService = BetaAuthService(
    supabase_url=settings.supabase_url,
    service_key=settings.supabase_service_key,
)


def get_beta_auth_service() -> BetaAuthService:
    return _beta_auth_service


def get_session_repository() -> SessionRepository:
    return _session_repo


def get_engine_bridge() -> DiagnosticEngineBridge:
    return _engine_bridge


def get_ai_service() -> AIService:
    return _ai_service


def get_diagnostic_service(
    repo: SessionRepository = Depends(get_session_repository),
    engine: DiagnosticEngineBridge = Depends(get_engine_bridge),
    ai_service: AIService = Depends(get_ai_service),
) -> DiagnosticService:
    return DiagnosticService(
        repository=repo,
        engine_bridge=engine,
        ai_service=ai_service,
    )


def require_authorized_session(
    session_id: str = Path(..., min_length=1, max_length=64),
    authorization: str | None = Header(default=None),
    repo: SessionRepository = Depends(get_session_repository),
) -> SessionRecord:
    """Enforce session-scoped Bearer token auth on every session endpoint."""
    if not authorization or not authorization.lower().startswith("bearer "):
        raise UnauthorizedError("Missing Bearer session token.")
    token = authorization.split(" ", 1)[1].strip()
    record = repo.get(session_id)
    if record is None:
        raise NotFoundError("Diagnostic session not found or expired.")
    if not verify_token(token, record.token_hash):
        raise UnauthorizedError("Session token is invalid for this session.")
    return record
