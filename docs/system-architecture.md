# SAHAYAK — System Architecture

**Version:** 1.0 · **Date:** 2026-12-07
Principle: **keep it simple** — one Flutter app, one FastAPI service, one external AI API. No microservices, no server database.

---

## 1. High-level architecture

```
┌──────────────────────────── Android phone ─────────────────────────────┐
│  Flutter app (SAHAYAK)                                                  │
│                                                                         │
│  ┌──────────┐  ┌───────────┐  ┌─────────────┐  ┌─────────────────────┐ │
│  │ Voice in │  │ Chat UI   │  │ Tutorials   │  │ Demo modules        │ │
│  │ (STT)    │→ │ + TTS out │  │ (JSON asset)│  │ Scam·Privacy·       │ │
│  └──────────┘  └─────┬─────┘  └─────────────┘  │ Reminders·SOS       │ │
│                      │                          │ (JSON asset, local) │ │
│   shared_preferences │ (language, text size…)   └─────────────────────┘ │
└──────────────────────┼──────────────────────────────────────────────────┘
                       │ HTTP POST /api/chat  (JSON)   ← only network call
                       ▼
┌──────────────── Laptop / cloud host ─────────────┐
│  FastAPI backend (Python 3.13)                   │
│  • validates request  • builds system prompt     │
│  • (optional) masks OTP/phone  • rate limit      │
│  • calls Gemini with timeout  • maps errors      │
│  GEMINI_API_KEY, GEMINI_MODEL in .env            │
└──────────────────────┬───────────────────────────┘
                       │ HTTPS (google-genai SDK)
                       ▼
             ┌─────────────────────┐
             │ Google Gemini API   │
             └─────────────────────┘
```

Only the AI assistant uses the network. Tutorials and demo modules are fully on-device.

## 2. Frontend architecture (Flutter)

**Pattern:** simple layered structure, `provider` + `ChangeNotifier` for state (easy to explain at review).

```
sahayak_app/lib/
├── main.dart                 # app entry, providers, theme
├── app/
│   ├── theme.dart            # colours, text sizes, button styles
│   ├── routes.dart           # named routes
│   └── strings.dart          # EN/HI UI strings (simple Map, no codegen)
├── state/
│   ├── settings_provider.dart  # language, text scale, speech rate, server URL
│   └── chat_provider.dart      # messages, status (idle/listening/thinking/speaking/error)
├── services/
│   ├── api_service.dart      # HTTP calls to FastAPI, timeout, error mapping
│   ├── speech_service.dart   # speech_to_text wrapper (en_IN / hi_IN)
│   ├── tts_service.dart      # flutter_tts wrapper (en-IN / hi-IN)
│   └── content_service.dart  # loads tutorials + demo JSON from assets
├── models/                   # ChatMessage, Tutorial, TutorialStep, ScamSample, Reminder, Contact
├── screens/                  # one folder per module (splash, onboarding, home, chat, tutorials,
│                             #   scam, privacy, reminders, sos, settings)
└── widgets/                  # BigButton, ModuleTile, DemoBanner, ChatBubble, MicButton, ErrorCard
assets/data/ tutorials.json   (demo samples live in lib/data/demo_data.dart)
```

**Dependencies (minimal):**

| Package | Purpose |
|---|---|
| `provider` | State management |
| `http` | Calls to FastAPI |
| `speech_to_text` | Android speech recognition |
| `flutter_tts` | Text-to-speech |
| `shared_preferences` | Store settings |
| `permission_handler` | Microphone permission flow (may be dropped if `speech_to_text` handles it adequately) |

**Localization decision:** a hand-written `strings.dart` map (`S.of(context).t('home_title')`) instead of Flutter `intl`/ARB codegen — fewer moving parts for two languages. Devanagari renders with the default Android fonts (Noto Sans Devanagari).

## 3. Backend architecture (FastAPI)

```
sahayak_backend/
├── app/
│   ├── main.py          # FastAPI app, CORS, routes
│   ├── config.py        # reads .env (pydantic-settings)
│   ├── schemas.py       # Pydantic request/response models
│   ├── gemini_client.py # google-genai wrapper: prompt, timeout, error mapping
│   ├── prompts.py       # system instructions (EN/HI)
│   ├── masking.py       # optional OTP/phone masking (FR-18, pending decision)
│   └── rate_limit.py    # tiny in-memory per-IP limiter
├── tests/test_api.py    # a few essential tests (Gemini mocked + 1 live smoke test)
├── requirements.txt     # fastapi, uvicorn, google-genai, pydantic-settings, python-dotenv, pytest, httpx
├── .env.example
└── README.md
```

