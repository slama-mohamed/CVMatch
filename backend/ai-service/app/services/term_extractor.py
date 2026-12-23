"""Detect skills that are NOT in the dictionary.

The dictionary cannot know every tool. This module finds extra skill names from:
  1. list-like lines:  "Outils : Git, Notion, ClickUp"  /  "Odoo, Dolibarr and Sage"
  2. cue phrases:      "maîtrise de Dolibarr", "experience with Terraform Cloud"
Words already recognized by the dictionary are removed first, so only unknown names remain.
To keep noise low, a term is kept only if it is short (1-3 words) and looks like a proper
name (starts with a capital letter or contains a digit, +, # or .), and is not a common word.
"""

import re

from .skill_extractor import skill_spans
from .text_utils import clean, normalize

_SEPARATORS = re.compile(r"\s*(?:[,;|/•·]|\s\+\s|\s&\s|\s-\s|\bet\b|\band\b|\bou\b|\bor\b)\s*", re.IGNORECASE)

# Phrases that introduce a skill: what follows them is a candidate.
_CUES = [
    "maitrise de", "maitrise du", "maitrise des", "maitrise d'", "maitrise", "bonne maitrise de",
    "connaissance de", "connaissance du", "connaissance des", "connaissance d'", "connaissances en",
    "connaissance en", "bonne connaissance de", "bonne connaissance du", "bonnes connaissances en",
    "notions de", "notions en", "notion de", "experience avec", "experience en", "experience sur",
    "experience dans", "experience de", "pratique de", "utilisation de", "utilisation du",
    "familiarite avec", "competences en", "expertise en", "expertise sur",
    "experience with", "experience in", "experience using", "knowledge of", "proficiency in",
    "proficient in", "proficient with", "familiarity with", "familiar with", "skilled in",
    "expertise in", "hands-on experience with", "working knowledge of", "use of",
    # generic links: kept only if followed by a capitalized name ("with Mailchimp", "avec Odoo")
    "with", "avec", "using", "via", "en utilisant",
]
_CUE_RE = re.compile(
    r"\b(?:" + "|".join(re.escape(c).replace(r"\ ", r"\s+") for c in sorted(_CUES, key=len, reverse=True))
    + r")\s*(?P<term>[^,;:.()\n]{2,60})",
    re.IGNORECASE,
)

# Common words that are capitalized at the start of a bullet but are not skills.
_STOP = set("""
a au aux avec bac bonne bonnes ce ces cette dans de des du en et etc il ils je la le les leur
mais moins nous on ou par pas plus pour que qui sa se ses son sur un une vous votre vos
an and are as at be by for from in is it of on or our the their this to with we you your
minimum maximum min max niveau level annee annees ans an year years mois month months
experience experiences competence competences skill skills connaissance connaissances maitrise
notions outils outil tools tool langages langage languages language logiciels logiciel
software technologies technologie technology frameworks framework environnement environment
profil profile poste role job mission missions taches tasks projet projets project projects
formation education diplome degree licence master ingenieur engineer engineering developpeur
developer developpeuse stage stagiaire intern internship equipe team client clients entreprise
company societe travail work bon bonne good strong solid excellent excellente avance advanced
basique basic base bases debutant beginner intermediaire intermediate confirme senior junior
francais anglais arabe english french arabic allemand espagnol permis
lundi mardi mercredi jeudi vendredi samedi dimanche janvier fevrier mars avril mai juin juillet
aout septembre octobre novembre decembre january february march april may june july august
september october november december present actuel aujourd'hui
concevoir developper participer realiser assurer gerer mettre rediger analyser integrer creer
contribuer maintenir accompagner suivre piloter animer design develop build manage create
maintain support ensure implement write analyze participate contribute deliver lead
autres other others divers various etc. h/f f/h m/f
data produit produits product products business ventes finance rh it tech informatique digital web
mobile design marketing commercial support operations service services management direction stock
plan run manage track drive own grow define coordinate monitor optimize prepare review test deploy
collaborate communicate conduct perform organize handle report research train assist help use
former parametrer suivre organiser preparer tester deployer optimiser superviser coordonner collaborer
travailler planifier identifier proposer definir elaborer garantir veiller etablir effectuer
the our their nos notre leurs vos ses
proficiency proficient knowledge familiarity familiar expertise fluent fluency understanding ability
capacite aptitude certification certified hands-on
""".split())

_MARK = "\u0000"  # stands for a skill the dictionary already knows

# Labelled lines that hold job/CV information, not skills ("Lieu : Tunis", "Contrat : CDI").
_INFO_LABELS = set("""
lieu localisation location ville city adresse address pays country contrat contract cdi cdd salaire salary
remuneration date debut start duree duration horaires hours teletravail remote entreprise company societe
secteur industry email mail contact telephone phone tel poste intitule title reference ref nombre
experience experiences niveau etudes diplome degree education formation langue langues languages
hobbies loisirs interets interests centres activites permis nationalite nationality age disponibilite
availability linkedin github site web avantages benefits
""".split())

