# EraLens AI — Manual testing checklist

These scenarios assume the backend runs at `http://127.0.0.1:8000` (host) and the Flutter app uses the correct URL for the platform (`10.0.2.2` on Android emulator).

Use **Swagger UI** (`GET /docs`) or **curl** for backend-only checks.

---

## 1) Valid input (happy path)

**Steps**

1. Start backend.
2. Run Flutter app.
3. Tap **Use Demo Input**.
4. Tap **Generate EraLens Simulation**.

**Expected**

- HTTP **200** from `/generate-simulation`.
- Response includes `source` (`ai` if Gemini works and schema parses; otherwise `mock`).
- JSON includes **Era sub-scores**, **budget EUR estimates**, **checklist**, **culture_shock_alerts**, **strengths**, **possible_challenges**, **score_explanation**.
- Result screen: **animated score ring**, **progress bars**, **budget pie chart**, **diary card**, **alert strip**, **checklist** with check icons.
- If AI is unavailable, `warning` explains fallback and `source` is `mock`.

---

## 2) Empty / missing dropdown selections

**Steps**

1. Open the form without demo fill.
2. Leave **Country** unselected (or clear behavior by switching country).
3. Tap **Generate**.

**Expected**

- Inline validation messages under **Country** / **City** fields (Flutter).
- Request should not be sent until validators pass.

---

## 3) Invalid budget (client-side)

**Steps**

1. Select valid country/city.
2. Enter budget `50` or `6000`.
3. Tap **Generate**.

**Expected**

- Inline message: budget must be **100–5000**.

---

## 4) Invalid duration (client-side)

**Steps**

1. Use dropdown for duration (1–12 only).

**Expected**

- UI cannot select invalid months (dropdown constrained).

**Backend-only extra**

Send JSON with `duration_months: 0` or `13` via `/docs`.

**Expected**

- HTTP **422** with `error: "validation_error"` and `details` entries.

---

## 5) Missing API key fallback (backend)

**Steps**

1. Ensure `.env` has **no** `GEMINI_API_KEY` (or unset it).
2. Keep `AI_PROVIDER=gemini` (default).

**Expected**

- HTTP **200** with `source: "mock"` and non-empty `warning` about missing provider configuration.

---

## 6) AI provider error fallback (backend)

**Steps**

1. Set `GEMINI_API_KEY` to an invalid value **or** temporarily break the model name in code (local dev only).
2. Submit a valid request.

**Expected**

- HTTP **200** with `source: "mock"` and `warning` about AI failure.
- Server logs a warning; response contains **no API key material**.

---

## 7) Frontend connection error

**Steps**

1. Stop the backend.
2. Submit a valid form from Flutter.

**Expected**

- Friendly snackbar about being unable to reach the server.
- No crash; loading ends.

---

## 8) Backend validation error surfaced in Flutter

**Steps**

1. Use Swagger (`/docs`) is easiest to craft invalid JSON; **or** temporarily bypass client validators only if you are testing integration.

Example invalid JSON:

```json
{
  "city": "Berlin",
  "country": "Poland",
  "monthly_budget": 600,
  "duration_months": 5,
  "personality": "balanced",
  "interests": ["travel"],
  "concern": "making friends"
}
```

**Expected**

- HTTP **422** with structured `{error, message, details}`.
- If you wire the Flutter client against this response path, snackbar shows readable validation lines.

---

## 9) Country–city dropdown behavior (Flutter)

**Steps**

1. Select **Germany**.
2. Confirm city list shows **Berlin, Munich, Cologne, Aachen** only.
3. Switch country to **Poland**.
4. Confirm city resets / requires picking a Polish city.

**Expected**

- City options always belong to the selected country.
- Selecting mismatched cities via API should be blocked by backend validation if attempted.

---

## 10) Unknown / internal server error path (backend)

This should be rare in MVP.

**Steps**

1. Induce an unexpected exception inside generation logic only in a dev branch (optional).

**Expected**

- HTTP **500** with `{error:"internal_error", message:"..."}`.
- No stack traces or secrets in JSON responses.
