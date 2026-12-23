from typing import Literal

from pydantic import BaseModel, Field

ENGINE_CONTRACT_VERSION = "1.0.0"


class EngineSymptomInput(BaseModel):
    """Input payload sent to Komal's C++ diagnostic engine (contract v1.0.0).

    Mirrors ``repairlens::SymptomInput`` in ``engine/include/repairlens/types.hpp``.
    """

    contract_version: str = Field(default=ENGINE_CONTRACT_VERSION)
    device_category: str = Field(
        default="auto",
        max_length=64,
        description="Device category ID (e.g. 'smartphones', 'laptops', 'air_conditioners', or 'auto').",
    )
    device_model: str = Field(
        default="unknown",
        max_length=120,
        description="Normalized brand/model string or 'unknown'.",
    )
    symptoms: list[str] = Field(
        default_factory=list,
        description="Canonical symptom identifiers (e.g. 'rapid_battery_drain').",
    )
    questionnaire_answers: dict[str, str] = Field(
        default_factory=dict,
        description="Optional structured answers from follow-up turns.",
    )
    include_unreviewed: bool = Field(
        default=False,
        description="Must remain False in production; True only for internal evaluation.",
    )


class EngineDiagnosticFinding(BaseModel):
    """Mirrors ``repairlens::DiagnosticFinding``."""

    rule_id: str = Field(min_length=1, max_length=64)
    probable_cause: str = Field(min_length=1, max_length=500)
    severity: Literal["low", "medium", "high"]
    recommended_checks: list[str] = Field(default_factory=list)
    review_status: str | None = None


class EngineDiagnosticResult(BaseModel):
    """Mirrors ``repairlens::DiagnosticResult``."""

    contract_version: str = Field(default=ENGINE_CONTRACT_VERSION)
    status: Literal["ok", "not_implemented", "unavailable", "error"]
    findings: list[EngineDiagnosticFinding] = Field(default_factory=list)
    message: str | None = None
