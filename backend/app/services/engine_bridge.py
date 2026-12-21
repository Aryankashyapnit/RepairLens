"""Boundary adapter for the RepairLens C++17 rule-based diagnostic engine (v1.0.0).

Security guarantees:
- Fixed executable path (never executes user-supplied commands)
- ``shell=False``
- Input/output byte limits
- Hard process timeout
- Bounded subprocess concurrency
- Strict JSON validation against ``EngineDiagnosticResult``
"""

import json
import subprocess
from abc import ABC, abstractmethod
from pathlib import Path
from threading import Semaphore

from app.schemas.engine import (
    ENGINE_CONTRACT_VERSION,
    EngineDiagnosticResult,
    EngineSymptomInput,
)

MAX_INPUT_BYTES = 64 * 1024
MAX_OUTPUT_BYTES = 256 * 1024
DEFAULT_MAX_CONCURRENCY = 4


class DiagnosticEngineBridge(ABC):
    """Abstract adapter interface decoupled from ``engine/`` internals."""

    @abstractmethod
    def evaluate(self, payload: EngineSymptomInput) -> EngineDiagnosticResult: ...


class UnavailableEngineBridge(DiagnosticEngineBridge):
    """Honest default adapter used until a compiled engine binary is configured."""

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
    """Hardened subprocess JSON adapter for the compiled C++17 engine executable."""

    def __init__(
        self,
        binary_path: str,
        *,
        kb_path: str = "",
        timeout_seconds: float = 5.0,
        max_concurrency: int = DEFAULT_MAX_CONCURRENCY,
    ) -> None:
        self.binary_path = Path(binary_path)
        self.kb_path = kb_path
        self.timeout_seconds = timeout_seconds
        self._semaphore = Semaphore(max(1, max_concurrency))

    def _build_command(self) -> list[str]:
        cmd = [str(self.binary_path), "--json"]
        if self.kb_path:
            cmd.extend(["--kb", self.kb_path])
        return cmd

    def evaluate(self, payload: EngineSymptomInput) -> EngineDiagnosticResult:
        if not self.binary_path.is_file():
            return UnavailableEngineBridge().evaluate(payload)

        encoded = payload.model_dump_json().encode("utf-8")
        if len(encoded) > MAX_INPUT_BYTES:
            return EngineDiagnosticResult(
                status="error",
                message="Diagnostic request payload exceeds maximum allowed size.",
            )

        if not self._semaphore.acquire(timeout=self.timeout_seconds):
            return EngineDiagnosticResult(
                status="error",
                message="Diagnostic engine is currently busy. Please retry shortly.",
            )

        try:
            proc = subprocess.run(
                self._build_command(),
                input=encoded.decode("utf-8"),
                text=True,
                encoding="utf-8",
                capture_output=True,
                timeout=self.timeout_seconds,
                shell=False,
                check=False,
            )
            if proc.returncode != 0:
                return EngineDiagnosticResult(
                    status="error",
                    message="Diagnostic engine exited with a non-zero status.",
                )
            stdout_bytes = proc.stdout.encode("utf-8")
            if len(stdout_bytes) > MAX_OUTPUT_BYTES:
                return EngineDiagnosticResult(
                    status="error",
                    message="Diagnostic engine output exceeded maximum allowed size.",
                )
            data = json.loads(proc.stdout)
            return EngineDiagnosticResult.model_validate(data)
        except (subprocess.TimeoutExpired, json.JSONDecodeError, OSError, ValueError):
            return EngineDiagnosticResult(
                status="error",
                message="Failed to execute or parse output from diagnostic engine.",
            )
        finally:
            self._semaphore.release()
