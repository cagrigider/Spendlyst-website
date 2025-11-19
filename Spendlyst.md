# Spendlyst — Simple AI-Powered Expense Tracker (iOS)

> Very detailed project markdown for the iOS V1 of Spendlyst. This doc is intended to be copy-pastable into other chats, saved in your repo, or used as the single-source-of-truth for development.

---

## 📦 Project Snapshot

**Project Title:** Spendlyst — Simple AI-Powered Expense Tracker

**Main Goal:** Build a lightweight, fast iOS expense-tracking app that uses AI to auto-categorize expenses, generate summaries, and enhance receipts, keeping development minimal for a solo developer using:
- SwiftUI
- SwiftData (local storage)
- Apple Vision (on-device OCR)
- OpenAI API (text-based categorization & summary)
- Firebase Analytics for crashes/debug logs

**Tools you said you'll use:** Cursor (development), Google Stitch (design), Supabase (optional backend), Firebase Analytics (crash/debug).

---

## 🌟 High-level Requirements (V1)

- Add expense manually or via receipt photo
- On-device OCR (Apple Vision) to extract text, amounts, dates, merchant
- One OpenAI API call per added/processed receipt to get: category, subcategory, cleaned merchant, cleaned note, tags
- All data stored locally with SwiftData; no accounts or sync (iCloud sync planned for V2)
- Free and Pro monetization tiers
- Minimal onboarding and zero-setup for users

---

## 🧩 Core Features (V1) — Detailed

### 1) Add Expense

Inputs available to user:
- Amount (required)
- Date (defaults to now)
- Optional note
- Optional merchant name
- Optional photo of receipt

Flow:
1. User taps `Add Expense`.
2. Optionally take/choose a photo. If photo chosen: run Vision OCR pipeline (on-device).
3. Gather parsed fields (amount, merchant, date, OCR text).
4. Build AI payload combining user inputs + OCR text and make a single OpenAI API call.
5. Receive JSON response; map to local model and pre-fill fields.
6. User confirms or edits fields, then Save.

Important constraints:
- AI call should be minimal (1 call for categorization + cleaning). Keep prompts small and deterministic.
- If the user has no internet or AI quota, fall back to a sensible default category `Uncategorized` and allow manual selection.


### 2) Receipt OCR (Free, On-Device)

- Use `Vision` (`VNRecognizeTextRequest`) to extract text from the receipt image.
- Apply heuristics (regex) to detect:
  - Amounts (currency-aware regex)
  - Merchant (top-left heuristics + phone/email/website detection)
  - Dates (multiple formats)
- Use the OCR output as `ocrText` in the AI payload.
- No server-side / cloud OCR: zero cost.


### 3) Home Screen

- Monthly total card (current month sum)
- Today's expenses quick list
- Recent expenses list (scrollable)
- Top 3 AI insights (short text bullets)
- Floating `Add Expense` button


### 4) Category Overview

- Pie chart using Swift Charts
- Tap a slice to navigate to category expense list
- Small AI text insight (generated from current month data)


### 5) AI Monthly Summary

- Triggered manually or automatically at the start of the month
- Key outputs:
  - Top categories (with percentage)
  - Comparison with previous month (absolute and % change)
  - Patterns & tips
  - Simple action suggestions

Implementation options:
- Generate summary on-demand with 1 OpenAI call that returns structured JSON and a short display text.
- Allow the Pro subscription to request unlimited summaries.


### 6) Local Data Storage

- All data stored locally with `SwiftData` models.
- No backend or account for V1 to keep scope small.
- Export (CSV) gated to Pro.


---

## 💰 Monetization (V1)

**Free Tier**
- Unlimited manual expenses
- 30 AI categorizations / month
- 1 AI summary / month
- Local OCR scans

**Pro Tier (Unlocks)**
- Unlimited AI categorizations
- Unlimited monthly summaries
- Unlimited receipt scans
- Additional categories & custom tags
- CSV export
- iCloud sync (V2 planned)

**Suggested Pricing**
- €14.99 lifetime (one-time)
- Or €1.49/month

**Implementation Notes**
- Use Apple In-App Purchase (non-consumable for lifetime, subscription for monthly).
- Validate purchase with StoreKit 2.
- Feature-gate AI endpoints and scanning in-app.


---

## 🛠 Tech Stack

- SwiftUI — UI implementation
- SwiftData — local persistent models
- Apple Vision — OCR `VNRecognizeTextRequest` (on-device)
- Swift Charts — Category graphs (iOS 16+)
- OpenAI API — AI categorization + summaries (text models such as `gpt-4o-mini` or `gpt-4.1-mini`)
- Firebase Analytics — crash and debug logs
- Cursor — primary dev environment
- Google Stitch — design system assets

