# SAHAYAK — Demo Guide

A 10-minute script for the review panel. Say clearly which parts are **functional** and which are **demonstrations**.

## Before the demo (15 min earlier)
1. Laptop and phone on the same Wi-Fi (a phone hotspot works well; college Wi-Fi often blocks device-to-device traffic).
2. Start the backend: `cd sahayak_backend` → `.venv\Scripts\python -m uvicorn app.main:app --host 0.0.0.0 --port 8000`.
3. On the phone: **Settings → Server address** → `http://<laptop-ip>:8000` → **Save & test** must show the model name.
4. Ask one test question so the first slow call is out of the way.
5. Phone volume up; text size **Large**; language **English** to start.
6. Backup: if the network fails, show the screen recording of a working chat (record one beforehand).

## Script

| # | Time | Show | Say |
|---|---|---|---|
| 1 | 0:30 | Splash → Home | "Built for elderly first-time smartphone users: big text, big buttons, two languages." |
| 2 | 2:00 | **AI Assistant (functional).** Tap the mic: "How do I make a video call on WhatsApp?" | "The phone converts speech to text, sends it to our FastAPI server, which calls Google Gemini. The reply is short and read aloud." |
| 3 | 1:00 | Follow-up: "And how do I end it?" | "The last few turns are sent as context, so follow-ups work." |
| 4 | 1:30 | Settings → Hindi. Mic: "मुझे UPI से पैसे कैसे भेजने हैं?" | "Same pipeline in Hindi: Hindi recognition, Hindi reply, Hindi voice." |
| 5 | 0:30 | Ask: "Someone is asking my OTP on phone" | "The assistant is instructed to warn about scams and mention the 1930 cyber helpline." |
| 6 | 1:30 | **Learn Phone (functional).** Open "Make a video call" → Next / Previous / Listen | "10 verified tutorials stored in the app, so they work without internet." |
| 7 | 1:00 | **Scam Shield (demo).** Tap the KYC sample → Check | "This is a demonstration with sample messages and simple keyword rules — not a real scam detector." |
| 8 | 0:30 | **Privacy (demo).** Toggle before/after | "Shows how an OTP or phone number would be hidden. Sample text only." |
| 9 | 0:30 | **Reminders (demo).** Add a medicine | "Sample screens only; no real notifications are scheduled." |
| 10 | 0:30 | **SOS (demo).** Hold 2 s | "Shows the flow. No GPS is read and no SMS is sent — the screen says so." |

## Failure handling to show (optional)
Stop the backend, ask a question → friendly "Can't reach the server" message with **Retry**. Restart backend → Retry works.

## Likely panel questions
- **Where is the API key?** Only in `sahayak_backend/.env` on the laptop. It is not in the app and not in GitHub.
- **Why a backend?** To keep the key secret, control prompt rules, limit requests and handle errors in one place.
- **Why not real scam detection?** Out of scope for a 3-credit project; it needs a labelled dataset and evaluation. Listed as future work.
- **Which model?** `gemini-3.5-flash-lite`, changeable in `.env` without rebuilding the app.

## Pilot task sheet (for informal user trials)
Ask 3–5 elderly participants (with consent) to try these. Note success (Y/N), time, and help needed.

| Task | Success | Time | Help needed / comment |
|---|---|---|---|
| Open the app and choose Hindi or English | | | |
| Ask the assistant a question by voice | | | |
| Replay the spoken answer | | | |
| Open a tutorial and reach the last step | | | |
| Make the text bigger in Settings | | | |
| Find the SOS screen and go back Home | | | |

Closing question: "Would you use this app again? What was hardest?"
Record only first names or initials; do not record phone numbers.
