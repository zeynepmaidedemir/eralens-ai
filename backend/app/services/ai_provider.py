import asyncio
import json
import logging
import os
from typing import Any, Dict, List

import httpx

from app.models import SimulationRequest, SimulationResponse

logger = logging.getLogger(__name__)


class AIProviderError(Exception):
    """Raised when an AI provider cannot return a valid structured simulation."""


class AIProvider:
    async def generate_simulation(self, payload: SimulationRequest) -> SimulationResponse:
        raise NotImplementedError


def _subscore(raw: Any, label: str) -> int:
    if isinstance(raw, bool):
        raise AIProviderError(f"Invalid {label} type")
    try:
        v = int(float(str(raw).strip().strip("%")))
    except (TypeError, ValueError) as exc:
        raise AIProviderError(f"Invalid {label}") from exc
    if v < 1 or v > 100:
        raise AIProviderError(f"{label} out of range")
    return v


def _euro_estimate(raw: Any, label: str) -> int:
    try:
        v = int(float(str(raw).strip()))
    except (TypeError, ValueError) as exc:
        raise AIProviderError(f"Invalid {label}") from exc
    if v < 0 or v > 5000:
        raise AIProviderError(f"{label} out of range")
    return v


def _as_str(val: Any, field: str) -> str:
    if val is None:
        raise AIProviderError(f"Null field: {field}")
    text = str(val).strip()
    if not text:
        raise AIProviderError(f"Empty field: {field}")
    return text


def _as_str_list(val: Any, field: str, min_len: int, max_len: int) -> List[str]:
    items: List[str] = []
    if isinstance(val, list):
        for x in val:
            s = str(x).strip()
            if s:
                items.append(s)
    elif isinstance(val, str):
        for line in val.replace("•", "\n").split("\n"):
            s = line.strip().lstrip("-* ").strip()
            if s:
                items.append(s)
    if len(items) < min_len or len(items) > max_len:
        raise AIProviderError(f"{field} must have {min_len}-{max_len} items, got {len(items)}")
    return items


def _merge_ai_payload(parsed: Dict[str, Any]) -> SimulationResponse:
    required_top = {
        "city_snapshot",
        "budget_breakdown",
        "first_week_plan",
        "culture_shock",
        "transportation",
        "social_life",
        "safety_tips",
        "daily_life_scenario",
        "era_score",
        "era_score_reason",
        "score_explanation",
    }
    missing = required_top - parsed.keys()
    if missing:
        raise AIProviderError(f"AI JSON missing keys: {sorted(missing)}")

    for sub in (
        "affordability_score",
        "social_life_score",
        "safety_score",
        "transportation_score",
        "student_friendliness_score",
    ):
        if sub not in parsed:
            raise AIProviderError(f"AI JSON missing keys: {sub}")

    for bkey in (
        "budget_rent_estimate_eur",
        "budget_food_estimate_eur",
        "budget_transport_estimate_eur",
        "budget_social_estimate_eur",
        "budget_emergency_estimate_eur",
    ):
        if bkey not in parsed:
            raise AIProviderError(f"AI JSON missing keys: {bkey}")

    if "strengths" not in parsed or "possible_challenges" not in parsed:
        raise AIProviderError("AI JSON missing strengths or possible_challenges")

    if "culture_shock_alerts" not in parsed or "first_week_checklist" not in parsed:
        raise AIProviderError("AI JSON missing culture_shock_alerts or first_week_checklist")

    era_score = _subscore(parsed["era_score"], "era_score")

    return SimulationResponse(
        city_snapshot=_as_str(parsed["city_snapshot"], "city_snapshot"),
        budget_breakdown=_as_str(parsed["budget_breakdown"], "budget_breakdown"),
        first_week_plan=_as_str(parsed["first_week_plan"], "first_week_plan"),
        culture_shock=_as_str(parsed["culture_shock"], "culture_shock"),
        transportation=_as_str(parsed["transportation"], "transportation"),
        social_life=_as_str(parsed["social_life"], "social_life"),
        safety_tips=_as_str(parsed["safety_tips"], "safety_tips"),
        daily_life_scenario=_as_str(parsed["daily_life_scenario"], "daily_life_scenario"),
        affordability_score=_subscore(parsed["affordability_score"], "affordability_score"),
        social_life_score=_subscore(parsed["social_life_score"], "social_life_score"),
        safety_score=_subscore(parsed["safety_score"], "safety_score"),
        transportation_score=_subscore(parsed["transportation_score"], "transportation_score"),
        student_friendliness_score=_subscore(
            parsed["student_friendliness_score"], "student_friendliness_score"
        ),
        era_score=era_score,
        era_score_reason=_as_str(parsed["era_score_reason"], "era_score_reason"),
        score_explanation=_as_str(parsed["score_explanation"], "score_explanation"),
        strengths=_as_str_list(parsed["strengths"], "strengths", 2, 8),
        possible_challenges=_as_str_list(parsed["possible_challenges"], "possible_challenges", 2, 8),
        culture_shock_alerts=_as_str_list(parsed["culture_shock_alerts"], "culture_shock_alerts", 3, 10),
        budget_rent_estimate_eur=_euro_estimate(parsed["budget_rent_estimate_eur"], "rent"),
        budget_food_estimate_eur=_euro_estimate(parsed["budget_food_estimate_eur"], "food"),
        budget_transport_estimate_eur=_euro_estimate(
            parsed["budget_transport_estimate_eur"], "transport"
        ),
        budget_social_estimate_eur=_euro_estimate(parsed["budget_social_estimate_eur"], "social"),
        budget_emergency_estimate_eur=_euro_estimate(
            parsed["budget_emergency_estimate_eur"], "emergency"
        ),
        first_week_checklist=_as_str_list(
            parsed["first_week_checklist"], "first_week_checklist", 5, 16
        ),
        source="ai",
        warning=None,
    )


