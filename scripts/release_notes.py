#!/usr/bin/env python3
"""CHANGELOG.md'deki bir surum bolumunden iki dilli Release notu uretir.

Kullanim: release_notes.py <surum> <CHANGELOG.md> [SHA256SUMS.txt] [elle denenen platformlar]
CHANGELOG satirlari "Turkce / English" bicimindedir.
"""
import sys

PLATFORMS = ["Windows", "macOS", "Linux", "Android"]


def section(changelog: str, version: str) -> list[str]:
    lines = changelog.splitlines()
    start = None
    for i, line in enumerate(lines):
        if line.startswith("## ") and f"[{version}]" in line or (
            version == "Unreleased" and line.startswith("## ") and "Unreleased" in line
        ):
            start = i + 1
            break
    if start is None:
        raise SystemExit(
            f"CHANGELOG.md'de [{version}] bolumu yok. Surumden once "
            f"'Yayimlanmadi / Unreleased' basligini '[{version}] - tarih' yap."
        )
    body = []
    for line in lines[start:]:
        if line.startswith("## "):
            break
        body.append(line)
    if not any(l.startswith("- ") for l in body):
        raise SystemExit(f"[{version}] bolumunde degisiklik maddesi yok.")
    return body


def split(text: str) -> tuple[str, str]:
    tr, sep, en = text.partition(" / ")
    return (tr, en) if sep else (text, text)


def notes(body: list[str], tested: list[str]) -> str:
    tr_out, en_out = [], []
    for line in body:
        if line.startswith("### "):
            tr, en = split(line[4:])
            tr_out += ["", f"### {tr}"]
            en_out += ["", f"### {en}"]
        elif line.startswith("- "):
            tr, en = split(line[2:])
            tr_out.append(f"- {tr}")
            en_out.append(f"- {en}")
    untested = [p for p in PLATFORMS if p.lower() not in {t.lower() for t in tested}]
    if untested:
        tr_out += ["", "Elle test edilmedi: " + ", ".join(untested) + "."]
        en_out += ["", "Not tested by hand: " + ", ".join(untested) + "."]
    return "\n".join(["## Türkçe", *tr_out, "", "## English", *en_out]) + "\n"


def main() -> None:
    if len(sys.argv) < 3:
        raise SystemExit(__doc__)
    version, changelog = sys.argv[1], sys.argv[2]
    sums = sys.argv[3] if len(sys.argv) > 3 and sys.argv[3] else None
    tested = [t.strip() for t in (sys.argv[4] if len(sys.argv) > 4 else "").split(",") if t.strip()]
    with open(changelog, encoding="utf-8") as f:
        out = notes(section(f.read(), version), tested)
    if sums:
        with open(sums, encoding="utf-8") as f:
            out += "\n## SHA-256\n\n```\n" + f.read().rstrip() + "\n```\n"
    sys.stdout.write(out)


if __name__ == "__main__":
    main()
