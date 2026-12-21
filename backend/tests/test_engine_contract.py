from app.schemas.engine import (
    ENGINE_CONTRACT_VERSION,
    EngineDiagnosticResult,
    EngineSymptomInput,
)
from app.services.engine_bridge import UnavailableEngineBridge


def test_engine_contract_roundtrip_matches_cpp_types() -> None:
    inp = EngineSymptomInput(
        device_model="Google Pixel 8",
        symptoms=["rapid_battery_drain"],
        questionnaire_answers={"warmth_context": "charging_only"},
    )
    assert inp.contract_version == ENGINE_CONTRACT_VERSION
    assert inp.model_dump()["device_model"] == "Google Pixel 8"

    result = UnavailableEngineBridge().evaluate(inp)
    assert isinstance(result, EngineDiagnosticResult)
    assert result.status == "unavailable"
    assert result.findings == []
