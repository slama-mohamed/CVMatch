"""Skill extraction, CV section detection and years-of-experience estimation."""

import re
from datetime import date

from .skills_db import IMPLIES, SKILLS
from .text_utils import clean, normalize, strip_accents


# ---------------------------------------------------------------------------
# Skill matching
# ---------------------------------------------------------------------------

def _alias_pattern(alias: str) -> str:
    # A space or hyphen in the alias matches any run of spaces, hyphens or line breaks.
    parts = [re.escape(p) for p in re.split(r"[ \-]+", alias) if p]
    return r"[\s\-]*".join(parts)


def _compile() -> list[tuple[re.Pattern, str, bool]]:
    patterns: list[tuple[re.Pattern, str, bool]] = []
    for skill, (_category, aliases, cs_aliases) in SKILLS.items():
        for alias in aliases:
            regex = r"(?<![a-z0-9+#])" + _alias_pattern(alias) + r"(?![a-z0-9+#])"
            patterns.append((re.compile(regex), skill, False))
        for alias in cs_aliases:
            # Single letters (C, R) must not be followed by "." so "John R. Smith" is not R.
            after = r"(?![A-Za-z0-9+#&'\-.])" if len(alias) == 1 else r"(?![A-Za-z0-9+#&'\-])"
            # One-letter names (C, R) are not matched after "/" or "." (URLs, paths); longer ones are ("AES/RSA").
            before = r"(?<![A-Za-z0-9+#&'\-./])" if len(alias) == 1 else r"(?<![A-Za-z0-9+#&'\-.])"
            regex = before + re.escape(alias) + after
            patterns.append((re.compile(regex), skill, True))
    return patterns


_PATTERNS = _compile()


def _matches(text: str) -> list[tuple[int, int, str]]:
    """Non-overlapping dictionary matches (start, end, skill) on already-cleaned text.

    When matches overlap ("react native" contains "react"), only the longest one is kept.
    """
    original = text
    lower = text.lower()
    if len(lower) != len(original):  # rare Unicode case: fall back to a same-length lowercase
        lower = "".join(c.lower() if len(c.lower()) == 1 else c for c in original)
    found: list[tuple[int, int, str]] = []
    for pattern, skill, case_sensitive in _PATTERNS:
        target = original if case_sensitive else lower
        for m in pattern.finditer(target):
            found.append((m.start(), m.end(), skill))

    found.sort(key=lambda f: (-(f[1] - f[0]), f[0]))  # longest first
    kept: list[tuple[int, int, str]] = []
    for start, end, skill in found:
        if any(start < k_end and end > k_start for k_start, k_end, _ in kept):
            continue
        kept.append((start, end, skill))
    kept.sort()
    return kept


def skill_spans(text: str) -> list[tuple[int, int]]:
    """Character spans of dictionary skills in `text` (text must already be clean())."""
    return [(start, end) for start, end, _ in _matches(text)]


def extract_skills(text: str) -> list[str]:
    """Return canonical skill names found in the text, in order of first appearance."""
    if not text:
        return []
    result: list[str] = []
    for _, _, skill in _matches(clean(text)):
        if skill not in result:
            result.append(skill)
    return result


def implied_closure(skills: set[str]) -> dict[str, str]:
    """Skills implied by the given ones -> the skill that implies them.

    Example: {"Spring Boot"} -> {"Spring": "Spring Boot", "Java": "Spring Boot"}.
    """
    implied: dict[str, str] = {}
    stack = [(s, s) for s in skills]
    while stack:
        source, current = stack.pop()
        for target in IMPLIES.get(current, []):
            if target not in skills and target not in implied:
                implied[target] = source
                stack.append((source, target))
    return implied


# ---------------------------------------------------------------------------
# CV sections
# ---------------------------------------------------------------------------

SECTION_HEADERS: dict[str, list[str]] = {
    "experience": [
        "experience", "experiences", "experience professionnelle", "experiences professionnelles",
        "work experience", "professional experience", "parcours professionnel", "employment history",
        "employment", "stages", "internships", "internship", "stages et experiences",
        "experiences et stages", "career", "work history",
    ],
    "education": ["formation", "formations", "education", "diplomes", "parcours academique",
                  "academic background", "cursus", "etudes"],
    "skills": ["competences", "skills", "technical skills", "competences techniques", "hard skills",
               "soft skills", "savoir-faire", "outils", "technologies", "key skills"],
    "projects": ["projets", "projects", "projets academiques", "academic projects", "projets personnels",
                 "personal projects", "realisations"],
    "languages": ["langues", "languages"],
    "certifications": ["certifications", "certificats", "certificates", "certification"],
    "summary": ["profil", "profile", "summary", "resume", "a propos", "about me", "objectif",
                "objective", "professional summary"],
    "interests": ["centres d'interet", "interests", "loisirs", "hobbies", "activites",
                  "vie associative", "activites associatives", "extracurricular activities"],
    "contact": ["contact", "coordonnees", "informations personnelles", "personal information"],
}


