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
    adapter = GeminiAIAdapter(api_key="test-key", model="gemini-2.5-flash")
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
        mock_client_cls.return_value.__enter__.return_value.post.return_value = mock_resp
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
