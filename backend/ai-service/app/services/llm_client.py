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
from .skill_extractor import extract_skills

log = logging.getLogger("cvmatch.llm")

MAX_CV_CHARS = 6000
MAX_JOB_CHARS = 4000


def llm_available() -> bool:
    local = settings.llm_base_url.startswith(("http://localhost", "http://127.0.0.1"))
    return settings.llm_enabled and bool(settings.llm_model) and (bool(settings.llm_api_key) or local)


def _prompt(cv_text: str, job_text: str, job: JobAnalysis, result: MatchResult, lang: str,
            already_given: list[str] | None = None) -> str:
    language = "French" if lang == "fr" else "English"
    you = 'Address the candidate directly with "vous"' if lang == "fr" else 'Address the candidate directly as "you"'
    have = ", ".join(m.name for m in result.matched) or "none"
    missing = ", ".join(f"{m.name} ({m.importance})" for m in result.missing) or "none"
    given = "\n".join(f"- {t}" for t in (already_given or [])) or "- none"
    return f"""You are an expert recruiter. You are talking to the candidate about their own CV and one job offer.

Analysis already computed:
- Compatibility score: {result.score}/100
- Skills the candidate HAS that the job wants: {have}
- Skills the candidate does NOT have (missing from the CV): {missing}
- Minimum years of experience asked: {job.min_experience_years if job.min_experience_years else "not stated"}

Tips the candidate has ALREADY received (do not repeat them or say the same thing in other words):
{given}

JOB OFFER:
\"\"\"{job_text[:MAX_JOB_CHARS]}\"\"\"

CV:
\"\"\"{cv_text[:MAX_CV_CHARS]}\"\"\"

Give 3 specific recommendations that are NOT in the list above.
Rules:
1. {you}, in {language}. Never write "the candidate" / "le candidat".
2. Each recommendation must name something concrete that is written in the CV (a job, a project, a task, a
   sentence) and say how to rewrite or present it better for this offer.
3. Never tell the candidate to add, list or highlight a skill from the "does NOT have" list: they do not have it,
   and writing it on the CV would be lying. Only suggest learning it or building a small project with it.
4. Never invent facts. Do not add numbers, percentages, results, tools or tasks that are not written in the CV,
   and do not move a fact from one experience to another. When a number would help, write a placeholder
   such as "X %" or "X utilisateurs" and tell the candidate to put their real figure.
5. Keep each detail to one to three short sentences.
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


_NUMBER_RE = re.compile(r"(?<![\w.,])(\d+(?:[.,]\d+)?)(\s?(?:%|k\b|x\b))?")


def _replace_invented_numbers(text: str, cv_text: str) -> str:
    """Replace numbers that do not appear in the CV with X (the model must not invent results)."""
    cv_numbers = set(re.findall(r"\d+(?:[.,]\d+)?", cv_text))

    def fix(m: re.Match) -> str:
        return m.group(0) if m.group(1) in cv_numbers else "X" + (m.group(2) or "")

    return _NUMBER_RE.sub(fix, text)


def clean_llm_recommendations(llm_recs: list[Recommendation], rule_recs: list[Recommendation],
                              cv_text: str) -> list[Recommendation]:
    """Safety checks on the model's answer.

    - A tip about the same skill as a rule-based tip is dropped (no duplicates).
    - Numbers that are not in the CV are replaced with X (no invented results).
    """
    rule_skills = {s for r in rule_recs for s in extract_skills(r.title)}
    kept = []
    for rec in llm_recs:
        if set(extract_skills(rec.title)) & rule_skills:
            continue
        rec.title = _replace_invented_numbers(rec.title, cv_text)
        rec.detail = _replace_invented_numbers(rec.detail, cv_text)
        kept.append(rec)
    return kept


def llm_recommendations(cv_text: str, job_text: str, job: JobAnalysis, result: MatchResult, lang: str,
                        already_given: list[str] | None = None) -> tuple[list[Recommendation], str | None]:
    """Return (recommendations, error message or None)."""
    if not llm_available():
        return [], None
    headers = {"Content-Type": "application/json"}
    if settings.llm_api_key:
        headers["Authorization"] = f"Bearer {settings.llm_api_key}"
    body = {
        "model": settings.llm_model,
        "temperature": 0.3,
        "messages": [{"role": "user", "content": _prompt(cv_text, job_text, job, result, lang, already_given)}],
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
