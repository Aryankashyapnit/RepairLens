from fastapi.testclient import TestClient

from app.main import app

client = TestClient(app)


def test_root_returns_initialized() -> None:
    response = client.get("/")
    assert response.status_code == 200
    body = response.json()
    assert body["status"] == "initialized"


def test_health_check_returns_ok() -> None:
    response = client.get("/api/v1/health")
    assert response.status_code == 200
    assert response.json() == {"status": "ok", "service": "repairlens-backend"}
