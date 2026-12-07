# SAHAYAK — UI/UX Screen Specifications

**Version:** 1.0 (for approval) · **Date:** 2026-12-07 · **Status:** ⏳ Awaiting UI/UX approval — no code until approved.
Visual mockups (16 screens on 6 boards): https://claude.ai/artifact/NspaFFWq7DVQ14NSD52yTH

---

## 1. Design principles
1. **One thing per screen.** One primary action, clearly the biggest.
2. **Words + icons, always.** No icon-only buttons for main actions.
3. **Big and calm.** Large type, generous spacing, light background, no animations faster than 300 ms.
4. **Always a way back.** Back arrow top-left + Home reachable in ≤ 1 tap from every module.
5. **Honest demos.** Every demo screen has an amber "DEMO · sample data" banner under the app bar.
6. **Voice where it helps.** Mic on Home and in Chat; "Listen" on tutorials.

## 2. Design system

### Theme: "soft blush" (light)
Warm blush background, serif headings, soft tinted cards with round icon chips and pill buttons. Pastels are used only for backgrounds; all text stays dark enough for AA contrast.

### Colours
| Token | Hex | Use |
|---|---|---|
| `primary` | `#B8475B` (rose) | Primary pill buttons, mic, selected states |
| `onPrimary` | `#FFFFFF` | Text on primary (≈ 5:1) |
| `background` | `#FBF5F2` (blush cream) | Screen background |
| `surface` | `#FFFFFF` + border `#F1E2DC`, shadow `0 2 10 rgba(150,90,80,.08)` | Cards, chat bubbles, back button |
| `text` | `#3B2B2F` (warm charcoal) | Body text |
| `textMuted` | `#725F62` | Secondary text (≥ 5:1 on background) |
| `tintRose` / `tintPeach` / `tintLavender` / `tintSage` | `#FDEBEC` / `#FEEFE6` / `#F3EDF8` / `#EEF6F0` | Module card backgrounds (Scam, Reminders, Privacy, Learn) |
| icon chip + icon | `#F9D9DC`/`#B8475B` · `#FCDCC8`/`#B05A26` · `#E6DCF3`/`#6A4A9E` · `#D5EBDD`/`#2E7550` | Round icon circles per module |
| `safe` | `#2E7550` | Safe result, success |
| `danger` | `#C2362F` | Unsafe result, SOS |
| `demo` | `#FFF0CC` bg / `#6E4E00` text | Demo pill banner |
| `userBubble` | `#FDEBEC` + border `#F4D3D7` | User chat bubble |

App bar: no coloured bar — blush background, 48 dp white round back button, serif title.

### Typography (sizes at the default "Large" text setting)
Headings: **Lora** (SemiBold) / **Noto Serif Devanagari** for Hindi. Body and buttons: **Noto Sans** / **Noto Sans Devanagari** (kept sans for readability). All bundled in the app via `google_fonts` or as assets.
| Style | Size (sp) | Weight | Use |
|---|---|---|---|
| Display | 32 | Bold | Splash, big titles |
| Title | 26 | Bold | Screen titles, app bar |
| Body-L | 22 | Regular | Chat replies, tutorial step text |
| Body | 20 | Regular | General text |
| Label | 20 | SemiBold | Buttons |
| Caption | 17 | Regular | Hints, timestamps (minimum anywhere) |

