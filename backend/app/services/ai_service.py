"""Provider-independent multimodal AI adapter with Gemini REST support.

Design guarantees:
- Configurable model via environment variable (no hard-coded retired model names)
- Hard request timeout, bounded retry limit, and per-process call budget
- Never bypasses deterministic safety gates
- Never invents fault records, source references, or accuracy percentages
- Clean, honest fallback when unconfigured or provider is unavailable
"""

from __future__ import annotations

import base64
import json
from abc import ABC, abstractmethod
from dataclasses import dataclass, field
from threading import Lock
from typing import Any

import httpx

from app.schemas.engine import EngineDiagnosticFinding
from app.services.safety_service import filter_approved_actions


@dataclass(frozen=True)
class AIExplanationRequest:
    device_model: str
    user_observations: list[str]
    findings: list[EngineDiagnosticFinding]
    image_description: str | None = None


@dataclass(frozen=True)
class AIExplanationResult:
    is_available: bool
    provider: str
    model: str
    plain_language_summary: str = ""
    missing_information: list[str] = field(default_factory=list)
    safe_next_steps: list[str] = field(default_factory=list)
    message: str | None = None


class AIAdapter(ABC):
    @abstractmethod
    def is_configured(self) -> bool: ...

    @abstractmethod
    def explain_findings(self, req: AIExplanationRequest) -> AIExplanationResult: ...


class UnavailableAIAdapter(AIAdapter):
    """Honest fallback used whenever AI credentials or budget are unavailable."""

    def is_configured(self) -> bool:
        return False

    def explain_findings(self, req: AIExplanationRequest) -> AIExplanationResult:
        return AIExplanationResult(
            is_available=False,
            provider="none",
            model="",
            message=(
                "Optional AI explanation service is not configured. "
                "Showing verified rule-based diagnostic information only."
            ),
        )


class GeminiAIAdapter(AIAdapter):
    """Official Gemini GenerateContent REST adapter using httpx."""

    def __init__(
        self,
        *,
        api_key: str,
        model: str,
        timeout_seconds: float = 10.0,
        max_retries: int = 1,
        max_calls_per_process: int = 500,
    ) -> None:
        self._api_key = api_key
        self._model = model
        self._timeout = timeout_seconds
        self._max_retries = max_retries
        self._max_calls = max_calls_per_process
        self._call_count = 0
        self._lock = Lock()

    def is_configured(self) -> bool:
        return bool(self._api_key and self._model)

    def _consume_budget(self) -> bool:
        with self._lock:
            if self._call_count >= self._max_calls:
                return False
            self._call_count += 1
            return True

    def _build_prompt(self, req: AIExplanationRequest) -> str:
        payload = {
            "device_model": req.device_model,
            "user_observations": req.user_observations,
            "rule_engine_findings": [f.model_dump() for f in req.findings],
            "image_note": req.image_description or "",
        }
        return (
            "You are RepairLens, a safety-first smartphone diagnostic assistant.\n"
            "Explain ONLY the provided rule-engine findings in calm, plain language.\n"
            "STRICT RULES:\n"
            "1. Do NOT invent new faults, sources, repair costs, or accuracy percentages.\n"
            "2. Do NOT suggest opening sealed devices, removing batteries, heat guns, or soldering.\n"
            "3. Respond ONLY with valid JSON matching keys: "
            '{"plain_language_summary": string, "missing_information": [string], "safe_next_steps": [string]}.\n'
            f"INPUT:\n{json.dumps(payload, ensure_ascii=False)}"
        )

    def explain_findings(self, req: AIExplanationRequest) -> AIExplanationResult:
        if not self.is_configured():
            return UnavailableAIAdapter().explain_findings(req)
        if not self._consume_budget():
            return AIExplanationResult(
                is_available=False,
                provider="gemini",
                model=self._model,
                message="AI usage budget reached for this process; using rule-based summary.",
            )

        url = f"https://generativelanguage.googleapis.com/v1beta/models/{self._model}:generateContent"
        body: dict[str, Any] = {
            "contents": [{"parts": [{"text": self._build_prompt(req)}]}],
            "generationConfig": {
                "responseMimeType": "application/json",
                "temperature": 0.2,
            },
        }
        headers = {"x-goog-api-key": self._api_key, "Content-Type": "application/json"}

        for _ in range(self._max_retries + 1):
            try:
                with httpx.Client(timeout=self._timeout) as client:
                    res = client.post(url, headers=headers, json=body)
                if res.status_code != 200:
                    continue
                data = res.json()
                text = (
                    data.get("candidates", [{}])[0]
                    .get("content", {})
                    .get("parts", [{}])[0]
                    .get("text", "")
                )
                parsed = json.loads(text)
                raw_steps = parsed.get("safe_next_steps") or []
                return AIExplanationResult(
                    is_available=True,
                    provider="gemini",
                    model=self._model,
                    plain_language_summary=str(parsed.get("plain_language_summary", "")).strip(),
                    missing_information=[
                        str(x) for x in (parsed.get("missing_information") or []) if str(x).strip()
                    ],
                    safe_next_steps=filter_approved_actions(
                        [str(x) for x in raw_steps if str(x).strip()]
                    ),
                )
            except (httpx.HTTPError, json.JSONDecodeError, KeyError, IndexError, TypeError):
                continue

        return AIExplanationResult(
            is_available=False,
            provider="gemini",
            model=self._model,
            message="Gemini provider temporarily unavailable; using rule-based summary.",
        )


