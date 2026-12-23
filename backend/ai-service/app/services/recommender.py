"""Rule-based recommendations to improve the CV for a given job offer."""

import re
from dataclasses import asdict, dataclass

from .job_analyzer import JobAnalysis
from .matcher import MatchResult
from .skills_db import CATEGORY_LABELS
from .text_utils import word_count

PRIORITY_ORDER = {"high": 0, "medium": 1, "low": 2}


@dataclass
class Recommendation:
    title: str
    detail: str
    priority: str      # "high" | "medium" | "low"
    category: str      # "missing_skill" | "wording" | "experience" | "structure" | "content" | "language"
    source: str = "rules"

    def to_dict(self) -> dict:
        return asdict(self)


def _names(items: list[str], lang: str) -> str:
    if len(items) <= 1:
        return "".join(items)
    joiner = " and " if lang == "en" else " et "
    return ", ".join(items[:-1]) + joiner + items[-1]


def build_recommendations(cv_text: str, cv_language: str, sections: dict[str, str],
                          contact: dict[str, str | None], cv_years: float | None,
                          job: JobAnalysis, result: MatchResult, lang: str) -> list[Recommendation]:
    en = lang == "en"
    recs: list[Recommendation] = []

    # 1. Missing required skills, grouped by category so the list stays short.
    missing_req = [m for m in result.missing if m.importance == "required"]
    by_category: dict[str, list[str]] = {}
    for m in missing_req:
        by_category.setdefault(m.category, []).append(m.name)
    for category, names in by_category.items():
        label = CATEGORY_LABELS[category][lang]
        if en:
            recs.append(Recommendation(
                f"Add or develop: {_names(names, lang)}",
                f"The offer requires {_names(names, lang)} ({label.lower()}). If you have used "
                f"{'it' if len(names) == 1 else 'them'}, add {'it' if len(names) == 1 else 'them'} to your skills "
                "section and mention a project or task where you applied "
                f"{'it' if len(names) == 1 else 'them'}. If not, a short course or a small personal project "
                "you can show on GitHub is the fastest way to close the gap.",
                "high", "missing_skill"))
        else:
            recs.append(Recommendation(
                f"Ajoutez ou développez : {_names(names, lang)}",
                f"L'offre exige {_names(names, lang)} ({label.lower()}). Si vous "
                f"{'la maîtrisez' if len(names) == 1 else 'les maîtrisez'}, ajoutez-"
                f"{'la' if len(names) == 1 else 'les'} dans votre section Compétences et citez un projet ou une "
                "mission où vous l'avez mis en pratique. Sinon, une courte formation ou un petit projet personnel "
                "visible sur GitHub est le moyen le plus rapide de combler l'écart.",
                "high", "missing_skill"))

    # 2. Missing nice-to-have skills.
    missing_nice = [m.name for m in result.missing if m.importance == "nice_to_have"]
    if missing_nice:
        recs.append(Recommendation(
            f"Bonus skills to consider: {_names(missing_nice, lang)}" if en
            else f"Compétences bonus à envisager : {_names(missing_nice, lang)}",
            "These are not mandatory, but mentioning them (even at a beginner level) can set you apart from "
            "other candidates." if en else
            "Elles ne sont pas obligatoires, mais les mentionner (même à un niveau débutant) peut vous "
            "démarquer des autres candidats.",
            "low", "missing_skill"))

    # 3. Skills matched only by inference: name them explicitly (ATS filters look for exact words).
    for m in result.matched:
        if m.status == "inferred":
            recs.append(Recommendation(
                f"Write \"{m.name}\" explicitly" if en else f"Écrivez « {m.name} » explicitement",
                f"Your CV mentions {m.via}, which implies {m.name}, but recruiters and automatic filters (ATS) "
                f"look for the exact word used in the offer. Add \"{m.name}\" next to {m.via}." if en else
                f"Votre CV cite {m.via}, ce qui implique {m.name}, mais les recruteurs et les filtres "
                f"automatiques (ATS) cherchent le mot exact de l'offre. Ajoutez « {m.name} » à côté de {m.via}.",
                "medium", "wording"))

    # 4. Experience.
    if job.min_experience_years:
        if cv_years is None:
            recs.append(Recommendation(
                "Make your experience dates clear" if en else "Rendez vos dates d'expérience claires",
                f"The offer asks for {job.min_experience_years:g}+ years of experience. Put start and end dates "
                "(e.g. \"06/2023 - 09/2023\") on every job or internship so your experience can be measured." if en
                else f"L'offre demande {job.min_experience_years:g} an(s) d'expérience minimum. Indiquez les dates "
                "de début et de fin (ex. « 06/2023 - 09/2023 ») pour chaque poste ou stage afin que votre "
                "expérience soit mesurable.",
                "medium", "experience"))
        elif cv_years < job.min_experience_years:
            recs.append(Recommendation(
                "Highlight all relevant experience" if en else "Valorisez toute expérience pertinente",
                f"The offer asks for {job.min_experience_years:g} years and about {cv_years:g} were detected. "
                "Include internships, freelance work, end-of-studies projects and significant academic projects "
                "with dates, and describe their concrete results." if en else
                f"L'offre demande {job.min_experience_years:g} an(s) et environ {cv_years:g} ont été détectés. "
                "Ajoutez stages, missions freelance, PFE et projets académiques importants avec leurs dates, et "
                "décrivez leurs résultats concrets.",
                "medium", "experience"))

    # 5. CV quality checks.
    words = word_count(cv_text)
    if words < 200:
        recs.append(Recommendation(
            "Add more detail to your CV" if en else "Étoffez votre CV",
            f"Your CV has about {words} words. Describe each experience and project with 2-4 bullet points: "
            "what you did, which technologies you used, and the result." if en else
            f"Votre CV contient environ {words} mots. Décrivez chaque expérience et projet en 2 à 4 points : "
            "ce que vous avez fait, les technologies utilisées et le résultat obtenu.",
            "medium", "content"))
    elif words > 1100:
        recs.append(Recommendation(
            "Make your CV more concise" if en else "Rendez votre CV plus concis",
            f"Your CV has about {words} words. Aim for 1-2 pages and keep what is relevant to this offer." if en
            else f"Votre CV contient environ {words} mots. Visez 1 à 2 pages et gardez ce qui est pertinent "
            "pour cette offre.",
            "low", "content"))

    if not re.search(r"\d+\s*%|\d+\s*(users|utilisateurs|clients|k\b|x\b|fois|times)", cv_text, re.IGNORECASE):
        recs.append(Recommendation(
            "Quantify your achievements" if en else "Chiffrez vos réalisations",
            "Add numbers that show impact, e.g. \"reduced loading time by 30%\" or \"app used by 500 students\"."
            if en else
            "Ajoutez des chiffres qui montrent l'impact, ex. « temps de chargement réduit de 30 % » ou "
            "« application utilisée par 500 étudiants ».",
            "medium", "content"))

    if "skills" not in sections:
        recs.append(Recommendation(
            "Add a dedicated skills section" if en else "Ajoutez une section Compétences",
            "A clearly titled \"Skills\" section, grouped by category (languages, frameworks, tools), makes your "
            "profile easier to scan for recruiters and ATS." if en else
            "Une section « Compétences » bien titrée et organisée par catégorie (langages, frameworks, outils) "
            "rend votre profil plus lisible pour les recruteurs et les ATS.",
            "medium", "structure"))

    missing_contact = [k for k in ("email", "phone") if not contact.get(k)]
    if missing_contact:
        what = " and ".join(missing_contact) if en else " et ".join(
            {"email": "e-mail", "phone": "téléphone"}[k] for k in missing_contact)
        recs.append(Recommendation(
            "Add your contact details" if en else "Ajoutez vos coordonnées",
            f"No {what} was found at the top of your CV." if en else
            f"Aucun {what} n'a été trouvé en haut de votre CV.",
            "high", "structure"))
    if not contact.get("linkedin") and not contact.get("github"):
        recs.append(Recommendation(
            "Add LinkedIn or GitHub links" if en else "Ajoutez vos liens LinkedIn ou GitHub",
            "A GitHub link lets recruiters see your code; a LinkedIn link helps them check your background." if en
            else "Un lien GitHub permet de voir votre code ; un lien LinkedIn permet de vérifier votre parcours.",
            "low", "structure"))

    if cv_language != job.language:
        recs.append(Recommendation(
            "Match the language of the offer" if en else "Adaptez la langue du CV à l'offre",
            f"The offer is written in {'French' if job.language == 'fr' else 'English'} and your CV in "
            f"{'French' if cv_language == 'fr' else 'English'}. Consider sending a version in the offer's language."
            if en else
            f"L'offre est rédigée en {'français' if job.language == 'fr' else 'anglais'} et votre CV en "
            f"{'français' if cv_language == 'fr' else 'anglais'}. Envisagez d'envoyer une version dans la langue "
            "de l'offre.",
            "low", "language"))

    if job.title and result.score < 75:
        recs.append(Recommendation(
            "Tailor your summary to this role" if en else "Adaptez votre profil à ce poste",
            f"Open your CV with 2-3 lines aimed at \"{job.title}\", reusing the key words of the offer." if en else
            f"Commencez votre CV par 2-3 lignes ciblant le poste « {job.title} », en reprenant les mots-clés "
            "de l'offre.",
            "medium", "content"))

    recs.sort(key=lambda r: PRIORITY_ORDER[r.priority])
    return recs
