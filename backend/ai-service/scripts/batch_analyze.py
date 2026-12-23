"""Analyze a whole folder of real CVs and report what the service understood.

Usage (from backend/ai-service, with the virtual environment active):
    python scripts/batch_analyze.py real_cvs
    python scripts/batch_analyze.py real_cvs --job samples/job_fr_flutter.txt
    python scripts/batch_analyze.py real_cvs --job my_offer.txt --save-json results

It prints one line per CV, writes batch_report.csv (opens in Excel), and lists the skill names
found outside the dictionary so you can add the good ones to custom_skills.json.
No server is needed, and nothing is sent anywhere (the LLM is not used).
"""

import argparse
import csv
import json
import sys
from collections import Counter
from pathlib import Path

SERVICE_DIR = Path(__file__).resolve().parent.parent
sys.path.insert(0, str(SERVICE_DIR))

from app.services.pdf_extractor import PdfError, extract_pdf_text  # noqa: E402
from app.services.pipeline import analyze_cv_text, run_match  # noqa: E402


def flags_for(cv: dict, pdf_warnings: list[str]) -> list[str]:
    flags = []
    if cv["word_count"] < 150:
        flags.append("LOW_TEXT")
    if len(cv["skills"]) < 5:
        flags.append("FEW_SKILLS")
    if "skills" not in cv["sections_found"]:
        flags.append("NO_SKILLS_SECTION")
    if "experience" not in cv["sections_found"]:
        flags.append("NO_EXPERIENCE_SECTION")
    if cv["experience_years"] is None:
        flags.append("NO_EXPERIENCE_YEARS")
    if not cv["contact"].get("email"):
        flags.append("NO_EMAIL")
    if pdf_warnings:
        flags.append("PDF_WARNING")
    return flags


def main() -> int:
    parser = argparse.ArgumentParser(description="Analyze a folder of PDF CVs.")
    parser.add_argument("folder", help="Folder containing the PDF CVs (sub-folders are included).")
    parser.add_argument("--job", help="Optional .txt file with a job offer: also computes scores.")
    parser.add_argument("--out", default="batch_report.csv", help="CSV report path (default: batch_report.csv).")
    parser.add_argument("--save-json", metavar="DIR", help="Also save the full JSON result of each CV in DIR.")
    args = parser.parse_args()

    folder = Path(args.folder)
    if not folder.is_dir():
        print(f"Folder not found: {folder}")
        return 1
    pdfs = sorted(p for p in folder.rglob("*") if p.suffix.lower() == ".pdf")
    if not pdfs:
        print(f"No PDF files in {folder}")
        return 1
    job_text = Path(args.job).read_text(encoding="utf-8") if args.job else None
    json_dir = Path(args.save_json) if args.save_json else None
    if json_dir:
        json_dir.mkdir(parents=True, exist_ok=True)

    rows = []
    other_terms: Counter = Counter()
    print(f"Analyzing {len(pdfs)} CV(s){' against ' + args.job if args.job else ''}...\n")
    header = f"{'CV':38} {'pages':>5} {'OCR':>4} {'words':>6} {'skills':>6} {'years':>6}"
    if job_text:
        header += f" {'score':>6}"
    print(header + "  flags")
    print("-" * (len(header) + 30))

    for pdf in pdfs:
        name = str(pdf.relative_to(folder))
        try:
            extracted = extract_pdf_text(pdf.read_bytes())
        except PdfError as exc:
            print(f"{name[:38]:38} ERROR: {exc}")
            rows.append({"file": name, "error": str(exc)})
            continue
        if len(extracted.text.strip()) < 50:
            msg = "no readable text (scanned PDF without OCR?)"
            print(f"{name[:38]:38} ERROR: {msg}")
            rows.append({"file": name, "error": msg})
            continue

        cv = analyze_cv_text(extracted.text)
        result = run_match(extracted.text, job_text, use_llm=False) if job_text else None
        flags = flags_for(cv, extracted.warnings)
        others = [s["name"] for s in cv["skills"] if s["category"] == "other"]
        other_terms.update(others)

        line = (f"{name[:38]:38} {extracted.pages:>5} {'yes' if extracted.ocr_used else '-':>4} "
                f"{cv['word_count']:>6} {len(cv['skills']):>6} "
                f"{cv['experience_years'] if cv['experience_years'] is not None else '?':>6}")
        if result:
            line += f" {result['score']:>6}"
        print(line + "  " + " ".join(flags))

        row = {
            "file": name,
            "pages": extracted.pages,
            "ocr_used": extracted.ocr_used,
            "language": cv["language"],
            "words": cv["word_count"],
            "skills_count": len(cv["skills"]),
            "skills": ", ".join(s["name"] for s in cv["skills"]),
            "unknown_skills": ", ".join(others),
            "experience_years": cv["experience_years"],
            "experience_method": cv["experience_method"],
            "sections": ", ".join(cv["sections_found"]),
            "email": cv["contact"].get("email") or "",
            "flags": " ".join(flags),
            "warnings": " | ".join(extracted.warnings),
        }
        if result:
            row.update({
                "score": result["score"],
                "level": result["level"],
                "matched": ", ".join(m["name"] for m in result["matched_skills"]),
                "missing_required": ", ".join(m["name"] for m in result["missing_skills"]
                                              if m["importance"] == "required"),
            })
        rows.append(row)
        if json_dir:
            payload = result if result else {**cv, "pages": extracted.pages, "ocr_used": extracted.ocr_used}
            payload = {**payload, "extracted_text": extracted.text}
            (json_dir / (pdf.stem + ".json")).write_text(
                json.dumps(payload, ensure_ascii=False, indent=2), encoding="utf-8")

    fields: list[str] = []
    for row in rows:
        fields += [k for k in row if k not in fields]
    # utf-8-sig and ";" so that Excel (French or English) opens accents and columns correctly.
    with open(args.out, "w", newline="", encoding="utf-8-sig") as f:
        writer = csv.DictWriter(f, fieldnames=fields, delimiter=";")
        writer.writeheader()
        writer.writerows(rows)

    print(f"\nReport written to {args.out}")
    if json_dir:
        print(f"Full JSON results (with the extracted text) in {json_dir}/")
    if other_terms:
        print("\nSkill names found outside the dictionary (count = number of CVs):")
        for term, count in other_terms.most_common(40):
            print(f"  {count:>3}  {term}")
        print("Real skills in this list can be added to custom_skills.json with a proper category.")
    print("\nFlags: LOW_TEXT=little text read, FEW_SKILLS=<5 skills, NO_EXPERIENCE_YEARS=no dates found,")
    print("       NO_SKILLS_SECTION / NO_EXPERIENCE_SECTION=heading not recognized, PDF_WARNING=see CSV.")
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
