#!/usr/bin/env python3
"""Erzeugt docs/*.html für GitHub Pages aus assets/legal/*.md.

Eine Quelle, zwei Ausgaben: Die App zeigt dieselben Texte aus assets/legal/.
Unterstützt: "# Titel", "## Abschnitt", "- Listenpunkt" und Absätze.

Aufruf (aus dem Projektordner): python3 tools/build_legal_html.py
"""
import html
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
SRC = ROOT / "assets" / "legal"
OUT = ROOT / "docs"

PAGES = {
    "datenschutz.md": ("datenschutz.html", "Datenschutzerklärung"),
    "impressum.md": ("impressum.html", "Impressum"),
}

TEMPLATE = """<!doctype html>
<html lang="de">
<head>
<meta charset="utf-8">
<meta name="viewport" content="width=device-width, initial-scale=1">
<title>{title} · MatheJeopardy</title>
<style>
  body {{ font-family: -apple-system, system-ui, Segoe UI, Roboto, sans-serif; background: #0A1B52; color: #F2F6FF; margin: 0; }}
  main {{ max-width: 760px; margin: 0 auto; padding: 32px 20px 64px; line-height: 1.55; }}
  h1 {{ color: #fff; font-size: 2rem; }}
  h2 {{ color: #FFD60A; font-size: 1.2rem; margin-top: 2rem; }}
  a {{ color: #FFD60A; }}
  nav {{ margin-bottom: 24px; font-weight: 700; }}
  nav a {{ margin-right: 16px; }}
</style>
</head>
<body>
<main>
<nav><a href="datenschutz.html">Datenschutz</a><a href="impressum.html">Impressum</a></nav>
{body}
</main>
</body>
</html>
"""


def convert(text: str) -> str:
    parts: list[str] = []
    in_list = False

    def close_list() -> None:
        nonlocal in_list
        if in_list:
            parts.append("</ul>")
            in_list = False

    for raw in text.splitlines():
        line = raw.rstrip()
        if not line.strip():
            close_list()
            continue
        if line.startswith("# "):
            close_list()
            parts.append(f"<h1>{html.escape(line[2:])}</h1>")
        elif line.startswith("## "):
            close_list()
            parts.append(f"<h2>{html.escape(line[3:])}</h2>")
        elif line.startswith("- "):
            if not in_list:
                parts.append("<ul>")
                in_list = True
            parts.append(f"<li>{html.escape(line[2:])}</li>")
        else:
            close_list()
            text_html = html.escape(line)
            # Links im Text automatisch klickbar machen
            for url in [w for w in line.split() if w.startswith("https://")]:
                text_html = text_html.replace(
                    html.escape(url), f'<a href="{html.escape(url)}">{html.escape(url)}</a>'
                )
            parts.append(f"<p>{text_html}</p>")
    close_list()
    return "\n".join(parts)


def main() -> None:
    OUT.mkdir(exist_ok=True)
    for src_name, (out_name, title) in PAGES.items():
        body = convert((SRC / src_name).read_text(encoding="utf-8"))
        (OUT / out_name).write_text(TEMPLATE.format(title=title, body=body), encoding="utf-8")
        print(f"geschrieben: docs/{out_name}")
    (OUT / "index.html").write_text(
        TEMPLATE.format(title="MatheJeopardy", body="<h1>MatheJeopardy</h1><p>Rechtliche Angaben: <a href=\"datenschutz.html\">Datenschutzerklärung</a> · <a href=\"impressum.html\">Impressum</a></p>"),
        encoding="utf-8",
    )
    print("geschrieben: docs/index.html")


if __name__ == "__main__":
    main()
