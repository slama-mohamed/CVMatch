"""Job offer analysis: required vs nice-to-have skills, experience, education level."""

import re
from dataclasses import dataclass, field

from .skill_extractor import explicit_years, extract_skills
from .term_extractor import extract_unknown_terms
from .text_utils import clean, detect_language, normalize

# Section headers that switch the following lines to "nice to have" or back to "required".
_NICE_HEADERS = [
    "nice to have", "nice-to-have", "bonus", "atouts", "atout", "un plus", "les plus",
    "competences appreciees", "competences souhaitees", "souhaite", "souhaitable", "apprecie",
    "preferred", "preferred qualifications", "pluses", "optionnel", "optional", "idealement",
    "would be a plus", "good to have",
]
_REQUIRED_HEADERS = [
    "profil recherche", "profil", "requirements", "required", "qualifications", "exigences",
    "competences requises", "competences", "must have", "must-have", "what we are looking for",
    "what we're looking for", "your profile", "vous avez", "vous etes", "missions", "responsabilites",
    "responsibilities", "skills", "required skills", "technical skills", "description du poste",
    "job description", "about the role", "votre profil", "prerequis", "who you are",
]
# Words inside a sentence that mark it as optional.
_NICE_INLINE = re.compile(
    r"\b(un plus|serait un plus|est un plus|sont un plus|apprecie|appreciee|apprecies|appreciees|"
    r"souhaite|souhaitee|souhaitable|idealement|atout|nice to have|is a plus|are a plus|a plus|"
    r"preferred|preferably|bonus|optional|optionnel|desirable|would be great|good to have|"
    r"familiarity with is|serait apprecie)\b"
)
_EDUCATION = [
    (r"\b(phd|doctorat|doctorate)\b", "PhD / Doctorate"),
    (r"\b(bac\s*\+\s*5|master|mastere|msc|ingenieur|engineering degree|diplome d'ingenieur)\b",
     "Master's / Engineering degree (Bac+5)"),
    (r"\b(bac\s*\+\s*3|licence|bachelor|bsc|bachelor's)\b", "Bachelor's (Bac+3)"),
    (r"\b(bac\s*\+\s*2|bts|dut|dsp)\b", "Bac+2"),
]
_SENIORITY = [
    (r"\b(senior|confirme|expert|lead)\b", "senior", 5.0),
    (r"\b(intermediaire|mid-level|mid level|experimente)\b", "mid", 3.0),
    (r"\b(junior|debutant|jeune diplome|graduate|entry level|entry-level|stagiaire|intern|internship|stage)\b",
     "junior", 0.0),
]


@dataclass
class JobAnalysis:
    title: str | None
    language: str
    required_skills: list[str] = field(default_factory=list)
    nice_to_have_skills: list[str] = field(default_factory=list)
    min_experience_years: float | None = None
    seniority: str | None = None
    education_level: str | None = None
    word_count: int = 0


def _header_kind(line: str) -> str | None:
    """'nice', 'required' or None. Only the part before ':' is checked, an exact match wins."""
    head = line.split(":", 1)[0] if ":" in line else line
    head = re.sub(r"[^a-z' \-]", " ", normalize(head))
    head = re.sub(r"\s+", " ", head).strip()
    if not head or len(head.split()) > 6:
        return None
    for kind, headers in (("nice", _NICE_HEADERS), ("required", _REQUIRED_HEADERS)):
        if head in headers:
            return kind
    for kind, headers in (("nice", _NICE_HEADERS), ("required", _REQUIRED_HEADERS)):
        if any(head.startswith(h + " ") for h in headers):
            return kind
    return None


def _segments(text: str) -> list[tuple[str, bool]]:
    """Split the offer into (segment, is_nice_to_have) pairs. Case is kept for skill matching."""
    segments: list[tuple[str, bool]] = []
    in_nice_section = False
    for line in clean(text).split("\n"):
        line = line.strip()
        if not line:
            continue
        kind = _header_kind(line)
        if kind:
            in_nice_section = kind == "nice"
            # A header line can carry skills too: "Un plus : Docker, Kubernetes"
            rest = line.split(":", 1)[1] if ":" in line else ""
            if rest.strip():
                segments.append((rest, in_nice_section))
            continue
        for sentence in re.split(r"(?<=[.;!?])\s+", line):
            nice = in_nice_section or bool(_NICE_INLINE.search(sentence.lower()))
            segments.append((sentence, nice))
    return segments


_ACCENTS = {"e": "[eéèêë]", "a": "[aàâä]", "i": "[iîï]", "o": "[oôö]", "u": "[uùûü]", "c": "[cç]"}


def _accent_insensitive(phrase: str) -> str:
    out = []
    for ch in phrase:
        if ch in _ACCENTS:
            out.append(_ACCENTS[ch])
        elif ch in " -":
            out.append(r"[\s\-]+")
        else:
            out.append(re.escape(ch))
    return "".join(out)


_ALL_HEADERS = sorted(set(_NICE_HEADERS + _REQUIRED_HEADERS), key=len, reverse=True)
_INLINE_HEADER_RE = re.compile(
    r"\s+(?=(?:" + "|".join(_accent_insensitive(h) for h in _ALL_HEADERS) + r")(?:\s+\w+){0,3}\s*:)",
    re.IGNORECASE,
)
_INLINE_BULLET_RE = re.compile(r"\s+(?=[-*\u2022\u2013\u2014]\s+\S)")
_GENDER_TAG_RE = re.compile(r"(\((?:h/f|f/h|m/f|f/m|m/w|w/m)\))\s+", re.IGNORECASE)


def restore_lines(text: str) -> str:
    """Put back line breaks when an offer was pasted as one line.

    Some inputs (single-line form fields, copy from some web pages) remove every line break,
    which hides section headers and bullet points. Text that already has several lines is
    returned unchanged.
    """
    text = text.replace("\r", "")
    if text.count("\n") >= 3:
        return text
    text = _GENDER_TAG_RE.sub(r"\1\n", text)
    text = _INLINE_HEADER_RE.sub("\n", text)
    text = _INLINE_BULLET_RE.sub("\n", text)
    return text


def _title(text: str) -> str | None:
    for line in text.replace("\r", "").split("\n"):
        line = line.strip(" :-*#\t\u2022\u2013\u2014")
        if 3 <= len(line) <= 80 and not line.endswith("."):
            return line
    return None


def analyze_job(text: str) -> JobAnalysis:
    text = restore_lines(text)
    norm = normalize(text)
    title = _title(text)
    skip = {title} if title else set()
    required: list[str] = []
    nice: list[str] = []
    for segment, is_nice in _segments(text):
        # Dictionary skills first, then skill-like names the dictionary does not know.
        for skill in extract_skills(segment) + extract_unknown_terms(segment, skip_lines=skip):
            if is_nice:
                if skill not in nice and skill not in required:
                    nice.append(skill)
            elif skill not in required:
                required.append(skill)
                if skill in nice:
                    nice.remove(skill)  # required wins

    years = explicit_years(text, first_only=True)
    seniority = None
    for pattern, level, default_years in _SENIORITY:
        if re.search(pattern, norm):
            seniority = level
            if years is None and default_years > 0:
                years = default_years
            break

    education = None
    for pattern, label in _EDUCATION:
        if re.search(pattern, norm):
            education = label
            break

    return JobAnalysis(
        title=title,
        language=detect_language(text),
        required_skills=required,
        nice_to_have_skills=nice,
        min_experience_years=years,
        seniority=seniority,
        education_level=education,
        word_count=len(re.findall(r"\w+", text)),
    )
