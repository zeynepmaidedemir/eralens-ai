import logging
import os
from pathlib import Path

from dotenv import load_dotenv
from fastapi import FastAPI, HTTPException
from fastapi.exceptions import RequestValidationError
from fastapi.middleware.cors import CORSMiddleware
from fastapi.responses import JSONResponse

from app.models import SimulationRequest, SimulationResponse
from app.services.ai_provider import AIProviderError, get_provider
from app.services.mock_data import build_mock_simulation

# Load `.env` from the backend folder even if uvicorn/python was started elsewhere.
_BACKEND_ROOT = Path(__file__).resolve().parent.parent
load_dotenv(_BACKEND_ROOT / ".env")

logging.basicConfig(level=logging.INFO)
logger = logging.getLogger("eralens")


app = FastAPI(title="EraLens AI API", version="1.1.0")

# Enable CORS so local Flutter/Web clients can call the API.
app.add_middleware(
    CORSMiddleware,
    allow_origins=["*"],
    allow_credentials=True,
    allow_methods=["*"],
    allow_headers=["*"],
)


@app.exception_handler(RequestValidationError)
async def validation_exception_handler(request, exc: RequestValidationError):
    """Normalize validation failures so mobile clients can render helpful messages."""

    details = []
    for error in exc.errors():
        loc_parts = [str(part) for part in error.get("loc", ()) if part not in {"body", "query", "path"}]
        field = ".".join(loc_parts) if loc_parts else "request"
        message = error.get("msg", "Invalid value.")
        if isinstance(message, str) and message.startswith("Value error, "):
            message = message[len("Value error, ") :]
        ctx_err = error.get("ctx", {}).get("error")
        if ctx_err:
            message = str(ctx_err)
        details.append({"field": field, "message": message})

    return JSONResponse(
        status_code=422,
        content={
            "error": "validation_error",
            "message": "Some fields are invalid. Please review your input.",
            "details": details,
        },
    )


@app.exception_handler(HTTPException)
async def http_exception_handler(request, exc: HTTPException):
    """Never leak stack traces or secrets—only structured, user-facing payloads."""

    if isinstance(exc.detail, dict):
        return JSONResponse(status_code=exc.status_code, content=exc.detail)
    return JSONResponse(
        status_code=exc.status_code,
        content={"error": "http_error", "message": str(exc.detail)},
    )


@app.get("/health")
def health() -> dict:
    return {"status": "ok", "service": "eralens-ai-backend"}


@app.get("/health/ready")
def health_ready() -> dict:
    """Quick diagnostics for local debugging (never exposes secrets)."""

    key_configured = bool(os.getenv("GEMINI_API_KEY", "").strip())
    return {
        "gemini_key_configured": key_configured,
        "gemini_model": os.getenv("GEMINI_MODEL", "gemini-2.5-flash"),
        "ai_provider": os.getenv("AI_PROVIDER", "gemini"),
    }


@app.post("/generate-simulation", response_model=SimulationResponse)
async def generate_simulation(payload: SimulationRequest) -> SimulationResponse:
    """
    Generate a structured Erasmus simulation.

    Error taxonomy:
    - 422 validation_error: bad user input (handled by FastAPI/Pydantic handler).
    - 200 with source=mock + warning: AI unavailable or failed (safe fallback).
    - 500 internal_error: unexpected server failure.
    """

    try:
        provider = get_provider()

        if provider is None:
            logger.info("No AI provider configured; returning mock simulation")
            return build_mock_simulation(
                payload,
                warning=(
                    "AI provider is not configured. "
                    "Showing a curated offline simulation instead."
                ),
            )

        try:
            return await provider.generate_simulation(payload)
        except AIProviderError:
            logger.warning("AI generation failed after retries")
            strict = os.getenv("AI_STRICT", "").lower() in ("1", "true", "yes")
            if strict:
                raise HTTPException(
                    status_code=503,
                    detail={
                        "error": "ai_unavailable",
                        "message": (
                            "The AI service could not generate a simulation. "
                            "Check GEMINI_API_KEY, GEMINI_MODEL, quotas, then retry."
                        ),
                    },
                ) from None
            return build_mock_simulation(
                payload,
                warning=(
                    "The AI service could not produce a response right now. "
                    "Showing a curated offline simulation instead."
                ),
            )

    except HTTPException:
        raise
    except Exception:
        logger.exception("Unexpected error while generating simulation")
        raise HTTPException(
            status_code=500,
            detail={
                "error": "internal_error",
                "message": "Something went wrong on our side. Please try again in a moment.",
            },
        ) from None


if __name__ == "__main__":
    import uvicorn

    host = os.getenv("HOST", "0.0.0.0")
    port = int(os.getenv("PORT", "8000"))
    uvicorn.run("app.main:app", host=host, port=port, reload=True)
