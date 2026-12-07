"""Essential backend tests. Gemini is mocked, except the optional live test.

Run:  pytest -q              (mocked tests)
      pytest -q -m live      (real Gemini call; needs GEMINI_API_KEY in .env)
"""
import asyncio

import pytest
from fastapi.testclient import TestClient

from app import main
from app.gemini_client import AIServiceError

client = TestClient(main.app)


def test_health():
    r = client.get("/health")
    assert r.status_code == 200
    assert r.json()["status"] == "ok"


@pytest.mark.parametrize("body", [{"message": "   "}, {"message": "hi", "language": "kn"}, {}])
def test_validation_errors(body):
    r = client.post("/api/chat", json=body)
    assert r.status_code == 422
    assert r.json()["error"]["code"] == "invalid_request"


def test_chat_success(monkeypatch):
    seen = {}

    async def fake_reply(message, language, history):
        seen.update(message=message, language=language, history_len=len(history))
        return "Open WhatsApp and tap the camera sign.", "test-model"

    monkeypatch.setattr(main.gemini, "reply", fake_reply)
    history = [{"role": "user", "text": f"q{i}"} for i in range(10)]
    r = client.post("/api/chat", json={"message": " How to video call? ", "language": "en", "history": history})
    assert r.status_code == 200
    assert r.json()["reply"].startswith("Open WhatsApp")
    assert r.json()["model"] == "test-model"
    assert seen == {"message": "How to video call?", "language": "en", "history_len": 6}


@pytest.mark.parametrize(
    "error, status, code",
    [
        (AIServiceError("ai_timeout", 504, "slow"), 504, "ai_timeout"),
        (AIServiceError("quota_exceeded", 429, "quota"), 429, "quota_exceeded"),
        (AIServiceError("ai_not_configured", 503, "no key"), 503, "ai_not_configured"),
        (AIServiceError("ai_busy", 503, "overloaded"), 503, "ai_busy"),
    ],
)
def test_chat_errors(monkeypatch, error, status, code):
    async def failing_reply(*_):
        raise error

    monkeypatch.setattr(main.gemini, "reply", failing_reply)
    r = client.post("/api/chat", json={"message": "hello"})
    assert r.status_code == status
    assert r.json()["error"]["code"] == code


def test_timeout_is_mapped(monkeypatch):
    """The real client turns a slow Gemini call into ai_timeout."""
    from app.config import Settings
    from app.gemini_client import GeminiClient

    gc = GeminiClient(Settings(gemini_api_key="test", gemini_timeout_seconds=0.05))

    async def slow(**_):
        await asyncio.sleep(1)

    monkeypatch.setattr(gc._client.aio.models, "generate_content", slow)
    with pytest.raises(AIServiceError) as info:
        asyncio.run(gc.reply("hi", "en", []))
    assert info.value.code == "ai_timeout"


def test_fallback_model_used_when_primary_overloaded(monkeypatch):
    """503 from the main model -> one retry on the fallback model."""
    from app.config import Settings
    from app.gemini_client import GeminiClient

    gc = GeminiClient(Settings(gemini_api_key="test", gemini_model="main", gemini_fallback_model="backup"))
    calls = []

    async def fake_generate(model, *_):
        calls.append(model)
        if model == "main":
            raise AIServiceError("ai_busy", 503, "overloaded", retryable=True)
        return "ok"

    monkeypatch.setattr(gc, "_generate", fake_generate)
    assert asyncio.run(gc.reply("hi", "en", [])) == ("ok", "backup")
    assert calls == ["main", "backup"]


@pytest.mark.live
@pytest.mark.parametrize("language, question", [("en", "How do I make a video call?"), ("hi", "UPI से पैसे कैसे भेजें?")])
def test_live_gemini(language, question):
    if not main.settings.gemini_configured:
        pytest.skip("GEMINI_API_KEY not set")
    r = client.post("/api/chat", json={"message": question, "language": language})
    assert r.status_code == 200, r.text
    reply = r.json()["reply"]
    print(f"\n[{language}] {reply}")
    assert reply
    if language == "hi":
        assert any("ऀ" <= ch <= "ॿ" for ch in reply), "Hindi reply should be in Devanagari"