Optional / Future
- Supabase — optional backend for remote sync if desired (V2)


---

## 🧱 Architecture & Folder Structure

```
SpendWiseAI/
 ├── Models/
 │     ├── Expense.swift
 │     ├── Category.swift
 │     └── SummaryInsight.swift
 ├── Services/
 │     ├── AIService.swift
 │     ├── VisionOCRService.swift
 │     ├── AnalyticsService.swift
 │     └── PersistenceService.swift
 ├── ViewModels/
 │     ├── ExpenseViewModel.swift
 │     ├── SummaryViewModel.swift
 │     └── HomeViewModel.swift
 ├── Views/
 │     ├── HomeView.swift
 │     ├── AddExpenseView.swift
 │     ├── CategoryOverviewView.swift
 │     ├── MonthlySummaryView.swift
 │     └── SettingsView.swift
 ├── Utils/
 │     ├── Formatting.swift
 │     ├── RegexHelpers.swift
 │     └── DateUtils.swift
 ├── Resources/
 │     ├── Assets.xcassets
 │     └── Stitch-design-pack/
 └── Tests/
       ├── Unit/
       └── UITests/
```

## Screens
For now not implement Login- Register flow but make it disable so app can work without account for now.

1. Onboarding Intro — first impression / intro slides ✅
2. Authentication Choice / Sign Up — select Apple, Google, or Email (Optional) ✅
3. Login Screen — existing users sign in (Optional) ✅
4. Forgot Password — reset flow (Optional) ✅
5. Email Sign-Up — create account manually (Optional) ✅
6. Welcome / Quick Tour — optional, after sign-up ✅
7. Dashboard / Home Screen — overview of spending, insights ✅
8. Add Expense / Income — manual entry screen ✅
9. Transactions List — all expenses and incomes ✅
10. Expense / Income Details — detail view of a single transaction ✅
11. Analytics / Insights — charts, trends, graphs ✅
12. Categories Management — add/edit categories ✅
13. Budgets Screen — set, track, and edit budgets ✅
14. Notifications / Alerts — spending alerts, reminders ✅
15. Settings / Profile — account info, preferences, logout ✅
16. Tutorial / Help / FAQ — optional guidance for users ✅

---

## 📄 Data Models (SwiftData) — Corrected & Detailed

```swift
import Foundation
import SwiftData

@Model
final class Expense {
    @Attribute(.unique) var id: UUID
    var amount: Double
    var date: Date
    var merchant: String
    var note: String
    var category: String
    var tags: [String]

    init(amount: Double,
         date: Date = .now,
         merchant: String = "",
         note: String = "",
         category: String = "Uncategorized",
         tags: [String] = []) {
        self.id = UUID()
        self.amount = amount
        self.date = date
        self.merchant = merchant
        self.note = note
        self.category = category
        self.tags = tags
    }
}
```

**Other models** (short forms):

```swift
@Model
final class Category {
    @Attribute(.unique) var id: UUID
    var name: String
    var budget: Double?
    init(name: String) { self.id = UUID(); self.name = name }
}

@Model
final class SummaryInsight {
    @Attribute(.unique) var id: UUID
    var month: Date
    var text: String
    var generatedAt: Date = .now
    init(month: Date, text: String) { self.id = UUID(); self.month = month; self.text = text }
}
```


---

## 🤖 AI Service — Request & Prompt Design

**Endpoint:** `POST https://api.openai.com/v1/chat/completions`

**Recommended models:** `gpt-4o-mini` or `gpt-4.1-mini` (text-only)

**Payload example (body)**

```json
{
  "model": "gpt-4o-mini",
  "messages": [
    {"role": "system", "content": "You are an AI that categorizes financial expenses for a personal finance app. Respond JSON only."},
    {"role": "user", "content": "{\"amount\": \"54.90\", \"merchant\": \"MC DONALDS TOKYO 34\", \"note\": \"burger receipt\", \"ocrText\": \"McDonalds Tokyo\nTotal: ¥1090\nDate: 2025-01-11\", \"date\": \"2025-01-11\"}"}
  ],
  "max_tokens": 250
}
```

**System prompt (detailed)** — Short, deterministic, strict JSON output only:

```
You are an AI that categorizes financial expenses for a personal finance app.
Your job:
- Determine the best category (Food, Groceries, Coffee, Subscription, Transport, Delivery, Shopping, Health, Rent, Other)
- Suggest a cleaned merchant name
- Rewrite the note to be short and clear
- Suggest any relevant tags (2-5 max)
Return JSON ONLY with fields: category, subcategory (optional), merchant, note, tags
Example response format:
{"category":"Food","subcategory":"Fast Food","merchant":"McDonald's","note":"Lunch meal","tags":["restaurant","lunch"]}
```

