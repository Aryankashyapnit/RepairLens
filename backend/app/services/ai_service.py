"""Boundary adapter for optional AI-assisted explanation and triage.

Not yet implemented. Credentials must be supplied via environment variables.
"""


class AIService:
    """Placeholder interface for future AI integration."""

    def __init__(self, provider: str = "", api_key: str = "") -> None:
        self.provider = provider
        self._api_key = api_key

    def is_configured(self) -> bool:
        return bool(self.provider and self._api_key)
