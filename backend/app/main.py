from uuid import uuid4

from fastapi import FastAPI, Request
from fastapi.middleware.cors import CORSMiddleware
from starlette.middleware.base import RequestResponseEndpoint
from starlette.responses import Response

from app.api.v1.health import router as health_router
from app.api.v1.sessions import router as sessions_router
from app.core.config import settings
from app.core.errors import register_error_handlers
from app.core.logging import configure_logging, logger
from app.core.rate_limit import InMemoryRateLimiter, RateLimitMiddleware


def create_app(*, rate_limiter: InMemoryRateLimiter | None = None) -> FastAPI:
    configure_logging("DEBUG" if settings.debug else "INFO")

    app = FastAPI(
        title=settings.app_name,
        version=settings.app_version,
        description=(
            "Safety-first backend API foundation for RepairLens smartphone diagnostics. "
            "Gemini AI and live Supabase persistence are intentionally not enabled yet."
        ),
        debug=settings.debug,
        openapi_tags=[
            {"name": "root", "description": "Service metadata"},
            {"name": "health", "description": "Liveness and integration status"},
            {"name": "diagnostics", "description": "Conversational diagnostic session API"},
        ],
    )

    app.add_middleware(
        CORSMiddleware,
        allow_origins=settings.cors_origin_list,
        allow_credentials=True,
        allow_methods=["*"],
        allow_headers=["*"],
    )

    limiter = rate_limiter or InMemoryRateLimiter(
        max_requests=settings.rate_limit_requests,
        window_seconds=settings.rate_limit_window_seconds,
    )
    app.add_middleware(RateLimitMiddleware, limiter=limiter)

    @app.middleware("http")
    async def request_context_middleware(
        request: Request, call_next: RequestResponseEndpoint
    ) -> Response:
        request_id = request.headers.get("X-Request-ID") or str(uuid4())
        request.state.request_id = request_id
        response = await call_next(request)
        response.headers["X-Request-ID"] = request_id
        logger.info(
            "%s %s -> %s",
            request.method,
            request.url.path,
            response.status_code,
            extra={"request_id": request_id},
        )
        return response

    register_error_handlers(app)

    @app.get("/", tags=["root"])
    def root() -> dict[str, str]:
        return {
            "service": settings.app_name,
            "version": settings.app_version,
            "status": "initialized",
        }

    app.include_router(health_router, prefix="/api/v1")
    app.include_router(sessions_router, prefix="/api/v1")
    return app


app = create_app()
