"""Boundary adapter for Komal's C++ rule-based diagnostic engine (contract v1.0.0)."""

import json
import subprocess
from abc import ABC, abstractmethod
from pathlib import Path

from app.schemas.engine import (
    ENGINE_CONTRACT_VERSION,
    EngineDiagnosticResult,
    EngineSymptomInput,
)


class DiagnosticEngineBridge(ABC):
    """Abstract adapter interface decoupled from Komal's ``engine/`` implementation."""

    @abstractmethod
    def evaluate(self, payload: EngineSymptomInput) -> EngineDiagnosticResult: ...


class UnavailableEngineBridge(DiagnosticEngineBridge):
    """Honest default adapter used until Komal's compiled engine binary is wired."""

    def evaluate(self, payload: EngineSymptomInput) -> EngineDiagnosticResult:
        return EngineDiagnosticResult(
            contract_version=ENGINE_CONTRACT_VERSION,
            status="unavailable",
            findings=[],
            message=(
                "C++ diagnostic engine is not connected in this environment. "
                "No diagnostic findings or accuracy percentages have been fabricated."
            ),
        )


class SubprocessEngineBridge(DiagnosticEngineBridge):
    """Subprocess JSON adapter prepared for Komal's compiled CLI executable."""

    def __init__(self, binary_path: str, timeout_seconds: float = 5.0) -> None:
        self.binary_path = Path(binary_path)
        self.timeout_seconds = timeout_seconds

    def evaluate(self, payload: EngineSymptomInput) -> EngineDiagnosticResult:
        if not self.binary_path.is_file():
            return UnavailableEngineBridge().evaluate(payload)
        try:
            proc = subprocess.run(
                [str(self.binary_path)],
                input=payload.model_dump_json(),
                text=True,
                capture_output=True,
                timeout=self.timeout_seconds,
                check=False,
            )
            if proc.returncode != 0:
                return EngineDiagnosticResult(
                    status="error",
                    message="Diagnostic engine exited with a non-zero status.",
                )
            data = json.loads(proc.stdout)
            return EngineDiagnosticResult.model_validate(data)
        except (subprocess.TimeoutExpired, json.JSONDecodeError, OSError, ValueError):
            return EngineDiagnosticResult(
                status="error",
                message="Failed to execute or parse output from diagnostic engine.",
            )