**AI Response mapping**
- Map `category` to local category model
- `merchant` → normalized merchant name
- `note` → cleaned note (store raw note as `rawNote` only if you want to keep original)
- `tags` → save as string array

**Error handling**
- If AI returns invalid JSON or fails, fallback to `Uncategorized` and increment local AI-failure metric for debugging.


---

## 👁️ OCR Pipeline (Apple Vision, On-device) — Implementation Notes

1. User takes/selects image.
2. Create `VNImageRequestHandler` and run `VNRecognizeTextRequest`.
3. Obtain recognized text blocks and order top-left → bottom-right.
4. Run helper regex to extract candidate amount(s) and date(s):
   - Amount regex should be currency-agnostic: `([\d{1,3}(?:[.,]\d{3})*(?:[.,]\d{2}))` and then prefer the largest numeric value.
   - Date regex: `\d{4}-\d{2}-\d{2}` or `\d{2}/\d{2}/\d{4}`, etc.
5. Merchant heuristics: primary text lines in the top 3 recognized lines; filter out generic words ("Total", "Tax", etc.).
6. Compose `ocrText` + extracted fields and send to AI.

**Quick Swift snippet (Vision)**

```swift
let request = VNRecognizeTextRequest { request, error in
    guard let observations = request.results as? [VNRecognizedTextObservation] else { return }
    let texts = observations.compactMap { $0.topCandidates(1).first?.string }
    let combined = texts.joined(separator: "\n")
    // run regex helpers on combined
}
request.recognitionLevel = .accurate
request.usesLanguageCorrection = true
```


---

## 🎨 UI Screens (V1) — Components & Behavior

1. **HomeView**
   - Top card: monthly total (tappable to change month)
   - Quick actions: Add Expense
   - List: Recent expenses (with small thumbnail/media if receipt exists)
   - AI insights: 3 short strings

2. **AddExpenseView**
   - Inputs: Amount (keyboard numeric), Merchant (text), Note (text), Category (picker), Photo selector
   - If photo present: show parsed merchant/amount/date + AI suggestion chips
   - Save button disabled until amount filled

3. **CategoryOverviewView**
   - Pie chart (Swift Charts), legend, list of categories sorted by spend
   - Tap category -> list expenses for category

4. **MonthlySummaryView**
   - Show AI generated summary text + small charts/trends
   - Button: regenerate summary (gated by limits)

5. **Settings**
   - Currency
   - Theme: Light / Dark / System
   - AI usage counter and quota UI
   - Upgrade to Pro


---

## 🔌 Services & Key Files (details)

- `AIService.swift`
  - Responsible for generating the OpenAI request payload
  - Handles retries/response parsing
  - Exposes `categorizeExpense(expense: ExpenseDraft) async -> CategorizationResult`

- `VisionOCRService.swift`
  - Wraps Vision APIs and returns `OCRResult` (ocrText, detectedAmount?, detectedDate?, merchantCandidate?)

- `PersistenceService.swift`
  - Thin wrapper around SwiftData operations (CRUD)

- `AnalyticsService.swift`
  - Wrap Firebase Analytics & crash logging hooks
  - Track events: `expense_added`, `ocr_scan_success`, `ai_classification_success`, `ai_classification_fail`, `summary_generated`, `purchase_pro`.

- `PurchaseService.swift`
  - StoreKit 2 implementation for subscriptions and lifetime purchase


---

## 🔒 Configuration & Secrets (Fastlane / .xcconfig guidance)

**Which values should be in Fastlane secrets (private):**
- `OPENAI_API_KEY` (must be secret)
- Firebase service account keys / Google plist (only if stored for CI) — prefer using environment-based upload
- App Store Connect API key for CI uploads
- Any Supabase private keys (if used later)

**Which values can remain in `.xcconfig`:**
- Build configurations (BUNDLE_ID, VERSION, SHORT_VERSION)
- Feature flags (non-secret booleans)
- API base URLs (non-secret), e.g. `OPENAI_BASE_URL` only if not secret

**Recommendation:**
- Move all API keys to Fastlane match / environment variables and access via `ProcessInfo.processInfo.environment` in CI/test. Locally use `.env` and keep it out of git.


---

## 📊 Analytics & Debugging (Firebase)

**Event list (minimum):**
- `expense_added` { amount, category, source: manual|ocr }
- `ocr_scan_success` { hasReceipt: bool }
- `ai_classification_success` { category }
- `ai_classification_fail` { reason }
- `summary_generated` { month }
- `purchase_pro` { payment_type }

**Crash logging:**
- Integrate Firebase Crashlytics and log contextual breadcrumbs on AI call, OCR steps.

**Local debug mode:**
- Add a Developer Settings toggle to force AI stubbing and to simulate offline mode.


