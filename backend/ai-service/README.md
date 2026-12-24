# CVMatch AI Service (Python / FastAPI)

The AI part of CVMatch. It receives a PDF CV and a job offer and returns:

- the text of the CV (text PDFs, and scanned PDFs through OCR)
- the skills found in the CV (French and English)
- the analysis of the job offer (required skills, nice-to-have skills, experience, education)
- an explainable compatibility score (0–100) with its breakdown
- matched and missing skills
- recommendations to improve the CV (rule-based, plus an optional LLM)

Spring Boot calls this service; Flutter never calls it directly.

```
Flutter ──> Spring Boot (:8080) ──> AI service (:8000)
                 │
               MySQL
```

---

## 1. Requirements

| Tool | Version | Needed for |
|---|---|---|
| Python | 3.11 to 3.14 (tested on 3.12, 3.13 and 3.14) | everything |
| Tesseract OCR | 5.x, with French and English data | scanned PDFs only (optional) |

Without Tesseract the service still works for normal (text) PDFs; scanned PDFs return a clear error.

## 2. Setup

All commands run from this folder: `backend/ai-service`.

**Windows (PowerShell)**

```powershell
py -3.12 -m venv .venv
.\.venv\Scripts\Activate.ps1
python -m pip install --upgrade pip
pip install -r requirements.txt
copy .env.example .env
```

If PowerShell says *running scripts is disabled*, run this once, then activate again:

```powershell
Set-ExecutionPolicy -Scope CurrentUser RemoteSigned
```

**macOS / Linux**

```bash
python3 -m venv .venv
source .venv/bin/activate
python -m pip install --upgrade pip
pip install -r requirements.txt
cp .env.example .env
```

### Tesseract (optional, for scanned PDFs)

