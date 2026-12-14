# CVMatch — AI-Powered Recruitment Assistant

CVMatch is a mobile application designed to help candidates evaluate how well their CVs match job offers using artificial intelligence.

## Project Objectives

- Import and manage multiple PDF CVs.
- Extract information from textual and scanned PDFs.
- Analyze job offers in French and English.
- Compare CVs and job requirements using hybrid matching.
- Calculate an explainable compatibility score.
- Identify matching and missing skills.
- Generate AI-powered recommendations.

## Technology Stack

| Component | Technologies |
|---|---|
| Mobile | Flutter, Dart |
| Main Backend | Java 24, Spring Boot |
| AI Service | Python, FastAPI |
| Database | MySQL 8.0 |
| ORM | Spring Data JPA |
| Build Tool | Maven |

## Architecture

- Flutter: Mobile application.
- Spring Boot: Authentication, business logic and database access.
- Python/FastAPI: PDF extraction, OCR, NLP, semantic matching and AI recommendations.
- MySQL: Central relational database.

## Repository Structure

```text
CVMatch/
├── mobile/
├── backend/
├── database/
├── infrastructure/
├── docs/
├── .env.example
├── .gitignore
└── README.md
```

## Project Status

Development in progress.