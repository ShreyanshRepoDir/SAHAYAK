"""Thin wrapper around the official Google Gen AI SDK (`google-genai`).

All Gemini-specific code is in this one file, so the rest of the backend
does not care which SDK call is used.
"""
import asyncio
import logging

from google import genai
from google.genai import errors, types

from .config import Settings
from .prompts import system_instruction
from .schemas import HistoryItem

log = logging.getLogger("sahayak.gemini")


class AIServiceError(Exception):
    """Raised with a stable error code the app understands."""

    def __init__(self, code: str, status: int, message: str, retryable: bool = False):
        super().__init__(message)
        self.retryable = retryable  # worth trying the fallback model
        self.code = code
        self.status = status
        self.message = message


class GeminiClient:
    def __init__(self, settings: Settings):
        self.settings = settings
        self._client = genai.Client(api_key=settings.gemini_api_key) if settings.gemini_configured else None

    def _build_contents(self, message: str, history: list[HistoryItem]) -> list[types.Content]:
        """Conversation = recent history turns + the new user message."""
        contents = [
            types.Content(role=item.role, parts=[types.Part.from_text(text=item.text)]) for item in history
        ]
        contents.append(types.Content(role="user", parts=[types.Part.from_text(text=message)]))
        return contents

    async def reply(self, message: str, language: str, history: list[HistoryItem]) -> tuple[str, str]:
        """Returns (reply text, model that answered).

        If the main model is overloaded (5xx) or out of quota (429), we try the
        fallback model once. Each model has its own capacity and free-tier quota.
        """
        if self._client is None:
            raise AIServiceError("ai_not_configured", 503, "GEMINI_API_KEY is not set on the server.")

        primary = self.settings.gemini_model
        fallback = self.settings.gemini_fallback_model.strip()
        try:
            return await self._generate(primary, message, language, history), primary
        except AIServiceError as exc:
            if not (exc.retryable and fallback and fallback != primary):
                raise
            log.warning("Model %s unavailable (%s); trying fallback %s", primary, exc.code, fallback)
            return await self._generate(fallback, message, language, history), fallback

    async def _generate(self, model: str, message: str, language: str, history: list[HistoryItem]) -> str:
        config = types.GenerateContentConfig(
            system_instruction=system_instruction(language),
            max_output_tokens=self.settings.max_output_tokens,
        )
        try:
            response = await asyncio.wait_for(
                self._client.aio.models.generate_content(
                    model=model,
                    contents=self._build_contents(message, history),
                    config=config,
                ),
                timeout=self.settings.gemini_timeout_seconds,
            )
        except asyncio.TimeoutError as exc:
            raise AIServiceError("ai_timeout", 504, "Gemini took too long to answer.") from exc
        except errors.ClientError as exc:  # 4xx from Google
            log.warning("Gemini client error %s on %s: %s", exc.code, model, exc)
            if exc.code == 429:
                raise AIServiceError("quota_exceeded", 429, "Gemini quota or rate limit reached.", retryable=True) from exc
            raise AIServiceError("ai_error", 502, "Gemini rejected the request.") from exc
        except errors.APIError as exc:  # 5xx, e.g. 503 "model overloaded"
            log.warning("Gemini API error %s on %s: %s", getattr(exc, "code", "?"), model, exc)
            if getattr(exc, "code", 0) == 503:
                raise AIServiceError("ai_busy", 503, "Gemini is overloaded right now.", retryable=True) from exc
            raise AIServiceError("ai_error", 502, "Gemini service error.", retryable=True) from exc
        except Exception as exc:  # network failure, DNS, etc.
            log.exception("Unexpected error calling Gemini")
            raise AIServiceError("ai_error", 502, "Could not reach Gemini.") from exc

        text = (response.text or "").strip()
        if not text:
            # Empty text usually means the answer was blocked by a safety filter.
            raise AIServiceError("ai_error", 502, "Gemini returned an empty answer.")
        return text
