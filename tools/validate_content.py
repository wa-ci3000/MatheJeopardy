#!/usr/bin/env python3
"""Prüft die Inhalte in assets/content/*.json.

Regeln je Kapitel:
- Jede Kategorie hat genau eine Frage pro Wert 1..5 (Punkte = Wert x 100).
- Alle Texte sind nicht leer, Bilddateien existieren.
- Die im index.json gelisteten Dateien existieren, IDs und Nummern sind eindeutig.

Aufruf (aus dem Projektordner):  python3 tools/validate_content.py
"""
import json
import sys
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
CONTENT = ROOT / "assets" / "content"


INPUT_TYPES = {"number", "set", "text"}


def check_input(path: Path, cat_name: str, q: dict, errors: list[str]) -> None:
    """Prüft die Eingabe-Regel einer Frage (Eingabe-Modus)."""
    where = f"{path.name} / {cat_name} / Wert {q.get('value')}"
    spec = q.get("input")
    if not isinstance(spec, dict):
        errors.append(f"{where}: 'input' fehlt")
        return
    kind = spec.get("type")
    if kind not in INPUT_TYPES:
        errors.append(f"{where}: input.type '{kind}' unbekannt")
        return
    if kind == "number":
        values = spec.get("values", [])
        if not (isinstance(values, list) and len(values) == 1):
            errors.append(f"{where}: number braucht genau einen Wert in 'values'")
    elif kind == "set":
        values = spec.get("values", [])
        if not (isinstance(values, list) and len(values) >= 1):
            errors.append(f"{where}: set braucht mindestens einen Wert in 'values'")
    else:
        accept = spec.get("accept", [])
        if not (isinstance(accept, list) and accept and all(isinstance(a, str) and a.strip() for a in accept)):
            errors.append(f"{where}: text braucht mindestens eine Antwort in 'accept'")


def check_chapter(path: Path, errors: list[str]) -> dict | None:
    try:
        data = json.loads(path.read_text(encoding="utf-8"))
    except json.JSONDecodeError as exc:
        errors.append(f"{path.name}: ungültiges JSON ({exc})")
        return None

    for key in ("id", "grade", "number", "title", "subtitle", "categories"):
        if key not in data:
            errors.append(f"{path.name}: Feld '{key}' fehlt")
    if not isinstance(data.get("grade"), int) or not 5 <= data["grade"] <= 10:
        errors.append(f"{path.name}: grade muss eine Zahl von 5 bis 10 sein")
    if not data.get("categories"):
        errors.append(f"{path.name}: keine Kategorien")
        return data

    for cat in data["categories"]:
        name = cat.get("name", "?")
        values = sorted(q.get("value") for q in cat.get("questions", []))
        if values != [1, 2, 3, 4, 5]:
            errors.append(f"{path.name} / {name}: Werte sind {values}, erwartet [1..5]")
        for q in cat.get("questions", []):
            for field in ("question", "answer"):
                if not str(q.get(field, "")).strip():
                    errors.append(f"{path.name} / {name} / Wert {q.get('value')}: '{field}' fehlt oder leer")
            check_input(path, name, q, errors)
            for field in ("questionImage", "answerImage"):
                img = q.get(field)
                if img and not (ROOT / img).is_file():
                    errors.append(f"{path.name} / {name} / Wert {q.get('value')}: Bild fehlt: {img}")
    return data


def main() -> int:
    errors: list[str] = []
    index_path = CONTENT / "index.json"
    index = json.loads(index_path.read_text(encoding="utf-8"))

    seen_ids: set[str] = set()
    seen_numbers: set[int] = set()
    total = 0
    for file_name in index["chapters"]:
        path = CONTENT / file_name
        if not path.is_file():
            errors.append(f"index.json verweist auf fehlende Datei: {file_name}")
            continue
        data = check_chapter(path, errors)
        if not data:
            continue
        if data.get("id") in seen_ids:
            errors.append(f"{file_name}: doppelte id {data.get('id')}")
        if data.get("number") in seen_numbers:
            errors.append(f"{file_name}: doppelte Kapitelnummer {data.get('number')}")
        seen_ids.add(data.get("id"))
        seen_numbers.add(data.get("number"))
        n = sum(len(c["questions"]) for c in data["categories"])
        total += n
        print(f"OK  {file_name}: {len(data['categories'])} Kategorien, {n} Fragen")

    if not errors:
        print(f"\nAlles in Ordnung: {len(seen_ids)} Kapitel, {total} Fragen.")
        return 0
    print("\nFEHLER:")
    for e in errors:
        print(f"  - {e}")
    return 1


if __name__ == "__main__":
    sys.exit(main())
