# SAHAYAK — Product Requirements Document (PRD)

**Version:** 1.0 · **Date:** 2026-12-07 · **Status:** Draft for build (no approval gate)
Related: [requirements-register.md](requirements-register.md) · [system-architecture.md](system-architecture.md) · [screen-specifications.md](screen-specifications.md)

---

## 1. Product overview

SAHAYAK ("helper") is an Android app for elderly and less-educated users. Its heart is a **voice-first AI assistant** that answers in short, simple English or Hindi, spoken aloud and in large text, plus **ten step-by-step phone tutorials**. Four safety/utility modules — Scam Shield, Privacy Protection, Reminders and SOS — are included as **visual demonstrations** of the intended product.

## 2. Problem statement

Elderly users own smartphones but use only calling and messaging. Technical language, crowded screens and fear of mistakes keep them dependent on family, and they are frequent targets of SMS scams ("KYC update", "digital arrest", electricity-bill threats). Existing assistants are built for confident, fluent users and answer in long, technical replies.

## 3. Target users

| Persona | Description | Needs |
|---|---|---|
| **Kamla Devi, 68** | Retired, lives with son's family, reads Hindi slowly, has a budget Android phone. | Speak instead of type; Hindi answers; learn to video-call grandchildren. |
| **Ramesh Kumar, 72** | Retired clerk, lives alone, comfortable in English, poor eyesight. | Large text; how to pay by UPI; warning about suspicious SMS. |
| **Family member (secondary)** | Sets up the app for a parent. | Quick setup, language choice, emergency contacts. |

## 4. Objectives

| # | Objective | Measured by |
|---|---|---|
| O1 | Answer spoken questions in English/Hindi in ≤ 3 simple sentences, spoken and shown in large text. | Gemini replies received for EN + HI test questions; reply length check. |
| O2 | Teach 10 everyday phone tasks step by step from prepared content. | 10 tutorials, each navigable end-to-end in both languages. |
| O3 | Demonstrate the intended scam, privacy, reminder and SOS experience. | All demo screens complete and clearly labelled. |
| O4 | Be easy for elderly users. | Accessibility checklist (§11); optional informal pilot. |

## 5. Scope

### In scope
- Android app (Flutter), English + Hindi.
- FastAPI backend with one Gemini-powered chat endpoint.
- Voice input (Android speech recognition) and voice output (TTS).
- 10 prepared bilingual tutorials.
- Demo modules: Scam Shield, Privacy, Reminders, SOS.
- Settings: language, text size, speech speed, server address.

### Out of scope / exclusions
- Kannada or any other language.
- Real scam detection, real message interception, reading SMS inbox.
- Real notifications/alarms, background scheduling.
- Real GPS location, real SMS sending, calling.
- User accounts, login, cloud database.
- iOS build.
- Smartphone advisor (optional; only after everything else is done).

## 6. Module descriptions

### 6.1 AI Voice Assistant — **Functional**
- Large microphone button. Tap → speak → speech is transcribed → sent to backend → Gemini reply → shown as a large chat bubble and spoken aloud.
- Keyboard fallback for typing.
- Each reply bubble has 🔊 Replay. A Stop button stops speech.
- Last 6 messages sent as context for follow-ups.
- Suggested question chips on an empty chat (e.g. "How do I make a video call?").
- States: Idle · Listening · Thinking · Speaking · Error.
- Gemini is instructed: max 3 short sentences, no jargon, reply in the selected language, never ask for OTP/PIN/passwords, warn about scams when relevant, suggest the Tutorials section for step-by-step help.

### 6.2 Smartphone Tutorials — **Functional**
Prepared bilingual content, bundled in the app (works offline):

