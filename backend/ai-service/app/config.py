"""Service settings, read from environment variables (and the .env file)."""

import os
from dataclasses import dataclass
from pathlib import Path

from dotenv import load_dotenv

# Load backend/ai-service/.env no matter which folder uvicorn is started from.
SERVICE_DIR = Path(__file__).resolve().parent.parent
load_dotenv(SERVICE_DIR / ".env")


def _bool(name: str, default: bool) -> bool:
    value = os.getenv(name)
    if value is None or value.strip() == "":
        return default
    return value.strip().lower() in {"1", "true", "yes", "on"}


def _int(name: str, default: int) -> int:
    value = os.getenv(name)
    try:
        return int(value) if value and value.strip() else default
    except ValueError:
        return default


@dataclass(frozen=True)
class Settings:
    api_key: str
    llm_enabled: bool
    llm_base_url: str
    llm_api_key: str
    llm_model: str
    llm_timeout: int
    tesseract_cmd: str
    ocr_langs: str
    max_file_mb: int
    max_pages: int
    cors_origins: list[str]


def load_settings() -> Settings:
    origins = os.getenv("CORS_ORIGINS", "*").strip() or "*"
    return Settings(
        api_key=os.getenv("AI_SERVICE_API_KEY", "").strip(),
        llm_enabled=_bool("LLM_ENABLED", False),
        llm_base_url=os.getenv("LLM_BASE_URL", "https://api.openai.com/v1").strip().rstrip("/"),
        llm_api_key=os.getenv("LLM_API_KEY", "").strip(),
        llm_model=os.getenv("LLM_MODEL", "gpt-4o-mini").strip(),
        llm_timeout=_int("LLM_TIMEOUT_SECONDS", 30),
        tesseract_cmd=os.getenv("TESSERACT_CMD", "").strip(),
        ocr_langs=os.getenv("OCR_LANGS", "fra+eng").strip() or "fra+eng",
        max_file_mb=_int("MAX_FILE_MB", 10),
        max_pages=_int("MAX_PAGES", 20),
        cors_origins=[o.strip() for o in origins.split(",") if o.strip()],
    )


settings = load_settings()