def _header_of(line: str) -> str | None:
    if ":" in line and line.split(":", 1)[1].strip():
        return None  # "Outils : Git, Postman" is content, not a section heading
    stripped = re.sub(r"[^a-z' ]", " ", strip_accents(line).lower())
    stripped = re.sub(r"\s+", " ", stripped).strip()
    if re.fullmatch(r"(?:[a-z] )+[a-z]", stripped):  # spaced letters: "C O M P E T E N C E S"
        stripped = stripped.replace(" ", "")
    if not stripped or len(stripped) > 45 or len(stripped.split()) > 5:
        return None
    for section, headers in SECTION_HEADERS.items():
        for header in headers:
            if stripped == header or stripped.startswith(header + " "):
                return section
    return None


def split_sections(text: str, keep_case: bool = False) -> dict[str, str]:
    """Split a CV into {section_name: text}. Text before the first header goes to 'header'.

    Text is accent-free and lowercase, unless keep_case=True (used to read skill names).
    """
    sections: dict[str, list[str]] = {"header": []}
    current = "header"
    source = clean(text) if keep_case else normalize(text)
    for line in source.split("\n"):
        section = _header_of(line)
        if section:
            current = section
            sections.setdefault(current, [])
        else:
            sections.setdefault(current, []).append(line)
    return {name: "\n".join(lines).strip() for name, lines in sections.items()}


# ---------------------------------------------------------------------------
# Years of experience
# ---------------------------------------------------------------------------

_NUMBER_WORDS = {
    "one": 1, "two": 2, "three": 3, "four": 4, "five": 5, "six": 6, "seven": 7, "eight": 8,
    "nine": 9, "ten": 10, "un": 1, "une": 1, "deux": 2, "trois": 3, "quatre": 4, "cinq": 5,
    "sept": 7, "huit": 8, "neuf": 9, "dix": 10,
}
_NUMBER_WORD_RE = re.compile(
    r"\b(" + "|".join(_NUMBER_WORDS) + r")\b(?=\s*\+?\s*(?:ans|annees|years?|yrs?)\b)"
)
_YEARS_RE = re.compile(
    r"(\d{1,2})\s*\+?\s*(?:(?:-|a|to)\s*(\d{1,2})\s*\+?\s*)?(?:ans|annees|an|years?|yrs?)\b"
)


def _words_to_digits(text: str) -> str:
    return _NUMBER_WORD_RE.sub(lambda m: str(_NUMBER_WORDS[m.group(1)]), text)


def explicit_years(text: str, first_only: bool) -> float | None:
    """Find 'X years of experience' / 'X ans d'experience' style statements.

    Returns the first lower bound (for a job offer) or the largest value (for a CV).
    """
    norm = _words_to_digits(normalize(text))
    values: list[int] = []
    for m in _YEARS_RE.finditer(norm):
        window = norm[max(0, m.start() - 40): m.end() + 40]
        if "exp" not in window:
            continue
        low = int(m.group(1))
        if 0 <= low <= 40:
            values.append(low)
            if first_only:
                break
    if not values:
        return None
    return float(values[0] if first_only else max(values))


