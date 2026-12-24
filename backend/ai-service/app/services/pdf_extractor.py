"""PDF text extraction: PyMuPDF for text PDFs, Tesseract OCR for scanned pages."""

import io
import os
import re
import shutil
from dataclasses import dataclass, field

import pymupdf

from ..config import settings
from .text_utils import fix_spacing_accents

try:
    import pytesseract
    from PIL import Image
except ImportError:  # pragma: no cover - both are in requirements.txt
    pytesseract = None
    Image = None

# A page with fewer characters than this is treated as a scanned image and sent to OCR.
MIN_CHARS_PER_PAGE = 40
OCR_DPI = 300


class PdfError(ValueError):
    """The upload is not a readable PDF."""


@dataclass
class PdfText:
    text: str
    pages: int
    ocr_pages: list[int] = field(default_factory=list)
    warnings: list[str] = field(default_factory=list)

    @property
    def ocr_used(self) -> bool:
        return bool(self.ocr_pages)


def _configure_tesseract() -> bool:
    if pytesseract is None:
        return False
    if settings.tesseract_cmd:
        pytesseract.pytesseract.tesseract_cmd = settings.tesseract_cmd
        return os.path.isfile(settings.tesseract_cmd) or shutil.which(settings.tesseract_cmd) is not None
    return shutil.which("tesseract") is not None


def ocr_status() -> tuple[bool, list[str]]:
    """(is Tesseract usable, list of installed languages)."""
    if not _configure_tesseract():
        return False, []
    try:
        return True, sorted(pytesseract.get_languages(config=""))
    except Exception:
        return False, []


def _ocr_langs(installed: list[str]) -> str | None:
    wanted = [lang for lang in settings.ocr_langs.split("+") if lang]
    usable = [lang for lang in wanted if lang in installed]
    if usable:
        return "+".join(usable)
    return "eng" if "eng" in installed else None


# ---------------------------------------------------------------------------
# Reading order: columns and wrapped lines
# ---------------------------------------------------------------------------

def _overlaps_vertically(a: tuple, b: tuple) -> bool:
    return a[1] < b[3] - 1 and b[1] < a[3] - 1


def _find_column_split(blocks: list[tuple], width: float) -> float | None:
    """x position separating two text columns, or None for a single-column page.

    A split is valid when no block crossing it sits beside text in both columns (titles above
    the columns are fine) and both sides hold a real share of the text.
    """
    total = sum(len(b[4]) for b in blocks)
    best, best_score = None, 0.0
    for x in range(int(width * 0.2), int(width * 0.8) + 1, 3):
        left = [b for b in blocks if b[2] <= x + 1]
        right = [b for b in blocks if b[0] >= x - 1]
        crossing = [b for b in blocks if b[0] < x - 1 and b[2] > x + 1]
        if any(any(_overlaps_vertically(c, b) for b in left) and any(_overlaps_vertically(c, b) for b in right)
               for c in crossing):
            continue
        left_chars, right_chars = sum(len(b[4]) for b in left), sum(len(b[4]) for b in right)
        if len(left) < 2 or len(right) < 2 or min(left_chars, right_chars) < max(120, total * 0.15):
            continue
        # The two columns must sit side by side, not one above the other.
        if not any(_overlaps_vertically(lb, rb) for lb in left for rb in right):
            continue
        gap = min([x - b[2] for b in left] + [b[0] - x for b in right])
        score = min(left_chars, right_chars) + gap * 10
        if score > best_score:
            best, best_score = float(x), score
    return best


def _ordered_blocks(page) -> list[tuple[tuple, float, float]]:
    """Text blocks in reading order, each with the left and right edges of its column."""
    blocks = [b for b in page.get_text("blocks") if b[6] == 0 and b[4].strip()]
    width = page.rect.width

    def with_edges(group: list[tuple]) -> list[tuple[tuple, float, float]]:
        if not group:
            return []
        lo, hi = min(b[0] for b in group), max(b[2] for b in group)
        return [(b, lo, hi) for b in group]

    split = _find_column_split(blocks, width) if len(blocks) >= 4 else None
    if split is None:
        return with_edges(sorted(blocks, key=lambda b: (round(b[1]), b[0])))
    left_all = [b for b in blocks if b[2] <= split + 1]
    right_all = [b for b in blocks if b[0] >= split - 1]
    l_lo, l_hi = min(b[0] for b in left_all), max(b[2] for b in left_all)
    r_lo, r_hi = min(b[0] for b in right_all), max(b[2] for b in right_all)

    ordered: list[tuple[tuple, float, float]] = []
    left: list[tuple] = []
    right: list[tuple] = []

    def flush() -> None:
        ordered.extend((b, l_lo, l_hi) for b in sorted(left, key=lambda b: b[1]))
        ordered.extend((b, r_lo, r_hi) for b in sorted(right, key=lambda b: b[1]))
        left.clear()
        right.clear()

    for b in sorted(blocks, key=lambda b: (b[1], b[0])):
        if b[2] <= split + 1:
            left.append(b)
        elif b[0] >= split - 1:
            right.append(b)
        else:  # block across both columns (title, full-width line): read it between bands
            flush()
            ordered.append((b, b[0], b[2]))
    flush()
    return ordered


