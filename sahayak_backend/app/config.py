"""Backend configuration, read from environment variables / the .env file.

The Gemini API key lives ONLY here (on the server). It is never sent to,
or stored in, the Flutter app.
"""
from functools import lru_cache

from pydantic_settings import BaseSettings, SettingsConfigDict


class Settings(BaseSettings):
    model_config = SettingsConfigDict(env_file=".env", env_file_encoding="utf-8", extra="ignore")

    gemini_api_key: str = ""
    # Stable, fast, low-cost model (checked against Google's model list on 2026-12-07).
    # Change it in .env without touching code if Google retires it.
    gemini_model: str = "gemini-3.5-flash-lite"
    # Tried once if the main model is overloaded or out of quota. Empty = no fallback.
    gemini_fallback_model: str = "gemini-3.5-flash-lite"
    gemini_timeout_seconds: float = 20.0
    max_output_tokens: int = 400
    rate_limit_per_minute: int = 10

    @property
    def gemini_configured(self) -> bool:
        return bool(self.gemini_api_key.strip())


@lru_cache
def get_settings() -> Settings:
    return Settings()
