# CVMatch — AI-Powered Recruitment Assistant

CVMatch is a mobile application that helps candidates see how well their CV matches a job offer.
The user imports a PDF CV, pastes a job offer, and gets a compatibility score, the matched and missing
skills, and recommendations to improve the CV.

## Features

| Feature | Where |
|---|---|
| Import a PDF CV (text or scanned) | Flutter → Spring Boot → AI service |
| Skill extraction (French and English) | AI service |
| Job offer analysis (required / nice-to-have skills, experience, education) | AI service |
| Explainable compatibility score (0–100) with its breakdown | AI service |
| Missing skills identification | AI service |
| Recommendations to improve the CV (rules + local LLM) | AI service |
| Accounts, password reset by email, profile, CV library, analysis history | Spring Boot + Flutter |

## Architecture

```text
┌──────────────┐  HTTP / JWT   ┌──────────────────┐   HTTP    ┌──────────────────┐   HTTP   ┌──────────────┐
│ Flutter app  │ ────────────► │ Spring Boot API  │ ────────► │ AI service       │ ───────► │ Ollama (LLM) │
│ (Android)    │ ◄──────────── │ port 8080        │ ◄──────── │ FastAPI, 8000    │ ◄─────── │ optional     │
└──────────────┘               └────────┬─────────┘           └──────────────────┘          └──────────────┘
                                        │
                                   ┌────▼────┐
                                   │ MySQL 8 │
                                   └─────────┘
```

- **Flutter** — mobile app. It only talks to Spring Boot.
- **Spring Boot** — authentication (JWT), users, CV storage, analysis history, password reset emails.
- **AI service (Python / FastAPI)** — PDF text extraction with OCR, NLP skill extraction, job offer analysis,
  scoring and recommendations. Details: [`backend/ai-service/README.md`](backend/ai-service/README.md).
- **MySQL** — users, CVs, job offers, analyses, skills and recommendations.
- **Ollama** (optional) — runs a local LLM (e.g. `llama3.2`) that writes personalised recommendations.
  The score never depends on it; without it, rule-based recommendations are returned.

## Technology stack

| Component | Technologies |
|---|---|
| Mobile | Flutter (3.32+), Dart, Riverpod, go_router, Dio |
| Main backend | Java 24+, Spring Boot 4, Spring Security (JWT), Spring Data JPA, Maven |
| AI service | Python 3.11–3.14, FastAPI, PyMuPDF, Tesseract OCR, scikit-learn (TF-IDF), pytest |
| LLM | Ollama with an open model (llama3.2), or any OpenAI-compatible API |
| Database | MySQL 8 |

## How the score works

The AI service extracts skills from the CV and the offer with a French/English dictionary of about 370 skills,
plus detection of skill names outside the dictionary. The score is a weighted, explainable formula:

| Component | Weight |
|---|---|
| Required skills found | 55% |
| Nice-to-have skills found | 15% |
| Overall text similarity (TF-IDF cosine) | 15% |
| Years of experience vs. years asked | 15% |

Components that cannot be computed are left out and the others re-weighted. The LLM only writes
recommendations, and its answer is checked before it is shown (no invented numbers, no duplicates).

## Repository structure

```text
CVMatch/
├── mobile/cvmatch_app/     Flutter application
├── backend/
│   ├── cvmatch-api/        Spring Boot API
│   └── ai-service/         Python / FastAPI AI service (with its own README and tests)
├── database/
│   ├── schema.sql          creates all tables
│   └── password_reset_codes.sql
├── .env.example            settings for the Spring Boot API (copy to backend/cvmatch-api/.env)
├── .gitignore
└── README.md
```

## Running the project locally

### Prerequisites

MySQL 8, Java 24 or newer, Python 3.11–3.14, Flutter 3.32+ with the Android SDK, and optionally
Ollama and Tesseract OCR.

### 1. Database

```sql
CREATE DATABASE cvmatch_db CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci;
```

Then create the tables, from the repository root:

```powershell
mysql -u root -p cvmatch_db -e "source database/schema.sql"
```

### 2. AI service

```powershell
cd backend\ai-service
py -m venv .venv
.\.venv\Scripts\Activate.ps1
pip install -r requirements.txt
copy .env.example .env
uvicorn app.main:app --port 8000
```

Check http://localhost:8000/health. To enable LLM recommendations, install Ollama, run `ollama pull llama3.2`
and set `LLM_ENABLED=true` in `backend/ai-service/.env` (see its README).

### 3. Spring Boot API

Copy the root `.env.example` to `backend/cvmatch-api/.env` and fill in the values, then:

```powershell
cd backend\cvmatch-api
.\mvnw.cmd spring-boot:run
```

The API listens on port 8080.

### 4. Flutter app

Set the backend address in `mobile/cvmatch_app/lib/core/constants/end_point_url_constant.dart`:

- phone on the same Wi-Fi or hotspot: `http://<your PC's IPv4>:8080` (allow port 8080 in the firewall);
- phone connected by USB: `http://127.0.0.1:8080`, then run `adb reverse tcp:8080 tcp:8080`;
- Android emulator: `http://10.0.2.2:8080`.

```powershell
cd mobile\cvmatch_app
flutter pub get
flutter build apk --release
flutter install --release
```

## Tests

```powershell
cd backend\ai-service
pytest
```

## Team

| Member | Main contribution |
|---|---|
| Slama Mohamed | Backend|
| Med Tayeb Bouzid | Flutter |
| Ayoub Sliti | AI service  |

## Status

Version 1.0 — all features implemented and tested end to end on Android.
