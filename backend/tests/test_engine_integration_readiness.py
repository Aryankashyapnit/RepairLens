import json
import subprocess
from pathlib import Path
from unittest.mock import patch

from app.repositories.session_repository import InMemorySessionRepository
from app.schemas.common import InputMode, SessionStatus
from app.schemas.diagnostics import (
    DeviceIdentificationRequest,
    SafetyAssessmentRequest,
    SessionCreateRequest,
    SymptomSubmissionRequest,
)
from app.schemas.engine import (
    ENGINE_CONTRACT_VERSION,
    EngineDiagnosticFinding,
    EngineDiagnosticResult,
    EngineSymptomInput,
)
from app.services.diagnostic_service import DiagnosticService
from app.services.engine_bridge import DiagnosticEngineBridge, SubprocessEngineBridge

FIXTURES_DIR = Path(__file__).parent / "fixtures" / "engine_contract_v1"


def test_request_fixtures_conform_to_v1_contract() -> None:
    for name in ("request_battery_heat.json", "request_unknown_device.json"):
        raw = json.loads((FIXTURES_DIR / name).read_text(encoding="utf-8"))
        model = EngineSymptomInput.model_validate(raw)
        assert model.contract_version == ENGINE_CONTRACT_VERSION
        assert model.device_model


def test_response_fixtures_conform_to_v1_contract() -> None:
    for name in (
        "response_ok.json",
        "response_unavailable.json",
        "response_not_implemented.json",
        "response_error.json",
    ):
        raw = json.loads((FIXTURES_DIR / name).read_text(encoding="utf-8"))
        model = EngineDiagnosticResult.model_validate(raw)
        assert model.contract_version == ENGINE_CONTRACT_VERSION
        assert "%" not in json.dumps(raw)


def test_subprocess_bridge_missing_binary_returns_unavailable(tmp_path: Path) -> None:
    bridge = SubprocessEngineBridge(str(tmp_path / "does_not_exist_engine"))
    result = bridge.evaluate(EngineSymptomInput(device_model="unknown", symptoms=[]))
    assert result.status == "unavailable"
    assert result.findings == []


def test_subprocess_bridge_handles_malformed_json(tmp_path: Path) -> None:
    fake_bin = tmp_path / "fake_engine"
    fake_bin.write_text("stub", encoding="utf-8")
    bridge = SubprocessEngineBridge(str(fake_bin))

    completed = subprocess.CompletedProcess(
        args=[str(fake_bin)], returncode=0, stdout="RepairLens plain text not JSON!", stderr=""
    )
    with patch("app.services.engine_bridge.subprocess.run", return_value=completed):
        result = bridge.evaluate(EngineSymptomInput(device_model="Google Pixel 8"))
    assert result.status == "error"
    assert result.findings == []


def test_subprocess_bridge_handles_timeout(tmp_path: Path) -> None:
    fake_bin = tmp_path / "fake_engine"
    fake_bin.write_text("stub", encoding="utf-8")
    bridge = SubprocessEngineBridge(str(fake_bin), timeout_seconds=0.1)

    with patch(
        "app.services.engine_bridge.subprocess.run",
        side_effect=subprocess.TimeoutExpired(cmd=str(fake_bin), timeout=0.1),
    ):
        result = bridge.evaluate(EngineSymptomInput(device_model="Google Pixel 8"))
    assert result.status == "error"
    assert result.findings == []


def test_subprocess_bridge_handles_nonzero_exit(tmp_path: Path) -> None:
    fake_bin = tmp_path / "fake_engine"
    fake_bin.write_text("stub", encoding="utf-8")
    bridge = SubprocessEngineBridge(str(fake_bin))

    completed = subprocess.CompletedProcess(
        args=[str(fake_bin)], returncode=2, stdout="", stderr="segfault"
    )
    with patch("app.services.engine_bridge.subprocess.run", return_value=completed):
        result = bridge.evaluate(EngineSymptomInput(device_model="Google Pixel 8"))
    assert result.status == "error"
    assert result.findings == []


def test_subprocess_bridge_parses_valid_json_fixture(tmp_path: Path) -> None:
    fake_bin = tmp_path / "fake_engine"
    fake_bin.write_text("stub", encoding="utf-8")
    bridge = SubprocessEngineBridge(str(fake_bin))
    ok_json = (FIXTURES_DIR / "response_ok.json").read_text(encoding="utf-8")

    completed = subprocess.CompletedProcess(
        args=[str(fake_bin)], returncode=0, stdout=ok_json, stderr=""
    )
    with patch("app.services.engine_bridge.subprocess.run", return_value=completed):
        result = bridge.evaluate(EngineSymptomInput(device_model="Google Pixel 8"))
    assert result.status == "ok"
    assert len(result.findings) == 1
    assert result.findings[0].rule_id == "RL-BATT-001"


class _SpyEngineBridge(DiagnosticEngineBridge):
    def __init__(self, result: EngineDiagnosticResult) -> None:
        self.called = False
        self._result = result

    def evaluate(self, payload: EngineSymptomInput) -> EngineDiagnosticResult:
        self.called = True
        return self._result


def test_critical_safety_stop_cannot_be_bypassed_by_engine() -> None:
    repo = InMemorySessionRepository()
    spy = _SpyEngineBridge(
        EngineDiagnosticResult(
            status="ok",
            findings=[
                EngineDiagnosticFinding(
                    rule_id="RL-BATT-001",
                    probable_cause="Should never be shown on critical stop",
                    severity="low",
                )
            ],
        )
    )
    service = DiagnosticService(repository=repo, engine_bridge=spy)
    created = service.create_session(SessionCreateRequest(input_mode=InputMode.TEXT_ONLY))
    record = repo.get(created.session_id)
    assert record is not None

    service.submit_safety(record, SafetyAssessmentRequest(battery_swelling=True))
    report = service.get_report(record)

    assert report.status == SessionStatus.CRITICAL_STOP
    assert report.safety_check_passed is False
    assert report.engine_status == "bypassed_critical_safety_stop"
    assert report.possible_causes == []
    assert spy.called is False


def test_engine_unsafe_diy_recommendation_is_filtered_out() -> None:
    repo = InMemorySessionRepository()
    spy = _SpyEngineBridge(
        EngineDiagnosticResult(
            status="ok",
            findings=[
                EngineDiagnosticFinding(
                    rule_id="RL-CHRG-001",
                    probable_cause="Loose charging connection",
                    severity="low",
                    recommended_checks=[
                        "Test with a certified charging cable.",
                        "Use a heat gun to pry open the back cover and solder the port.",
                    ],
                )
            ],
        )
    )
    service = DiagnosticService(repository=repo, engine_bridge=spy)
    created = service.create_session(SessionCreateRequest(input_mode=InputMode.TEXT_ONLY))
    record = repo.get(created.session_id)
    assert record is not None

    service.submit_safety(record, SafetyAssessmentRequest())
    service.identify_device(record, DeviceIdentificationRequest(is_unknown_device=True))
    service.submit_symptoms(
        record, SymptomSubmissionRequest(symptom_ids=["charging_intermittent"])
    )
    report = service.get_report(record)

    assert spy.called is True
    assert report.possible_causes[0].recommended_checks == [
        "Test with a certified charging cable."
    ]
