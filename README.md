# EraLens AI

**An AI-powered Erasmus relocation simulator.**  
Preview life abroad—budget, culture, transport, social rhythm, and your first week—before you board the plane.

---

## Vision

EraLens helps exchange students **reduce uncertainty** by turning preferences into a **personalized, cinematic “city simulation”**: structured scores, practical checklists, and emotionally intelligent storytelling—without replacing official university guidance.

---

## Problem

Students often struggle with:

- Cost-of-living reality vs expectations  
- First-week admin overload  
- Culture shock and social integration  
- Local transit habits and safety norms  

---

## Value proposition

| Benefit | How EraLens delivers |
|--------|----------------------|
| **Clarity** | Multi-axis **Era Score** + plain-language explanation |
| **Planning** | **Smart budget split** (EUR estimates + chart) + survival checklist |
| **Empathy** | **Daily life diary** scenario tuned to personality & interests |
| **Grounding** | **Culture shock alerts** + city-specific transport & social tips |

---

## Architecture

```
Flutter app  →  FastAPI (/generate-simulation)  →  Gemini (JSON)  →  validated report
                      ↘ mock fallback (stable demos)
```

- **No auth, no database** — hackathon-stable, runs locally.  
- **Pydantic** validates every request and response shape.  
- **Gemini** returns one JSON object; backend normalizes lists and numbers.  
- If the provider fails: **`source: "mock"`** + **`warning`** + realistic curated content.

---

## AI’s role

The model synthesizes **city + country + budget + duration + personality + interests + concern** into:

- Narrative sections (snapshot, culture, transport, social, safety)  
- **Five sub-scores** + **overall Era Score**  
- **Budget EUR buckets** for visualization  
- **Checklist** + **culture alerts**  
- A **second-person, cinematic day-in-the-life** paragraph  

If local facts are uncertain, the prompt asks the model to stay **student-plausible** and grounded in the curated city list.

---

## Features (product)

1. **Era Score system** — affordability, social, safety, transport, student-friendliness + overall score, explanation, strengths, watch-outs.  
2. **Daily life simulation** — diary-style immersive scenario.  
3. **Culture shock alerts** — compact warning cards.  
4. **Smart budget visualization** — rent / food / transit / social / buffer with **pie chart** (Flutter).  
5. **First-week survival checklist** — animated check rows + narrative plan.  
6. **Premium result UI** — glassmorphism panels, gradients, animated ring & progress bars.  
7. **Structured country → city** dropdowns (invalid pairs impossible in the UI; server re-validates).

---

## Setup

### Backend

```bash
cd backend
python3 -m venv .venv
source .venv/bin/activate   # Windows: .venv\Scripts\activate
pip install -r requirements.txt
cp .env.example .env
# Add GEMINI_API_KEY=... to .env (optional for mock-only demos)
python -m app.main
```

- API: `http://127.0.0.1:8000`  
- Docs: `http://127.0.0.1:8000/docs`  
- Diagnostics: `GET /health/ready` (key **configured** flag only—never the secret)

### Frontend

```bash
cd frontend
flutter create .          # once, if platform folders missing
flutter pub get
flutter run
```

- **Android emulator** → backend on host: app uses `http://10.0.2.2:8000` automatically in `form_screen.dart`.  
- **iOS simulator** → usually `http://127.0.0.1:8000`.

---

## Validation

Server-side rules include: curated **city ∈ country**, **budget 100–5000 EUR**, **duration 1–12 months**, personality enum, **1–8 interests**, concern length, and full **response schema** checks after AI generation.

---

## Fallback system

| Condition | Behavior |
|-----------|----------|
| No `GEMINI_API_KEY` | Curated **`mock`** report + warning |
| Gemini error / invalid JSON | Retries then **`mock`** + warning |
| `AI_STRICT=true` | After retries, **503** instead of mock (optional debugging) |

---

## Demo scenario

1. Open app → **Use Demo Input** (Krakow, Poland, 600 EUR, etc.).  
2. Tap **Generate** → full-screen **loading card** while the backend runs.  
3. Result: animated **Era ring**, sub-score bars, **budget pie**, **diary** block, **alerts**, **checklist**.

---

## Example response (truncated)

See `POST /generate-simulation` in `/docs` for the live schema. New fields include:

`affordability_score`, `social_life_score`, `safety_score`, `transportation_score`, `student_friendliness_score`, `score_explanation`, `strengths`, `possible_challenges`, `culture_shock_alerts`, `budget_*_estimate_eur`, `first_week_checklist`, `source`, `warning`.

---

## Future improvements (out of scope for this repo)

- Optional OpenAI provider with the same JSON contract  
- i18n (TR/EN toggle)  
- Export report as PDF  
- Cached “city packs” for fully offline demos  

---

## Manual tests

See **[TESTING.md](TESTING.md)**.

---

## License

Hackathon / portfolio use—adjust before production deployment.
