"""Unit tests for the NLP / matching logic. Run with:  pytest"""

from datetime import date

from app.services.job_analyzer import analyze_job
from app.services.matcher import match, text_similarity
from app.services.skill_extractor import (date_ranges_months, estimate_cv_experience, explicit_years,
                                          extract_contact, extract_skills, implied_closure, split_sections)
from app.services.text_utils import detect_language, normalize


# ---------- text utils ----------

def test_normalize_removes_accents_and_unifies_dashes():
    assert normalize("Expérience – Présent") == "experience - present"


def test_detect_language():
    assert detect_language("Nous recherchons un développeur avec de l'expérience pour le poste") == "fr"
    assert detect_language("We are looking for a developer with experience for the role") == "en"


# ---------- skill extraction ----------

def test_extracts_french_and_english_skills():
    text = "Maîtrise de Python, Spring Boot et PostgreSQL. Travail en équipe. Machine learning."
    skills = extract_skills(text)
    for s in ["Python", "Spring Boot", "PostgreSQL", "Teamwork", "Machine Learning"]:
        assert s in skills


def test_longest_match_wins():
    skills = extract_skills("Mobile apps with React Native")
    assert "React Native" in skills
    assert "React" not in skills


def test_case_sensitive_short_skills():
    assert "Go" in extract_skills("Backend in Go and Rust")
    assert "Go" not in extract_skills("ready to go live next week")
    assert "R" in extract_skills("Statistics with R and Python")
    assert "R" not in extract_skills("Supervisor: John R. Smith, R&D department")
    assert "C" in extract_skills("Langages : C, C++, Java")
    assert "C++" in extract_skills("Langages : C, C++, Java")


def test_no_false_positives_inside_words():
    skills = extract_skills("JavaScript developer, excellent communication")
    assert "JavaScript" in skills
    assert "Java" not in skills
    assert "Excel" not in skills


def test_hyphen_and_space_variants():
    assert "Problem Solving" in extract_skills("strong problem-solving skills")
    assert "Scikit-learn" in extract_skills("scikit learn, sklearn")


def test_implied_closure():
    implied = implied_closure({"Spring Boot", "MySQL"})
    assert implied["Java"] == "Spring Boot"
    assert implied["SQL"] == "MySQL"


# ---------- sections, experience, contact ----------

CV = """Amira Ben Salah
amira@mail.com | +216 22 123 456
EXPÉRIENCE PROFESSIONNELLE
Développeuse Flutter - TechTunis   Juin 2023 - Présent
Stage backend - SoftCorp           02/2022 - 08/2022
FORMATION
Ingénieur informatique 2019 - 2022
COMPÉTENCES
Flutter, Dart, MySQL
"""


def test_split_sections():
    sections = split_sections(CV)
    assert "experience" in sections and "education" in sections and "skills" in sections
    assert "2019" not in sections["experience"]


def test_date_ranges_ignore_education_and_merge():
    years, method = estimate_cv_experience(CV, today=date(2025, 6, 1))
    # Jun 2023 -> Jun 2025 = 25 months, Feb -> Aug 2022 = 7 months (end months included) => 2.7 years
    assert method == "date_ranges"
    assert years == 2.7


def test_overlapping_ranges_are_merged():
    text = "2020 - 2022 job A\n2021 - 2022 job B"
    assert date_ranges_months(text, today=date(2025, 1, 1)) == 24


def test_explicit_years():
    assert explicit_years("Minimum 3 à 5 ans d'expérience", first_only=True) == 3
    assert explicit_years("5+ years of experience with Java", first_only=True) == 5
    assert explicit_years("two years of experience", first_only=True) == 2
    assert explicit_years("J'ai 22 ans", first_only=True) is None


def test_contact():
    contact = extract_contact("john@mail.com  +216 22 123 456  linkedin.com/in/john-doe  2019 - 2022")
    assert contact["email"] == "john@mail.com"
    assert contact["phone"] == "+216 22 123 456"
    assert contact["linkedin"] == "linkedin.com/in/john-doe"


# ---------- job analysis ----------

JOB_FR = """Développeur Flutter (H/F)
Profil recherché :
- Minimum 2 ans d'expérience
- Maîtrise de Flutter et Dart
- Connaissance de SQL
Compétences appréciées :
- Docker
La maîtrise de l'anglais est un plus.
"""


def test_job_required_vs_nice():
    job = analyze_job(JOB_FR)
    assert job.title == "Développeur Flutter (H/F)"
    assert job.language == "fr"
    assert job.required_skills == ["Flutter", "Dart", "SQL"]
    assert set(job.nice_to_have_skills) == {"Docker", "English"}
    assert job.min_experience_years == 2


def test_profil_souhaite_is_required_not_nice():
    job = analyze_job("Poste\nProfil souhaité :\n- Java\n- Spring Boot")
    assert job.required_skills == ["Java", "Spring Boot"]
    assert job.nice_to_have_skills == []