| # | Tutorial | Steps (approx.) |
|---|---|---|
| T1 | Make a WhatsApp video call | 5 |
| T2 | Send money using UPI (scan QR) | 6 |
| T3 | Turn on mobile hotspot | 5 |
| T4 | Recharge your mobile | 6 |
| T5 | Save a new contact | 5 |
| T6 | Send a WhatsApp voice message | 4 |
| T7 | Take a photo and share it on WhatsApp | 5 |
| T8 | Make text bigger on your phone | 4 |
| T9 | Connect to Wi-Fi | 5 |
| T10 | Block a spam caller | 5 |

Each step: number, short instruction (≤ 2 sentences), an icon, optional tip/warning. "Menu names may differ slightly on your phone" note on the first step. Previous / Next / Listen buttons; final step shows "Done! 🎉" with Back to tutorials.

### 6.3 Scam Shield — **Demonstration**
- Text box "Paste or type a message" + 4 sample message chips (fake KYC, electricity bill threat, "digital arrest", genuine bank OTP-free message).
- "Check message" → illustrative result card: SAFE (green) / UNSAFE (red), one-sentence reason, highlighted warning signs, safety tips, helpline **1930** and **cybercrime.gov.in**.
- Classification uses a small, visible keyword list for illustration. The result card always shows: *"Demonstration result — not real scam detection."*

### 6.4 Privacy Protection — **Demonstration**
- Two or three example cards, each showing **Before** (e.g. "Your OTP is 482913. Call 9876543210") and **After** ("Your OTP is ●●●●●●. Call 98XXXXXX10").
- "Show protected version" toggle animates the change.
- Short explanation: why OTPs and numbers should never be shared, and how SAHAYAK *intends* to hide them before sending text to AI.
- Banner: "Demonstration — this screen shows examples only."

### 6.5 Medicine & Bill Reminders — **Demonstration**
- Dashboard: Today's reminders (sample), tabs/filters Medicine · Bills.
- Add Medicine form: name, dose, time(s), days. Add Bill form: bill type, amount, due date.
- Saving adds the item to the on-screen list for this session only.
- Detail screen with illustrative status (Upcoming / Taken / Missed / Paid).
- Banner: "Demo — reminders will not actually ring."

### 6.6 Emergency SOS — **Demonstration**
- Large red SOS button (press-and-hold 2 s to avoid accidental taps).
- Sample emergency contacts (2–3), sample location card (static map illustration + address text), sample message preview.
- After hold → "Demo: message *would be* sent to Rahul, Priya" confirmation with ✓ list. Nothing is actually sent.
- Banner: "Demo — no SMS is sent and no location is shared."

### 6.7 Settings — **Functional**
Language (English/हिंदी), text size (3 levels), speech speed (slow/normal), server address (advanced), "About SAHAYAK & demo features" page.

## 7. User stories

| ID | As a… | I want to… | So that… | Acceptance criteria |
|---|---|---|---|---|
| US-01 | Hindi-speaking user | choose Hindi on first launch | the whole app is in Hindi | All labels in Hindi; chat replies in Hindi. |
| US-02 | elderly user | ask "WhatsApp पर वीडियो कॉल कैसे करें?" by voice | I don't have to type | Speech transcribed; Gemini reply shown + spoken within ~10 s on normal internet. |
| US-03 | user with weak eyesight | read replies in large text | I can read them easily | Reply text ≥ 22 sp; text-size setting enlarges it. |
| US-04 | user | hear the answer again | I can understand it | Replay button speaks it again. |
| US-05 | user | learn hotspot step by step | I can do it alone | One step per screen, Prev/Next work, counter shows "Step 2 of 5". |
| US-06 | user | see if a message is a scam (demo) | I learn the warning signs | Sample message → result card with reason, tips and "Demonstration" label. |
| US-07 | family member | see how SOS will work (demo) | I understand the future feature | SOS hold → demo confirmation; nothing sent. |
| US-08 | user | get a clear message when internet is off | I am not confused | Error card: "No internet. Please check and try again." + Retry. |

## 8. Key user journeys

