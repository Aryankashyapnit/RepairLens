from fastapi.testclient import TestClient

from tests.conftest import create_session

VALID_PNG = b"\x89PNG\r\n\x1a\n" + b"\x00" * 32


def test_full_conversational_workflow_returns_honest_unavailable_report(
    client: TestClient,
) -> None:
    session_id, headers = create_session(client, "My battery drains quickly")

    # Cannot skip mandatory safety assessment
    blocked = client.post(
        f"/api/v1/sessions/{session_id}/device",
        json={"brand": "Google", "model": "Pixel 8"},
        headers=headers,
    )
    assert blocked.status_code == 409
    assert blocked.json()["error"]["code"] == "critical_safety_stop"

    # Pass safety check
    safety = client.post(
        f"/api/v1/sessions/{session_id}/safety",
        json={},
        headers=headers,
    )
    assert safety.status_code == 200
    assert safety.json()["safety_check_passed"] is True
    assert safety.json()["next_step"] == "device_identification"

    # Unknown device option works
    device = client.post(
        f"/api/v1/sessions/{session_id}/device",
        json={"is_unknown_device": True},
        headers=headers,
    )
    assert device.status_code == 200
    assert device.json()["is_unknown_device"] is True

    # Submit symptoms
    sym = client.post(
        f"/api/v1/sessions/{session_id}/symptoms",
        json={"symptom_ids": ["rapid_battery_drain"], "free_text": "Drops overnight"},
        headers=headers,
    )
    assert sym.status_code == 200
    assert sym.json()["next_question"] is not None

    # Upload valid PNG with explicit consent
    upload = client.post(
        f"/api/v1/sessions/{session_id}/media",
        files={"file": ("check.png", VALID_PNG, "image/png")},
        data={"consent_confirmed": "true"},
        headers=headers,
    )
    assert upload.status_code == 201
    assert upload.json()["analysis_status"] == "not_connected"

    # Complete 2 conversational turns
    turn1 = client.post(
        f"/api/v1/sessions/{session_id}/turns",
        json={"message": "Past week", "question_id": "onset", "selected_option_id": "past_week"},
        headers=headers,
    )
    assert turn1.status_code == 200
    assert turn1.json()["ready_for_report"] is False

    turn2 = client.post(
        f"/api/v1/sessions/{session_id}/turns",
        json={
            "message": "Only while charging",
            "question_id": "warmth_context",
            "selected_option_id": "charging_only",
        },
        headers=headers,
    )
    assert turn2.status_code == 200
    assert turn2.json()["ready_for_report"] is True

    # Report never fabricates faults or percentages
    report = client.get(f"/api/v1/sessions/{session_id}/report", headers=headers)
    assert report.status_code == 200
    body = report.json()
    assert body["engine_status"] == "unavailable"
    assert body["possible_causes"] == []
    assert body["service_notice"] is not None
    assert "%" not in str(body["possible_causes"])

    # Submit feedback
    fb = client.post(
        f"/api/v1/sessions/{session_id}/feedback",
        json={"helpful": True, "comment": "Clear safety steps."},
        headers=headers,
    )
    assert fb.status_code == 201

    # Delete session cascades cleanly
    deleted = client.delete(f"/api/v1/sessions/{session_id}", headers=headers)
    assert deleted.status_code == 200
    assert deleted.json()["deleted"] is True

    after = client.get(f"/api/v1/sessions/{session_id}/report", headers=headers)
    assert after.status_code == 404
