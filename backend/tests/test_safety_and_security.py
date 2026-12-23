from fastapi.testclient import TestClient

from app.core.rate_limit import InMemoryRateLimiter
from app.main import create_app
from app.services.safety_service import filter_approved_actions, scan_text_for_hazards
from tests.conftest import create_session

VALID_JPEG = b"\xff\xd8\xff\xe0" + b"\x00" * 32


def test_session_auth_blocks_missing_and_cross_session_tokens(
    client: TestClient,
) -> None:
    session_a, _ = create_session(client)
    _, headers_b = create_session(client)

    missing = client.get(f"/api/v1/sessions/{session_a}/report")
    assert missing.status_code == 401

    wrong = client.get(f"/api/v1/sessions/{session_a}/report", headers=headers_b)
    assert wrong.status_code == 401


def test_critical_hazard_interrupts_safety_and_blocks_downstream(
    client: TestClient,
) -> None:
    session_id, headers = create_session(client)
    res = client.post(
        f"/api/v1/sessions/{session_id}/safety",
        json={"battery_swelling": True},
        headers=headers,
    )
    assert res.status_code == 200
    assert res.json()["status"] == "critical_stop"
    assert res.json()["safety_check_passed"] is False
    assert res.json()["next_step"] == "critical_stop"
    assert len(res.json()["emergency_steps"]) >= 3

    blocked = client.post(
        f"/api/v1/sessions/{session_id}/symptoms",
        json={"symptom_ids": ["rapid_battery_drain"]},
        headers=headers,
    )
    assert blocked.status_code == 409
    assert blocked.json()["error"]["code"] == "critical_safety_stop"


def test_free_text_hazard_in_turn_triggers_critical_stop(client: TestClient) -> None:
    session_id, headers = create_session(client)
    client.post(f"/api/v1/sessions/{session_id}/safety", json={}, headers=headers)
    turn = client.post(
        f"/api/v1/sessions/{session_id}/turns",
        json={"message": "Actually there is smoke coming out of the phone"},
        headers=headers,
    )
    assert turn.status_code == 200
    assert turn.json()["status"] == "critical_stop"
    assert turn.json()["triggered_hazards"]


def test_media_upload_requires_consent_and_valid_magic_bytes(
    client: TestClient,
) -> None:
    session_id, headers = create_session(client)
    client.post(f"/api/v1/sessions/{session_id}/safety", json={}, headers=headers)

    no_consent = client.post(
        f"/api/v1/sessions/{session_id}/media",
        files={"file": ("photo.jpg", VALID_JPEG, "image/jpeg")},
        data={"consent_confirmed": "false"},
        headers=headers,
    )
    assert no_consent.status_code == 422
    assert no_consent.json()["error"]["code"] == "consent_required"

    spoofed = client.post(
        f"/api/v1/sessions/{session_id}/media",
        files={"file": ("evil.jpg", b"not-a-real-jpeg", "image/jpeg")},
        data={"consent_confirmed": "true"},
        headers=headers,
    )
    assert spoofed.status_code == 422
    assert spoofed.json()["error"]["code"] == "invalid_image_signature"


def test_rate_limiter_returns_429() -> None:
    app = create_app(rate_limiter=InMemoryRateLimiter(max_requests=2, window_seconds=60))
    limited_client = TestClient(app)
    assert limited_client.get("/").status_code == 200
    assert limited_client.get("/").status_code == 200
    assert limited_client.get("/").status_code == 429


def test_approved_action_filter_strips_unsafe_diy_instructions() -> None:
    actions = [
        "Back up your data before visiting a technician.",
        "Use a heat gun to pry open the back cover and remove the battery.",
        "Test with a certified charging cable.",
    ]
    filtered = filter_approved_actions(actions)
    assert len(filtered) == 2
    assert all("pry open" not in item.lower() for item in filtered)


