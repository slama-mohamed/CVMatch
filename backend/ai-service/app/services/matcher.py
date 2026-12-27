"""CV vs job matching and the explainable compatibility score."""

from dataclasses import dataclass, field

from sklearn.feature_extraction.text import TfidfVectorizer
from sklearn.metrics.pairwise import cosine_similarity

from .job_analyzer import JobAnalysis
from .skill_extractor import implied_closure
from .skills_db import SKILLS, category_of
from .term_extractor import find_in_text
from .text_utils import normalize

# Base weights. Components that cannot be computed are dropped and the rest re-scaled to 100%.
WEIGHTS = {"required_skills": 0.55, "nice_to_have_skills": 0.15, "text_similarity": 0.15, "experience": 0.15}
INFERRED_CREDIT = 0.8        # credit for a skill implied by another one (MySQL -> SQL)
SIMILARITY_FULL_AT = 0.3     # a raw TF-IDF cosine of 0.3 or more counts as 100%

_STOP_WORDS = [
    # French
    "le", "la", "les", "de", "des", "du", "un", "une", "et", "en", "au", "aux", "a", "pour", "avec",
    "dans", "sur", "par", "ce", "ces", "cette", "qui", "que", "est", "sont", "nous", "vous", "votre",
    "vos", "notre", "nos", "il", "elle", "ils", "leur", "leurs", "ou", "ne", "pas", "plus", "son", "sa",
    "ses", "se", "y", "d", "l", "j", "qu", "s", "n", "c", "m", "t",
    # English
    "the", "and", "or", "of", "to", "in", "on", "for", "with", "an", "is", "are", "be", "as", "at",
    "by", "we", "you", "your", "our", "this", "that", "it", "from", "will", "can", "have", "has",
    "i", "my", "me", "their", "they", "was", "were", "been", "not",
]

LABELS = {
    "required_skills": {"en": "Required skills", "fr": "Compétences requises"},
    "nice_to_have_skills": {"en": "Nice-to-have skills", "fr": "Compétences appréciées"},
    "text_similarity": {"en": "Overall text similarity", "fr": "Similarité globale du texte"},
    "experience": {"en": "Experience", "fr": "Expérience"},
}
LEVELS = [
    (75, {"en": "Excellent match", "fr": "Excellente correspondance"}),
    (55, {"en": "Good match", "fr": "Bonne correspondance"}),
    (35, {"en": "Partial match", "fr": "Correspondance partielle"}),
    (0, {"en": "Weak match", "fr": "Correspondance faible"}),
]


@dataclass
class SkillMatch:
    name: str
    category: str
    importance: str           # "required" | "nice_to_have"
    status: str               # "exact" | "inferred" | "missing"
    via: str | None = None    # for "inferred": the CV skill that implies it


@dataclass
class MatchResult:
    score: int
    level: str
    components: list[dict] = field(default_factory=list)
    skills: list[SkillMatch] = field(default_factory=list)
    extra_skills: list[str] = field(default_factory=list)
    text_similarity_raw: float = 0.0
    warnings: list[str] = field(default_factory=list)

    @property
    def matched(self) -> list[SkillMatch]:
        return [s for s in self.skills if s.status != "missing"]

    @property
    def missing(self) -> list[SkillMatch]:
        return [s for s in self.skills if s.status == "missing"]


def text_similarity(cv_text: str, job_text: str) -> float:
    """TF-IDF cosine similarity (0..1) between CV and job, on accent-free lowercase words."""
    a, b = normalize(cv_text), normalize(job_text)
    if not a.strip() or not b.strip():
        return 0.0
    vectorizer = TfidfVectorizer(ngram_range=(1, 2), sublinear_tf=True, stop_words=_STOP_WORDS,
                                 token_pattern=r"(?u)\b[a-z0-9][a-z0-9+#.]*[a-z0-9+#]\b|\b[a-z]\b")
    try:
        matrix = vectorizer.fit_transform([a, b])
    except ValueError:  # empty vocabulary
        return 0.0
    return float(cosine_similarity(matrix[0], matrix[1])[0][0])