_MONTHS = {
    "jan": 1, "janv": 1, "janvier": 1, "january": 1, "feb": 2, "fev": 2, "fevr": 2, "fevrier": 2,
    "february": 2, "mar": 3, "mars": 3, "march": 3, "apr": 4, "avr": 4, "avril": 4, "april": 4,
    "may": 5, "mai": 5, "jun": 6, "juin": 6, "june": 6, "jul": 7, "juil": 7, "juillet": 7,
    "july": 7, "aug": 8, "aou": 8, "aout": 8, "august": 8, "sep": 9, "sept": 9, "septembre": 9,
    "september": 9, "oct": 10, "octobre": 10, "october": 10, "nov": 11, "novembre": 11,
    "november": 11, "dec": 12, "decembre": 12, "december": 12,
}
_MONTH_ALT = "|".join(sorted(_MONTHS, key=len, reverse=True))
_START = rf"(?:\b(?P<sm_name>{_MONTH_ALT})\.?\s*|(?P<sm_num>\d{{1,2}})\s*[/.\-]\s*)?(?P<sy>(?:19|20)\d{{2}})"
_END = (rf"(?:(?:\b(?P<em_name>{_MONTH_ALT})\.?\s*|(?P<em_num>\d{{1,2}})\s*[/.\-]\s*)?(?P<ey>(?:19|20)\d{{2}})"
        r"|(?P<present>present|aujourd'hui|actuel|actuellement|current|currently|now|ce jour|en cours|today))")
_RANGE_RE = re.compile(_START + r"\s*(?:-|to|a|au|jusqu'a|jusqu'en|->)\s*" + _END)


def _month(name: str | None, num: str | None) -> int | None:
    if name:
        return _MONTHS.get(name)
    if num and 1 <= int(num) <= 12:
        return int(num)
    return None


def date_ranges_months(text: str, today: date | None = None) -> int:
    """Total months covered by date ranges like 'Jan 2021 - Present' (overlaps merged).

    When the end month is written (or "Present"), it counts as worked: "Jul 2026 - Aug 2026" = 2 months.
    Year-only ranges ("2020 - 2022") are counted from January to January (24 months).
    """
    today = today or date.today()
    now_index = today.year * 12 + today.month
    intervals: list[tuple[int, int]] = []
    for m in _RANGE_RE.finditer(normalize(text)):
        sy = int(m.group("sy"))
        sm = _month(m.group("sm_name"), m.group("sm_num")) or 1
        if m.group("present"):
            end = now_index + 1
        else:
            ey = int(m.group("ey"))
            em = _month(m.group("em_name"), m.group("em_num"))
            if em:
                end = ey * 12 + em + 1          # the end month itself counts
            else:
                end = ey * 12 + (12 if ey == sy else 1)
        start = sy * 12 + sm
        end = min(end, now_index + 1)
        if start > now_index or end < start or end - start > 45 * 12:
            continue
        intervals.append((start, max(end, start + 1)))

    intervals.sort()
    total = 0
    cur_start, cur_end = None, None
    for start, end in intervals:
        if cur_end is None or start > cur_end:
            if cur_end is not None:
                total += cur_end - cur_start
            cur_start, cur_end = start, end
        else:
            cur_end = max(cur_end, end)
    if cur_end is not None:
        total += cur_end - cur_start
    return total


def estimate_cv_experience(text: str, today: date | None = None) -> tuple[float | None, str]:
    """Return (years, method). method is 'explicit', 'date_ranges' or 'unknown'."""
    years = explicit_years(text, first_only=False)
    if years is not None:
        return years, "explicit"
    sections = split_sections(text)
    experience_text = sections.get("experience", "")
    if experience_text:
        months = date_ranges_months(experience_text, today)
        if months > 0:
            return round(months / 12, 1), "date_ranges"
    return None, "unknown"


# ---------------------------------------------------------------------------
# Contact details (used for CV quality tips)
# ---------------------------------------------------------------------------

_EMAIL_RE = re.compile(r"[\w.+-]+@[\w-]+(?:\.[\w-]+)+")
_PHONE_RE = re.compile(r"(?:\+|00)?\d[\d\s.\-()]{7,}\d")
_LINKEDIN_RE = re.compile(r"linkedin\.com/in/[\w\-%]+", re.IGNORECASE)
_GITHUB_RE = re.compile(r"github\.com/[\w\-]+", re.IGNORECASE)


def extract_contact(text: str) -> dict[str, str | None]:
    email = _EMAIL_RE.search(text)
    phone = None
    for m in _PHONE_RE.finditer(text):
        digits = re.sub(r"\D", "", m.group())
        # Skip date ranges such as "2019 - 2022" that look like numbers.
        if 8 <= len(digits) <= 15 and not re.fullmatch(r"((19|20)\d{2})+", digits):
            phone = m.group().strip()
            break
    linkedin = _LINKEDIN_RE.search(text)
    github = _GITHUB_RE.search(text)
    return {
        "email": email.group() if email else None,
        "phone": phone,
        "linkedin": linkedin.group() if linkedin else None,
        "github": github.group() if github else None,
    }