def test_inline_plus_marker_in_english():
    job = analyze_job("Backend role\nRequirements:\n- Java\n- Experience with Go is a plus")
    assert "Java" in job.required_skills
    assert "Go" in job.nice_to_have_skills


def test_seniority_sets_default_years():
    job = analyze_job("Senior Java Developer\nWe need a senior engineer with Java and Kafka.")
    assert job.seniority == "senior"
    assert job.min_experience_years == 5


# ---------- matching ----------

def test_match_score_and_missing_skills():
    job = analyze_job(JOB_FR)
    skills = extract_skills(CV)
    result = match(CV, skills, 2.5, JOB_FR, job, "fr")
    statuses = {s.name: s.status for s in result.skills}
    assert statuses["Flutter"] == "exact"
    assert statuses["SQL"] == "inferred"       # via MySQL
    assert statuses["Docker"] == "missing"
    assert 0 <= result.score <= 100
    assert result.score >= 60
    assert sum(c["weight"] for c in result.components) in (99, 100, 101)


def test_better_cv_scores_higher():
    job = analyze_job(JOB_FR)
    good = match(CV, extract_skills(CV), 2.5, JOB_FR, job, "en")
    bad_cv = "Accountant. Excel, financial reporting, payroll. 2015 - 2020."
    bad = match(bad_cv, extract_skills(bad_cv), None, JOB_FR, job, "en")
    assert good.score > bad.score


def test_experience_dropped_when_cv_years_unknown():
    job = analyze_job(JOB_FR)
    result = match(CV, extract_skills(CV), None, JOB_FR, job, "en")
    assert "experience" not in [c["key"] for c in result.components]
    assert result.warnings


def test_text_similarity_range():
    assert text_similarity("", "anything") == 0.0
    sim = text_similarity("Flutter developer Dart Firebase", "Flutter Dart Firebase developer wanted")
    assert 0.0 < sim <= 1.0


def test_offer_pasted_as_one_line_gives_same_result():
    one_line = " ".join(JOB_FR.split("\n"))
    flat, normal = analyze_job(one_line), analyze_job(JOB_FR)
    assert flat.title == normal.title == "Développeur Flutter (H/F)"
    assert flat.required_skills == normal.required_skills
    assert set(flat.nice_to_have_skills) == set(normal.nice_to_have_skills)
    assert flat.min_experience_years == normal.min_experience_years


# ---------- real-world robustness: columns, unknown skills, custom skills ----------

from pathlib import Path  # noqa: E402

from app.services import skills_db  # noqa: E402
from app.services.pdf_extractor import extract_pdf_text  # noqa: E402
from app.services.pipeline import cv_skills_from_text  # noqa: E402
from app.services.term_extractor import extract_unknown_terms, find_in_text  # noqa: E402

SAMPLES = Path(__file__).resolve().parent.parent / "samples"


def test_two_column_cv_is_read_column_by_column():
    text = extract_pdf_text((SAMPLES / "cv_civil_two_columns.pdf").read_bytes()).text
    sections = split_sections(text)
    assert "structa" in sections["experience"]
    assert "francais" not in sections["experience"]        # sidebar not mixed into the main column
    assert "autocad" in sections["skills"]
    assert "Robot Structural Analysis" in extract_skills(text)  # name wrapped over two lines


def test_spaced_section_header():
    assert "skills" in split_sections("Name\nC O M P E T E N C E S\nPython, Java")


def test_unknown_terms_found_and_noise_ignored():
    assert extract_unknown_terms("Outils : Git, Anaplan, Postman") == ["Anaplan"]
    assert extract_unknown_terms("- Docker, AWS, Terraform, Pulumi") == ["Pulumi"]
    assert extract_unknown_terms("Maîtrise de Odoo et du BAEL") == ["BAEL"]
    assert extract_unknown_terms("Experience with Kafka Streams and Snowflake") == []
    for noise in ["Lieu : Tunis", "Type de contrat : CDI", "Hobbies : Football, Lecture",
                  "- Plan and run campaigns on LinkedIn, Meta and Google Ads"[:30],
                  "Vous travaillerez avec nos équipes Produit, Design et Data",
                  "- Concevoir et développer des applications mobiles"]:
        assert extract_unknown_terms(noise) == [], noise


def test_unknown_job_skill_is_matched_in_cv():
    job = analyze_job("DevOps Engineer\nRequirements:\n- Docker, Kubernetes, Pulumi\n- 2 years of experience")
    assert "Pulumi" in job.required_skills
    cv = "DevOps engineer. Skills: Docker, Kubernetes, pulumi. 2021 - 2024"
    result = match(cv, extract_skills(cv), 3, "", job, "en")
    pulumi = next(s for s in result.skills if s.name == "Pulumi")
    assert pulumi.status == "exact" and pulumi.category == "other"
    cv2 = "Developer. Skills: Docker"
    assert next(s for s in match(cv2, extract_skills(cv2), 3, "", job, "en").skills
                if s.name == "Pulumi").status == "missing"


def test_find_in_text_ignores_case_accents_and_line_breaks():
    assert find_in_text("Robot Structural Analysis", "robot\nstructural-analysis")
    assert not find_in_text("Notion", "notions de base")


