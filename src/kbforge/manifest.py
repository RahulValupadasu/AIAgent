"""The corpus ledger: every file, its decision, and its processing state.

This exists so nothing is silently missed. The ledger is the single source of
truth on disk — not conversation memory — so progress survives a restart, and
`status` can be audited at any point with `--report`.

Decisions recorded here were established by measurement (see
docs/DEDUP_VERDICTS.md), not by guessing from filenames.

States
------
pending      in scope, not yet processed
done         a Gold document has been written
resource     cannot be processed: the source is unusable, owner must re-supply
delete       redundant; proven duplicate, owner to remove
archive      keep as audit trail, exclude from the active index
ignore       out of scope
superseded   a better copy of the same content arrived; kept for provenance
"""

from __future__ import annotations

import csv
import json
import re
from dataclasses import asdict, dataclass, field
from pathlib import Path

LEDGER = Path("corpus/manifest.csv")

SQL_PDF = re.compile(r"storedproc|storedpric|scalarfunction", re.I)
DECK = re.compile(r"^(02|05|06|07|08)[- ]")
MANUAL = re.compile(r"^M[0-4][ -]")
KT_INDIVIDUAL = re.compile(r"^Blak(ely|ley) KT\s*[-:]?\s*[\d.]+\s*$", re.I)


@dataclass
class Entry:
    drive_id: str
    title: str
    mime: str
    size: int
    category: str = ""
    decision: str = ""
    status: str = "pending"
    gold_path: str = ""
    note: str = ""


def classify(title: str, mime: str, size: int) -> tuple[str, str, str, str]:
    """-> (category, decision, status, note)"""
    t = title.strip()

    if size == 0:
        return ("empty", "delete", "delete", "0 bytes — failed upload")

    if SQL_PDF.search(t):
        if t == "FBW-CreateExportTable_storedproc.pdf":
            return (
                "sql_scan",
                "delete",
                "delete",
                "duplicate of FBW_CreateExportTable (same proc, 1 day apart)",
            )
        return (
            "sql_scan",
            "resource",
            "resource",
            "SSMS screenshot: order scrambled, lines clipped, operators lost",
        )

    if DECK.match(t):
        return ("training_deck", "process", "pending", "PowerPoint slide deck")
    if MANUAL.match(t):
        return ("training_manual", "process", "pending", "written reference manual")

    if re.search(r"KT_Master", t, re.I):
        return ("kt_master", "process", "pending", "verified 100% superset of individuals")
    if KT_INDIVIDUAL.match(t):
        return ("kt_individual", "archive", "archive", "100% inside the master; audit trail")

    if t == "Blakely Training DEX-0 to 2":
        return ("dex_transcript", "process", "pending", "superset of the other two DEX docs")
    if t in ("Copy of Blakely Training DEX - 1", "Blakely training DEX -02"):
        return ("dex_transcript", "delete", "delete", "100% inside Blakely Training DEX-0 to 2")

    if re.search(r"script$|Script$|_Script", t) and mime.endswith("document"):
        return ("sql_native", "process", "pending", "native text — exact characters")

    if "transcript" in t.lower():
        return ("meeting_transcript", "process", "pending", "native text, low authority")

    if t.endswith(".xlsx") or "spreadsheet" in mime:
        return ("job_data", "ignore", "ignore", "owner excluding; possible PII")

    if mime == "text/markdown" or t.endswith(".md"):
        return ("derived", "archive", "archive", "LLM output — not a source")

    if mime == "application/pdf":
        return ("reference_scan", "process", "pending", "scanned reference material")

    return ("other", "process", "pending", "")


def build(listing: Path) -> list[Entry]:
    data = json.loads(listing.read_text(encoding="utf-8"))
    entries: list[Entry] = []
    for f in data["files"]:
        title = f.get("title", "")
        mime = f.get("mimeType", "")
        size = int(f.get("fileSize") or 0)
        cat, dec, st, note = classify(title, mime, size)
        entries.append(
            Entry(
                drive_id=f.get("id", ""),
                title=title,
                mime=mime,
                size=size,
                category=cat,
                decision=dec,
                status=st,
                note=note,
            )
        )
    return sorted(entries, key=lambda e: (e.category, e.title))


def load(path: Path = LEDGER) -> list[Entry]:
    with path.open(encoding="utf-8") as fh:
        return [
            Entry(
                drive_id=r["drive_id"],
                title=r["title"],
                mime=r["mime"],
                size=int(r["size"] or 0),
                category=r["category"],
                decision=r["decision"],
                status=r["status"],
                gold_path=r["gold_path"],
                note=r["note"],
            )
            for r in csv.DictReader(fh)
        ]