- **Windows:** install from the UB Mannheim build (https://github.com/UB-Mannheim/tesseract/wiki).
  During installation open *Additional language data* and tick **French**. Then put this line in `.env`:
  `TESSERACT_CMD=C:\Program Files\Tesseract-OCR\tesseract.exe`
- **macOS:** `brew install tesseract tesseract-lang`
- **Ubuntu/Debian:** `sudo apt install tesseract-ocr tesseract-ocr-fra`

## 3. Run

```bash
uvicorn app.main:app --reload --port 8000
```

- Health check: http://localhost:8000/health (shows whether OCR and the LLM are available)
- Interactive docs (try every endpoint in the browser): http://localhost:8000/docs

To reach it from another device on your network, add `--host 0.0.0.0`.

## 4. Tests

```bash
pytest
```

All tests should pass. The OCR test is skipped automatically if Tesseract is not installed.

---

## 5. API

If `AI_SERVICE_API_KEY` is set in `.env`, every `/api/v1/...` call must send the header
`X-API-Key: <that value>`. Leave it empty during development.

| Method | Path | Body | Returns |
|---|---|---|---|
| GET | `/health` | – | status, OCR and LLM availability |
| POST | `/api/v1/cv/extract` | multipart: `file` (PDF), optional `lang` | CV text, skills, experience, contact, sections |
| POST | `/api/v1/job/analyze` | JSON: `{"text": "...", "lang": "fr"}` | required / nice-to-have skills, years, education |
| POST | `/api/v1/match` | multipart: `file` (PDF), `job_text`, optional `lang`, `use_llm` | **full analysis** (main endpoint) |
| POST | `/api/v1/match/text` | JSON: `{"cv_text", "job_text", "lang", "use_llm"}` | full analysis from text |

`lang` is `fr` or `en` and sets the language of labels and recommendations.
If omitted, the language of the job offer is used.

**Errors:** `400` not a PDF / corrupted / password-protected · `401` wrong API key ·
`413` file larger than `MAX_FILE_MB` · `422` no readable text, or job text shorter than 20 characters.
The body is always `{"detail": "message"}`.

### Example

```bash
curl -X POST http://localhost:8000/api/v1/match \
  -F "file=@samples/cv_fr_flutter.pdf" \
  -F "job_text=<samples/job_fr_flutter.txt"
```

### Response of `/api/v1/match` (shortened)

```json
{
  "score": 78,
  "level": "Excellente correspondance",
  "language": "fr",
  "breakdown": [
    {"key": "required_skills", "label": "Compétences requises", "score": 97, "weight": 55, "detail": "7/7 trouvées"},
    {"key": "nice_to_have_skills", "label": "Compétences appréciées", "score": 25, "weight": 15, "detail": "1/4 trouvées"},
    {"key": "text_similarity", "label": "Similarité globale du texte", "score": 40, "weight": 15, "detail": "cosine 0.12"},
    {"key": "experience", "label": "Expérience", "score": 100, "weight": 15, "detail": "4.2 / 2 ans"}
  ],
  "matched_skills": [
    {"name": "Flutter", "category": "mobile", "importance": "required", "match_type": "exact", "via": null},
    {"name": "SQL", "category": "database", "importance": "required", "match_type": "inferred", "via": "MySQL"}
  ],
  "missing_skills": [
    {"name": "Docker", "category": "devops", "importance": "nice_to_have"}
  ],
  "extra_skills": ["GitHub", "JWT", "Spring Boot"],
  "cv": {
    "language": "fr", "word_count": 127,
    "skills": [{"name": "Flutter", "category": "mobile", "category_label": "Développement mobile"}],
    "experience_years": 4.2, "experience_method": "date_ranges",
    "contact": {"email": "amira.bensalah@email.com", "phone": "+216 22 123 456", "linkedin": null, "github": "github.com/amira-bs"},
    "sections_found": ["summary", "experience", "education", "skills", "languages"]
  },
  "job": {
    "title": "Développeur Mobile Flutter (H/F)", "language": "fr", "word_count": 79,
    "required_skills": [{"name": "Flutter", "category": "mobile", "category_label": "Développement mobile"}],
    "nice_to_have_skills": [{"name": "Docker", "category": "devops", "category_label": "DevOps et cloud"}],
    "min_experience_years": 2.0, "seniority": null,
    "education_level": "Master's / Engineering degree (Bac+5)"
  },
  "recommendations": [
    {"title": "Écrivez « SQL » explicitement",
     "detail": "Votre CV cite MySQL, ce qui implique SQL, mais les recruteurs et les filtres automatiques (ATS) cherchent le mot exact de l'offre. Ajoutez « SQL » à côté de MySQL.",
     "priority": "medium", "category": "wording", "source": "rules"}
  ],
  "llm_used": false,
  "llm_enabled": false,
  "text_similarity_raw": 0.12,
  "warnings": [],
  "filename": "cv_fr_flutter.pdf",
  "ocr_used": false
}
```

Field notes for the Spring Boot and Flutter side:

- `match_type`: `exact` (written in the CV) or `inferred` (implied by another CV skill, shown in `via`).
- `importance`: `required` or `nice_to_have`.
- `category`: `other` means the skill was found outside the dictionary (see section 6); show it under "Other skills".
- `cv.unknown_skills`, `cv.flags`, `cv.flag_details`: the same quality checks as the batch script (section 7),
  for one CV. `flags` is empty when nothing looks wrong.
- `include_text` (form field of `/api/v1/match`, default `false`): set it to `true` to get the extracted CV text
  in `text`, to check what was read. `/api/v1/cv/extract` always returns `text`.
- `priority`: `high`, `medium` or `low`. Recommendations are sorted with LLM ones first, then by priority.
- `source`: `rules` or `llm`.
- `experience_years` can be `null` when the CV has no dates; the experience component is then left out of the score.
- `warnings` holds non-blocking messages to show to the user (for example, "LLM request failed").

---

## 6. How it works

1. **PDF extraction** (`pdf_extractor.py`): PyMuPDF reads the text of each page. Two-column layouts
   (sidebar CVs) are detected and read column by column, and lines that were only cut because a column was
   narrow are joined back ("Robot / Structural Analysis" → "Robot Structural Analysis"). Accents that LaTeX
   (Overleaf) PDFs store as separate characters are repaired ("EXP´ERIENCE" → "EXPÉRIENCE", "Pr´esent" → "Présent"). A page with less
   than 40 characters is treated as scanned: it is rendered at 300 DPI and read with Tesseract (`fra+eng`).
2. **Normalization** (`text_utils.py`): accents removed, dashes, quotes and bullets unified, lowercase.
   Language is detected by counting common French and English words.
3. **Skill extraction**, in two layers:
   - **Dictionary** (`skill_extractor.py`, `skills_db.py`): about 370 skills (IT, data/AI, design, engineering,
     business, soft skills, languages) with French and English aliases, matched with word-boundary regular
     expressions. Short ambiguous names (Go, R, C, AI, REST) are matched case-sensitively. When two matches
     overlap ("React Native" / "React"), the longest wins. `custom_skills.json` adds skills without code.
   - **Skills outside the dictionary** (`term_extractor.py`): names written in list lines
     ("Outils : Git, Anaplan") or after phrases like "maîtrise de", "experience with" are kept as skills of
     category `other` if they look like a proper name (capital letter, digit, `+`, `#` or `.`), are 1–3 words
     long and are not common words. In the CV only the skills section is used for this, so hobbies are ignored.
     A job skill found this way counts as matched if the same words appear anywhere in the CV.
4. **CV structure**: section headers (Expérience, Formation, Compétences, Skills…) split the CV.
   Years of experience come from an explicit sentence ("3 ans d'expérience") or from date ranges in the
   experience section ("Juin 2023 - Présent", "02/2022 - 08/2022"), with overlaps merged. The end month counts
   as worked: "Juil. 2026 – Août 2026" is 2 months.
5. **Job analysis** (`job_analyzer.py`): lines under headers such as "Profil recherché" / "Requirements" are
   required; lines under "Compétences appréciées" / "Nice to have", or sentences with "un plus", "is a plus",
   "souhaité", "preferred"… are nice-to-have. Minimum years, seniority and education level are also read.
6. **Matching and score** (`matcher.py`):

   | Component | Weight | How it is computed |
   |---|---|---|
   | Required skills | 55% | exact = 1 point, inferred = 0.8 point, divided by the number of required skills |
   | Nice-to-have skills | 15% | same rule |
   | Text similarity | 15% | TF-IDF cosine similarity (scikit-learn) between CV and offer; 0.3 or more = 100% |
   | Experience | 15% | CV years ÷ required years, capped at 100% |

   A component that cannot be computed (no nice-to-have skills in the offer, no experience asked, CV years
   unknown) is removed and the other weights are scaled back to 100%. Levels: ≥75 excellent, ≥55 good,
   ≥35 partial, below weak.
7. **Recommendations** (`recommender.py`): missing required skills (grouped by category), bonus skills,
   skills to write explicitly, experience gaps, CV length, quantified results, skills section, contact details,
   LinkedIn/GitHub links, language of the CV vs the offer, and tailoring the summary.
8. **LLM (optional)** (`llm_client.py`): if enabled, the CV, the offer and the computed analysis are sent to
   an OpenAI-compatible chat API, which returns 3–5 personalized recommendations as JSON. If the call fails,
   times out or returns something unreadable, the rule-based recommendations are still returned.

### Enabling the LLM

In `.env`:

```
LLM_ENABLED=true
LLM_BASE_URL=https://api.openai.com/v1     # or another OpenAI-compatible provider
LLM_API_KEY=your-key
LLM_MODEL=gpt-4o-mini                      # a model your provider offers
```

For a free, offline option install Ollama, run `ollama pull llama3.2`, then use
`LLM_BASE_URL=http://localhost:11434/v1`, `LLM_MODEL=llama3.2` and leave `LLM_API_KEY` empty.

Privacy: when the LLM is enabled, CV text is sent to that provider. Prefer Ollama for real CVs.

### Adding a skill

Without touching the code, add it to `custom_skills.json` and restart uvicorn:

```json
{
  "Anaplan": {"category": "business", "aliases": ["anaplan", "anaplan connect"], "implies": ["ERP"]},
  "Go": {"aliases": ["golang"], "case_sensitive": ["Go"]}
}
```

`category` is one of: programming, web, backend, mobile, database, devops, tools, data_ai, methodology,
soft_skills, languages, design, engineering, business, other. Keys starting with `_` are ignored (comments).
A broken file is ignored with an error in the log; the service still starts.

For skills that belong to everyone, add a line to `SKILLS` in `app/services/skills_db.py` instead, then run
`pytest`.

---

## 7. Testing on real CVs

**One CV at a time:** open http://localhost:8000/docs and use `POST /api/v1/match` with `include_text` set to
`true` (or `POST /api/v1/cv/extract` without an offer). The response contains the same checks as the script:
`cv.flags` with their explanation in `cv.flag_details`, `cv.unknown_skills`, and the extracted `text`.

**A whole folder at once:**

1. Put the PDF CVs in a folder named `real_cvs` inside `backend/ai-service`. It is in `.gitignore`:
   **real CVs contain personal data and must never be committed.**
2. Run (virtual environment active):

   ```bash
   python scripts/batch_analyze.py real_cvs
   python scripts/batch_analyze.py real_cvs --job samples/job_fr_flutter.txt --save-json results
   ```

3. Read the output:
   - one line per CV with pages, OCR, words, skills found, years of experience, score (with `--job`) and flags;
   - `batch_report.csv` with all details (opens in Excel);
   - `results/` (with `--save-json`): the full JSON and the extracted text of each CV, to see exactly what was read;
   - the list of skill names found outside the dictionary: add the real ones to `custom_skills.json`.

| Flag | Meaning | What to check |
|---|---|---|
| `LOW_TEXT` | fewer than 150 words read | scanned CV without OCR, or an image-only CV made in Canva |
| `FEW_SKILLS` | fewer than 5 skills found | open the JSON: are the CV's skills missing from the dictionary? |
| `NO_SKILLS_SECTION` / `NO_EXPERIENCE_SECTION` | heading not recognized | add the heading to `SECTION_HEADERS` in `skill_extractor.py` |
| `NO_EXPERIENCE_YEARS` | no dates found | dates written in an unusual format |
| `PDF_WARNING` | see the `warnings` column | e.g. OCR not installed, more than `MAX_PAGES` pages |

Nothing is sent anywhere: the script runs locally and never calls the LLM.

Known limits: CVs with three or more columns, text inside images or charts (skill bars), and tables with
merged cells may still be read in a mixed order; open the JSON to check the extracted text.

---

## 8. Project structure

```
ai-service/
├── app/
│   ├── main.py               FastAPI app and endpoints
│   ├── config.py             settings from .env
│   ├── schemas.py            request/response models (used by /docs)
│   └── services/
│       ├── pdf_extractor.py  PDF text, column detection, OCR
│       ├── text_utils.py     normalization, language detection
│       ├── skills_db.py      skills dictionary, implications, category labels
│       ├── skill_extractor.py skills, CV sections, experience, contact
│       ├── term_extractor.py skills outside the dictionary
│       ├── cv_checks.py      CV quality flags (API and batch script)
│       ├── job_analyzer.py   job offer analysis
│       ├── matcher.py        matching and score
│       ├── recommender.py    rule-based recommendations
│       ├── llm_client.py     optional LLM recommendations
│       └── pipeline.py       puts everything together
├── scripts/batch_analyze.py  analyze a folder of real CVs, CSV report
├── tests/                    pytest tests
├── samples/                  fictional CVs (text, scanned, two-column) and job offers
├── custom_skills.json        your own skills, loaded at startup
├── requirements.txt
├── .env.example
└── pytest.ini
```

## 9. Troubleshooting

| Problem | Fix |
|---|---|
| `uvicorn` is not recognized | The virtual environment is not active. Activate it (section 2). |
| `ModuleNotFoundError: No module named 'app'` | Run commands from `backend/ai-service`, not from another folder. |
| Scanned PDF returns 422 | Tesseract is not installed, or `TESSERACT_CMD` is wrong. Check `/health`. |
| `/health` shows `ocr_languages` without `fra` | Reinstall Tesseract with French language data. |
| `llm_enabled` is false | `LLM_ENABLED=true` and `LLM_API_KEY` must be set in `.env` (no key needed for localhost). Restart uvicorn. |
| Port 8000 already in use | `uvicorn app.main:app --reload --port 8001`, and update `AI_SERVICE_URL` for Spring Boot. |
