"""Optional LLM recommendations through any OpenAI-compatible chat API.

If LLM_ENABLED is false, the call fails or the answer cannot be parsed, this returns
an empty list and the service keeps the rule-based recommendations.
"""

import json
import logging
import re

import httpx

from ..config import settings
from .job_analyzer import JobAnalysis
from .matcher import MatchResult
from .recommender import Recommendation

log = logging.getLogger("cvmatch.llm")

MAX_CV_CHARS = 6000
MAX_JOB_CHARS = 4000


def llm_available() -> bool:
    local = settings.llm_base_url.startswith(("http://localhost", "http://127.0.0.1"))
    return settings.llm_enabled and bool(settings.llm_model) and (bool(settings.llm_api_key) or local)


def _prompt(cv_text: str, job_text: str, job: JobAnalysis, result: MatchResult, lang: str) -> str:
    language = "French" if lang == "fr" else "English"
    matched = ", ".join(m.name for m in result.matched) or "none"
    missing = ", ".join(f"{m.name} ({m.importance})" for m in result.missing) or "none"
    return f"""You are an expert technical recruiter helping a candidate improve their CV for one job offer.

Analysis already computed:
- Compatibility score: {result.score}/100
- Skills found in the CV that the job wants: {matched}
- Skills the job wants that are missing from the CV: {missing}
- Minimum years of experience asked: {job.min_experience_years if job.min_experience_years else "not stated"}

JOB OFFER:
\"\"\"{job_text[:MAX_JOB_CHARS]}\"\"\"

CV:
\"\"\"{cv_text[:MAX_CV_CHARS]}\"\"\"

Give 3 to 5 specific, actionable recommendations to improve THIS CV for THIS offer.
Refer to concrete content of the CV (projects, experiences, wording). Never invent experience the candidate
does not have; for missing skills, suggest how to learn or demonstrate them.
Write in {language}.
Answer ONLY with a JSON array, no other text, in this exact format:
[{{"title": "short title", "detail": "one to three sentences", "priority": "high|medium|low"}}]"""


def _parse(content: str) -> list[Recommendation]:
    content = re.sub(r"^```(?:json)?|```$", "", content.strip(), flags=re.MULTILINE).strip()
    start, end = content.find("["), content.rfind("]")
    if start == -1 or end <= start:
        return []
    items = json.loads(content[start:end + 1])
    recs = []
    for item in items[:6]:
        if not isinstance(item, dict):
            continue
        title = str(item.get("title", "")).strip()
        detail = str(item.get("detail", "")).strip()
        priority = str(item.get("priority", "medium")).strip().lower()
        if priority not in {"high", "medium", "low"}:
            priority = "medium"
        if title and detail:
            recs.append(Recommendation(title[:150], detail[:800], priority, "ai", source="llm"))
    return recs


def llm_recommendations(cv_text: str, job_text: str, job: JobAnalysis,
                        result: MatchResult, lang: str) -> tuple[list[Recommendation], str | None]:
    """Return (recommendations, error message or None)."""
    if not llm_available():
        return [], None
    headers = {"Content-Type": "application/json"}
    if settings.llm_api_key:
        headers["Authorization"] = f"Bearer {settings.llm_api_key}"
    body = {
        "model": settings.llm_model,
        "temperature": 0.3,
        "messages": [{"role": "user", "content": _prompt(cv_text, job_text, job, result, lang)}],
    }
    try:
        response = httpx.post(f"{settings.llm_base_url}/chat/completions", headers=headers,
                              json=body, timeout=settings.llm_timeout)
        response.raise_for_status()
        content = response.json()["choices"][0]["message"]["content"]
        recs = _parse(content)
        if not recs:
            return [], "The LLM answer could not be parsed."
        return recs, None
    except httpx.HTTPStatusError as exc:
        log.warning("LLM HTTP error %s: %s", exc.response.status_code, exc.response.text[:300])
        return [], f"LLM request failed with HTTP {exc.response.status_code}."
    except Exception as exc:  # network error, timeout, bad JSON...
        log.warning("LLM call failed: %s", exc)
        return [], f"LLM request failed: {type(exc).__name__}."