def test_cv_unknown_skills_come_from_skills_section_only():
    cv = "Jean Dupont\nCOMPETENCES\nOutils : Git, Anaplan\nCENTRES D'INTERET\nFootball, Echecs, Voyage"
    skills = cv_skills_from_text(cv)
    assert "Anaplan" in skills and "Football" not in skills and "Echecs" not in skills


def test_other_field_offers():
    civil = analyze_job((SAMPLES / "job_fr_civil_structure.txt").read_text(encoding="utf-8"))
    assert {"AutoCAD", "Revit", "Tekla Structures", "BAEL"} <= set(civil.required_skills)
    assert set(civil.nice_to_have_skills) == {"ETABS", "SAFE"}
    mkt = analyze_job((SAMPLES / "job_en_digital_marketing.txt").read_text(encoding="utf-8"))
    assert {"Google Ads", "HubSpot", "Semrush", "Ahrefs", "Canva"} <= set(mkt.required_skills)
    assert "Plan" not in mkt.required_skills
    erp = analyze_job((SAMPLES / "job_fr_erp_odoo.txt").read_text(encoding="utf-8"))
    assert {"Odoo", "Dolibarr", "Zoho"} <= set(erp.required_skills)
    assert "Tunis" not in erp.required_skills and "Sfax" not in erp.required_skills


def test_custom_skills_file(tmp_path, monkeypatch):
    monkeypatch.setattr(skills_db, "SKILLS", dict(skills_db.SKILLS))
    monkeypatch.setattr(skills_db, "IMPLIES", dict(skills_db.IMPLIES))
    path = tmp_path / "custom_skills.json"
    path.write_text('{"_comment": "x", "Anaplan": {"category": "business", "aliases": ["Anaplan Connect"],'
                    ' "implies": ["ERP"]}, "Bad": "not an object"}', encoding="utf-8")
    assert skills_db.load_custom_skills(path) == 1
    assert skills_db.SKILLS["Anaplan"] == ("business", ["anaplan connect", "anaplan"], [])
    assert skills_db.IMPLIES["Anaplan"] == ["ERP"]
    path.write_text("{not json", encoding="utf-8")
    assert skills_db.load_custom_skills(path) == 0     # a broken file is ignored, not fatal


def test_llm_answer_safety_checks():
    from app.services.llm_client import clean_llm_recommendations
    from app.services.recommender import Recommendation
    cv = "Flutter app used by 2000 users. Loading time reduced by 35 %. Internship: Spring Boot and MySQL."
    rules = [Recommendation("Écrivez « SQL » explicitement", "...", "medium", "wording")]
    llm = [
        Recommendation("Insister sur la connaissance de SQL", "Précisez vos requêtes SQL.", "medium", "ai", "llm"),
        Recommendation("Réécrire le stage", "Ajoutez « réduction de 30% du temps », comme les 35 % de "
                       "l'app utilisée par 2000 utilisateurs.", "high", "ai", "llm"),
    ]
    kept = clean_llm_recommendations(llm, rules, cv)
    assert [r.title for r in kept] == ["Réécrire le stage"]          # SQL duplicate dropped
    assert "X%" in kept[0].detail and "30" not in kept[0].detail     # invented number replaced
    assert "35 %" in kept[0].detail and "2000" in kept[0].detail     # real CV numbers kept



def test_end_month_is_counted():
    assert date_ranges_months("Jul 2026 - Aug 2026", today=date(2026, 12, 24)) == 2
    assert date_ranges_months("Juin 2025 - Juin 2025", today=date(2026, 12, 24)) == 1
    assert date_ranges_months("Dec 2026 - Present", today=date(2026, 12, 24)) == 1
    assert date_ranges_months("2020 - 2022", today=date(2026, 12, 24)) == 24


def test_latex_spacing_accents():
    from app.services.text_utils import fix_spacing_accents
    assert fix_spacing_accents("EXP´ERIENCE PROFESSIONNELLE") == "EXPÉRIENCE PROFESSIONNELLE"
    assert fix_spacing_accents("Juin 2025 – Aoˆut 2025, Pr´esent") == "Juin 2025 – Août 2025, Présent"
    assert fix_spacing_accents("Maˆıtrise, fran¸cais") == "Maîtrise, français"
    assert fix_spacing_accents("C^2 and x~y") == "C^2 and x~y"
    cv = "Nom\nEXP´ERIENCE PROFESSIONNELLE\nStage - X\nJuil. 2026 – Aoˆut 2026\nCOMP´ETENCES\nPython, Docker"
    sections = split_sections(cv)
    assert "experience" in sections and "skills" in sections
    assert estimate_cv_experience(cv, today=date(2026, 12, 24)) == (0.2, "date_ranges")


def test_short_uppercase_skill_after_slash():
    assert {"Cryptography", "AWS"} <= set(extract_skills("Security: AES/RSA. Cloud: GCP/AWS"))
    assert "R" not in extract_skills("see github.com/R and https://x.io/R")