Stateless: no database. Conversation context arrives with each request.

## 4. API specification

### `GET /health`
`200 {"status":"ok","model":"gemini-3.5-flash-lite","gemini_configured":true}`

### `POST /api/chat`
**Request**
```json
{
  "message": "WhatsApp par video call kaise karte hain?",
  "language": "hi",
  "history": [
    {"role": "user",  "text": "Namaste"},
    {"role": "model", "text": "नमस्ते! मैं आपकी कैसे मदद करूँ?"}
  ]
}
```
| Field | Rules |
|---|---|
| `message` | required, 1–500 chars, trimmed |
| `language` | `"en"` or `"hi"` |
| `history` | optional, max 6 items, each text ≤ 1000 chars; extra items dropped (oldest first) |

**Success `200`**
```json
{ "reply": "WhatsApp खोलें। जिस व्यक्ति से बात करनी है उसका नाम दबाएँ। ऊपर कैमरे वाला निशान दबाएँ।",
  "language": "hi", "model": "gemini-3.5-flash-lite" }
```

**Errors** — always `{"error": {"code": "...", "message": "..."}}`

| HTTP | `code` | When |
|---|---|---|
| 422 | `invalid_request` | Validation failed (FastAPI default, reshaped) |
| 429 | `rate_limited` | App exceeded local limit (10 req/min/IP) |
| 429 | `quota_exceeded` | Gemini returned 429 RESOURCE_EXHAUSTED |
| 502 | `ai_error` | Gemini returned an error or empty reply / safety block |
| 503 | `ai_not_configured` | `GEMINI_API_KEY` missing |
| 504 | `ai_timeout` | Gemini call > 20 s |

The app maps `code` → friendly EN/HI message (PRD §12). Raw error details are logged on the server only.

## 5. AI integration workflow

```
App                        FastAPI                         Gemini
 │ POST /api/chat            │                               │
 │──────────────────────────▶│ validate + rate-limit         │
 │                           │ (optional) mask OTP/phone     │
 │                           │ build system instruction (lang)│
 │                           │ build turns: history + message │
 │                           │── SDK call (timeout 20 s) ───▶│
 │                           │◀──────── reply text ──────────│
 │                           │ trim, check non-empty          │
 │◀── 200 {reply} ───────────│                               │
 │ show bubble + speak       │                               │
```

### Gemini decisions (verified against Google docs on 2026-12-07)
| Topic | Decision |
|---|---|
| SDK | Official `google-genai` (`pip install -U google-genai`), `from google import genai`, `client = genai.Client(api_key=settings.gemini_api_key)`. |
| API style | `client.aio.models.generate_content(model, contents, config=GenerateContentConfig(system_instruction, max_output_tokens))` from `google-genai` 3.7.0. Chosen over the newer Interactions API because it is typed and easy to explain; the call is isolated in `gemini_client.py`. Backend is stateless; the app resends up to 6 history turns. |
| Model | **`gemini-3.5-flash-lite`** (Stable; Google: "fastest, most cost-effective 3.5 model"). Set via `GEMINI_MODEL` in `.env`. Fallback candidate: `gemini-3.1-flash-lite` (Stable). Avoid preview models and the deprecated `gemini-2.5-*`. |
| Temperature | Not set — Google states Gemini 3.6+/4 models ignore it; brevity is controlled by the prompt + `max_output_tokens: 400`. |
| Authentication | API key from Google AI Studio, stored in backend `.env` as `GEMINI_API_KEY`. Never in Flutter, never in Git (`.gitignore` covers `.env`). |
| Timeout | `asyncio.wait_for(…, 20)` around the call (SDK call run in a thread if no async variant). |
| Quota | Free-tier limits are per Google Cloud project and reset at midnight Pacific. Local rate limit (10/min/IP) + max 500-char input + 400 output tokens + max 6 history turns keep usage low. 429 from Gemini → `quota_exceeded`; 503 overload → `ai_busy`. On 429/5xx the backend retries once with `GEMINI_FALLBACK_MODEL`; the response's `model` field says which model answered. Live limits: AI Studio → Rate limits page. |