class AIService:
    """Backward-compatible facade wrapping the configured AIAdapter."""

    def __init__(self, provider: str = "", api_key: str = "", model: str = "") -> None:
        self.provider = provider
        self._api_key = api_key
        self._model = model
        if provider.lower() == "gemini" and api_key and model:
            self._adapter: AIAdapter = GeminiAIAdapter(api_key=api_key, model=model)
        else:
            self._adapter = UnavailableAIAdapter()

    def is_configured(self) -> bool:
        return self._adapter.is_configured()

    def explain_findings(self, req: AIExplanationRequest) -> AIExplanationResult:
        return self._adapter.explain_findings(req)

    def extract_visual_cues(
        self, *, image_bytes: bytes, mime_type: str
    ) -> dict[str, Any]:
        """Extract strictly observable exterior cues via Gemini multimodal vision."""
        if not self.is_configured():
            return {
                "is_available": False,
                "observations": [],
                "message": "Multimodal AI vision is not configured.",
            }
        b64 = base64.b64encode(image_bytes).decode("ascii")
        url = (
            f"https://generativelanguage.googleapis.com/v1beta/models/"
            f"{self._model}:generateContent"
        )
        prompt = (
            "Describe ONLY visible exterior smartphone conditions in this image. "
            "Do NOT diagnose hidden internal faults, invent percentages, or suggest opening the phone. "
            "Set safety_concern to true ONLY for severe hazards (bulging/swollen battery or lifted back/screen, "
            "smoke, burn/char marks, exposed internal components/battery, or heavy liquid immersion), "
            "and false for ordinary cosmetic wear or minor hairline screen cracks. "
            'Respond ONLY with JSON: {"observations": [string], "safety_concern": boolean}.'
        )
        body = {
            "contents": [
                {
                    "parts": [
                        {"text": prompt},
                        {"inline_data": {"mime_type": mime_type, "data": b64}},
                    ]
                }
            ],
            "generationConfig": {"responseMimeType": "application/json", "temperature": 0.1},
        }
        headers = {"x-goog-api-key": self._api_key, "Content-Type": "application/json"}
        try:
            with httpx.Client(timeout=12.0) as client:
                res = client.post(url, headers=headers, json=body)
            if res.status_code != 200:
                return {
                    "is_available": False,
                    "observations": [],
                    "message": f"Vision provider returned HTTP {res.status_code}.",
                }
            data = res.json()
            text = (
                data.get("candidates", [{}])[0]
                .get("content", {})
                .get("parts", [{}])[0]
                .get("text", "")
            )
            parsed = json.loads(text)
            return {
                "is_available": True,
                "observations": [str(x) for x in (parsed.get("observations") or [])],
                "safety_concern": bool(parsed.get("safety_concern", False)),
            }
        except (httpx.HTTPError, json.JSONDecodeError, KeyError, IndexError, TypeError):
            return {
                "is_available": False,
                "observations": [],
                "message": "Vision provider unavailable; photo kept locally without analysis.",
            }
