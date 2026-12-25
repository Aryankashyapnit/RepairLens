from pydantic import field_validator
from pydantic_settings import BaseSettings, SettingsConfigDict


class Settings(BaseSettings):
    """Environment-driven settings. Never commit real credentials or API keys."""

    model_config = SettingsConfigDict(
        env_file=".env",
        env_file_encoding="utf-8",
        extra="ignore",
    )

    app_name: str = "RepairLens API"
    app_version: str = "0.1.0"
    app_env: str = "development"
    debug: bool = False
    enforce_https: bool = False
    api_host: str = "127.0.0.1"
    api_port: int = 8000
    cors_origins: str = "http://localhost:3000,http://127.0.0.1:8000"

    # Security & limits
    rate_limit_requests: int = 60
    rate_limit_window_seconds: int = 60
    session_ttl_hours: int = 24
    max_upload_bytes: int = 5 * 1024 * 1024  # 5 MiB
    beta_access_code: str = ""  # Optional invite code for private beta sessions

    # Optional future integrations (intentionally blank in V1)
    supabase_url: str = ""
    supabase_service_key: str = ""
    diagnostic_engine_path: str = ""
    ai_provider: str = ""
    gemini_model: str = ""
    ai_api_key: str = ""

    @field_validator(
        "supabase_url",
        "supabase_service_key",
        "ai_provider",
        "gemini_model",
        "ai_api_key",
        "beta_access_code",
        "diagnostic_engine_path",
        mode="before",
    )
    @classmethod
    def _strip_secret_whitespace(cls, value: object) -> object:
        if isinstance(value, str):
            return value.strip().strip('"').strip("'").strip()
        return value

    @property
    def cors_origin_list(self) -> list[str]:
        return [o.strip() for o in self.cors_origins.split(",") if o.strip()]

    @property
    def supabase_configured(self) -> bool:
        return bool(self.supabase_url and self.supabase_service_key)

    @property
    def engine_configured(self) -> bool:
        return bool(self.diagnostic_engine_path)

    @property
    def ai_configured(self) -> bool:
        return bool(
            self.ai_provider.lower() == "gemini"
            and self.gemini_model
            and self.ai_api_key
        )


settings = Settings()
