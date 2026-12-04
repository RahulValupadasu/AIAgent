"""Build an identifier dictionary from native-text SQL, standing in for the
database access we do not have.

`sqlcheck`'s most valuable test compares identifiers against ground truth from
INFORMATION_SCHEMA. With no database connection, that truth has to come from
somewhere else — and it is already in the corpus: the SQL scripts that live in
Google Docs are copy-pasted, not scanned, so their characters are exact.

Harvesting their identifiers gives a dictionary of known-good spellings, which
is then enough to catch OCR damage in the scanned copies of other procedures.
It is narrower than INFORMATION_SCHEMA (only objects these scripts happen to
touch) but it is real ground truth, and it costs nothing.

Why regex rather than the parse tree: real T-SQL routinely contains syntax
sqlglot cannot model (`SET NOCOUNT ON`, `OBJECT_ID(...)` guards, procedure
bodies), and on hitting one it collapses the whole script into a single opaque
Command node, which yields no identifiers at all. Bracketed identifiers are
unambiguous in T-SQL, so scanning for them is both more robust here and
sufficient for the purpose.
"""

from __future__ import annotations

import json
import re
from collections import Counter
from pathlib import Path

# [Bracketed] identifiers are unambiguous in T-SQL.
BRACKETED = re.compile(r"\[([A-Za-z_][A-Za-z0-9_ ]{0,127})\]")

# schema.object and alias.column, unbracketed.
DOTTED = re.compile(r"\b([A-Za-z_][A-Za-z0-9_]{1,127})\.([A-Za-z_][A-Za-z0-9_]{1,127})\b")

# FROM / JOIN / INTO / UPDATE targets, bracketed or not.
TARGETS = re.compile(
    r"\b(?:FROM|JOIN|INTO|UPDATE|EXEC|EXECUTE)\s+((?:\[[^\]]+\]|[A-Za-z_#][A-Za-z0-9_#]*)"
    r"(?:\.(?:\[[^\]]+\]|[A-Za-z_][A-Za-z0-9_]*))*)",
    re.I,
)

# Column list after SELECT/SET, unbracketed bare words that look like columns
# (contain an underscore or mixed case) — conservative on purpose.
BARE_COLUMNISH = re.compile(r"\b([A-Za-z]+(?:_[A-Za-z0-9]+){1,6})\b")

PARAMS = re.compile(r"@([A-Za-z_][A-Za-z0-9_]{0,127})")

NOISE = {
    "nvarchar", "varchar", "max", "int", "bit", "money", "date", "datetime",
    "u", "tempdb", "dbo", "null", "set", "nocount", "on", "off",
}


def harvest_file(path: Path) -> dict[str, set[str]]:
    text = path.read_text(encoding="utf-8", errors="replace")
    out: dict[str, set[str]] = {
        "bracketed": set(),
        "objects": set(),
        "qualified": set(),
        "underscored": set(),
        "params": set(),
    }

    for m in BRACKETED.finditer(text):
        out["bracketed"].add(m.group(1).strip())

    for m in TARGETS.finditer(text):
        raw = m.group(1).strip()
        clean = raw.replace("[", "").replace("]", "")
        if clean.lower() not in NOISE:
            out["objects"].add(clean)
            # Also record the bare object name, so `Phase1_Cleansing.Working`
            # contributes `Working` as a known spelling.
            if "." in clean:
                out["objects"].add(clean.rsplit(".", 1)[-1])

    for m in DOTTED.finditer(text):
        left, right = m.group(1), m.group(2)
        if left.lower() in NOISE or right.lower() in NOISE:
            continue
        out["qualified"].add(f"{left}.{right}")
        out["underscored"].add(right)

    for m in BARE_COLUMNISH.finditer(text):
        tok = m.group(1)
        if tok.lower() not in NOISE:
            out["underscored"].add(tok)

    for m in PARAMS.finditer(text):
        out["params"].add(m.group(1))

    return out


def harvest(paths: list[Path]) -> tuple[dict[str, list[str]], Counter]:
    merged: dict[str, set[str]] = {}
    provenance: Counter = Counter()
    files: list[Path] = []
    for p in paths:
        files.extend(sorted(p.rglob("*.sql")) if p.is_dir() else [p])

    for f in files:
        got = harvest_file(f)
        n = 0
        for k, v in got.items():
            merged.setdefault(k, set()).update(v)
            n += len(v)
        provenance[str(f)] = n

    return {k: sorted(v) for k, v in merged.items()}, provenance


def as_schema_rows(dictionary: dict[str, list[str]]) -> list[dict]:
    """Shape the harvest like an INFORMATION_SCHEMA export so `sqlcheck
    --schema` consumes it unchanged."""
    rows: list[dict] = []
    for obj in dictionary.get("objects", []):
        schema, _, table = obj.rpartition(".")
        rows.append(
            {"TABLE_SCHEMA": schema, "TABLE_NAME": table, "COLUMN_NAME": "", "DATA_TYPE": ""}
        )
    seen_cols = set()
    for group in ("bracketed", "underscored"):
        for col in dictionary.get(group, []):
            if col in seen_cols:
                continue
            seen_cols.add(col)
            rows.append(
                {"TABLE_SCHEMA": "", "TABLE_NAME": "", "COLUMN_NAME": col, "DATA_TYPE": ""}
            )
    return rows


def main(argv: list[str] | None = None) -> int:
    import argparse

    ap = argparse.ArgumentParser(
        description="Harvest an identifier dictionary from native-text SQL."
    )
    ap.add_argument("paths", type=Path, nargs="+")
    ap.add_argument(
        "--schema-out",
        type=Path,
        default=None,
        help="Write an INFORMATION_SCHEMA-shaped JSON for `sqlcheck --schema`",
    )
    ap.add_argument("--report", action="store_true", help="Print the harvested groups")
    args = ap.parse_args(argv)

    dictionary, provenance = harvest(args.paths)

    total = sum(len(v) for v in dictionary.values())
    print(f"Harvested {total} identifier spellings from {len(provenance)} file(s):")
    for group, vals in sorted(dictionary.items()):
        print(f"  {group:12} {len(vals):4}")
    print()
    for f, n in provenance.most_common():
        print(f"  {n:5} from {Path(f).name}")

    if args.report:
        print()
        for group, vals in sorted(dictionary.items()):
            print(f"--- {group} ---")
            for v in vals:
                print(f"  {v}")

    if args.schema_out:
        args.schema_out.parent.mkdir(parents=True, exist_ok=True)
        args.schema_out.write_text(
            json.dumps(as_schema_rows(dictionary), indent=2), encoding="utf-8"
        )
        print(f"\nWrote schema dictionary -> {args.schema_out}")
        print("Use it with:  python3 -m kbforge.sqlcheck <files> --schema " f"{args.schema_out}")
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
