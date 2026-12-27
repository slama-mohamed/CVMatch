"""Glue code: CV analysis, job analysis and full matching, returning plain dicts for the API."""

from .job_analyzer import JobAnalysis, analyze_job
from .llm_client import clean_llm_recommendations, llm_available, llm_recommendations
from .matcher import match
from .recommender import build_recommendations
from .skill_extractor import estimate_cv_experience, extract_contact, extract_skills, split_sections
from .skills_db import CATEGORY_LABELS, category_of
from .cv_checks import flag_details, flags_for
from .term_extractor import extract_unknown_terms
from .text_utils import detect_language, normalize, word_count


def _skills_payload(skills: list[str], lang: str) -> list[dict]:
    return [{"name": s, "category": category_of(s), "category_label": CATEGORY_LABELS[category_of(s)][lang]}
            for s in skills]


def _by_category(skills: list[str]) -> dict[str, list[str]]:
    grouped: dict[str, list[str]] = {}
    for s in skills:
        grouped.setdefault(category_of(s), []).append(s)
    return grouped


def cv_skills_from_text(text: str) -> list[str]:
    """Dictionary skills from the whole CV + unknown skill names listed in its skills section."""
    skills = extract_skills(text)
    known = {normalize(s) for s in skills}
    known_words = " " + " ".join(known) + " "
    for term in extract_unknown_terms(split_sections(text, keep_case=True).get("skills", "")):
        # Skip pieces of skills already found ("Robot" when "Robot Structural Analysis" is known).
        if normalize(term) not in known and f" {normalize(term)} " not in known_words:
            known.add(normalize(term))
            skills.append(term)
    return skills


def resolve_lang(requested: str | None, fallback: str) -> str:
    if requested and requested.lower() in {"fr", "en"}:
        return requested.lower()
    return fallback


def analyze_cv_text(text: str, lang: str | None = None) -> dict:
    language = detect_language(text)
    out_lang = resolve_lang(lang, language)
    skills = cv_skills_from_text(text)
    sections = split_sections(text)
    years, method = estimate_cv_experience(text)
    cv = {
        "language": language,
        "word_count": word_count(text),
        "skills": _skills_payload(skills, out_lang),
        "skills_by_category": _by_category(skills),
        "experience_years": years,
        "experience_method": method,
        "contact": extract_contact(text),
        "sections_found": [s for s in sections if s != "header" and sections[s]],
    }
    return _with_checks(cv)


def _with_checks(cv: dict, pdf_warnings: list[str] | None = None) -> dict:
    """Add unknown_skills, flags and flag_details (the same checks as the batch script)."""
    cv["unknown_skills"] = [s["name"] for s in cv["skills"] if s["category"] == "other"]
    cv["flags"] = flags_for(cv, pdf_warnings)
    cv["flag_details"] = flag_details(cv["flags"])
    return cv


def add_pdf_warning_flag(cv: dict, pdf_warnings: list[str]) -> None:
    """Called by the API once the PDF warnings are known."""
    if pdf_warnings and "PDF_WARNING" not in cv["flags"]:
        cv["flags"].append("PDF_WARNING")
        cv["flag_details"] = flag_details(cv["flags"])


def job_payload(job: JobAnalysis, lang: str) -> dict:
    return {
        "title": job.title,
        "language": job.language,
        "word_count": job.word_count,
        "required_skills": _skills_payload(job.required_skills, lang),
        "nice_to_have_skills": _skills_payload(job.nice_to_have_skills, lang),
        "min_experience_years": job.min_experience_years,
        "seniority": job.seniority,
        "education_level": job.education_level,
    }


def analyze_job_text(text: str, lang: str | None = None) -> dict:
    job = analyze_job(text)
    return job_payload(job, resolve_lang(lang, job.language))


def run_match(cv_text: str, job_text: str, lang: str | None = None, use_llm: bool = True) -> dict:
    job = analyze_job(job_text)
    out_lang = resolve_lang(lang, job.language)

    cv_language = detect_language(cv_text)
    cv_skills = cv_skills_from_text(cv_text)
    sections = split_sections(cv_text)
    contact = extract_contact(cv_text)
    cv_years, years_method = estimate_cv_experience(cv_text)

    result = match(cv_text, cv_skills, cv_years, job_text, job, out_lang)
    rule_recs = build_recommendations(cv_text, cv_language, sections, contact, cv_years, job, result, out_lang)

    warnings = list(result.warnings)
    llm_recs, llm_error = ([], None)
    if use_llm:
        llm_recs, llm_error = llm_recommendations(cv_text, job_text, job, result, out_lang,
                                                 [r.title for r in rule_recs])
    llm_recs = clean_llm_recommendations(llm_recs, rule_recs, cv_text)
    if llm_error:
        warnings.append(llm_error)

    return {
        "score": result.score,
        "level": result.level,
        "language": out_lang,
        "breakdown": result.components,
        "matched_skills": [
            {"name": m.name, "category": m.category, "importance": m.importance,
             "match_type": m.status, "via": m.via}
            for m in result.matched
        ],
        "missing_skills": [
            {"name": m.name, "category": m.category, "importance": m.importance}
            for m in result.missing
        ],
        "extra_skills": result.extra_skills,
        "cv": _with_checks({
            "language": cv_language,
            "word_count": word_count(cv_text),
            "skills": _skills_payload(cv_skills, out_lang),
            "experience_years": cv_years,
            "experience_method": years_method,
            "contact": contact,
            "sections_found": [s for s in sections if s != "header" and sections[s]],
        }),
        "job": job_payload(job, out_lang),
        "recommendations": [r.to_dict() for r in llm_recs + rule_recs],
        "llm_used": bool(llm_recs),
        "llm_enabled": llm_available(),
        "text_similarity_raw": result.text_similarity_raw,
        "warnings": warnings,
    }