class GeminiProvider(AIProvider):
    """
    Gemini via official google-generativeai SDK (sync API run in a worker thread).

    Falls back to REST only if the SDK is unavailable (should not happen if deps are installed).
    """

    def __init__(self, api_key: str):
        self.api_key = api_key
        self.model = os.getenv("GEMINI_MODEL", "gemini-2.5-flash").strip()
        self._max_attempts = int(os.getenv("GEMINI_MAX_RETRIES", "3"))
        try:
            import google.generativeai  # noqa: F401

            self._use_sdk = True
        except ImportError:
            self._use_sdk = False
            logger.warning(
                "Package google-generativeai not installed; using REST fallback. "
                "Run: pip install -r requirements.txt"
            )

    async def generate_simulation(self, payload: SimulationRequest) -> SimulationResponse:
        last_error: AIProviderError | None = None
        for attempt in range(self._max_attempts):
            try:
                return await self._generate_simulation_attempt(payload)
            except AIProviderError as exc:
                last_error = exc
                logger.warning(
                    "Gemini attempt %s/%s failed: %s",
                    attempt + 1,
                    self._max_attempts,
                    exc,
                )
                if attempt < self._max_attempts - 1:
                    await asyncio.sleep(0.5 * (2**attempt))
        assert last_error is not None
        raise last_error

    async def _generate_simulation_attempt(self, payload: SimulationRequest) -> SimulationResponse:
        if not self._use_sdk:
            return await self._generate_via_rest(payload)

        import google.generativeai as genai

        def _sync_call() -> str:
            try:
                genai.configure(api_key=self.api_key)
                model = genai.GenerativeModel(
                    model_name=self.model,
                    generation_config={
                        "temperature": 0.55,
                        "max_output_tokens": 8192,
                        "response_mime_type": "application/json",
                    },
                )
                prompt = _build_prompt(payload)
                response = model.generate_content(prompt)

                if getattr(response, "prompt_feedback", None) and getattr(
                    response.prompt_feedback, "block_reason", None
                ):
                    raise AIProviderError("Prompt blocked by safety filters")

                try:
                    text = response.text or ""
                except ValueError as exc:
                    raise AIProviderError("Empty or blocked model response") from exc

                if not text.strip():
                    raise AIProviderError("Empty model text")

                return text
            except AIProviderError:
                raise
            except Exception as exc:
                logger.warning("Gemini SDK error (%s): %s", type(exc).__name__, exc)
                raise AIProviderError("Gemini SDK call failed") from exc

        text = await asyncio.to_thread(_sync_call)
        parsed = _safe_json_parse(text)
        return _merge_ai_payload(parsed)

    async def _generate_via_rest(self, payload: SimulationRequest) -> SimulationResponse:
        """REST fallback (no SDK)."""

        endpoint = (
            "https://generativelanguage.googleapis.com/v1beta/models/"
            f"{self.model}:generateContent?key={self.api_key}"
        )
        prompt = _build_prompt(payload)
        body = {
            "contents": [{"parts": [{"text": prompt}]}],
            "generationConfig": {
                "temperature": 0.55,
                "maxOutputTokens": 8192,
                "responseMimeType": "application/json",
            },
        }

        async with httpx.AsyncClient(timeout=90) as client:
            response = await client.post(endpoint, json=body)

        if response.status_code >= 400:
            hint = ""
            try:
                err_json = response.json()
                err = err_json.get("error")
                if isinstance(err, dict):
                    msg = err.get("message")
                elif isinstance(err, str):
                    msg = err
                else:
                    msg = None
                if msg:
                    hint = f" ({str(msg)[:200]})"
            except Exception:  # noqa: BLE001
                pass
            logger.warning(
                "Gemini REST HTTP error %s for model=%s%s",
                response.status_code,
                self.model,
                hint,
            )
            raise AIProviderError("Gemini REST returned an error status")

        data = response.json()
        text = _extract_text_from_gemini_response(data)
        parsed = _safe_json_parse(text)
        return _merge_ai_payload(parsed)