### System instruction (summary)
> You are SAHAYAK, a patient helper for elderly people in India who are new to smartphones.
> Reply **only in {English | Hindi (Devanagari script)}**. Use **at most 3 short sentences**, simple everyday words, no technical jargon, no markdown, no emojis, no lists.
> If the user asks how to do a phone task, give the main idea briefly and suggest the **"Learn Phone"** section for step-by-step help. Do not invent exact menu names you are unsure of.
> Never ask for or repeat OTPs, PINs, passwords or bank details. If a message sounds like a scam (KYC, prize, digital arrest, urgent payment), warn the user and mention helpline 1930.
> For medical or legal emergencies, tell the user to contact family or call 112.

### Language handling
- `language` field drives the system instruction; the app also sets STT locale (`en_IN`/`hi_IN`) and TTS language (`en-IN`/`hi-IN`).
- If a Hindi-mode user speaks Hinglish (Roman script), Gemini still replies in Devanagari Hindi (TTS reads Devanagari correctly).

### Conversation context
- App keeps messages in memory; sends last 6 turns (3 exchanges) with each request.
- "New chat" button clears it. Nothing is stored on the server.

## 6. Voice input and output workflow

```
[Tap mic] → permission check → speech_to_text.listen(localeId: en_IN|hi_IN, listenFor: 30s, pauseFor: 3s)
   → partial results shown live in the input bar
   → final result → if empty: "I didn't hear anything" ; else send to /api/chat
   → reply received → add bubble → flutter_tts.speak(reply) (lang en-IN|hi-IN, rate from settings)
   → [Stop] button calls tts.stop(); [Replay] on any bubble speaks it again
```
- TTS is stopped when the user starts listening again or leaves the screen.
- If `hi-IN` TTS voice is unavailable, show a one-time tip to install Hindi voice data (Google TTS settings).

## 7. Module dependencies

| Module | Depends on |
|---|---|
| Onboarding / Language | SettingsProvider |
| Home | Settings, routes |
| AI Chat | ChatProvider → ApiService → FastAPI → Gemini; SpeechService; TtsService |
| Tutorials | ContentService (tutorials.json); TtsService (Listen) |
| Scam / Privacy / Reminders / SOS demos | ContentService (demo JSON); DemoBanner widget |
| Settings | SettingsProvider, ApiService (/health "Test connection") |

Demo modules have **no** dependency on the backend — the app still demos fully if the backend is down.

## 8. Database design
No server database. On-device: `shared_preferences` keys:

| Key | Type | Default |
|---|---|---|
| `language` | `"en"`/`"hi"` | unset → language screen |
| `onboarding_done` | bool | false |
| `text_scale` | double (1.0 / 1.2 / 1.4) | 1.2 |
| `speech_rate` | double (0.4 slow / 0.5 normal) | 0.45 |
| `server_url` | string | build-time `--dart-define=API_BASE_URL` |

## 9. Configuration and deployment plan

**Backend `.env.example`**
```
GEMINI_API_KEY=your-key-here
GEMINI_MODEL=gemini-3.5-flash-lite
GEMINI_TIMEOUT_SECONDS=20
MAX_OUTPUT_TOKENS=400
GEMINI_FALLBACK_MODEL=gemini-3.5-flash-lite
RATE_LIMIT_PER_MINUTE=10
```

**Run locally (demo setup):**
1. `cd sahayak_backend && python -m venv .venv && .venv\Scripts\activate && pip install -r requirements.txt`
2. copy `.env.example` → `.env`, paste key.
3. `uvicorn app.main:app --host 0.0.0.0 --port 8000`
4. Phone and laptop on the same Wi-Fi (mobile hotspot from a second phone works well). Allow port 8000 in Windows Firewall.
5. In the app: Settings → Server address → `http://<laptop-IP>:8000` → Test connection. (Emulator: `http://10.0.2.2:8000`.)

Android needs `INTERNET` + `RECORD_AUDIO` permissions and a network-security config permitting cleartext HTTP for the local address (demo only). **Optional:** deploy backend to Render/Railway free tier with HTTPS for a demo that doesn't depend on Wi-Fi.

**APK:** `flutter build apk --release --dart-define=API_BASE_URL=http://<ip>:8000` (debug-signed is fine for college demo).

**Prerequisites on this PC (found by `flutter doctor`):** install Android SDK *Command-line Tools* (Android Studio → SDK Manager → SDK Tools) and run `flutter doctor --android-licenses`.

## 10. Security notes
- API key only in backend `.env`; `.gitignore` includes `.env`, `*.jks`, `key.properties`.
- Input length limits and rate limit protect quota.
- CORS not needed for the Android app; left closed except `localhost` for testing.
- Chat history not persisted anywhere.
