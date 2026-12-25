"""Unit tests for provider-independent Gemini AI adapter & hardened engine bridge."""

import json
from pathlib import Path
from unittest.mock import MagicMock, patch

from app.schemas.engine import EngineDiagnosticFinding, EngineSymptomInput
from app.services.ai_service import (
    AIExplanationRequest,
    AIService,
    GeminiAIAdapter,
    UnavailableAIAdapter,
)
from app.services.engine_bridge import MAX_INPUT_BYTES, SubprocessEngineBridge


def test_unconfigured_ai_returns_honest_unavailable() -> None:
    svc = AIService()
    assert svc.is_configured() is False
    res = svc.explain_findings(
        AIExplanationRequest(
            device_model="Google Pixel 8",
            user_observations=["Rapid battery drain"],
            findings=[],
        )
    )
    assert res.is_available is False
    assert res.provider == "none"


def test_gemini_adapter_parses_structured_json_and_filters_unsafe_steps() -> None:
    fake_payload = {
        "candidates": [
            {
                "content": {
                    "parts": [
                        {
                            "text": json.dumps(
                                {
                                    "plain_language_summary": "Your battery may be aging.",
                                    "missing_information": ["Phone age"],
                                    "safe_next_steps": [
                                        "Back up your data.",
                                        "Use a heat gun to pry open the back cover.",
                                    ],
                                }
                            )
                        }
                    ]
                }
            }
        ]
    }
    mock_resp = MagicMock()
    mock_resp.status_code = 200
    mock_resp.json.return_value = fake_payload

    with patch("app.services.ai_service.httpx.Client") as mock_client_cls:
        mock_client_cls.return_value.post.return_value = mock_resp
        adapter = GeminiAIAdapter(api_key="test-key", model="gemini-3.5-flash-lite")
        res = adapter.explain_findings(
            AIExplanationRequest(
                device_model="Google Pixel 8",
                user_observations=["Rapid battery drain"],
                findings=[
                    EngineDiagnosticFinding(
                        rule_id="RL-BATT-001",
                        probable_cause="Aging battery",
                        severity="medium",
                    )
                ],
            )
        )

    assert res.is_available is True
    assert res.provider == "gemini"
    assert res.safe_next_steps == ["Back up your data."]


def test_gemini_adapter_respects_budget_and_falls_back_cleanly() -> None:
    adapter = GeminiAIAdapter(
        api_key="test-key", model="gemini-2.5-flash", max_calls_per_process=0
    )
    res = adapter.explain_findings(
        AIExplanationRequest(
            device_model="Google Pixel 8",
            user_observations=[],
            findings=[],
        )
    )
    assert res.is_available is False
    assert "budget" in (res.message or "").lower()


def test_subprocess_bridge_rejects_oversized_input(tmp_path: Path) -> None:
    fake_bin = tmp_path / "fake_engine"
    fake_bin.write_text("stub", encoding="utf-8")
    bridge = SubprocessEngineBridge(str(fake_bin))
    big = EngineSymptomInput(
        device_model="Google Pixel 8",
        symptoms=["x" * (MAX_INPUT_BYTES + 10)],
    )
    res = bridge.evaluate(big)
    assert res.status == "error"
    assert "size" in (res.message or "").lower()


def test_unavailable_adapter_interface() -> None:
    adapter = UnavailableAIAdapter()
    assert not adapter.is_configured()