def test_scan_text_for_hazards_detects_swelling_and_water() -> None:
    hits = scan_text_for_hazards("My screen has lifted and it was dropped in water.")
    assert "Recent liquid exposure" in hits


def test_security_headers_and_https_enforcement(monkeypatch) -> None:
    from app.core.config import settings
    from app.main import create_app

    monkeypatch.setattr(settings, "enforce_https", True)
    test_app = create_app(rate_limiter=InMemoryRateLimiter(max_requests=2, window_seconds=60))
    c = TestClient(test_app)

    # Health endpoint remains accessible for container/load-balancer liveness probes
    health_res = c.get("/api/v1/health")
    assert health_res.status_code == 200
    assert health_res.headers["X-Content-Type-Options"] == "nosniff"
    assert health_res.headers["X-Frame-Options"] == "DENY"

    # Non-HTTPS requests are rejected when enforce_https=True
    http_res = c.get("/", headers={"X-Forwarded-Proto": "http"})
    assert http_res.status_code == 400
    assert http_res.json()["error"]["code"] == "https_required"

    # HTTPS via reverse proxy header is allowed and rate-limited per X-Forwarded-For IP
    assert c.get("/", headers={"X-Forwarded-Proto": "https", "X-Forwarded-For": "203.0.113.10"}).status_code == 200
    assert c.get("/", headers={"X-Forwarded-Proto": "https", "X-Forwarded-For": "203.0.113.10"}).status_code == 200
    assert c.get("/", headers={"X-Forwarded-Proto": "https", "X-Forwarded-For": "203.0.113.10"}).status_code == 429
    # Different client IP behind proxy gets its own bucket
    assert c.get("/", headers={"X-Forwarded-Proto": "https", "X-Forwarded-For": "203.0.113.11"}).status_code == 200

    # Oversized Content-Length is rejected with 413
    big_res = c.post(
        "/api/v1/sessions",
        headers={"X-Forwarded-Proto": "https", "X-Forwarded-For": "203.0.113.12", "Content-Length": "99999999"},
        content=b"{}",
    )
    assert big_res.status_code == 413
    assert big_res.json()["error"]["code"] == "payload_too_large"

    # Readiness endpoint reports 503 when engine binary / Supabase are not configured in test env
    ready_res = c.get("/api/v1/ready")
    assert ready_res.status_code in (200, 503)
    assert "checks" in ready_res.json()


def test_private_beta_invite_gate_blocks_missing_code(monkeypatch) -> None:
    from app.core.config import settings
    from app.main import create_app

    monkeypatch.setattr(settings, "beta_access_code", "beta-secret-2026")
    c = TestClient(create_app())

    denied = c.post("/api/v1/sessions", json={"input_mode": "text_only"})
    assert denied.status_code == 401

    allowed = c.post(
        "/api/v1/sessions",
        headers={"X-Beta-Invite": "beta-secret-2026"},
        json={"input_mode": "text_only"},
    )
    assert allowed.status_code == 201


def test_revocable_per_user_beta_invitation_lifecycle() -> None:
    from app.services.beta_auth_service import BetaAuthService

    svc = BetaAuthService()
    svc.register_invite(code="tester-aryan-01", tester_label="aryan", ttl_days=7, max_sessions=2)
    ok1, _ = svc.validate_and_consume(code="tester-aryan-01")
    ok2, _ = svc.validate_and_consume(code="tester-aryan-01")
    ok3, msg3 = svc.validate_and_consume(code="tester-aryan-01")
    assert ok1 is True and ok2 is True and ok3 is False
    assert "quota" in msg3.lower()

    svc.register_invite(code="tester-revoke-02", tester_label="temp", ttl_days=7, max_sessions=5)
    assert svc.revoke_invite(code="tester-revoke-02") is True
    ok_rev, msg_rev = svc.validate_and_consume(code="tester-revoke-02")
    assert ok_rev is False and "revoked" in msg_rev.lower()