Text-size setting: Normal 0.9×, **Large 1.0× (default)**, Extra large 1.2× (applied on top of the phone's own font scale, capped at 1.3×). Layouts scroll; nothing truncates.

### Components
| Component | Spec |
|---|---|
| `BigButton` | Full width, height 64 dp, pill (radius 32), label 20 sp bold. Primary (rose filled), secondary (white, 1 dp border, rose text). |
| `ModuleTile` | ~150 × 124 dp tinted card, radius 24, 44 dp round icon chip, serif label, subtitle + 32 dp round arrow button. |
| `MicButton` | 96 dp circle (Home hero) / 72 dp (chat), pulsing ring while listening. |
| `ChatBubble` | Max width 85 %, padding 16, radius 20, Body-L text; Sahayak bubble has 🔊 Replay (48 dp). |
| `DemoBanner` | Full width, 48 dp, amber bg, ⓘ icon + "DEMO · sample data — not a real feature". Tapping opens a short explanation sheet. |
| `ErrorCard` | Icon + 2-line message + Retry `BigButton`. |
| `StepCard` | Step counter pill, 120 dp illustration icon, Body-L text, tip box. |
| App bar | 64 dp, primary bg, back arrow (48 dp target), title, Home icon on module screens. |

Spacing: 8 dp grid, screen padding 20 dp, gap between buttons 16 dp. Min touch target 56 dp everywhere.

## 3. Navigation map

```
Splash ─▶ (first run) Language ─▶ Onboarding (3) ─▶ Home
       └▶ (later runs) ─────────────────────────────▶ Home

Home ─┬─ Ask Sahayak (mic hero / tile) ─▶ Chat
      ├─ Learn Phone ─▶ Tutorial list ─▶ Tutorial steps ─▶ Done
      ├─ Scam Shield (demo) ─▶ Result
      ├─ Privacy (demo)
      ├─ Reminders (demo) ─▶ Add medicine / Add bill / Detail
      ├─ SOS (demo) ─▶ Demo confirmation
      └─ ⚙ Settings (app bar) ─▶ About & demo info
```
Flat structure: every module is one tap from Home; the deepest screen is 3 levels.

## 4. Screen-by-screen specification

### S01 Splash
- **Layout:** centred logo (hands-holding-phone mark in blue circle), "SAHAYAK" Display, subtitle "Your phone helper · आपका फ़ोन सहायक".
- **Behaviour:** 1.5 s, loads settings. First run → S02; else → S04.

### S02 Language selection
- Title (bilingual): "Choose your language / अपनी भाषा चुनें".
- Two large cards (full width, 120 dp): **English** "A" icon; **हिंदी** "अ" icon. Selected card: 3 dp primary border + ✓.
- Each card has a small 🔊 that speaks "English" / "हिंदी".
- `BigButton` "Continue / आगे बढ़ें" (disabled until a choice).
- **Action:** saves `language` → S03.

### S03 Onboarding (3 pages, swipe or Next)
| Page | Illustration | Title | Text |
|---|---|---|---|
| 1 | Mic + speech bubble | Just speak | Tap the microphone and ask anything. Sahayak answers in simple words and speaks aloud. |
| 2 | Phone with numbered steps | Learn your phone | Easy step-by-step lessons for video calls, UPI, hotspot and more. |
| 3 | Shield + bell + SOS | Stay safe | See how Sahayak will warn about scams, remind you and help in emergencies. *These are demo features.* |
- Bottom: dot indicator, **Skip** (text button, top-right), **Next** / **Start** `BigButton`.
- On "Start": microphone permission explainer sheet — "Sahayak needs the microphone to hear you" [Allow] [Not now] → system dialog → S04.

### S04 Home dashboard
- **App bar:** "Namaste 🙏" / "नमस्ते 🙏", ⚙ Settings icon (right).
- **Hero card (primary bg):** "Ask me anything / कुछ भी पूछें" + 96 dp white `MicButton` + "Tap to speak". Tap → S05 and starts listening immediately.
- **Grid 2 × 2 `ModuleTile`s:** Learn Phone · Scam Shield (DEMO tag) · Privacy (DEMO tag) · Reminders (DEMO tag).
- **SOS bar:** full-width red 72 dp button "SOS – Emergency" with DEMO tag → S14.
- Small "Type a question" text link under the hero → S05 with keyboard.
- Scrolls at Extra-large text size.

### S05 AI Chat
- **App bar:** back, "Ask Sahayak", "New chat" (↺ icon + label in overflow).
- **Empty state:** Sahayak greeting bubble + 3 suggestion chips (tap = send): "How do I make a video call?", "How to check if a message is fake?", "How do I increase text size?" (Hindi equivalents in HI).
- **Messages:** user bubbles right (light blue), Sahayak left (white, 🔊 Replay). Auto-scroll to newest.
- **Bottom bar (fixed, 96 dp):** text field (hint "Type here…") · send button (when text) · 72 dp **MicButton**.
- **States:**
  | State | Visual |
  |---|---|
  | Idle | Mic blue, label "Tap to speak" |
  | Listening | Mic red with pulsing ring, live transcript in field, label "Listening… tap to stop" |
  | Thinking | Typing bubble "Sahayak is thinking…" with 3 dots; mic disabled |
  | Speaking | Floating "■ Stop speaking" chip above bottom bar |
  | Error | `ErrorCard` inline as a Sahayak bubble with Retry (resends last message) |
- Footer caption under first AI reply: "Answers are from AI and may not be perfect."

### S06 Tutorial list ("Learn Phone")
- Search not needed (10 items). Vertical list of 10 cards (88 dp): icon, title, "5 steps".
- Tap → S07.

### S07 Tutorial step
- App bar: back, tutorial title.
- Progress: "Step 2 of 5" pill + segmented progress bar.
- `StepCard`: big icon/illustration, instruction (Body-L), optional tip box (💡) or warning box (⚠, e.g. "Never share your UPI PIN").
- Step 1 shows note: "Menu names may look a little different on your phone."
- Bottom: [◀ Previous] (outlined, hidden on step 1) · [🔊 Listen] · [Next ▶] (filled). Swipe also works.
- Last step: Next becomes "✓ Finish" → completion view: "Well done! 🎉 You learned: Turn on hotspot" + [Back to lessons] + [Ask Sahayak a question].

### S08 Scam Shield — input (DEMO)
- DemoBanner.
- Title "Is this message safe?" + text "Paste or type a message you received."
- Multiline text box (5 lines, 22 sp) + "Paste" button.
- "Try an example:" 4 chips → fill text box: *KYC update*, *Electricity bill*, *Digital arrest*, *Bank message (safe)*.
- `BigButton` "Check message" → S09.

### S09 Scam Shield — result (DEMO)
- DemoBanner.
- Result card: large icon + word — **⚠ UNSAFE – Likely scam** (red) or **✓ Looks SAFE** (green).
- "Why:" one-sentence reason.
- "Warning signs found:" 2–4 chips (e.g. *Asks to click a link*, *Creates urgency*, *Threatens to cut power*). Matching words highlighted in the original message.
- "What to do:" 3 bullet tips + **Call 1930** and **cybercrime.gov.in** (display only in demo).
- Small print: "Demonstration result using sample rules — not real scam detection."
- [Check another message] [Home].

### S10 Privacy Protection (DEMO)
- DemoBanner. Title "Keep your secrets safe".
- Explanation (2 lines): "OTPs and phone numbers are like house keys. Sahayak hides them before sending text to AI."
- 3 example cards, each: label "Before" message → toggle "Show protected" → "After" with masked parts highlighted:
  - "Your OTP is 482913…" → "Your OTP is ●●●●●●…"
  - "Call me on 9876543210" → "Call me on 98XXXXXX10"
  - "Account 123456789012, IFSC…" → "Account XXXXXXXX9012…"
- "Golden rules" box: Never share OTP · Bank never asks PIN · Don't read OTP to callers.

### S11 Reminders dashboard (DEMO)
- DemoBanner ("Demo — reminders will not actually ring").
- Segmented control: **Medicine** | **Bills**.
- "Today" list of sample cards: 💊 "Metformin 500 mg · 8:00 AM · ✓ Taken" ; "BP tablet · 9:00 PM · Upcoming"; 🧾 "Electricity bill ₹1,240 · Due 12 Dec · Pending".
- Status chips: Upcoming (blue), Taken/Paid (green), Missed/Overdue (red) — icon + word.
- Two `BigButton`s: "+ Add medicine", "+ Add bill".
- Tap card → S13.

### S12 Add reminder form (DEMO) — two variants
- **Medicine:** name (text + mic), dose (chips: ½, 1, 2 tablets), time (large time picker), days (Every day / chips Mon–Sun).
- **Bill:** bill type (chips: Electricity, Water, Phone, Gas, Other), amount (number pad), due date (date picker).
- `BigButton` "Save reminder" → snackbar "Saved for this demo only" → back to S11 with the new card on top (session only).

### S13 Reminder detail (DEMO)
- Big icon, name, time/due date, repeat, status chip. Buttons: "Mark as taken / paid" (updates chip, demo), "Delete" (confirm dialog). Note: "In the full app, Sahayak would speak this reminder aloud."

### S14 Emergency SOS (DEMO)
- DemoBanner ("Demo — no SMS is sent, no location is shared").
- Huge 200 dp red circle "SOS" + "Press and hold for 2 seconds" (circular progress fills while holding).
- "Will alert:" sample contacts list (avatar initial, name, relation, number partially masked): Rahul (Son), Priya (Daughter), Dr. Mehta.
- Location card: static illustrated map tile + "Sample location: MG Road, Bengaluru".
- "Message preview:" "I need help. My location: [map link]. — Sent by SAHAYAK".
- Release before 2 s → nothing happens ("Hold a little longer").

### S15 SOS demo confirmation
- Full-screen sheet: ✓ icon, "Demo complete", "In the real app, this message *would be sent* to: Rahul ✓, Priya ✓, Dr. Mehta ✓". Clear line: **"No message was actually sent."** [OK].

### S16 Settings
- **Language:** English / हिंदी radio cards.
- **Text size:** 3 option cards showing "Aa" at each size + live preview sentence.
- **Speech speed:** Slow / Normal + "Test voice" button.
- **Server address** (in an "Advanced" expandable): text field + "Test connection" → ✓ Connected (model name) / ✗ Not reachable.
- **About SAHAYAK:** version, team, which features are real vs demo (table), AI disclaimer.

## 5. Interaction & feedback rules
- Every tap gives visible feedback (ripple + state change ≤ 100 ms).
- Destructive actions (delete reminder, new chat) ask once with plain words.
- Snackbars stay 4 s (longer than default) and are 20 sp.
- No timeouts that close screens automatically.
- System back = in-app back everywhere; on Home, back asks "Close Sahayak?".
- Haptic tick on mic start/stop and SOS hold complete.
- Language switch applies immediately everywhere (no restart).

## 6. Hindi copy samples (key labels)
| English | हिंदी |
|---|---|
| Ask Sahayak | सहायक से पूछें |
| Tap to speak | बोलने के लिए दबाएँ |
| Listening… | सुन रहा हूँ… |
| Sahayak is thinking… | सहायक सोच रहा है… |
| Learn Phone | फ़ोन सीखें |
| Scam Shield | धोखा कवच |
| Privacy | निजता सुरक्षा |
| Reminders | याद दिलाना |
| Emergency SOS | आपातकालीन SOS |
| Previous / Next | पिछला / अगला |
| Listen | सुनें |
| Check message | संदेश जाँचें |
| Demo · sample data | डेमो · नमूना जानकारी |
| Settings | सेटिंग्स |
| Try again | फिर से कोशिश करें |
