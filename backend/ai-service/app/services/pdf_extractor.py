"""PDF text extraction: PyMuPDF for text PDFs, Tesseract OCR for scanned pages."""

import io
import os
import shutil
from dataclasses import dataclass, field

import pymupdf

from ..config import settings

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
            text = page.get_text("text", sort=True) or ""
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

    full_text = "\n".join(t.strip() for t in texts if t.strip())
    if not full_text.strip():
        warnings.append("No text could be extracted from this PDF.")
    return PdfText(text=full_text, pages=page_count, ocr_pages=ocr_pages, warnings=warnings)
