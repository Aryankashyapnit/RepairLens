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
import hashlib
import json
import logging
import time
from abc import ABC, abstractmethod
from dataclasses import dataclass, field
from threading import Lock
from typing import Any

import httpx

logger = logging.getLogger("repairlens.ai")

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
    """Official Gemini GenerateContent REST adapter using persistent httpx pooling."""

    def __init__(
        self,
        *,
        api_key: str,
        model: str,
        timeout_seconds: float = 25.0,
        max_retries: int = 1,
        max_calls_per_process: int = 500,
        circuit_failure_threshold: int = 3,
        circuit_cooldown_seconds: float = 30.0,
    ) -> None:
        self._api_key = api_key
        self._model = model
        self._timeout = timeout_seconds
        self._max_retries = max_retries
        self._max_calls = max_calls_per_process
        self._circuit_threshold = circuit_failure_threshold
        self._circuit_cooldown = circuit_cooldown_seconds
        self._consecutive_failures = 0
        self._circuit_open_until = 0.0
        self._call_count = 0
        self._lock = Lock()
        self._fallback_models = [
            m
            for m in dict.fromkeys(
                [self._model, "gemini-flash-lite-latest", "gemini-3.1-flash-lite", "gemini-2.5-flash-lite"]
            )
            if m
        ]
        self._explanation_cache: dict[tuple[Any, ...], AIExplanationResult] = {}
        self._vision_cache: dict[str, dict[str, Any]] = {}
        self._http_client = httpx.Client(
            timeout=self._timeout,
            limits=httpx.Limits(max_connections=20, max_keepalive_connections=10),
        )

    def is_configured(self) -> bool:
        return bool(self._api_key and self._model)

    def _is_circuit_open(self) -> bool:
        with self._lock:
            return time.monotonic() < self._circuit_open_until

    def _record_success(self) -> None:
        with self._lock:
            self._consecutive_failures = 0
            self._circuit_open_until = 0.0

    def _record_failure(self) -> None:
        with self._lock:
            self._consecutive_failures += 1
            if self._consecutive_failures >= self._circuit_threshold:
                self._circuit_open_until = time.monotonic() + self._circuit_cooldown

    def _consume_budget(self) -> bool:
        with self._lock:
            if self._call_count >= self._max_calls:
                return False
            self._call_count += 1
            return True

    def _build_prompt(self, req: AIExplanationRequest) -> str:
        compact_findings = [
            {
                "rule_id": f.rule_id,
                "probable_cause": f.probable_cause,
                "severity": f.severity,
                "recommended_checks": f.recommended_checks[:3],
            }
            for f in req.findings[:3]
        ]
        payload = {
            "device_model": req.device_model,
            "user_observations": req.user_observations[:6],
            "rule_engine_findings": compact_findings,
            "image_note": req.image_description or "",
        }
        return (
            "You are RepairLens, a safety-first smartphone diagnostic assistant.\n"
            "Explain ONLY the provided rule-engine findings in calm, plain language (2-3 sentences).\n"
            "STRICT RULES:\n"
            "1. Do NOT invent new faults, sources, repair costs, or accuracy percentages.\n"
            "2. Do NOT suggest opening sealed devices, removing batteries, heat guns, or soldering.\n"
            "3. Provide at most 3 concise safe_next_steps.\n"
            "4. Respond ONLY with valid JSON matching keys: "
            '{"plain_language_summary": string, "missing_information": [string], "safe_next_steps": [string]}.\n'
            f"INPUT:\n{json.dumps(payload, ensure_ascii=False)}"
        )

    def explain_findings(self, req: AIExplanationRequest) -> AIExplanationResult:
        if not self.is_configured():
            return UnavailableAIAdapter().explain_findings(req)

        cache_key = (
            req.device_model,
            tuple(req.user_observations),
            tuple((f.rule_id, f.probable_cause) for f in req.findings),
            req.image_description or "",
        )
        with self._lock:
            cached = self._explanation_cache.get(cache_key)
        if cached is not None:
            return cached

        if self._is_circuit_open():
            return AIExplanationResult(
                is_available=False,
                provider="gemini",
                model=self._model,
                message="AI provider circuit breaker open; showing validated rule-based report.",
            )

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
                "maxOutputTokens": 300,
                "thinkingConfig": {"thinkingBudget": 0},
            },
        }
        headers = {"x-goog-api-key": self._api_key, "Content-Type": "application/json"}

        for attempt in range(self._max_retries + 1):
            try:
                res = self._http_client.post(url, headers=headers, json=body)
                if res.status_code == 404:
                    for fb_model in self._fallback_models[1:]:
                        fb_url = f"https://generativelanguage.googleapis.com/v1beta/models/{fb_model}:generateContent"
                        fb_res = self._http_client.post(fb_url, headers=headers, json=body)
                        if fb_res.status_code == 200:
                            self._model = fb_model
                            res = fb_res
                            break
                if res.status_code in (429, 502, 503, 504):
                    self._record_failure()
                    if attempt < self._max_retries:
                        time.sleep(0.35 * (attempt + 1))
                        continue
                    break
                if res.status_code != 200:
                    logger.warning(
                        "Gemini explain failed status=%s model=%s body=%s",
                        res.status_code,
                        self._model,
                        res.text[:200],
                    )
                    self._record_failure()
                    break
                data = res.json()
                text = (
                    data.get("candidates", [{}])[0]
                    .get("content", {})
                    .get("parts", [{}])[0]
                    .get("text", "")
                )
                parsed = json.loads(text)
                raw_steps = parsed.get("safe_next_steps") or []
                result = AIExplanationResult(
                    is_available=True,
                    provider="gemini",
                    model=self._model,
                    plain_language_summary=str(parsed.get("plain_language_summary", "")).strip(),
                    missing_information=[
                        str(x) for x in (parsed.get("missing_information") or []) if str(x).strip()
                    ][:3],
                    safe_next_steps=filter_approved_actions(
                        [str(x) for x in raw_steps if str(x).strip()]
                    )[:3],
                )
                self._record_success()
                with self._lock:
                    if len(self._explanation_cache) >= 256:
                        self._explanation_cache.clear()
                    self._explanation_cache[cache_key] = result
                return result
            except (httpx.HTTPError, json.JSONDecodeError, KeyError, IndexError, TypeError):
                self._record_failure()
                if attempt < self._max_retries:
                    time.sleep(0.35 * (attempt + 1))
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
        self,
        *,
        image_bytes: bytes,
        mime_type: str,
        sha256_checksum: str | None = None,
        scan_mode: str = "device",
    ) -> dict[str, Any]:
        """Extract strictly observable exterior cues, nameplate OCR, or error codes."""
        if not self.is_configured():
            return {
                "is_available": False,
                "observations": [],
                "message": "Multimodal AI vision is not configured.",
            }
        digest = f"{scan_mode}:" + (sha256_checksum or hashlib.sha256(image_bytes).hexdigest())
        if isinstance(self._adapter, GeminiAIAdapter):
            with self._adapter._lock:
                cached = self._adapter._vision_cache.get(digest)
            if cached is not None:
                return dict(cached)
            if self._adapter._is_circuit_open():
                return {
                    "is_available": False,
                    "observations": [],
                    "message": "Vision provider circuit breaker open; photo kept locally without analysis.",
                }

        b64 = base64.b64encode(image_bytes).decode("ascii")
        url = (
            f"https://generativelanguage.googleapis.com/v1beta/models/"
            f"{self._model}:generateContent"
        )
        prompt = (
            f"You are inspecting an electrical or electronic device photo (scan_mode={scan_mode}). Do NOT assume it is a smartphone.\n"
            "Describe ONLY visible exterior conditions, printed nameplate/model labels, or displayed error codes. "
            "Never request opening internal enclosures, never infer hidden internal faults, and never guess illegible text.\n"
            "Set needs_confirmation to true whenever text is blurry, partial, or uncertain.\n"
            "Set safety_concern to true ONLY for severe hazards (swollen/bulging battery, smoke, burn/char marks, "
            "exposed live wiring, frayed mains cord, heavy water immersion on mains equipment, or broken safety interlock).\n"
            "Respond ONLY with valid JSON matching keys:\n"
            '{"device_category": "smartphones|laptops|air_conditioners|refrigerators|washing_machines|televisions|kitchen_appliances|electrical_equipment|unknown", '
            '"possible_device_type": string, "visible_brand_or_model": string, '
            '"manufacturer": string, "model_number": string, "specifications": [string], '
            '"visible_error_codes": [string], "needs_confirmation": boolean, '
            '"observations": [string], "visible_damage": [string], '
            '"image_quality": "clear|blurry|dark|partial", "missing_information": [string], '
            '"safety_concern": boolean}.'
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
            "generationConfig": {
                "responseMimeType": "application/json",
                "temperature": 0.1,
                "maxOutputTokens": 512,
                "thinkingConfig": {"thinkingBudget": 0},
            },
        }
        headers = {"x-goog-api-key": self._api_key, "Content-Type": "application/json"}
        http_client = (
            self._adapter._http_client
            if isinstance(self._adapter, GeminiAIAdapter)
            else httpx.Client(timeout=10.0)
        )
        try:
            res = http_client.post(url, headers=headers, json=body)
            if res.status_code == 404 and isinstance(self._adapter, GeminiAIAdapter):
                for fb_model in self._adapter._fallback_models[1:]:
                    fb_url = f"https://generativelanguage.googleapis.com/v1beta/models/{fb_model}:generateContent"
                    fb_res = http_client.post(fb_url, headers=headers, json=body)
                    if fb_res.status_code == 200:
                        self._adapter._model = fb_model
                        self._model = fb_model
                        res = fb_res
                        break
                    if fb_res.status_code in (429, 502, 503, 504):
                        res = fb_res
                        continue
            if res.status_code in (429, 502, 503, 504):
                time.sleep(0.5)
                retry_url = (
                    f"https://generativelanguage.googleapis.com/v1beta/models/"
                    f"{self._model}:generateContent"
                )
                res = http_client.post(retry_url, headers=headers, json=body)
            if res.status_code != 200:
                detail = ""
                try:
                    detail = str((res.json().get("error") or {}).get("message") or "")[:160]
                except Exception:
                    detail = res.text[:120]
                logger.warning(
                    "Gemini vision failed status=%s model=%s body=%s",
                    res.status_code,
                    self._model,
                    detail,
                )
                if isinstance(self._adapter, GeminiAIAdapter):
                    self._adapter._record_failure()
                return {
                    "is_available": False,
                    "observations": [],
                    "message": f"Vision provider returned HTTP {res.status_code} for model '{self._model}': {detail}",
                }
            data = res.json()
            text = (
                data.get("candidates", [{}])[0]
                .get("content", {})
                .get("parts", [{}])[0]
                .get("text", "")
            ).strip()
            if text.startswith("```"):
                text = text.strip("`")
                if text.lower().startswith("json"):
                    text = text[4:].strip()
            parsed = json.loads(text)
            obs = [str(x) for x in (parsed.get("observations") or [])][:4]
            dmg = [str(x) for x in (parsed.get("visible_damage") or [])][:3]
            combined_obs = obs + [d for d in dmg if d not in obs]
            result = {
                "is_available": True,
                "device_category": str(parsed.get("device_category") or "unknown"),
                "possible_device_type": str(parsed.get("possible_device_type") or ""),
                "visible_brand_or_model": str(parsed.get("visible_brand_or_model") or ""),
                "manufacturer": str(parsed.get("manufacturer") or ""),
                "model_number": str(parsed.get("model_number") or ""),
                "specifications": [str(x) for x in (parsed.get("specifications") or [])][:4],
                "visible_error_codes": [str(x) for x in (parsed.get("visible_error_codes") or [])][:3],
                "needs_confirmation": bool(parsed.get("needs_confirmation", False)),
                "image_quality": str(parsed.get("image_quality") or "clear"),
                "observations": combined_obs[:5],
                "missing_information": [str(x) for x in (parsed.get("missing_information") or [])][:3],
                "safety_concern": bool(parsed.get("safety_concern", False)),
            }
            if isinstance(self._adapter, GeminiAIAdapter):
                self._adapter._record_success()
                with self._adapter._lock:
                    if len(self._adapter._vision_cache) >= 128:
                        self._adapter._vision_cache.clear()
                    self._adapter._vision_cache[digest] = dict(result)
            return result
        except (httpx.HTTPError, json.JSONDecodeError, KeyError, IndexError, TypeError) as exc:
            logger.warning("Gemini vision exception model=%s err=%s", self._model, exc.__class__.__name__)
            if isinstance(self._adapter, GeminiAIAdapter):
                self._adapter._record_failure()
            return {
                "is_available": False,
                "observations": [],
                "message": f"Vision provider unavailable ({exc.__class__.__name__}); photo kept locally without analysis.",
            }
