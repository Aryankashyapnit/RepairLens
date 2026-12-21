import pytest
from fastapi.testclient import TestClient

from app.api.deps import get_engine_bridge, get_session_repository
from app.core.rate_limit import InMemoryRateLimiter
from app.main import create_app
from app.repositories.session_repository import InMemorySessionRepository
from app.services.engine_bridge import UnavailableEngineBridge


@pytest.fixture()
def repo() -> InMemorySessionRepository:
    return InMemorySessionRepository()


@pytest.fixture()
def client(repo: InMemorySessionRepository) -> TestClient:
    app = create_app(rate_limiter=InMemoryRateLimiter(max_requests=200, window_seconds=60))
    app.dependency_overrides[get_session_repository] = lambda: repo
    app.dependency_overrides[get_engine_bridge] = lambda: UnavailableEngineBridge()
    return TestClient(app)


def create_session(client: TestClient, initial_prompt: str | None = None) -> tuple[str, dict[str, str]]:
    res = client.post(
        "/api/v1/sessions",
        json={"input_mode": "text_only", "initial_prompt": initial_prompt},
    )
    assert res.status_code == 201
    body = res.json()
    headers = {"Authorization": f"Bearer {body['session_token']}"}
    return body["session_id"], headers