def test_upload_media_uses_vision_when_configured_and_halts_on_hazard() -> None:
    from app.repositories.session_repository import InMemorySessionRepository
    from app.schemas.common import InputMode, SessionStatus
    from app.schemas.diagnostics import SafetyAssessmentRequest, SessionCreateRequest
    from app.services.ai_service import AIService
    from app.services.diagnostic_service import DiagnosticService
    from app.services.engine_bridge import UnavailableEngineBridge

    class FakeVisionAI(AIService):
        def __init__(self, safety_concern: bool) -> None:
            super().__init__()
            self._safety = safety_concern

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
                "observations": ["Hairline crack on upper-right glass."],
                "safety_concern": self._safety,
            }

    jpeg_bytes = b"\xff\xd8\xff\xe0" + b"\x00" * 128

    repo = InMemorySessionRepository()
    svc = DiagnosticService(repo, UnavailableEngineBridge(), FakeVisionAI(False))
    s = svc.create_session(SessionCreateRequest(input_mode=InputMode.CAMERA_AND_TEXT))
    rec = repo.get(s.session_id)
    assert rec is not None
    svc.submit_safety(rec, SafetyAssessmentRequest())
    up = svc.upload_media(
        rec,
        data=jpeg_bytes,
        declared_content_type="image/jpeg",
        consent_confirmed=True,
    )
    assert up.analysis_status == "analyzed"
    assert "Hairline crack on upper-right glass." in up.observations

    svc_hazard = DiagnosticService(repo, UnavailableEngineBridge(), FakeVisionAI(True))
    s2 = svc_hazard.create_session(SessionCreateRequest(input_mode=InputMode.CAMERA_AND_TEXT))
    rec2 = repo.get(s2.session_id)
    assert rec2 is not None
    svc_hazard.submit_safety(rec2, SafetyAssessmentRequest())
    up2 = svc_hazard.upload_media(
        rec2,
        data=jpeg_bytes,
        declared_content_type="image/jpeg",
        consent_confirmed=True,
    )
    assert up2.analysis_status == "safety_flagged"
    assert rec2.status == SessionStatus.CRITICAL_STOP


def test_gemini_circuit_breaker_opens_after_repeated_503s() -> None:
    mock_503 = MagicMock()
    mock_503.status_code = 503

    with patch("app.services.ai_service.httpx.Client") as mock_client_cls, patch(
        "app.services.ai_service.time.sleep"
    ):
        mock_client_cls.return_value.post.return_value = mock_503
        adapter = GeminiAIAdapter(
            api_key="test-key",
            model="gemini-3.5-flash-lite",
            max_retries=1,
            circuit_failure_threshold=2,
            circuit_cooldown_seconds=60.0,
        )
        req = AIExplanationRequest(
            device_model="Google Pixel 8",
            user_observations=["Screen black"],
            findings=[
                EngineDiagnosticFinding(
                    rule_id="RL-DISP-001",
                    probable_cause="Display flex cable",
                    severity="medium",
                )
            ],
        )
        res1 = adapter.explain_findings(req)
        assert res1.is_available is False
        # Circuit should now be open; subsequent call returns immediately without calling post again
        calls_before = mock_client_cls.return_value.post.call_count
        res2 = adapter.explain_findings(req)
        assert res2.is_available is False
        assert "circuit breaker" in (res2.message or "").lower()
        assert mock_client_cls.return_value.post.call_count == calls_before


def test_report_guidance_is_concise_and_capped() -> None:
    from app.repositories.session_repository import InMemorySessionRepository
    from app.schemas.common import InputMode
    from app.schemas.diagnostics import SafetyAssessmentRequest, SessionCreateRequest
    from app.schemas.engine import EngineDiagnosticResult
    from app.services.ai_service import AIService
    from app.services.diagnostic_service import DiagnosticService
    from app.services.engine_bridge import DiagnosticEngineBridge

    class StubEngine(DiagnosticEngineBridge):
        def evaluate(self, payload: EngineSymptomInput) -> EngineDiagnosticResult:
            return EngineDiagnosticResult(
                status="ok",
                findings=[
                    EngineDiagnosticFinding(
                        rule_id="RL-DISP-001",
                        probable_cause="Cracked glass",
                        severity="medium",
                        recommended_checks=[
                            "Back up your important files safely.",
                            "Avoid pressing hard on the cracked corner.",
                            "Inspect under bright light for screen flicker.",
                            "Extra check 4.",
                        ],
                    )
                ],
            )

    repo = InMemorySessionRepository()
    svc = DiagnosticService(repo, StubEngine(), AIService())
    s = svc.create_session(SessionCreateRequest(input_mode=InputMode.TEXT_ONLY))
    rec = repo.get(s.session_id)
    assert rec is not None
    svc.submit_safety(rec, SafetyAssessmentRequest())
    rep = svc.get_report(rec)
    assert len(rep.approved_guidance) <= 5
    assert "Back up your important files safely." in rep.approved_guidance