_URL_OR_MAIL = re.compile(r"@|https?:|www\.|\.com\b|\.tn\b|\.fr\b")
_DATE_LIKE = re.compile(r"^(?:\d{1,2}[/.\-])?(?:19|20)\d{2}$|^\d+$")


def _mask_known(text: str) -> str:
    """Replace dictionary skills with a separator so only unknown words remain."""
    spans = skill_spans(text)
    if not spans:
        return text
    out, last = [], 0
    for start, end in sorted(spans):
        if start < last:
            continue
        out.append(text[last:start])
        out.append(_MARK)
        last = end
    out.append(text[last:])
    return "".join(out)


_LEADING = re.compile(r"^(?:(?:de la|de|du|des|la|le|les|un|une|of|the|a|an|our|nos|notre)\s+|(?:de l|d|l)')",
                      re.IGNORECASE)
_TRAILING_KNOWN = re.compile(r"\s+(?:for|pour|in|en|with|avec|on|sur|de|du|des|as|comme|via)\s+\u0000.*$",
                             re.IGNORECASE)


def _clean_term(term: str) -> str | None:
    term = _TRAILING_KNOWN.sub("", term.strip())  # "Ahrefs for SEO" -> "Ahrefs"
    if _MARK in term:  # part of a known skill ("Kafka Streams", "Odoo 17"): not a new skill
        return None
    term = term.strip(" \t-*:.()[]\"'")
    for _ in range(2):
        term = _LEADING.sub("", term).strip()
    term = re.sub(r"\s+", " ", term)
    term = re.sub(r"\s*\(.*$", "", term).strip()  # drop "(niveau avancé)" and the like
    if not term or _URL_OR_MAIL.search(term.lower()) or _DATE_LIKE.match(term):
        return None
    words = term.split(" ")
    if not 1 <= len(words) <= 3 or len(term) > 30 or len(term) < 2:
        return None
    if any(len(w) > 20 for w in words):
        return None
    plain = normalize(term)
    plain_words = plain.split(" ")
    if plain in _STOP or plain_words[0] in _STOP:
        return None
    if not re.search(r"[A-Za-z]", term):
        return None
    # Looks like a proper name: the first word has a capital letter, a digit, or + # . (C++, iPhone, S4).
    if not re.search(r"[A-Z0-9+#.]", words[0]):
        return None
    # A long capitalized phrase whose other words are lowercase is usually a sentence, not a name.
    if len(words) == 3 and not any(w[:1].isupper() or re.search(r"[0-9+#.]", w) for w in words[1:]):
        return None
    return term


def _list_items(line: str) -> list[str]:
    """Items of a list-like line, or [] if the line does not look like a list."""
    body = line.split(":", 1)[1] if ":" in line else line
    body = body.strip()
    if not body:
        return []
    masked = _mask_known(body)
    parts = [p for p in _SEPARATORS.split(masked) if p and p.strip()]
    separators = len(_SEPARATORS.findall(masked))
    label = line.split(":", 1)[0] if ":" in line else ""
    labelled = bool(label) and len(label.split()) <= 4
    if labelled and set(re.findall(r"[a-z]+", normalize(label))) & _INFO_LABELS:
        return []
    if separators == 0 and not labelled:
        return []
    if len(body.split()) > 25:  # a paragraph, not a list
        return []
    if not labelled:
        # Unlabelled line: only a real list (short items), not a sentence with commas.
        sizes = [len(p.replace(_MARK, " ").split()) for p in parts]
        if sizes and (sizes[0] > 4 or sum(1 for n in sizes if n <= 3) * 2 < len(sizes)):
            return []
    return parts


def extract_unknown_terms(text: str, skip_lines: set[str] | None = None) -> list[str]:
    """Skill-like names found in the text that the dictionary does not know, in order."""
    skip = {normalize(s) for s in (skip_lines or set())}
    found: list[str] = []
    seen: set[str] = set()

    def add(raw: str) -> None:
        term = _clean_term(raw)
        if term:
            key = normalize(term)
            if key not in seen:
                seen.add(key)
                found.append(term)

    for line in clean(text).split("\n"):
        line = line.strip(" -*\t")
        if not line or normalize(line) in skip or re.search(r"\((?:h/f|f/h|m/f|f/m)\)", line, re.I):
            continue
        for item in _list_items(line):
            add(item)
        for m in _CUE_RE.finditer(_mask_known(line)):
            # Only the first item after the cue; lists after a cue are handled above.
            first = _SEPARATORS.split(m.group("term"))[0]
            add(first)
    return found


def find_in_text(term: str, text: str) -> bool:
    """Is this (unknown) term written in the text? Accent-, case- and hyphen-insensitive."""
    words = [re.escape(w) for w in re.split(r"[\s\-]+", normalize(term)) if w]
    if not words:
        return False
    pattern = r"(?<![a-z0-9+#])" + r"[\s\-]*".join(words) + r"(?![a-z0-9+#])"
    return re.search(pattern, normalize(text)) is not None
