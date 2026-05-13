from typing import List, Literal, Optional

from pydantic import BaseModel, Field, field_validator, model_validator

from app.cities_data import is_valid_pair


class SimulationRequest(BaseModel):
    """Validated client payload for /generate-simulation."""

    city: str = Field(..., min_length=2, max_length=50)
    country: str = Field(..., min_length=2, max_length=50)
    monthly_budget: int = Field(..., ge=100, le=5000, description="EUR per month")
    duration_months: int = Field(..., ge=1, le=12)
    personality: Literal["introvert", "balanced", "extrovert"]
    interests: List[str] = Field(..., min_length=1, max_length=8)
    concern: str = Field(..., min_length=5, max_length=200)

    @field_validator("city", "country")
    @classmethod
    def strip_strings(cls, value: str) -> str:
        return value.strip()

    @field_validator("interests", mode="before")
    @classmethod
    def normalize_interests(cls, value: object) -> List[str]:
        if not isinstance(value, list):
            raise ValueError("Interests must be a list.")
        cleaned: List[str] = []
        for item in value:
            text = str(item).strip()
            if text:
                cleaned.append(text)
        return cleaned

    @field_validator("interests")
    @classmethod
    def each_interest_length(cls, items: List[str]) -> List[str]:
        for item in items:
            if len(item) > 80:
                raise ValueError("Each interest must be at most 80 characters.")
        return items

    @model_validator(mode="after")
    def city_must_match_country(self) -> "SimulationRequest":
        if not is_valid_pair(self.country, self.city):
            raise ValueError(
                "Selected city does not belong to the selected country. "
                "Pick a city from the list for that country."
            )
        return self


class SimulationResponse(BaseModel):
    """Full EraLens report (AI or curated fallback)."""

    city_snapshot: str
    budget_breakdown: str
    first_week_plan: str
    culture_shock: str
    transportation: str
    social_life: str
    safety_tips: str
    daily_life_scenario: str

    affordability_score: int = Field(..., ge=1, le=100)
    social_life_score: int = Field(..., ge=1, le=100)
    safety_score: int = Field(..., ge=1, le=100)
    transportation_score: int = Field(..., ge=1, le=100)
    student_friendliness_score: int = Field(..., ge=1, le=100)
    era_score: int = Field(..., ge=1, le=100)
    era_score_reason: str
    score_explanation: str
    strengths: List[str] = Field(..., min_length=2, max_length=8)
    possible_challenges: List[str] = Field(..., min_length=2, max_length=8)

    culture_shock_alerts: List[str] = Field(..., min_length=3, max_length=10)

    budget_rent_estimate_eur: int = Field(..., ge=0, le=5000)
    budget_food_estimate_eur: int = Field(..., ge=0, le=5000)
    budget_transport_estimate_eur: int = Field(..., ge=0, le=5000)
    budget_social_estimate_eur: int = Field(..., ge=0, le=5000)
    budget_emergency_estimate_eur: int = Field(..., ge=0, le=5000)

    first_week_checklist: List[str] = Field(..., min_length=5, max_length=16)

    source: Literal["ai", "mock"]
    warning: Optional[str] = None


class ValidationErrorDetail(BaseModel):
    field: str
    message: str
