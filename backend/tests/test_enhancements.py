from pathlib import Path
import subprocess
import sys

from app.repositories.session_repository import InMemorySessionRepository
from app.schemas.common import InputMode
from app.schemas.diagnostics import (
    ConversationTurnRequest,
    ErrorCodeRequest,
    SafetyAssessmentRequest,
    SessionCreateRequest,
)
from app.services.ai_service import AIService
from app.services.diagnostic_service import DiagnosticService
from app.services.engine_bridge import UnavailableEngineBridge
from app.services.error_code_service import resolve_error_code
from app.services.source_registry import lookup_sources


def test_error_code_never_assumes_cross_brand_meaning() -> None:
    lg_oe = resolve_error_code(code="oe", brand="LG", device_category="washing_machines")
    assert lg_oe["status"] == "verified"
    assert "Drain error" in str(lg_oe["meaning"])

    # Same code on different brand or unknown brand must return unknown
    samsung_oe = resolve_error_code(code="OE", brand="Samsung", device_category="washing_machines")
    assert samsung_oe["status"] == "unknown"
    unknown_brand = resolve_error_code(code="OE", brand="Unknown", device_category="washing_machines")
    assert unknown_brand["status"] == "unknown"


def test_nameplate_blurry_label_requests_confirmation_and_error_code_endpoint() -> None:
    class BlurryNameplateAI(AIService):
        def is_configured(self) -> bool:
            return True

        def extract_visual_cues(
            self,
            *,
            image_bytes: bytes,
            mime_type: str,
            sha256_checksum: str | None = None,
            scan_mode: str = "device",
        ) -> dict:
            return {
                "is_available": True,
                "device_category": "washing_machines",
                "possible_device_type": "Front-load washer",
                "visible_brand_or_model": "LGWM?",
                "manufacturer": "LG",
                "model_number": "F4V5?",
                "specifications": ["220-240V ~ 50Hz"],
                "visible_error_codes": ["OE"],
                "needs_confirmation": True,
                "image_quality": "blurry",
                "observations": ["Blurry rating sticker on exterior side panel."],
                "missing_information": ["Exact full model suffix"],
                "safety_concern": False,
            }

    repo = InMemorySessionRepository()
    svc = DiagnosticService(repo, UnavailableEngineBridge(), BlurryNameplateAI())
    created = svc.create_session(SessionCreateRequest(input_mode=InputMode.CAMERA_AND_TEXT))
    rec = repo.get(created.session_id)
    assert rec is not None
    svc.submit_safety(rec, SafetyAssessmentRequest())

    jpeg = b"\xff\xd8\xff\xe0" + b"\x00" * 128
    up = svc.upload_media(
        rec,
        data=jpeg,
        declared_content_type="image/jpeg",
        consent_confirmed=True,
        scan_mode="nameplate",
    )
    assert up.scan_mode == "nameplate"
    assert up.needs_confirmation is True
    assert up.manufacturer == "LG"
    assert up.error_code_lookup is not None
    assert up.error_code_lookup["status"] == "verified"

    ec_res = svc.lookup_error_code(rec, ErrorCodeRequest(code="OE", brand="LG", device_category="washing_machines"))
    assert ec_res.status == "verified"


def test_conversation_engine_never_repeats_answered_questions() -> None:
    repo = InMemorySessionRepository()
    svc = DiagnosticService(repo, UnavailableEngineBridge(), AIService())
    created = svc.create_session(SessionCreateRequest(input_mode=InputMode.TEXT_ONLY))
    rec = repo.get(created.session_id)
    assert rec is not None
    svc.submit_safety(rec, SafetyAssessmentRequest())

    t1 = svc.add_conversation_turn(
        rec,
        ConversationTurnRequest(message="Today", question_id="onset", selected_option_id="today"),
    )
    assert t1.next_question is not None
    assert t1.next_question["id"] != "onset"

    t2 = svc.add_conversation_turn(
        rec,
        ConversationTurnRequest(
            message="Only while charging",
            question_id="warmth_context",
            selected_option_id="charging_only",
        ),
    )
    assert t2.ready_for_report is True
    assert t2.next_question is None


def test_verified_source_registry_and_review_cli() -> None:
    sources = lookup_sources(brand="LG", device_category="air_conditioners")
    assert len(sources) == 1
    assert sources[0]["source_url"].startswith("https://")
    assert sources[0]["last_verified_at"]

    review_script = Path(__file__).resolve().parents[1] / "scripts" / "review_kb.py"
    res = subprocess.run(
        [sys.executable, str(review_script), "list", "--category", "air_conditioners"],
        capture_output=True,
        text=True,
        timeout=10,
    )
    assert res.returncode == 0
    assert "ai_draft_pending_review" in res.stdout
