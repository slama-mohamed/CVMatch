"""API tests with FastAPI's TestClient (no server needed). Run with:  pytest"""

from pathlib import Path

import pytest
from fastapi.testclient import TestClient

from app import main
from app.config import settings
from app.services import llm_client
from app.services.pdf_extractor import ocr_status

client = TestClient(main.app)
SAMPLES = Path(__file__).resolve().parent.parent / "samples"
JOB_FR = (SAMPLES / "job_fr_flutter.txt").read_text(encoding="utf-8")


def upload(name: str):
    return {"file": (name, (SAMPLES / name).read_bytes(), "application/pdf")}


def test_health():
    r = client.get("/health")
    assert r.status_code == 200
    assert r.json()["status"] == "ok"


def test_extract_cv():
    r = client.post("/api/v1/cv/extract", files=upload("cv_fr_flutter.pdf"))
    assert r.status_code == 200, r.text
    body = r.json()
    assert body["pages"] == 1
    assert body["ocr_used"] is False
    names = [s["name"] for s in body["skills"]]
    assert "Flutter" in names and "MySQL" in names
    assert body["contact"]["email"] == "amira.bensalah@email.com"
    assert body["experience_years"] is not None


@pytest.mark.skipif(not ocr_status()[0], reason="Tesseract is not installed")
def test_extract_scanned_cv_uses_ocr():
    r = client.post("/api/v1/cv/extract", files=upload("cv_fr_flutter_scanned.pdf"))
    assert r.status_code == 200, r.text
    body = r.json()
    assert body["ocr_used"] is True
    assert "Flutter" in [s["name"] for s in body["skills"]]


def test_analyze_job():
    r = client.post("/api/v1/job/analyze", json={"text": JOB_FR})
    assert r.status_code == 200, r.text
    body = r.json()
    assert "Flutter" in [s["name"] for s in body["required_skills"]]
    assert body["min_experience_years"] == 2


def test_match_pdf():
    r = client.post("/api/v1/match", files=upload("cv_fr_flutter.pdf"),
                    data={"job_text": JOB_FR, "use_llm": "false"})
    assert r.status_code == 200, r.text
    body = r.json()
    assert 0 <= body["score"] <= 100
    assert body["language"] == "fr"
    assert body["filename"] == "cv_fr_flutter.pdf"
    assert body["recommendations"]
    assert all(rec["source"] == "rules" for rec in body["recommendations"])
    assert {m["name"] for m in body["missing_skills"]} >= {"Docker"}


def test_match_text_english_labels():
    cv = (SAMPLES / "cv_en_backend.pdf")  # just to be sure samples exist
    assert cv.exists()
    r = client.post("/api/v1/match/text", json={
        "cv_text": "Python developer with Flask and PostgreSQL, 2 years of experience.",
        "job_text": "Data Scientist. Requirements: Python, SQL, machine learning, 3 years of experience.",
        "lang": "en", "use_llm": False})
    assert r.status_code == 200, r.text
    body = r.json()
    assert body["breakdown"][0]["label"] == "Required skills"
    assert "Machine Learning" in [m["name"] for m in body["missing_skills"]]


def test_rejects_non_pdf():
    r = client.post("/api/v1/cv/extract", files={"file": ("cv.pdf", b"hello world", "application/pdf")})
    assert r.status_code == 400


def test_rejects_short_job_text():
    r = client.post("/api/v1/match", files=upload("cv_fr_flutter.pdf"), data={"job_text": "short"})
    assert r.status_code == 422


def test_api_key_required_when_configured(monkeypatch):
    monkeypatch.setattr(main, "settings", settings.__class__(**{**settings.__dict__, "api_key": "secret"}))
    r = client.post("/api/v1/job/analyze", json={"text": JOB_FR})
    assert r.status_code == 401
    r = client.post("/api/v1/job/analyze", json={"text": JOB_FR}, headers={"X-API-Key": "secret"})
    assert r.status_code == 200


