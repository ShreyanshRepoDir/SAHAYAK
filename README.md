# SAHAYAK

A multilingual (English + Hindi) AI chatbot for digital inclusion and scam protection among the elderly.
Android app (Flutter) → FastAPI backend → Google Gemini API.

BMSIT&M · CSE · Mini Project 2026-27 · Batch 7

| Module | Type | What is real |
|---|---|---|
| AI Voice Assistant | **Functional** | Real Gemini replies via the backend, Android speech recognition, text-to-speech |
| 10 Smartphone Tutorials | **Functional** | Prepared, bilingual, step-by-step, read aloud |
| Scam Shield | Demonstration | Sample messages + simple keyword rules. **Not** a real detector |
| Privacy Protection | Demonstration | Before/after masking of sample text only |
| Medicine & Bill Reminders | Demonstration | Sample list and forms. **No** real notifications |
| Emergency SOS | Demonstration | Sample contacts and location. **No** GPS, **no** SMS |

Demonstration modules have no on-screen DEMO label (team decision, 2026-12-07). They are identified in this README, the About screen and the demo guide. The SOS confirmation still says no message was sent, and the scam result notes it may not catch every scam.

## Repository layout
```
sahayak_app/       Flutter Android app
sahayak_backend/   FastAPI backend (holds the Gemini key)
docs/              PRD, requirements, architecture, screens, roadmap, tests, progress
DEMO_GUIDE.md      How to present the project
```

## 1. Run the backend (laptop)
Requires Python 3.11+.

```powershell
cd sahayak_backend
python -m venv .venv
.venv\Scripts\pip install -r requirements.txt
copy .env.example .env
```

Open `.env` and set `GEMINI_API_KEY` (get one at https://aistudio.google.com/apikey).
**Never commit `.env`** — it is in `.gitignore`.

```powershell
.venv\Scripts\python -m uvicorn app.main:app --host 0.0.0.0 --port 8000
```

Check it: open http://localhost:8000/health → `"gemini_configured": true`.

| Variable | Default | Meaning |
|---|---|---|
| `GEMINI_API_KEY` | — | Your key (backend only) |
| `GEMINI_MODEL` | `gemini-3.5-flash-lite` | Any current Gemini model id |
| `GEMINI_FALLBACK_MODEL` | `gemini-3.5-flash-lite` | Tried once if the main model is overloaded (503) or out of quota (429); empty = off |
| `GEMINI_TIMEOUT_SECONDS` | 20 | Backend → Gemini timeout |
| `MAX_OUTPUT_TOKENS` | 400 | Reply length cap |
| `RATE_LIMIT_PER_MINUTE` | 10 | Requests per minute per device |

## 2. Run the app
Requires Flutter 3.50+ and the Android SDK.

```powershell
cd sahayak_app
flutter pub get
flutter run
```

**Server address.** The app needs to reach the backend:
- Android emulator: default `http://10.0.2.2:8000` works as is.
- Real phone on the same Wi-Fi: find the laptop IP (`ipconfig`, e.g. `192.168.1.5`), then either
  - in the app: **Settings → Server address** → `http://192.168.1.5:8000` → Save & test, or
  - at build time: `flutter build apk --dart-define=API_BASE_URL=http://192.168.1.5:8000`
- Allow Python through Windows Firewall on private networks if the phone cannot connect.

## 3. Build the APK
```powershell
cd sahayak_app
flutter build apk --release --dart-define=API_BASE_URL=http://<laptop-ip>:8000
```
Output: `sahayak_app\build\app\outputs\flutter-apk\app-release.apk`
(The release build is signed with the debug key — fine for a college demo, not for the Play Store.)

## 4. Tests
```powershell
cd sahayak_backend
.venv\Scripts\python -m pytest -q            # offline tests (Gemini mocked)
.venv\Scripts\python -m pytest -m live -s    # real Gemini call in EN + HI (needs .env)
cd ..\sahayak_app
flutter analyze
flutter test
```

## Known limitations
- The AI assistant needs the laptop backend running and reachable; there is no cloud deployment.
- Hindi voice depends on the phone having Hindi speech recognition and a Hindi TTS voice installed (Google app / Speech Services).
- Fonts are fetched by `google_fonts` at first launch; without internet the first run uses the system font.
- Demo modules use sample data only and never send, detect or notify anything.
- Reminders added in the demo are kept in memory and reset when the app restarts.
- Gemini free-tier quota limits apply; the app shows a friendly "busy" message when hit.

## Documents
- [Project understanding](docs/project-understanding.md) · [Requirements register](docs/requirements-register.md) · [PRD](docs/PRD.md)
- [System architecture](docs/system-architecture.md) · [Screen specifications](docs/screen-specifications.md) · [UI mockups](https://claude.ai/artifact/NspaFFWq7DVQ14NSD52yTH)
- [Development roadmap](docs/development-roadmap.md) · [Test plan & results](docs/test-plan.md) · [Progress](docs/progress.md)
- [Demo guide](DEMO_GUIDE.md)