---

## 🔁 Offline & Error Handling

- If the AI call fails: fallback to `Uncategorized` and show a non-blocking message to user plus a `Retry` button.
- If Vision OCR fails: allow manual entry.
- Queue AI calls in a lightweight in-memory queue for retries (do not store sensitive data in server logs).


---

## 🧪 Testing Plan

**Unit tests**
- Regex helpers for amounts & dates
- Mapping AI JSON -> CategorizationResult
- Persistence CRUD

**Integration tests**
- Vision OCR pipeline using sample images (assets in tests)
- AIService with mocked network responses

**UI tests**
- Add expense flow (manual + OCR)
- Purchase flow (StoreKit test environment)


---

## 🚀 V1 Development Roadmap — Day-by-day (Detailed)

**Day 1 — Setup & Core CRUD**
- Initialize Xcode project (iOS 17+/Swift 5.9+ recommended)
- Install dependencies (if any) and configure SwiftData
- Implement `Expense` model and basic `PersistenceService`
- Create `AddExpenseView` (basic fields) and Save/Delete flows
- Create `HomeView` with list and monthly total

**Day 2 — OCR & AI integration**
- Implement `VisionOCRService` (on-device OCR pipeline)
- Build `AIService` networking + prompt templates
- Integrate AI into `AddExpenseView` to pre-fill fields
- Implement CategoryOverview + Swift Charts

**Day 3 — Summaries, Settings & Polish**
- Implement `SummaryViewModel` + summary view UI
- Implement Settings screen with AI quota UI and currency selection
- Add basic animations and polish
- Add Analytics events

**Day 4 — Monetization & App Store Prep**
- Implement StoreKit 2 purchase flow and gating logic
- Design app icon & screenshots using Google Stitch assets
- Prepare TestFlight build and internal testing

**QA / Buffer**
- Extra 2–3 days for bug fixes, real-device testing, and AppStore review iterations.


---

## 🔭 V2 & Long-term Ideas

- iCloud sync & multi-device support
- Batch receipt scanning
- Recurring payments detection
- Auto-currency detection by location
- Export to Excel / CSV (Pro)
- Widgets & Siri shortcuts
- Supabase backend option for optional remote sync


---

## 🔧 Sample Code Snippets (Helpers)

**API call (simplified)**

```swift
struct AIService {
    let apiKey: String
    let baseURL = "https://api.openai.com/v1/chat/completions"

    func categorize(payload: [String: String]) async throws -> CategorizationResult {
        var request = URLRequest(url: URL(string: baseURL)!)
        request.httpMethod = "POST"
        request.addValue("Bearer \(apiKey)", forHTTPHeaderField: "Authorization")
        request.addValue("application/json", forHTTPHeaderField: "Content-Type")
        let body: [String: Any] = ["model": "gpt-4o-mini", "messages": [["role":"system","content":"You are an AI that categorizes financial expenses for a personal finance app. Return JSON only."], ["role":"user","content": jsonString(from: payload)]]]
        request.httpBody = try JSONSerialization.data(withJSONObject: body)

        let (data, _) = try await URLSession.shared.data(for: request)
        // parse JSON and map to CategorizationResult
    }
}
```

**Vision OCR (simplified)**

```swift
func extractText(from image: CGImage) async throws -> String {
    let request = VNRecognizeTextRequest()
    request.recognitionLevel = .accurate
    let handler = VNImageRequestHandler(cgImage: image, options: [:])
    try handler.perform([request])
    let observations = request.results as? [VNRecognizedTextObservation] ?? []
    return observations.compactMap { $0.topCandidates(1).first?.string }.joined(separator: "\n")
}
```


---

## ✅ Checklist (Before shipping V1)

- [ ] Core CRUD (Add/Edit/Delete expense)
- [ ] Vision OCR Extractor
- [ ] AIService integration + serialized prompt
- [ ] Home view + Category overview + Charts
- [ ] Monthly summary (AI)
- [ ] StoreKit 2 integration (Pro gating)
- [ ] Firebase Analytics & Crashlytics
- [ ] App icon + Screenshots
- [ ] TestFlight release & internal QA


---

## 📎 Appendix: Useful Prompts & Examples

**Prompt template (compact)**

```
System: You are an AI that categorizes financial expenses for a personal finance app. Respond JSON only.
User: {"amount":"{amount}","merchant":"{merchant}","note":"{note}","ocrText":"{ocrText}","date":"{date}"}
```

**Example AI response**

```json
{"category":"Food","subcategory":"Fast Food","merchant":"McDonald's","note":"Lunch meal","tags":["restaurant","lunch","fast-food"]}
```

---

*End of Spendlyst — iOS Project Plan*

