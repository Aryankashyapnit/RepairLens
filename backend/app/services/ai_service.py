"""Boundary adapter for optional AI-assisted explanation and triage.

Gemini / LLM integration is intentionally NOT enabled in V1 backend foundation.
Credentials must be supplied via environment variables when approved.
"""


class AIService:
    """Placeholder interface for future AI integration."""

    def __init__(self, provider: str = "", api_key: str = "") -> None:
        self.provider = provider
        self._api_key = api_key

    def is_configured(self) -> bool:
        return bool(self.provider and self._api_key)
