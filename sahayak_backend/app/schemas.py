"""Request / response shapes for the chat API (validated by Pydantic)."""
from typing import Literal

from pydantic import BaseModel, Field, field_validator

MAX_HISTORY = 6


class HistoryItem(BaseModel):
    role: Literal["user", "model"]
    text: str = Field(min_length=1, max_length=1000)


class ChatRequest(BaseModel):
    message: str = Field(min_length=1, max_length=500)
    language: Literal["en", "hi"] = "en"
    history: list[HistoryItem] = Field(default_factory=list)

    @field_validator("message")
    @classmethod
    def strip_message(cls, value: str) -> str:
        value = value.strip()
        if not value:
            raise ValueError("message must not be empty")
        return value

    @field_validator("history")
    @classmethod
    def keep_recent(cls, value: list[HistoryItem]) -> list[HistoryItem]:
        # Keep only the most recent turns so requests stay small (quota friendly).
        return value[-MAX_HISTORY:]


class ChatResponse(BaseModel):
    reply: str
    language: Literal["en", "hi"]
    model: str


class ErrorBody(BaseModel):
    code: str
    message: str
