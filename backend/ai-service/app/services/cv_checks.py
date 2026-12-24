"""Quality flags for an analyzed CV: shared by the API and scripts/batch_analyze.py."""

FLAG_LEGEND = {
    "LOW_TEXT": "Fewer than 150 words read: scanned CV without OCR, or an image-only CV.",
    "FEW_SKILLS": "Fewer than 5 skills found: check the extracted text; add missing skills to custom_skills.json.",
    "NO_SKILLS_SECTION": "No skills heading recognized.",
    "NO_EXPERIENCE_SECTION": "No experience heading recognized.",
    "NO_EXPERIENCE_YEARS": "No experience dates found, so experience is not scored.",
    "NO_EMAIL": "No email address found.",
    "PDF_WARNING": "The PDF reader reported a problem: see warnings.",
}


def flags_for(cv: dict, pdf_warnings: list[str] | None = None) -> list[str]:
    """cv: a dict with word_count, skills, sections_found, experience_years and contact."""
    flags = []
    if cv["word_count"] < 150:
        flags.append("LOW_TEXT")
    if len(cv["skills"]) < 5:
        flags.append("FEW_SKILLS")
    if "skills" not in cv["sections_found"]:
        flags.append("NO_SKILLS_SECTION")
    if "experience" not in cv["sections_found"]:
        flags.append("NO_EXPERIENCE_SECTION")
    if cv["experience_years"] is None:
        flags.append("NO_EXPERIENCE_YEARS")
    if not cv["contact"].get("email"):
        flags.append("NO_EMAIL")
    if pdf_warnings:
        flags.append("PDF_WARNING")
    return flags


def flag_details(flags: list[str]) -> dict[str, str]:
    return {f: FLAG_LEGEND[f] for f in flags}