**J1 – First launch:** Splash → Choose language → Onboarding (3 short pages, Skip available) → Microphone permission explained → Home.
**J2 – Ask by voice:** Home → big "Ask Sahayak" mic → Listening (live transcript) → Thinking → reply bubble + speech → follow-up or Home.
**J3 – Learn a task:** Home → Learn Phone → pick "Turn on hotspot" → Step 1…5 (Listen/Next) → Done → back to list.
**J4 – Demo walkthrough:** Home → Scam Shield → tap sample "KYC" → Check → Unsafe card. Home → SOS → hold → demo confirmation.

## 9. Workflows

Chat request flow: see [system-architecture.md §5](system-architecture.md#5-ai-integration-workflow).
Voice flow: see [system-architecture.md §6](system-architecture.md#6-voice-input-and-output-workflow).

## 10. Data requirements

| Data | Where | Persistence |
|---|---|---|
| Language, text size, speech speed, server URL, onboarding done | `shared_preferences` on device | Persistent |
| Chat messages | App memory | Cleared when app closes (privacy-friendly; no DB needed) |
| Tutorials (10 × EN/HI) | `assets/data/tutorials.json` | Bundled, read-only |
| Demo data (scam samples, privacy examples, reminders, SOS contacts) | `assets/data/demo_*.json` | Bundled; session-only additions |
| Gemini API key, model name | Backend `.env` | Server only, never in Git |

**Decision:** SQLite is *not* needed. Nothing in the approved scope requires a relational store; preferences + bundled JSON are simpler to build and explain. SQLite would only be justified if reminders became real.

## 11. Accessibility requirements
- Body ≥ 20 sp, chat reply ≥ 22 sp, headings ≥ 26 sp; 3 text-size levels.
- Buttons ≥ 64 dp tall, full-width where possible; icon + text label on every button (no icon-only primary actions).
- WCAG AA contrast; never colour alone for meaning (Safe/Unsafe also uses icon + word).
- One primary action per screen; max 6 tiles on Home.
- Plain words: "Ask", "Learn", "Back", "Next" — no jargon.
- Semantics labels for TalkBack on all controls.
- Press-and-hold for SOS to avoid accidental activation.
- Back button in every app bar + system back works everywhere.

## 12. Error handling

| Situation | Message (EN) | Action |
|---|---|---|
| No internet / server unreachable | "Cannot reach Sahayak. Please check your internet." | Retry |
| Gemini timeout | "Sahayak is taking too long. Please try again." | Retry |
| Gemini quota (429) | "Sahayak is busy right now. Please try again in a minute." | Retry |
| Empty speech | "I didn't hear anything. Tap the mic and speak." | Mic |
| Mic permission denied | "Microphone permission is needed to speak. You can type instead." | Open settings / type |
| Speech not supported for Hindi | "Voice in Hindi isn't available on this phone. Please type." | Keyboard |
| Server error (5xx) | "Something went wrong. Please try again." | Retry |
All messages also exist in Hindi.

## 13. Acceptance criteria (release)
1. App installs from APK and launches on an Android 8+ phone.
2. Language choice changes every visible label.
3. At least 3 English and 3 Hindi questions return real Gemini replies, displayed and spoken.
4. Voice input works in English and Hindi on the demo phone.
5. All 10 tutorials open and navigate from first to last step in both languages.
6. All four demo modules are complete and labelled "Demo".
7. No API key in the Flutter project or Git history.
8. Error state shown (not a crash) when backend is stopped.

## 14. Risks and limitations
See [project-understanding.md §7](project-understanding.md#7-technical-risks). Key limitations: chat needs internet and a running backend; LLM answers may be imperfect; demo modules are not real features; Hindi voice depends on device speech services.

## 15. Future scope
Real scam detection (Gemini + labelled Indian dataset), active OTP/number masking, real reminders with local notifications, real SOS via SMS + GPS, Kannada and other Indian languages, offline small model, smartphone advisor, pilot study.