def _classify(job_skills: list[str], importance: str, cv: set[str], implied: dict[str, str],
              cv_text: str) -> list[SkillMatch]:
    cv_plain = {normalize(s) for s in cv}
    result = []
    for skill in job_skills:
        if skill not in SKILLS:
            # Detected outside the dictionary: look for the same words in the CV.
            found = normalize(skill) in cv_plain or find_in_text(skill, cv_text)
            result.append(SkillMatch(skill, category_of(skill), importance, "exact" if found else "missing"))
        elif skill in cv:
            result.append(SkillMatch(skill, category_of(skill), importance, "exact"))
        elif skill in implied:
            result.append(SkillMatch(skill, category_of(skill), importance, "inferred", implied[skill]))
        else:
            result.append(SkillMatch(skill, category_of(skill), importance, "missing"))
    return result


def _coverage(matches: list[SkillMatch]) -> float:
    if not matches:
        return 0.0
    points = sum(1.0 if m.status == "exact" else INFERRED_CREDIT if m.status == "inferred" else 0.0
                 for m in matches)
    return points / len(matches)


def match(cv_text: str, cv_skills: list[str], cv_years: float | None,
          job_text: str, job: JobAnalysis, lang: str) -> MatchResult:
    cv_set = set(cv_skills)
    implied = implied_closure(cv_set)
    required = _classify(job.required_skills, "required", cv_set, implied, cv_text)
    nice = _classify(job.nice_to_have_skills, "nice_to_have", cv_set, implied, cv_text)
    warnings: list[str] = []

    raw_sim = text_similarity(cv_text, job_text)
    values: dict[str, float] = {"text_similarity": min(1.0, raw_sim / SIMILARITY_FULL_AT)}
    details: dict[str, str] = {}

    n_ok = sum(1 for m in required if m.status != "missing")
    if required:
        values["required_skills"] = _coverage(required)
        details["required_skills"] = (f"{n_ok}/{len(required)} found" if lang == "en"
                                      else f"{n_ok}/{len(required)} trouvées")
    n_ok_nice = sum(1 for m in nice if m.status != "missing")
    if nice:
        values["nice_to_have_skills"] = _coverage(nice)
        details["nice_to_have_skills"] = (f"{n_ok_nice}/{len(nice)} found" if lang == "en"
                                          else f"{n_ok_nice}/{len(nice)} trouvées")
    if not required and not nice:
        warnings.append("No known skills were detected in the job offer; the score relies on text similarity"
                        " and experience only." if lang == "en" else
                        "Aucune compétence connue n'a été détectée dans l'offre ; le score repose uniquement"
                        " sur la similarité du texte et l'expérience.")

    if job.min_experience_years:
        if cv_years is not None:
            values["experience"] = min(1.0, cv_years / job.min_experience_years)
            details["experience"] = (f"{cv_years:g} / {job.min_experience_years:g} years" if lang == "en"
                                     else f"{cv_years:g} / {job.min_experience_years:g} ans")
        else:
            warnings.append("The job asks for experience, but the CV's years of experience could not be"
                            " determined, so experience is not scored." if lang == "en" else
                            "L'offre demande de l'expérience, mais la durée d'expérience du CV n'a pas pu être"
                            " déterminée ; l'expérience n'est donc pas notée.")
    details["text_similarity"] = f"cosine {raw_sim:.2f}"

    total_weight = sum(WEIGHTS[k] for k in values)
    score = sum(values[k] * WEIGHTS[k] for k in values) / total_weight if total_weight else 0.0
    score_int = int(round(score * 100))

    components = []
    for key in WEIGHTS:
        if key in values:
            components.append({
                "key": key,
                "label": LABELS[key][lang],
                "score": int(round(values[key] * 100)),
                "weight": int(round(WEIGHTS[key] / total_weight * 100)),
                "detail": details.get(key, ""),
            })
    level = next(label[lang] for threshold, label in LEVELS if score_int >= threshold)

    job_all = {normalize(s) for s in job.required_skills + job.nice_to_have_skills}
    extra = [s for s in cv_skills if normalize(s) not in job_all]

    return MatchResult(score=score_int, level=level, components=components, skills=required + nice,
                       extra_skills=extra, text_similarity_raw=round(raw_sim, 3), warnings=warnings)