def save(entries: list[Entry], path: Path = LEDGER) -> None:
    path.parent.mkdir(parents=True, exist_ok=True)
    fields = list(asdict(entries[0]).keys())
    with path.open("w", encoding="utf-8", newline="") as fh:
        w = csv.DictWriter(fh, fieldnames=fields)
        w.writeheader()
        for e in entries:
            w.writerow(asdict(e))


def add(
    drive_id: str,
    title: str,
    mime: str,
    size: int,
    category: str,
    decision: str,
    status: str,
    note: str = "",
    gold_path: str = "",
    path: Path = LEDGER,
) -> str:
    """Register a file that arrived after the ledger was seeded."""
    entries = load(path)
    if any(e.drive_id == drive_id for e in entries):
        return f"already present: {title!r}"
    entries.append(
        Entry(drive_id, title, mime, size, category, decision, status, gold_path, note)
    )
    save(sorted(entries, key=lambda e: (e.category, e.title)), path)
    return f"added: {title!r} [{category}/{status}]"


def mark(
    title: str, status: str, gold_path: str = "", note: str = "", path: Path = LEDGER
) -> str:
    """Set one entry's status. Matches on exact title, else unique substring."""
    entries = load(path)
    hits = [e for e in entries if e.title.strip() == title.strip()]
    if not hits:
        hits = [e for e in entries if title.strip().lower() in e.title.strip().lower()]
    if len(hits) != 1:
        return f"ERROR: {len(hits)} matches for {title!r}"
    hits[0].status = status
    if gold_path:
        hits[0].gold_path = gold_path
    if note:
        hits[0].note = note
    save(entries, path)
    return f"ok: {hits[0].title!r} -> {status}"


def report(entries: list[Entry]) -> str:
    from collections import Counter

    lines = ["# Corpus processing ledger", ""]
    by_status = Counter(e.status for e in entries)
    total = len(entries)
    lines.append(f"**{total} files total**")
    lines.append("")
    lines.append("| status | count | meaning |")
    lines.append("| --- | --- | --- |")
    meaning = {
        "pending": "in scope, not yet processed",
        "done": "Gold document written",
        "resource": "unusable source — owner must re-supply",
        "delete": "proven redundant — owner to remove",
        "archive": "audit trail only, excluded from the index",
        "ignore": "out of scope",
        "superseded": "replaced by a better copy of the same content",
    }
    for st, n in sorted(by_status.items(), key=lambda kv: -kv[1]):
        lines.append(f"| `{st}` | {n} | {meaning.get(st, '')} |")

    in_scope = [e for e in entries if e.status in ("pending", "done")]
    done = [e for e in in_scope if e.status == "done"]
    lines += [
        "",
        f"**Processing progress: {len(done)} / {len(in_scope)} "
        f"({100 * len(done) // max(len(in_scope), 1)}%)**",
        "",
    ]

    for cat in sorted({e.category for e in entries}):
        rows = [e for e in entries if e.category == cat]
        nd = sum(1 for e in rows if e.status == "done")
        np_ = sum(1 for e in rows if e.status == "pending")
        head = f"## {cat} ({len(rows)})"
        if np_ or nd:
            head += f" — {nd} done, {np_} pending"
        lines += [head, "", "| file | status | gold output | note |", "| --- | --- | --- | --- |"]
        for e in rows:
            g = f"`{e.gold_path}`" if e.gold_path else "—"
            lines.append(f"| {e.title} | `{e.status}` | {g} | {e.note} |")
        lines.append("")
    return "\n".join(lines)


def main(argv: list[str] | None = None) -> int:
    import argparse

    ap = argparse.ArgumentParser(description="Corpus processing ledger.")
    sub = ap.add_subparsers(dest="cmd", required=True)

    b = sub.add_parser("build", help="seed the ledger from a Drive listing JSON")
    b.add_parser = None  # type: ignore[attr-defined]
    b.add_argument("listing", type=Path)
    b.add_argument("--force", action="store_true")

    m = sub.add_parser("mark", help="update one entry's status")
    m.add_argument("title")
    m.add_argument("status")
    m.add_argument("--gold", default="")
    m.add_argument("--note", default="")

    r = sub.add_parser("report", help="write/print the markdown ledger")
    r.add_argument("--out", type=Path, default=Path("docs/LEDGER.md"))

    args = ap.parse_args(argv)

    if args.cmd == "build":
        if LEDGER.exists() and not args.force:
            print(f"{LEDGER} exists; pass --force to rebuild (statuses will be lost)")
            return 1
        entries = build(args.listing)
        save(entries)
        print(f"seeded {len(entries)} entries -> {LEDGER}")
    elif args.cmd == "mark":
        print(mark(args.title, args.status, args.gold, args.note))
    else:
        entries = load()
        md = report(entries)
        args.out.parent.mkdir(parents=True, exist_ok=True)
        args.out.write_text(md, encoding="utf-8")
        print(md)
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
