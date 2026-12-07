# SAHAYAK — Project Understanding Report

**Prepared by:** Product Manager role (Claude) · **Date:** 2026-12-07
**Sources read:** `Synopsis_New.pdf` (BMSIT&M Mini Project Synopsis, Batch 7, 8 pages) and `Review1_Final.pptx` (16 slides).

---

## 1. Summary

SAHAYAK is a voice-first Android chatbot that helps elderly and less-educated users use their smartphones independently. It answers spoken questions in short, plain sentences (speech + large text), teaches everyday phone tasks step by step, and raises awareness of scams. Reminders, SOS and a phone advisor are secondary.

## 2. What the documents say

| Item | From the synopsis / PPT |
|---|---|
| **Problem statement** | "Design a mobile chatbot that gives simple, non-technical, voice-first assistance to elderly and less-educated users for basic smartphone tasks, reminders, emergency help and protection against fraudulent messages and scams." |
| **Target users** | Elderly users and users with limited formal education in India who mostly only call and message, and depend on family for recharge, video calls, UPI etc. |
| **Gaps identified** | (1) Assistants built for experts, (2) ungrounded LLM answers that invent menu steps, (3) scam detection without explanation, (4) help scattered across apps, (5) privacy (OTPs sent to cloud) and connectivity. |
| **Objective O1** | Voice-first chatbot, English + regional language, max **3 short sentences**, speech + large text; **10 guided tutorials** (video call, UPI, hotspot…). |
| **Objective O2** | Explainable scam check (safe/unsafe + one-sentence reason); mask OTPs and phone numbers before text reaches the LLM. |
| **Objective O3** | Offline reminders with spoken alert; one-tap/voice SOS SMS with location within 10 s in ≥ 9/10 trials; optional 4-question phone advisor. |
| **Objective O4** | Pilot study with 10–15 elderly users; scam check tested on a labelled Indian scam set (detection rate, false-alarm rate). |
| **Technology** | Flutter (Android), Python FastAPI backend, LLM API, speech-to-text, text-to-speech, on-device storage (SQLite mentioned on PPT slide 8). |
| **Architecture (PPT slide 8)** | Phone (voice → STT → privacy masking → response as text + voice; offline reminders/SOS) → FastAPI (tutorial / scam check / general query router) → LLM. |
| **Expected outcomes** | Working app, 10 tutorials, scam check, reminders + SOS, evaluation report, wider digital-inclusion benefit. |
| **Evaluation criteria** | % of tasks completed unaided in pilot; difficulties observed; scam detection & false-alarm rate; SOS latency/reliability; masking coverage. |
| **SDGs** | Primary SDG 10 (Target 10.2); supporting SDG 3, SDG 4 (Target 4.4), SDG 16. |

## 3. Approved scope for this build (from the master prompt)

| Module | Type | Note |
|---|---|---|
| AI Voice Assistant | **Functional** | Real Gemini API via FastAPI; English + Hindi; voice in/out. |
| Smartphone Tutorials (10) | **Functional** | Prepared, verified content (not LLM-generated). |
| Scam Shield | Demonstration | Sample data, illustrative labels only. |
| Privacy Protection | Demonstration | Before/after masking examples only. |
| Medicine & Bill Reminders | Demonstration | No real notifications or scheduling. |
| Emergency SOS | Demonstration | No real GPS or SMS. |
| Smartphone Advisor | Optional | Only after everything else is done. |

**Languages: English and Hindi only. Kannada is out of scope.** ✅ Confirmed.

## 4. Gaps between the synopsis and the approved scope (important for your review)

The synopsis/PPT promise more than the approved build delivers. Your guide may ask about these, so be ready to explain them:

