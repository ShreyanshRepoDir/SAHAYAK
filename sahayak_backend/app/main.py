"""SAHAYAK backend — FastAPI app.

Endpoints:
  GET  /health    -> is the server up, which model, is Gemini configured
  POST /api/chat  -> send a question, get a short Gemini answer
"""
import logging

from fastapi import FastAPI, Request
from fastapi.exceptions import RequestValidationError
from fastapi.responses import JSONResponse

from .config import get_settings
from .gemini_client import AIServiceError, GeminiClient
from .rate_limit import RateLimiter
from .schemas import ChatRequest, ChatResponse

logging.basicConfig(level=logging.INFO, format="%(asctime)s %(levelname)s %(name)s: %(message)s")

settings = get_settings()
app = FastAPI(title="SAHAYAK Backend", version="1.0.0")
gemini = GeminiClient(settings)
limiter = RateLimiter(settings.rate_limit_per_minute)


def error_response(status: int, code: str, message: str) -> JSONResponse:
    return JSONResponse(status_code=status, content={"error": {"code": code, "message": message}})


@app.exception_handler(RequestValidationError)
async def validation_handler(_: Request, exc: RequestValidationError) -> JSONResponse:
    first = exc.errors()[0] if exc.errors() else {}
    return error_response(422, "invalid_request", str(first.get("msg", "Invalid request")))


@app.exception_handler(AIServiceError)
async def ai_error_handler(_: Request, exc: AIServiceError) -> JSONResponse:
    return error_response(exc.status, exc.code, exc.message)


@app.get("/health")
async def health() -> dict:
    return {"status": "ok", "model": settings.gemini_model, "gemini_configured": settings.gemini_configured}


@app.post("/api/chat", response_model=ChatResponse)
async def chat(body: ChatRequest, request: Request):
    client_ip = request.client.host if request.client else "unknown"
    if not limiter.allow(client_ip):
        return error_response(429, "rate_limited", "Too many questions. Please wait a minute.")

    reply = await gemini.reply(body.message, body.language, body.history)
    return ChatResponse(reply=reply, language=body.language, model=settings.gemini_model)
