"""Text normalization and language detection (NLP helpers)."""

import re
import unicodedata

_DASHES = dict.fromkeys(map(ord, "\u2010\u2011\u2012\u2013\u2014\u2015\u2212"), "-")
_QUOTES = dict.fromkeys(map(ord, "\u2018\u2019\u201a\u201b\u2032\u00b4`"), "'")
_BULLETS = dict.fromkeys(map(ord, "\u2022\u25cf\u25aa\u25a0\u25e6\u2023\u2043\u00b7\uf0b7\uf0a7"), "\n")


# PDFs made with LaTeX (Overleaf templates) often store an accent as a separate character placed
# before the letter: "EXP´ERIENCE", "Pr´esent", "Aoˆut", "fran¸cais". These are put back together.
_SPACING_TO_COMBINING = {
    "\u00b4": "\u0301", "\u02ca": "\u0301",   # ´  acute
    "\u02cb": "\u0300", "`": "\u0300",         # `  grave
    "\u02c6": "\u0302", "^": "\u0302",         # ˆ  circumflex
    "\u00a8": "\u0308",                        # ¨  diaeresis
    "\u02dc": "\u0303", "~": "\u0303",         # ˜  tilde
    "\u02da": "\u030a", "\u02c7": "\u030c",    # ˚ ˇ
}
# Dedicated accent characters are never used alone in a CV; ASCII ` ^ ~ only before a vowel (or n for ~).
_SPACING_ACCENT_RE = re.compile(
    r"([\u00b4\u02ca\u02cb\u02c6\u00a8\u02dc\u02da\u02c7]) ?([A-Za-z\u0131])|([`^])([aeiouAEIOU\u0131])"
    r"|(~)([aeiouAEIOUnN])"
)
_CEDILLA_RE = re.compile(r"([cC]) ?\u00b8|\u00b8 ?([cC])")


def fix_spacing_accents(text: str) -> str:
    """'Pr´esent' -> 'Présent', 'EXP´ERIENCE' -> 'EXPÉRIENCE', 'fran¸cais' -> 'français'."""
    if not text:
        return text

    def compose(m: re.Match) -> str:
        mark = m.group(1) or m.group(3) or m.group(5)
        letter = m.group(2) or m.group(4) or m.group(6)
        if letter == "\u0131":  # LaTeX writes î / ï with a dotless i: "Maˆıtrise", "ma¨ıs"
            letter = "i"
        combined = unicodedata.normalize("NFC", letter + _SPACING_TO_COMBINING[mark])
        return combined if len(combined) == 1 else m.group(0)

    text = _SPACING_ACCENT_RE.sub(compose, text)
    return _CEDILLA_RE.sub(lambda m: "ç" if (m.group(1) or m.group(2)) == "c" else "Ç", text)


def strip_accents(text: str) -> str:
    decomposed = unicodedata.normalize("NFKD", text)
    return "".join(c for c in decomposed if not unicodedata.combining(c))


def clean(text: str) -> str:
    """Unify dashes, quotes, bullets and spaces, strip accents, keep case and newlines."""
    text = fix_spacing_accents(text)
    text = text.translate(_DASHES).translate(_QUOTES).translate(_BULLETS)
    text = text.replace("\u00a0", " ").replace("\t", " ")
    text = strip_accents(text)
    text = re.sub(r"[ ]{2,}", " ", text)
    text = re.sub(r"\n\s*\n+", "\n", text)
    return text.strip()


def normalize(text: str) -> str:
    """clean() + lowercase. This is the form all keyword matching runs on."""
    return clean(text).lower()


_FR_WORDS = {
    "le", "la", "les", "des", "du", "un", "une", "et", "est", "pour", "avec", "dans",
    "sur", "nous", "vous", "en", "au", "aux", "ce", "cette", "qui", "que", "par",
    "experience", "competences", "formation", "annees", "ans", "poste", "profil",
    "recherche", "maitrise", "connaissance", "connaissances", "langues", "projet",
}
_EN_WORDS = {
    "the", "and", "is", "are", "for", "with", "in", "on", "we", "you", "of", "to",
    "a", "an", "this", "that", "who", "by", "experience", "skills", "education",
    "years", "role", "job", "required", "knowledge", "languages", "project", "our",
}


def detect_language(text: str) -> str:
    """Return 'fr' or 'en' by counting very common words."""
    tokens = re.findall(r"[a-z]+", normalize(text))
    fr = sum(1 for t in tokens if t in _FR_WORDS)
    en = sum(1 for t in tokens if t in _EN_WORDS)
    return "fr" if fr > en else "en"


def word_count(text: str) -> int:
    return len(re.findall(r"\w+", text))