| # | Synopsis says | Approved build does | Suggested explanation at review |
|---|---|---|---|
| G1 | "Hindi **or Kannada**" (Objective 1) | English + Hindi only | PPT already narrowed to English + Hindi; synopsis wording is outdated. |
| G2 | Real explainable scam check with detection-rate/false-alarm evaluation | Visual demo with sample data | Scope reduced for a 3-credit project; the demo shows the intended UX. Detection-rate metrics **cannot** be reported. |
| G3 | OTP/phone masking **before text reaches the LLM** | Visual demo only | Chat text currently goes to Gemini unmasked. See recommendation R1 below. |
| G4 | Offline reminders with spoken alert at set time | Demo dashboard, no real alerts | Reliability metric ("alerts fired on schedule") cannot be reported. |
| G5 | SOS SMS with location in ≤ 10 s, ≥ 9/10 trials | Demo screen, no SMS/GPS | SOS latency metric cannot be reported. |
| G6 | Pilot study with 10–15 elderly users | Not a software deliverable | The team must run it. I will provide a short pilot task sheet in DEMO_GUIDE.md. |

## 5. Inconsistencies found in the documents

1. The synopsis SDG table refers to "Objective 5", "Objectives 2 and 7", "Objectives 4 and 6", but only **four** objectives exist.
2. Reference numbers differ between the synopsis and PPT (e.g. PaeLife is [5] in the synopsis body, [1] in its reference list, and [7] in the PPT).
3. Motivation statistics (I4C, MHA Rajya Sabha) cite [3] and [4], which in the reference list are voice-assistant papers, not the government sources.

These are documentation issues, not software issues — fix them in the final report.

## 6. Recommendations (not documented requirements)

| ID | Recommendation | Why | Cost |
|---|---|---|---|
| R1 | Add simple regex masking of 4–8 digit OTPs and 10-digit phone numbers on the **backend** before chat text is sent to Gemini. | Partially honours Objective O2 for the real chatbot at very low cost; becomes a genuine (small) privacy feature you can show. | ~30 lines of Python. **Decision 2026-12-07: not adopted** — masking stays a demonstration only. |
| R2 | Add a "Listen" button on tutorial steps (TTS). | Voice-first promise; reuses TTS already built for chat. | Very low. |
| R3 | Show a "Demo" banner on every demonstration screen. | Honesty at evaluation; examiners can't mistake demos for real features. | Very low. |
| R4 | Keep the backend stateless; the app sends the last few chat turns. | No database needed on the server. | None. |

## 7. Technical risks

| Risk | Impact | Mitigation |
|---|---|---|
| Android toolchain on this PC is incomplete (`flutter doctor`: cmdline-tools missing, licences not accepted; system Java is 1.8) | APK build will fail | Install Android SDK Command-line Tools from Android Studio → SDK Manager, run `flutter doctor --android-licenses`. Flutter uses Android Studio's bundled JDK 17+. |
| Gemini free-tier quota / 429 errors during the live demo | Chat fails in front of examiners | Friendly error message, retry button, small request rate limit, keep a short recorded demo video as backup. |
| Phone can't reach the laptop backend (Wi-Fi isolation, firewall, cleartext HTTP blocked) | Chat fails | Configurable server address in Settings; Android network-security config for local HTTP; optional free cloud deploy (Render). |
| Hindi speech recognition depends on Google speech services on the phone | Hindi voice input may fail on some phones | Text input always available; check device has Google app + Hindi offline pack. |
| LLM still invents phone menu steps | Misleading for elderly users | System prompt tells Gemini to keep answers general and point to the Tutorials section for step-by-step help. |
| Gemini model names change often (several deprecations in 2026) | Code breaks | Model name in `.env` (`GEMINI_MODEL`), not hardcoded. |
| Tutorial steps differ across phone brands | User confusion | Use generic wording + note "names may differ slightly on your phone". |

## 8. Missing information (non-blocking; I've assumed defaults)

| Question | Assumed default |
|---|---|
| Where will the backend run during demo? | Team laptop on same Wi-Fi as the phone; optional Render deploy later. |
| Which 10 tutorials exactly? | List in PRD §6.2 — change any you like. |
| Minimum Android version? | Android 8.0 (API 26)+. |
| Is the user allowed to type in chat? | Yes — voice is primary, typing is a fallback. |
