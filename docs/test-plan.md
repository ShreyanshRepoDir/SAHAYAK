# SAHAYAK — Essential Test Plan

Token-efficient: a few meaningful checks per milestone, one integration pass, one final build.

## Automated (run once per milestone)

| ID | Level | Test | When |
|---|---|---|---|
| AT-01 | Backend | `GET /health` returns 200 | Foundation |
| AT-02 | Backend | `/api/chat` validation: empty message → 422; bad language → 422 | AI module |
| AT-03 | Backend | Gemini mocked: success → reply; timeout → 504 `ai_timeout`; 429 → `quota_exceeded` | AI module |
| AT-04 | Backend (live) | One real Gemini call in EN and one in HI returns non-empty text | AI module (needs key) |
| AT-05 | Flutter | `flutter analyze` clean | Each checkpoint |
| AT-06 | Flutter widget | App boots to language screen; choosing Hindi shows Hindi Home labels | Main UI |
| AT-07 | Flutter unit | tutorials.json loads: 10 tutorials, each with EN+HI steps of equal count | Tutorials |
| AT-08 | Flutter unit | Demo scam classifier marks the 3 scam samples UNSAFE and the bank sample SAFE | Demo modules |

## Integration pass (once, on a real phone)

| ID | Check |
|---|---|
| IT-01 | Phone app → laptop backend → Gemini: English typed question answered and spoken |
| IT-02 | Hindi voice question answered in Hindi and spoken in Hindi |
| IT-03 | Backend stopped → friendly error + Retry works after restart |
| IT-04 | Follow-up question uses context ("and on WhatsApp?") |
| IT-05 | Each module reachable from Home and back |

## Final manual checks
- Release APK installs and launches on Android 8+.
- Text-size Extra large: no clipped text on Home, Chat, Tutorial step.
- All demo screens show DEMO banner.
- `git log -p | grep -i "AIza"` returns nothing (no key committed).

## Results (2026-12-07)

| ID | Result | Notes |
|---|---|---|
| AT-01 | ✅ Passed | pytest |
| AT-02 | ✅ Passed | pytest (parametrised validation cases) |
| AT-03 | ✅ Passed | pytest, Gemini mocked; also real-client timeout mapping |
| AT-04 | ⏸ Not executed | Needs `GEMINI_API_KEY` in `sahayak_backend/.env` → `pytest -m live -s` |
| AT-05 | ✅ Passed | `flutter analyze`: no issues |
| AT-06 | ✅ Passed | Widget test: Hindi Home labels |
| AT-07 | ✅ Passed | 10 tutorials, EN/HI step counts equal |
| AT-08 | ✅ Passed | 3 scam samples UNSAFE, bank sample SAFE |
| Build | ✅ Passed | `flutter build apk --debug` → `app-debug.apk` |
| Secret scan | ✅ Passed | No API-key pattern in git history |
| IT-01 … IT-05 | ⏸ Not executed | Need a phone/emulator and a live key (no Android device was connected) |
| Final manual checks | ⏸ Not executed | Need a device |

Totals: backend 9 passed (2 live deselected); Flutter 4 passed.
