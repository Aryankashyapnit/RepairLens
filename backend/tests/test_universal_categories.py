from fastapi.testclient import TestClient

from app.main import app
from app.repositories.session_repository import InMemorySessionRepository
from app.schemas.common import InputMode, SessionStatus
from app.schemas.diagnostics import SafetyAssessmentRequest, SessionCreateRequest
from app.schemas.engine import EngineDiagnosticFinding, EngineDiagnosticResult, EngineSymptomInput
from app.services.ai_service import AIService
from app.services.diagnostic_service import DiagnosticService
from app.services.engine_bridge import DiagnosticEngineBridge
from app.services.safety_service import filter_approved_actions, scan_text_for_hazards


def test_categories_endpoint_lists_supported_experimental_and_unsupported() -> None:
    client = TestClient(app)
    res = client.get("/api/v1/categories")
    assert res.status_code == 200
    cats = {c["id"]: c for c in res.json()["categories"]}
    assert cats["smartphones"]["support_status"] == "supported"
    assert cats["air_conditioners"]["support_status"] == "experimental"
    assert cats["laptops"]["support_status"] == "experimental"
    assert cats["kitchen_appliances"]["support_status"] == "unsupported"
    assert cats["electrical_equipment"]["support_status"] == "unsupported"


def test_universal_electrical_and_refrigerant_hazards_block_diagnostics() -> None:
    assert "Electrical shock or exposed live wiring" in scan_text_for_hazards(
        "I felt an electric shock from the washing machine door"
    )
    assert "Gas or refrigerant leak hazard" in scan_text_for_hazards(
        "There is a hissing pipe and refrigerant leak smell near the AC"
    )
    filtered = filter_approved_actions(
        [
            "Unplug the appliance safely.",
            "Discharge capacitor with a screwdriver.",
            "Open microwave enclosure and bypass interlock.",
            "Handle refrigerant lines directly.",
        ]
    )
    assert filtered == ["Unplug the appliance safely."]


def test_universal_multimodal_recognition_updates_auto_category() -> None:
    class FakeACVisionAI(AIService):
        def is_configured(self) -> bool:
            return True

        def extract_visual_cues(
            self,
            *,
            image_bytes: bytes,
            mime_type: str,
            sha256_checksum: str | None = None,
        ) -> dict:
            return {
                "is_available": True,
                "device_category": "air_conditioners",
                "possible_device_type": "Split wall-mounted air conditioner",
                "visible_brand_or_model": "LG Dual Inverter",
                "image_quality": "clear",
                "observations": ["Frost visible on indoor copper pipe flare."],
                "missing_information": ["Outdoor fan status"],
                "safety_concern": False,
            }

    class CaptureCatEngine(DiagnosticEngineBridge):
        def __init__(self) -> None:
            self.last_category = ""

        def evaluate(self, payload: EngineSymptomInput) -> EngineDiagnosticResult:
            self.last_category = payload.device_category
            return EngineDiagnosticResult(
                status="ok",
                findings=[
                    EngineDiagnosticFinding(
                        rule_id="AC-002",
                        probable_cause="Restricted airflow or low refrigerant",
                        severity="medium",
                        recommended_checks=["Clean washable indoor dust filters."],
                    )
                ],
            )

    repo = InMemorySessionRepository()
    engine = CaptureCatEngine()
    svc = DiagnosticService(repo, engine, FakeACVisionAI())
    created = svc.create_session(SessionCreateRequest(input_mode=InputMode.CAMERA_AND_TEXT))
    rec = repo.get(created.session_id)
    assert rec is not None
    svc.submit_safety(rec, SafetyAssessmentRequest())

    jpeg_bytes = b"\xff\xd8\xff\xe0" + b"\x00" * 128
    up = svc.upload_media(
        rec,
        data=jpeg_bytes,
        declared_content_type="image/jpeg",
        consent_confirmed=True,
    )
    assert up.analysis_status == "analyzed"
    assert up.device_category == "air_conditioners"
    assert up.visible_brand_or_model == "LG Dual Inverter"

    rep = svc.get_report(rec)
    assert engine.last_category == "air_conditioners"
    assert rep.status == SessionStatus.COMPLETED


def test_review_status_gate_blocks_ai_draft_pending_review_in_report() -> None:
    class DraftEngine(DiagnosticEngineBridge):
        def evaluate(self, payload: EngineSymptomInput) -> EngineDiagnosticResult:
            assert payload.include_unreviewed is False
            return EngineDiagnosticResult(
                status="ok",
                findings=[
                    EngineDiagnosticFinding(
                        rule_id="AC-001",
                        probable_cause="Unreviewed draft hypothesis",
                        severity="medium",
                        recommended_checks=["Unreviewed draft step"],
                        review_status="ai_draft_pending_review",
                    )
                ],
            )

    repo = InMemorySessionRepository()
    svc = DiagnosticService(repo, DraftEngine(), AIService())
    created = svc.create_session(
        SessionCreateRequest(input_mode=InputMode.TEXT_ONLY, device_category="air_conditioners")
    )
    rec = repo.get(created.session_id)
    assert rec is not None
    svc.submit_safety(rec, SafetyAssessmentRequest())
    rep = svc.get_report(rec)
    assert rep.possible_causes == []


def test_unauthorized_client_cannot_enable_include_unreviewed_via_api() -> None:
    client = TestClient(app)
    s_res = client.post(
        "/api/v1/sessions",
        json={
            "input_mode": "text_only",
            "device_category": "air_conditioners",
            "include_unreviewed": True,
            "initial_prompt": "AC blowing warm air",
        },
    )
    assert s_res.status_code == 201
    sid = s_res.json()["session_id"]
    hdr = {"Authorization": f"Bearer {s_res.json()['session_token']}"}
    try:
        assert client.post(f"/api/v1/sessions/{sid}/safety", headers=hdr, json={}).status_code == 200
        assert (
            client.post(
                f"/api/v1/sessions/{sid}/symptoms",
                headers=hdr,
                json={"symptom_ids": [], "free_text": "AC blowing warm air", "include_unreviewed": True},
            ).status_code
            == 200
        )
        rep = client.get(f"/api/v1/sessions/{sid}/report?include_unreviewed=true", headers=hdr)
        assert rep.status_code == 200
        assert rep.json()["possible_causes"] == []
    finally:
        client.delete(f"/api/v1/sessions/{sid}", headers=hdr)
