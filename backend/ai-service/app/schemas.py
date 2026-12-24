"""Request and response models. They also generate the documentation at /docs."""

from typing import Literal

from pydantic import BaseModel, Field

Lang = Literal["fr", "en"]


class JobRequest(BaseModel):
    text: str = Field(..., min_length=20, description="Full text of the job offer.")
    lang: Lang | None = Field(None, description="Language of labels/recommendations. Default: offer language.")


class TextMatchRequest(BaseModel):
    cv_text: str = Field(..., min_length=20, description="Text of the CV (already extracted).")
    job_text: str = Field(..., min_length=20, description="Full text of the job offer.")
    lang: Lang | None = None
    use_llm: bool = True


class Skill(BaseModel):
    name: str
    category: str
    category_label: str


class Contact(BaseModel):
    email: str | None = None
    phone: str | None = None
    linkedin: str | None = None
    github: str | None = None


class CvSummary(BaseModel):
    language: str
    word_count: int
    skills: list[Skill]
    experience_years: float | None
    experience_method: str = Field(..., description="explicit | date_ranges | unknown")
    contact: Contact
    sections_found: list[str]
    unknown_skills: list[str] = Field(..., description="Skills found outside the dictionary (category 'other').")
    flags: list[str] = Field(..., description="Quality checks, e.g. LOW_TEXT, FEW_SKILLS, NO_EXPERIENCE_YEARS.")
    flag_details: dict[str, str] = Field(..., description="Explanation of each flag.")


class CvExtractionResponse(CvSummary):
    filename: str | None
    pages: int
    ocr_used: bool
    ocr_pages: list[int]
    skills_by_category: dict[str, list[str]]
    text: str
    warnings: list[str]


class JobAnalysisResponse(BaseModel):
    title: str | None
    language: str
    word_count: int
    required_skills: list[Skill]
    nice_to_have_skills: list[Skill]
    min_experience_years: float | None
    seniority: str | None
    education_level: str | None


class ScoreComponent(BaseModel):
    key: str
    label: str
    score: int = Field(..., ge=0, le=100)
    weight: int = Field(..., description="Weight in % of the final score.")
    detail: str


class MatchedSkill(BaseModel):
    name: str
    category: str
    importance: Literal["required", "nice_to_have"]
    match_type: Literal["exact", "inferred"]
    via: str | None = Field(None, description="For 'inferred': the CV skill that implies this one.")


class MissingSkill(BaseModel):
    name: str
    category: str
    importance: Literal["required", "nice_to_have"]


class RecommendationOut(BaseModel):
    title: str
    detail: str
    priority: Literal["high", "medium", "low"]
    category: str
    source: Literal["rules", "llm"]


class MatchResponse(BaseModel):
    score: int = Field(..., ge=0, le=100)
    level: str
    language: str
    breakdown: list[ScoreComponent]
    matched_skills: list[MatchedSkill]
    missing_skills: list[MissingSkill]
    extra_skills: list[str]
    cv: CvSummary
    job: JobAnalysisResponse
    recommendations: list[RecommendationOut]
    llm_used: bool
    llm_enabled: bool
    text_similarity_raw: float
    warnings: list[str]
    filename: str | None = None
    ocr_used: bool | None = None
    pages: int | None = None
    text: str | None = Field(None, description="Extracted CV text, only when include_text is true.")


class HealthResponse(BaseModel):
    status: str
    version: str
    ocr_available: bool
    ocr_languages: list[str]
    llm_enabled: bool
