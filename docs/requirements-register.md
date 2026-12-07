# SAHAYAK — Requirements Register

**Source codes:** SYN = Synopsis PDF · PPT = Review 1 PPT · MP = Master prompt (approved scope) · REC = Recommendation (not a documented requirement) · ASM = Assumption
**Priority:** P1 = must have · P2 = should have · P3 = optional
**Status values:** Not started · In progress · Completed · Verified

## Functional requirements

| ID | Requirement | Type | Priority | Source | Status |
|---|---|---|---|---|---|
| FR-01 | App supports English and Hindi for all UI text; user picks language at first launch and can change it in Settings. | Functional | P1 | MP, PPT FR1 | Completed |
| FR-02 | User can ask a question by voice (Android speech recognition, `en-IN` / `hi-IN`). | Functional | P1 | SYN O1, PPT FR1 | In progress (needs device check) |
| FR-03 | User can type a question as a fallback. | Functional | P1 | ASM | Completed |
| FR-04 | The question is sent to the FastAPI backend, which gets a real response from the Gemini API. | Functional | P1 | MP | Completed (live Gemini verified; device check pending) |
| FR-05 | Responses are at most 3 short, non-technical sentences in the selected language. | Functional | P1 | SYN O1 | Completed (live Gemini verified; device check pending) |
| FR-06 | Responses are shown in large text and spoken aloud (TTS); user can replay or stop speech. | Functional | P1 | SYN O1, PPT | In progress (needs device check) |
| FR-07 | The chat shows loading ("Thinking…") and friendly error states with a Retry option. | Functional | P1 | MP | Completed |
| FR-08 | Recent conversation turns (max 6) are sent as context so follow-up questions work. | Functional | P2 | MP | Completed |
| FR-09 | App provides 10 prepared smartphone tutorials in English and Hindi. | Functional | P1 | SYN O1, PPT FR2 | Verified (AT-07) |
| FR-10 | Each tutorial shows one step at a time with Previous / Next and a step counter. | Functional | P1 | MP | Completed |
| FR-11 | Tutorial step can be read aloud ("Listen" button). | Functional | P2 | REC R2 | Completed |
| FR-12 | Scam Shield demo: input screen, sample messages, illustrative Safe/Unsafe result with reason, warning signs and safety tips (incl. helpline 1930, cybercrime.gov.in). | Demonstration | P1 | MP, SYN O2 | Completed (AT-08 on classifier) |
| FR-13 | Privacy demo: before/after masking of sample OTP and phone number, with explanation. | Demonstration | P1 | MP, SYN O2 | Completed |
| FR-14 | Reminders demo: dashboard, medicine form, bill form, sample list, detail, illustrative status. | Demonstration | P1 | MP, SYN O3 | Completed |
| FR-15 | SOS demo: big SOS button, sample contacts, sample location, sample message, demo confirmation. | Demonstration | P1 | MP, SYN O3 | Completed |
| FR-16 | Every demonstration screen shows a visible "Demo – sample data" label. | Demonstration | P1 | MP, REC R3 | Dropped (team decision 2026-12-07: labels removed; demos listed in About, README and DEMO_GUIDE) |
| FR-17 | Settings: language, text size, speech speed, server address, about/disclaimer. | Functional | P2 | ASM | Completed |
| FR-18 | Backend masks OTPs/phone numbers in chat text before calling Gemini. | Functional | P3 | REC R1 (declined by team) | Dropped (out of scope) |
| FR-19 | Smartphone advisor (4 questions → suggested phones). | Optional | P3 | SYN O3 | Not started (optional) |

## Non-functional requirements

| ID | Requirement | Priority | Source | Status |
|---|---|---|---|---|
| NFR-01 | Body text ≥ 20 sp, headings ≥ 26 sp; text size adjustable (Normal / Large / Extra large). | P1 | PPT Usability | Completed |
| NFR-02 | Touch targets ≥ 56 dp (primary buttons 64 dp). | P1 | MP | Completed |
| NFR-03 | Light theme, WCAG AA contrast (≥ 4.5:1 for text). | P1 | MP | Completed |
| NFR-04 | Max 2 taps from Home to any module; Home always reachable. | P1 | MP | Completed |
| NFR-05 | Gemini API key stored only in backend `.env`; never in Flutter code or Git. | P1 | MP | Verified (git history scanned) |
| NFR-06 | Backend → Gemini timeout 20 s; app → backend timeout 30 s. | P1 | MP | Verified (AT-03) |
| NFR-07 | Backend returns structured errors (400/429/502/503/504) mapped to friendly bilingual messages. | P1 | MP | Verified (AT-02, AT-03) |
| NFR-08 | Gemini model name configurable via `GEMINI_MODEL`. | P1 | MP | Completed |
| NFR-09 | Tutorials and all demo modules work without internet. | P2 | SYN O3 (adapted) | Completed |
| NFR-10 | Android 8.0 (API 26) or newer. | P2 | ASM | Completed (minSdk from Flutter default) |
| NFR-11 | Demo features never claim real detection, notifications, GPS or SMS. | P1 | MP | Completed |

## Documented requirements NOT in approved scope

| Synopsis item | Reason excluded |
|---|---|
| Kannada support | Approved scope: English + Hindi only. |
| Real scam detection + detection/false-alarm evaluation | Scam Shield is demonstration-only. |
| Real offline spoken reminders | Reminders are demonstration-only. |
| Real SOS SMS ≤ 10 s with GPS | SOS is demonstration-only. |
| Pilot study with 10–15 users | Team activity, not software; guide sheet in DEMO_GUIDE.md. |