def test_llm_recommendations_are_added(monkeypatch):
    class FakeResponse:
        status_code = 200

        def raise_for_status(self):
            pass

        def json(self):
            content = ('```json\n[{"title": "Mettez en avant votre app Flutter", '
                       '"detail": "Ajoutez un lien vers le Play Store.", "priority": "high"}]\n```')
            return {"choices": [{"message": {"content": content}}]}

    monkeypatch.setattr(llm_client, "llm_available", lambda: True)
    monkeypatch.setattr(llm_client.httpx, "post", lambda *a, **k: FakeResponse())
    r = client.post("/api/v1/match", files=upload("cv_fr_flutter.pdf"), data={"job_text": JOB_FR})
    body = r.json()
    assert body["llm_used"] is True
    assert body["recommendations"][0]["source"] == "llm"


def test_llm_failure_falls_back_to_rules(monkeypatch):
    def boom(*a, **k):
        raise llm_client.httpx.ConnectError("no network")

    monkeypatch.setattr(llm_client, "llm_available", lambda: True)
    monkeypatch.setattr(llm_client.httpx, "post", boom)
    r = client.post("/api/v1/match", files=upload("cv_fr_flutter.pdf"), data={"job_text": JOB_FR})
    assert r.status_code == 200
    body = r.json()
    assert body["llm_used"] is False
    assert body["recommendations"] and all(x["source"] == "rules" for x in body["recommendations"])
    assert any("LLM" in w for w in body["warnings"])


def test_match_with_one_line_job_text_like_docs_form():
    one_line = " ".join(JOB_FR.split("\n"))
    normal = client.post("/api/v1/match", files=upload("cv_fr_flutter.pdf"),
                         data={"job_text": JOB_FR, "use_llm": "false"}).json()
    flat = client.post("/api/v1/match", files=upload("cv_fr_flutter.pdf"),
                       data={"job_text": one_line, "use_llm": "false"}).json()
    assert flat["score"] == normal["score"]
    assert flat["job"]["title"] == normal["job"]["title"]


def test_batch_script_on_samples(tmp_path):
    import subprocess
    import sys
    out = tmp_path / "report.csv"
    script = Path(__file__).resolve().parent.parent / "scripts" / "batch_analyze.py"
    run = subprocess.run([sys.executable, str(script), str(SAMPLES), "--job", str(SAMPLES / "job_fr_flutter.txt"),
                          "--out", str(out)], capture_output=True, text=True, encoding="utf-8")
    assert run.returncode == 0, run.stderr
    report = out.read_text(encoding="utf-8-sig")
    assert "cv_civil_two_columns.pdf" in report and "score" in report.splitlines()[0]


def test_single_cv_shows_batch_diagnostics():
    r = client.post("/api/v1/cv/extract", files=upload("cv_civil_two_columns.pdf"))
    body = r.json()
    assert "BAEL" in body["unknown_skills"]
    assert "LOW_TEXT" in body["flags"] and "LOW_TEXT" in body["flag_details"]
    r = client.post("/api/v1/match", files=upload("cv_fr_flutter.pdf"),
                    data={"job_text": JOB_FR, "use_llm": "false", "include_text": "true"})
    body = r.json()
    assert body["cv"]["flags"] and "Flutter" in body["text"] and body["pages"] == 1
    r = client.post("/api/v1/match", files=upload("cv_fr_flutter.pdf"), data={"job_text": JOB_FR, "use_llm": "false"})
    assert r.json()["text"] is None


def test_llm_prompt_lists_tips_already_given(monkeypatch):
    captured = {}

    class FakeResponse:
        def raise_for_status(self):
            pass

        def json(self):
            return {"choices": [{"message": {"content": '[{"title": "T", "detail": "D", "priority": "low"}]'}}]}

    def fake_post(url, headers=None, json=None, timeout=None):
        captured["prompt"] = json["messages"][0]["content"]
        return FakeResponse()

    monkeypatch.setattr(llm_client, "llm_available", lambda: True)
    monkeypatch.setattr(llm_client.httpx, "post", fake_post)
    body = client.post("/api/v1/match", files=upload("cv_fr_flutter.pdf"), data={"job_text": JOB_FR}).json()
    prompt = captured["prompt"]
    rule_titles = [r["title"] for r in body["recommendations"] if r["source"] == "rules"]
    assert rule_titles and all(t in prompt for t in rule_titles)
    assert '"vous"' in prompt and "Docker" in prompt.split("does NOT have")[1]
