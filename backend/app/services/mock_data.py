import logging

from app.models import SimulationRequest, SimulationResponse

logger = logging.getLogger(__name__)


def _split_budget(budget: int) -> tuple[int, int, int, int, int]:
    """Rough student-style monthly split (EUR) for mock visualization."""

    rent = int(budget * 0.38)
    food = int(budget * 0.24)
    transport = int(budget * 0.12)
    social = int(budget * 0.13)
    emergency = max(0, budget - rent - food - transport - social)
    return rent, food, transport, social, emergency


def build_mock_simulation(
    payload: SimulationRequest,
    *,
    warning: str | None = None,
) -> SimulationResponse:
    """Curated fallback when AI is unavailable — still feels like a full report."""

    city = payload.city
    country = payload.country
    personality = payload.personality
    interests = ", ".join(payload.interests)
    budget = payload.monthly_budget
    months = payload.duration_months
    rent, food, transport, social, emergency = _split_budget(budget)

    social_hint = {
        "introvert": "choose smaller student meetups and hobby-based clubs first",
        "balanced": "mix campus events with cozy coffee chats",
        "extrovert": "join Erasmus parties and weekly group activities",
    }.get(personality, "mix structured events with spontaneous plans")

    transport_hint = {
        "Germany": "Expect punctual transit; validate tickets before boarding regional trains.",
        "France": "Metro passes are common in larger cities; validate tickets where required.",
        "Spain": "Late dinners are normal; plan transport around reduced night frequency.",
        "Italy": "Historic centers may be walkable; intercity trains vary by provider.",
        "Poland": "Affordable tickets; night buses may run less frequently on weekdays.",
    }.get(country, "Buy a student transit pass early and keep offline maps available.")

    concern_snip = payload.concern[:80] + ("..." if len(payload.concern) > 80 else "")

    affordability = min(95, 55 + min(40, budget // 80))
    social_s = 72 if personality == "extrovert" else 68 if personality == "balanced" else 62
    safety = 78
    trans_s = 74
    student_f = 80

    era = int(round((affordability + social_s + safety + trans_s + student_f) / 5))

    strengths = [
        f"{city} has a strong student ecosystem and international meetups.",
        f"Your {budget} EUR/month budget can work with shared housing discipline.",
        f"Interests ({interests}) map well to clubs and city events.",
    ]
    challenges = [
        "First 10 days feel chaotic—housing admin and jet lag stack together.",
        "Night transport frequency differs from weekends—plan return routes.",
        f"Your concern (“{concern_snip}”) needs a simple weekly plan, not willpower alone.",
    ]

    alerts = [
        "⚠️ Punctuality and queue norms may differ—observe locals in shops and transit.",
        "⚠️ Store hours can be shorter Sundays/holidays—buy basics before Sunday evening.",
        "⚠️ Student culture may feel more direct or more reserved than home—give it time.",
        "⚠️ Validate transit tickets where required—fines are real and sudden.",
    ]

    checklist = [
        "Get a student transport pass or semester ticket",
        "Buy a local SIM or eSIM and test data on campus",
        "Join official Erasmus / international student chats",
        "Register housing and note emergency exits + landlord contact",
        "Save local emergency numbers and embassy info",
        "Attend orientation or buddy meetup within 72 hours",
        "Map two safe routes home from nightlife areas",
        "Open a basic budget spreadsheet for the first month",
    ]

    daily = (
        f"It's day three in {city}, {country}. Your alarm is softer than at home—you brew cheap coffee "
        f"in the shared kitchen while someone hums along to a playlist in Polish (or Italian, or German—"
        f"you're still learning the sound of the hallway). You wrap a scarf, check your transit app, "
        f"and step into a crisp morning that smells like bakeries and diesel. Campus feels huge until "
        f"you recognize one friendly face from yesterday's intro session; you walk together, laugh at "
        f"your mispronounced street name, and realize this is the moment Erasmus stops being an idea "
        f"and becomes a life you're actually living—with {personality} energy, {interests} on your mind, "
        f"and {budget} EUR/month reminding you that adventure still needs a spreadsheet."
    )

    logger.info("Serving mock simulation for %s, %s", city, country)

    return SimulationResponse(
        city_snapshot=(
            f"{city}, {country} reads like a student city: walkable pockets, affordable eats, "
            "international crowds, and rhythms shaped by local transit and campus life. "
            "Expect curiosity, mild overwhelm, and quick wins once your first-week systems click."
        ),
        budget_breakdown=(
            f"With about {budget} EUR/month across {months} months, anchor on housing first, then food, "
            "then transit. Below is a realistic split for many shared-flat students—adjust if you land a dorm."
        ),
        first_week_plan=(
            f"First week in {city}: Day 1-2 housing + SIM + groceries. Day 3 international office. "
            "Day 4 transit pass + campus routes. Day 5-7 one social event + one quiet reset day."
        ),
        culture_shock=(
            f"Cultural adaptation in {country} often shows up in tone, timing, and expectations around "
            "meals, queues, and small talk. Use your {personality} style as a compass, not a limit."
        ),
        transportation=(
            f"{transport_hint} In {city}, keep one transit app, two backup routes, and weekend night schedules."
        ),
        social_life=(
            f"Profile ({personality}): {social_hint}. Interests: {interests}. Aim for one hobby anchor + "
            "one international meetup weekly."
        ),
        safety_tips=(
            "Split cash, keep passport scans offline, verify ride-hailing plates at night, "
            "share live location with a trusted friend on late trips."
        ),
        daily_life_scenario=daily,
        affordability_score=affordability,
        social_life_score=social_s,
        safety_score=safety,
        transportation_score=trans_s,
        student_friendliness_score=student_f,
        era_score=era,
        era_score_reason=(
            f"{era}/100: {city} fits your mobility profile when budget discipline meets early social momentum."
        ),
        score_explanation=(
            f"Affordability reflects typical shared-housing pressure at {budget} EUR/month. Social and "
            f"student-friendliness scores assume you use structured meetups aligned with {personality} energy. "
            f"Safety and transport assume you learn local norms quickly."
        ),
        strengths=strengths,
        possible_challenges=challenges,
        culture_shock_alerts=alerts,
        budget_rent_estimate_eur=rent,
        budget_food_estimate_eur=food,
        budget_transport_estimate_eur=transport,
        budget_social_estimate_eur=social,
        budget_emergency_estimate_eur=emergency,
        first_week_checklist=checklist,
        source="mock",
        warning=warning,
    )