class OpenAIProvider(AIProvider):
    """Placeholder until OpenAI structured outputs are wired."""

    async def generate_simulation(self, payload: SimulationRequest) -> SimulationResponse:
        logger.info("OpenAI provider requested but not implemented")
        raise AIProviderError("OpenAI provider is not implemented yet.")


def get_provider() -> AIProvider | None:
    provider_name = os.getenv("AI_PROVIDER", "gemini").lower()

    if provider_name == "gemini":
        api_key = os.getenv("GEMINI_API_KEY", "").strip()
        if api_key:
            return GeminiProvider(api_key)
        return None

    if provider_name == "openai":
        return OpenAIProvider()

    return None


def _extract_text_from_gemini_response(data: Dict[str, Any]) -> str:
    candidates = data.get("candidates", [])
    if not candidates:
        raise AIProviderError("Gemini response missing candidates.")

    parts = candidates[0].get("content", {}).get("parts", [])
    if not parts:
        raise AIProviderError("Gemini response missing content parts.")

    return parts[0].get("text", "")


def _safe_json_parse(text: str) -> Dict[str, Any]:
    cleaned = text.strip()

    if cleaned.startswith("```"):
        cleaned = cleaned.strip("`")
        cleaned = cleaned.replace("json", "", 1).strip()

    try:
        return json.loads(cleaned)
    except json.JSONDecodeError:
        start = cleaned.find("{")
        end = cleaned.rfind("}")
        if start != -1 and end != -1 and end > start:
            return json.loads(cleaned[start : end + 1])
        raise


def _build_prompt(payload: SimulationRequest) -> str:
    context = payload.model_dump()
    keys_block = (
        "Return ONE JSON object with EXACTLY these keys (all required):\n"
        "- city_snapshot (string)\n"
        "- budget_breakdown (string narrative)\n"
        "- first_week_plan (string)\n"
        "- culture_shock (string summary)\n"
        "- transportation (string)\n"
        "- social_life (string)\n"
        "- safety_tips (string)\n"
        "- daily_life_scenario (string): cinematic, emotionally engaging, second-person, "
        "realistic student day; mention city, country, personality, interests, budget; "
        "start like 'It's your third day in {city}...' or similar hook.\n"
        "- affordability_score, social_life_score, safety_score, transportation_score, "
        "student_friendliness_score: integers 1-100 each, grounded in that city for a student.\n"
        "- era_score: integer 1-100 overall Erasmus fit; should roughly align with the five scores.\n"
        "- era_score_reason: one punchy sentence.\n"
        "- score_explanation: 2-4 sentences tying scores to budget, duration, personality, concern.\n"
        "- strengths: array of 2-6 short strings.\n"
        "- possible_challenges: array of 2-6 short strings.\n"
        "- culture_shock_alerts: array of 3-10 short strings; each may start with '⚠️ ' "
        "(punctuality, shops, social norms, transit behavior, student culture).\n"
        "- budget_rent_estimate_eur, budget_food_estimate_eur, budget_transport_estimate_eur, "
        "budget_social_estimate_eur, budget_emergency_estimate_eur: integers EUR/month, "
        f"non-negative, should roughly sum near monthly_budget ({payload.monthly_budget}) "
        "for a typical student in that city (small rounding OK).\n"
        "- first_week_checklist: array of 5-16 actionable strings (imperative, e.g. 'Get transport card').\n"
    )
    return (
        "You are EraLens AI — an emotionally intelligent Erasmus relocation simulator.\n"
        "Voice: warm, practical, specific to the city; never generic brochure tone.\n"
        f"{keys_block}\n"
        "If you are uncertain about hyper-local facts, stay plausible and student-realistic; "
        "the city is from a curated list so prefer concrete local texture.\n\n"
        f"Student context JSON:\n{json.dumps(context, ensure_ascii=False)}"
    )
