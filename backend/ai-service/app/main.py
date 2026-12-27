"""CVMatch AI service (FastAPI).

Run from the backend/ai-service folder:
    uvicorn app.main:app --reload --port 8000
Interactive documentation: http://localhost:8000/docs
"""

import logging

from fastapi import Depends, FastAPI, File, Form, Header, HTTPException, UploadFile
from fastapi.middleware.cors import CORSMiddleware

from .config import settings
from .schemas import (CvExtractionResponse, HealthResponse, JobAnalysisResponse, JobRequest, Lang,
                      MatchResponse, TextMatchRequest)
from .services.llm_client import llm_available
from .services.pdf_extractor import PdfError, extract_pdf_text, ocr_status
from .services.pipeline import add_pdf_warning_flag, analyze_cv_text, analyze_job_text, run_match

VERSION = "1.0.0"
MIN_TEXT_CHARS = 50

logging.basicConfig(level=logging.INFO, format="%(asctime)s %(levelname)s %(name)s: %(message)s")

app = FastAPI(
    title="CVMatch AI Service",
    version=VERSION,
    description="PDF CV extraction, skill extraction, job offer analysis, compatibility score, "
                "missing skills and CV recommendations.",
)
app.add_middleware(
    CORSMiddleware,
    allow_origins=settings.cors_origins,
    allow_methods=["*"],
    allow_headers=["*"],
)




def check_api_key(x_api_key: str | None = Header(None)) -> None:
    """If AI_SERVICE_API_KEY is set, require the same value in the X-API-Key header."""
    if settings.api_key and x_api_key != settings.api_key:
        raise HTTPException(status_code=401, detail="Invalid or missing X-API-Key header.")


def read_pdf_upload(file: UploadFile) -> tuple[str, dict]:
    """Read an uploaded PDF and return (text, info). Raises clean HTTP errors."""
    max_bytes = settings.max_file_mb * 1024 * 1024
    data = file.file.read(max_bytes + 1)
    if len(data) > max_bytes:
        raise HTTPException(status_code=413, detail=f"File larger than {settings.max_file_mb} MB.")
    try:
        pdf = extract_pdf_text(data)
    except PdfError as exc:
        raise HTTPException(status_code=400, detail=str(exc)) from exc
    if len(pdf.text.strip()) < MIN_TEXT_CHARS:
        detail = "No readable text was found in this PDF."
        if pdf.warnings:
            detail += " " + " ".join(pdf.warnings)
        raise HTTPException(status_code=422, detail=detail)
    info = {"filename": file.filename, "pages": pdf.pages, "ocr_used": pdf.ocr_used,
            "ocr_pages": pdf.ocr_pages, "warnings": pdf.warnings}
    return pdf.text, info


def check_job_text(job_text: str) -> str:
    job_text = (job_text or "").strip()
    if len(job_text) < 20:
        raise HTTPException(status_code=422, detail="The job offer text is too short (minimum 20 characters).")
    return job_text


@app.get("/health", response_model=HealthResponse, tags=["system"])
def health() -> dict:
    ocr_ok, langs = ocr_status()
    return {"status": "ok", "version": VERSION, "ocr_available": ocr_ok,
            "ocr_languages": langs, "llm_enabled": llm_available()}


@app.post("/api/v1/cv/extract", response_model=CvExtractionResponse, tags=["cv"],
          dependencies=[Depends(check_api_key)],
          summary="Extract text, skills, experience and contact details from a PDF CV")
def extract_cv(file: UploadFile = File(..., description="The CV as a PDF file."),
               lang: Lang | None = Form(None)) -> dict:
    text, info = read_pdf_upload(file)
    analysis = analyze_cv_text(text, lang)
    add_pdf_warning_flag(analysis, info["warnings"])
    return {**analysis, **info, "text": text}


@app.post("/api/v1/job/analyze", response_model=JobAnalysisResponse, tags=["job"],
          dependencies=[Depends(check_api_key)],
          summary="Analyze a job offer: required / nice-to-have skills, experience, education")
def analyze_job_endpoint(request: JobRequest) -> dict:
    return analyze_job_text(check_job_text(request.text), request.lang)


@app.post("/api/v1/match", response_model=MatchResponse, tags=["match"],
          dependencies=[Depends(check_api_key)],
          summary="Full analysis: PDF CV + job offer text -> score, missing skills, recommendations")
def match_pdf(file: UploadFile = File(..., description="The CV as a PDF file."),
              job_text: str = Form(..., description="Full text of the job offer."),
              lang: Lang | None = Form(None),
              use_llm: bool = Form(True),
              include_text: bool = Form(False, description="Also return the extracted CV text (for checking).")
              ) -> dict:
    job_text = check_job_text(job_text)
    text, info = read_pdf_upload(file)
    result = run_match(text, job_text, lang, use_llm)
    add_pdf_warning_flag(result["cv"], info["warnings"])
    result["warnings"] = info["warnings"] + result["warnings"]
    result["filename"] = info["filename"]
    result["ocr_used"] = info["ocr_used"]
    result["pages"] = info["pages"]
    if include_text:
        result["text"] = text
    return result


@app.post("/api/v1/match/text", response_model=MatchResponse, tags=["match"],
          dependencies=[Depends(check_api_key)],
          summary="Full analysis from already-extracted CV text")
def match_text(request: TextMatchRequest) -> dict:
    return run_match(request.cv_text, check_job_text(request.job_text), request.lang, request.use_llm)