_LINK_END = re.compile(r"(?:[,/&]|[a-z]-|\b(?:et|de|des|du|la|le|les|en|au|aux|and|of|the|for|with|avec|pour|ou|or|in|to))$",
                       re.IGNORECASE)
_BULLET_START = re.compile(r"[-\u2022*\u25cf\u25aa\u2013\u2014\uf0b7\uf0a7]")


def page_text(page) -> str:
    """Text of a page in reading order: column by column, with word-wrapped lines joined back."""
    words = page.get_text("words")
    if not words:
        return ""
    lines_by_block: dict[int, dict[int, list]] = {}
    for w in words:
        lines_by_block.setdefault(w[5], {}).setdefault(w[6], []).append(w)

    out: list[str] = []
    for block, col_left, col_right in _ordered_blocks(page):
        lines = [sorted(ws, key=lambda w: w[0]) for _, ws in sorted(lines_by_block.get(block[5], {}).items())]
        if not lines:
            continue
        col_width = max(col_right - col_left, 1.0)
        text = " ".join(w[4] for w in lines[0])
        for prev, cur in zip(lines, lines[1:]):
            first = cur[0]
            line = " ".join(w[4] for w in cur)
            space = (first[3] - first[1]) * 0.3
            prev_end = prev[-1][2]
            # Word wrap: the previous line was nearly full and the next word could not fit on it.
            # A capitalized next line is joined only if the previous one clearly continues
            # (ends with a comma or a linking word), so separate list lines stay separate.
            continues = bool(first[4][:1].islower() or _LINK_END.search(text))
            wrapped = ((prev_end - col_left) >= 0.6 * col_width
                       and (first[2] - first[0]) + space > col_right - prev_end
                       and not _BULLET_START.match(first[4])
                       and continues)
            if wrapped and text.endswith("-") and not text.endswith(" -"):
                text = text[:-1] + line           # "dévelop-" + "pement"
            elif wrapped:
                text += " " + line
            else:
                text += "\n" + line
        out.append(text)
    return "\n".join(out)


def extract_pdf_text(data: bytes) -> PdfText:
    if not data:
        raise PdfError("The file is empty.")
    if not data.lstrip()[:5].startswith(b"%PDF-"):
        raise PdfError("The file is not a PDF.")
    try:
        doc = pymupdf.open(stream=data, filetype="pdf")
    except Exception as exc:
        raise PdfError(f"The PDF could not be opened: {exc}") from exc

    warnings: list[str] = []
    with doc:
        if doc.needs_pass:
            raise PdfError("The PDF is password-protected.")
        page_count = doc.page_count
        if page_count == 0:
            raise PdfError("The PDF has no pages.")
        if page_count > settings.max_pages:
            warnings.append(f"Only the first {settings.max_pages} of {page_count} pages were read.")

        ocr_ok, installed = None, []
        texts: list[str] = []
        ocr_pages: list[int] = []
        for index in range(min(page_count, settings.max_pages)):
            page = doc[index]
            text = page_text(page)
            if len(text.strip()) < MIN_CHARS_PER_PAGE:
                if ocr_ok is None:
                    ocr_ok, installed = ocr_status()
                    if not ocr_ok:
                        warnings.append(
                            "Some pages look scanned, but Tesseract OCR is not installed, "
                            "so their text could not be read."
                        )
                langs = _ocr_langs(installed) if ocr_ok else None
                if langs:
                    pix = page.get_pixmap(dpi=OCR_DPI)
                    image = Image.open(io.BytesIO(pix.tobytes("png")))
                    ocr_text = pytesseract.image_to_string(image, lang=langs)
                    if len(ocr_text.strip()) > len(text.strip()):
                        text = ocr_text
                        ocr_pages.append(index + 1)
            texts.append(text)

    full_text = fix_spacing_accents("\n".join(t.strip() for t in texts if t.strip()))
    if not full_text.strip():
        warnings.append("No text could be extracted from this PDF.")
    return PdfText(text=full_text, pages=page_count, ocr_pages=ocr_pages, warnings=warnings)
