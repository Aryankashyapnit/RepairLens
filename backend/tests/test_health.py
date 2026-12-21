from fastapi.testclient import TestClient


def test_root_returns_initialized(client: TestClient) -> None:
    response = client.get("/")
    assert response.status_code == 200
    body = response.json()
    assert body["status"] == "initialized"


def test_health_reports_honest_integration_status(client: TestClient) -> None:
    response = client.get("/api/v1/health")
    assert response.status_code == 200
    body = response.json()
    assert body["status"] == "ok"
    assert body["service"] == "repairlens-backend"
    assert body["integrations"]["supabase"] in {"configured", "not_connected"}
    assert body["integrations"]["cpp_engine"] in {"configured", "not_connected"}
    assert body["integrations"]["ai_gemini"] in {"configured", "not_enabled"}
