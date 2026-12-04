"""Phase 3: OCR-damage detection for SQL recovered from scans.

Document 1 promised "100% verbatim SQL". That is unobtainable from a scanned
image — OCR cannot guarantee characters, and SQL identifiers get no benefit
from the dictionary-based error correction that rescues prose, because
`tblSegments` and `LMKF` are not words.

So we do not claim fidelity. We *measure* it, with three deterministic checks
that need no LLM and no judgement:

  1. Parse       — sqlglot either parses the statement or it does not. OCR
                   damage very often lands on punctuation and breaks parsing
                   outright, which is a free, certain signal.
  2. Homoglyphs  — characters OCR is known to confuse, flagged positionally
                   so a human looks at a line rather than a file.
  3. Identifiers — every table/column name cross-checked against a ground-truth
                   dictionary from INFORMATION_SCHEMA. An identifier that is
                   *close to* a real one but not equal is the signature of OCR
                   damage, and is the single highest-value finding here.

Check 3 is what turns an untrustworthy blob into a short, bounded list of
lines to verify by eye. It needs only read access to run, once:

    SELECT TABLE_SCHEMA, TABLE_NAME, COLUMN_NAME, DATA_TYPE
    FROM INFORMATION_SCHEMA.COLUMNS
    ORDER BY TABLE_SCHEMA, TABLE_NAME, ORDINAL_POSITION;
"""

from __future__ import annotations

import json
import re
from dataclasses import asdict, dataclass, field
from pathlib import Path

import sqlglot
from sqlglot import exp
from rapidfuzz import process as fuzz_process

# Characters OCR substitutes for one another, and characters that have no
# business being in SQL at all (smart quotes, dashes, non-breaking spaces).
SUSPECT_CHARS = {
    "‘": "left single smart quote -> should be '",
    "’": "right single smart quote -> should be '",
    "“": "left double smart quote -> should be \"",
    "”": "right double smart quote -> should be \"",
    "–": "en dash -> should be - or --",
    "—": "em dash -> should be - or --",
    "−": "unicode minus -> should be -",
    "≥": "greater-equal glyph -> should be >=",
    "≤": "less-equal glyph -> should be <=",
    "≠": "not-equal glyph -> should be <> or !=",
    " ": "non-breaking space",
    "·": "middle dot",
    "□": "OCR could-not-read box",
    "�": "replacement char (decode failure)",
    "|": "pipe - frequently a misread lowercase l or digit 1",
}

# Shape-based homoglyph detection is a trap: any rule keyed on the *letters*
# l/I/O fires on PROCEDURE, FROM, PanelType and most correct identifiers, which
# buries the real findings. The actual discriminator is a *digit* embedded in an
# otherwise alphabetic identifier — `tblSegments` (letter l) is fine,
# `tb1Segments` (digit 1) is damage. We only flag that, and only off-keyword.
HOMOGLYPH_PATTERNS = [
    (
        re.compile(r"\b(?=[A-Za-z_]*[01])[A-Za-z_]*[A-Za-z]{2}[01][A-Za-z]{2}[A-Za-z0-9_]*\b"),
        "digit 0/1 embedded in an alphabetic identifier (likely a misread O/l/I)",
    ),
    (re.compile(r"\brn[aeiou]"), "'rn' may be a misread 'm'"),
    (re.compile(r"[A-Za-z]{2,}\s+_\s*[A-Za-z]"), "underscore separated by spaces (lost ligature)"),
]

# Comparing against a digit is normal; comparing against a bare letter O or l is
# a misread digit. Catch `= O` / `> l` without flagging real column comparisons.
BARE_LETTER_LITERAL = re.compile(r"(?:=|<|>|<=|>=|<>)\s*([OolI])\s*(?:;|$|\)|\s+(?:AND|OR)\b)", re.I)

# --- Patterns observed in this corpus specifically -------------------------
# The scanned SQL here is screenshots of the SSMS editor, and its dominant
# failure mode is not character substitution but SPACE INJECTION:
#   [uspGrossCounts] -> [uspGross Counts]
#   E.UniqueID       -> E. Unique ID
#   ROW_NUMBER()     -> Ron Number()
#   STRING_SPLIT()   -> string.split()
# and, worst, DROPPED OPERATORS:
#   where RN >= @Count -> where RN @Count
# The last class is unrecoverable: the operator is simply not in the image.

# A space immediately after a qualifier dot is never valid style and is always
# OCR noise in practice: `E. Priority`, `S. priority`.
DOT_SPACE = re.compile(r"\b([A-Za-z_][A-Za-z0-9_]*)\.\s+([A-Za-z_][A-Za-z0-9_]*)")

# A space inside an otherwise-CamelCase bracketed identifier.
BRACKET_SPACE = re.compile(r"\[([A-Za-z][A-Za-z0-9_]*[a-z]) ([A-Z][A-Za-z0-9_]*)\]")

# T-SQL builtins whose underscore is frequently misread as a dot or a space,
# turning a function call into a bogus schema-qualified object reference.
UNDERSCORE_BUILTINS = {
    "string_split", "string_agg", "row_number", "object_id", "ansi_nulls",
    "quoted_identifier", "scope_identity", "isnull", "datepart", "datediff",
    "charindex", "patindex", "object_name", "col_length", "newid",
}
BUILTIN_MANGLED = re.compile(
    r"\b([A-Za-z]{3,})[.\s]([A-Za-z]{3,})\s*\(",
)

# An identifier followed directly by a parameter or literal with no comparison
# operator between them: the operator was lost in the scan.
MISSING_OPERATOR = re.compile(
    r"\b(?:WHERE|AND|OR)\s+([A-Za-z_][A-Za-z0-9_]*)\s+(@[A-Za-z_][A-Za-z0-9_]*|\d+)\b",
    re.I,
)

# An assignment that lost its '=': `set @FCol COALESCE(...)`.
#
# SELECT is deliberately NOT included. `SELECT @TotalRows as TotalRows` and even
# `SELECT @TotalRows TotalRows` are legal display queries — the second word is a
# column alias, not a lost assignment. Including SELECT flagged a correct line
# in template_mid_point_script.sql. SET has no alias form, so there the pattern
# is unambiguous.
MISSING_ASSIGNMENT = re.compile(
    r"\bSET\s+(@[A-Za-z_][A-Za-z0-9_]*)\s+(?!=)([A-Za-z_(])", re.I
)

# sqlglot knows the dialect's reserved words, but a cheap local set keeps the
# character-level scan from reporting keywords as suspicious identifiers.
SQL_KEYWORDS = {
    "select", "from", "where", "and", "or", "not", "null", "insert", "into",
    "update", "delete", "create", "alter", "drop", "procedure", "proc", "function",
    "view", "table", "as", "begin", "end", "declare", "set", "exec", "execute",
    "inner", "outer", "left", "right", "join", "on", "group", "by", "order",
    "having", "union", "all", "distinct", "case", "when", "then", "else",
    "int", "varchar", "nvarchar", "bit", "money", "date", "datetime", "char",
    "primary", "key", "foreign", "references", "index", "with", "values",
    "like", "between", "in", "is", "top", "newid", "cast", "convert", "isnull",
    "coalesce", "count", "sum", "avg", "min", "max", "returns", "output",
}

# Type names, so a DECLARE is never read as a function call.
SQL_TYPES = {
    "int", "bigint", "smallint", "tinyint", "bit", "decimal", "numeric",
    "money", "smallmoney", "float", "real", "date", "datetime", "datetime2",
    "smalldatetime", "time", "char", "varchar", "nchar", "nvarchar", "text",
    "ntext", "binary", "varbinary", "image", "uniqueidentifier", "xml",
    "sql_variant", "table", "cursor",
}

# How close a bad identifier must be to a real one before we call it damage
# rather than something genuinely absent from the schema.
NEAR_MISS_THRESHOLD = 78.0


@dataclass
class Finding:
    severity: str  # error | warn | info
    check: str
    line: int | None
    detail: str
    suggestion: str | None = None


@dataclass
class SqlReport:
    path: str
    statements_parsed: int = 0
    statements_failed: int = 0
    identifiers_found: list[str] = field(default_factory=list)
    unknown_identifiers: list[str] = field(default_factory=list)
    findings: list[Finding] = field(default_factory=list)
    verdict: str = "unknown"


def load_schema_dictionary(path: Path) -> set[str]:
    """Ground truth from INFORMATION_SCHEMA, as JSON or CSV.

    JSON: [{"TABLE_SCHEMA":..,"TABLE_NAME":..,"COLUMN_NAME":..}, ...]
    CSV : header row with those column names.
    """
    names: set[str] = set()
    text = path.read_text(encoding="utf-8", errors="replace")
    rows: list[dict] = []
    if path.suffix.lower() == ".json":
        rows = json.loads(text)
    else:
        import csv
        from io import StringIO

        rows = list(csv.DictReader(StringIO(text)))

    for r in rows:
        schema = (r.get("TABLE_SCHEMA") or r.get("table_schema") or "").strip()
        table = (r.get("TABLE_NAME") or r.get("table_name") or "").strip()
        col = (r.get("COLUMN_NAME") or r.get("column_name") or "").strip()
        if table:
            names.add(table)
            if schema:
                names.add(f"{schema}.{table}")
        if col:
            names.add(col)
    return names


def mask_noncode(sql: str) -> str:
    """Blank out comment text and string-literal contents, keeping positions.

    Calibrating against the seven native-text scripts showed every lexical
    check firing on material that cannot affect execution:

      --1.a. Killfiles check      -> read as `a. Killfiles`, "space after dot"
      --Moved function to _master_ -> read as `to _m`, "lost ligature"
      '||' AS '||'                 -> read as a misread `l` or `1`
      -- ... O.[Constituent ID]    -> read as a damaged identifier

    OCR damage inside a comment cannot break a run, and a string literal's
    contents are data, not identifiers. Both are therefore replaced with
    spaces: same line count, same column numbers, no false findings. Only the
    delimiters are kept, so a check can still see that something was there.
    """
    out: list[str] = []
    i, n = 0, len(sql)
    while i < n:
        two = sql[i : i + 2]
        if two == "--":
            j = sql.find("\n", i)
            j = n if j == -1 else j
            out.append("--" + " " * (j - i - 2))
            i = j
        elif two == "/*":
            j = sql.find("*/", i + 2)
            j = n if j == -1 else j + 2
            # Keep newlines so line numbers stay correct.
            out.append("".join("\n" if c == "\n" else " " for c in sql[i:j]))
            i = j
        elif sql[i] == "'":
            j = i + 1
            while j < n:
                if sql[j] == "'":
                    if j + 1 < n and sql[j + 1] == "'":  # escaped quote
                        j += 2
                        continue
                    j += 1
                    break
                j += 1
            out.append("'" + "".join("\n" if c == "\n" else " " for c in sql[i + 1 : j - 1]) + "'")
            i = j
        else:
            out.append(sql[i])
            i += 1
    return "".join(out)


def _char_checks(sql: str) -> list[Finding]:
    out: list[Finding] = []
    for lineno, line in enumerate(mask_noncode(sql).splitlines(), start=1):
        for ch, why in SUSPECT_CHARS.items():
            if ch in line:
                col = line.index(ch) + 1
                out.append(
                    Finding(
                        severity="error" if ch != "|" else "warn",
                        check="suspect_char",
                        line=lineno,
                        detail=f"U+{ord(ch):04X} at col {col}: {why}",
                        suggestion="Replace with the ASCII equivalent and re-verify against the page image.",
                    )
                )
        for pat, why in HOMOGLYPH_PATTERNS:
            for m in pat.finditer(line):
                token = m.group(0)
                if token.lower().strip("_") in SQL_KEYWORDS:
                    continue
                out.append(
                    Finding(
                        severity="warn",
                        check="homoglyph_shape",
                        line=lineno,
                        detail=f"{why}: {token!r}",
                        suggestion="Confirm this identifier against the schema dictionary.",
                    )
                )
        for m in BARE_LETTER_LITERAL.finditer(line):
            out.append(
                Finding(
                    severity="error",
                    check="letter_for_digit_literal",
                    line=lineno,
                    detail=f"comparison against bare letter {m.group(1)!r} where a digit belongs",
                    suggestion=f"{m.group(1)!r} is almost certainly a misread "
                    f"{'0' if m.group(1) in 'Oo' else '1'}.",
                )
            )

        # --- space-injection family ---
        for m in DOT_SPACE.finditer(line):
            out.append(
                Finding(
                    severity="error",
                    check="space_after_qualifier",
                    line=lineno,
                    detail=f"space after qualifier dot: {m.group(0)!r}",
                    suggestion=f"Should be {m.group(1)}.{m.group(2)}",
                )
            )
        # NOTE: BRACKET_SPACE is intentionally not checked here. Brackets exist
        # in T-SQL precisely so an identifier may contain spaces, and the corpus
        # has real ones: `[Constituent ID]`, `[Monthly donors with last gift
        # date match file for Blakely]`. Whether a space is damage can only be
        # decided against the schema, so the test lives in _identifier_checks.
        for m in BUILTIN_MANGLED.finditer(line):
            left, right = m.group(1).lower(), m.group(2).lower()
            # `@colsIsNull NVARCHAR(MAX)` is a variable declaration, not a
            # mangled call: the left side is a variable name (preceded by @)
            # and the right side is a type. Either fact alone is enough.
            if m.start() > 0 and line[m.start() - 1] == "@":
                continue
            if right in SQL_TYPES:
                continue
            # `THEN ISNULL(` is a keyword followed by a correct builtin, not a
            # mangled identifier. Reject when the left side is a keyword, or
            # when the right side is already a valid builtin on its own —
            # otherwise every correct call site gets flagged.
            if left in SQL_KEYWORDS or right in UNDERSCORE_BUILTINS:
                continue
            joined = f"{left}_{right}"
            # Exact join catches `string.split` -> STRING_SPLIT. But OCR often
            # also substitutes a character, so `Ron Number()` joins to
            # `ron_number`, which is not an exact builtin. Fuzzy-match so both
            # the space/dot damage and a co-occurring misread are caught.
            if joined not in UNDERSCORE_BUILTINS:
                near = fuzz_process.extractOne(joined, sorted(UNDERSCORE_BUILTINS))
                if near and near[1] >= 85.0:
                    out.append(
                        Finding(
                            severity="error",
                            check="builtin_mangled",
                            line=lineno,
                            detail=f"{m.group(1)} {m.group(2)!r} is {near[1]:.0f}% similar to the "
                            f"builtin {near[0].upper()}",
                            suggestion=f"Should be {near[0].upper()}(...). Both the separator and "
                            "at least one character are damaged.",
                        )
                    )
                    continue
            if joined in UNDERSCORE_BUILTINS:
                out.append(
                    Finding(
                        severity="error",
                        check="builtin_underscore_lost",
                        line=lineno,
                        detail=f"{m.group(1)}{m.group(0)[len(m.group(1)):len(m.group(1))+1]}"
                        f"{m.group(2)} looks like the builtin {joined.upper()}",
                        suggestion=f"Should be {joined.upper()}(...). As written it reads as a "
                        "schema-qualified object and will not resolve.",
                    )
                )

        # --- dropped-operator family (unrecoverable) ---
        for m in MISSING_OPERATOR.finditer(line):
            out.append(
                Finding(
                    severity="error",
                    check="missing_comparison_operator",
                    line=lineno,
                    detail=f"no comparison operator between {m.group(1)!r} and {m.group(2)!r}",
                    suggestion="UNRECOVERABLE from this source: the operator (>, >=, <, <=) is "
                    "absent from the image. Re-source this procedure.",
                )
            )
        for m in MISSING_ASSIGNMENT.finditer(line):
            out.append(
                Finding(
                    severity="error",
                    check="missing_assignment_operator",
                    line=lineno,
                    detail=f"variable {m.group(1)!r} followed by an expression with no '='",
                    suggestion="Assignment operator lost in the scan. Re-source this procedure.",
                )
            )
    return out


def _parse_checks(sql: str, dialect: str) -> tuple[list[Finding], list[exp.Expression]]:
    findings: list[Finding] = []
    trees: list[exp.Expression] = []
    try:
        trees = [t for t in sqlglot.parse(sql, read=dialect) if t is not None]
    except Exception as exc:  # noqa: BLE001
        # WARN, not ERROR. sqlglot's T-SQL coverage is incomplete: five of the
        # seven byte-exact native scripts in this corpus fail to parse on
        # `USE [db]`, a bare `return`, batch-level control flow and client
        # procedure bodies. Treating that as damage marked known-good files
        # DO_NOT_EXECUTE. A parse failure is a reason to read the file, not a
        # verdict on its fidelity — only the lexical and identifier checks,
        # which have been calibrated against those seven files, carry errors.
        findings.append(
            Finding(
                severity="warn",
                check="parse",
                line=getattr(exc, "line", None),
                detail=f"sqlglot could not parse this: {type(exc).__name__}: {str(exc)[:200]}",
                suggestion="Expected on real T-SQL batches, so not damage on its own. On a scanned "
                "source, check the reported line against the page image for lost punctuation.",
            )
        )
    return findings, trees


def _identifier_checks(
    trees: list[exp.Expression], schema: set[str] | None, sql: str = ""
) -> tuple[list[Finding], list[str], list[str]]:
    findings: list[Finding] = []
    found: set[str] = set()
    declared: set[str] = set()

    for tree in trees:
        # sqlglot models a CREATE PROCEDURE/VIEW/FUNCTION target as an exp.Table.
        # Checking it against a table/column dictionary is a category error and
        # was producing a false DO_NOT_EXECUTE on correct files. Collect the DDL
        # targets and the CTE/alias names first, then exclude them by identity.
        ddl_target_ids: set[int] = set()
        for create in tree.find_all(exp.Create):
            target = create.this
            if target is not None:
                for tbl in [target] if isinstance(target, exp.Table) else list(
                    target.find_all(exp.Table)
                ):
                    ddl_target_ids.add(id(tbl))
                    if tbl.name:
                        declared.add(tbl.name)
                        if tbl.db:
                            declared.add(f"{tbl.db}.{tbl.name}")
        # Common table expressions and derived-table aliases are defined inline,
        # so they will never appear in INFORMATION_SCHEMA.
        for cte in tree.find_all(exp.CTE):
            if cte.alias:
                declared.add(cte.alias)
        for alias in tree.find_all(exp.TableAlias):
            if alias.name:
                declared.add(alias.name)
        # Local variables and parameters (@JobID) are not schema objects either.
        for param in tree.find_all(exp.Parameter):
            if param.name:
                declared.add(param.name)

        for node in tree.find_all(exp.Table):
            if id(node) in ddl_target_ids:
                continue
            if node.name:
                found.add(node.name)
                if node.db:
                    found.add(f"{node.db}.{node.name}")
        for node in tree.find_all(exp.Column):
            if node.name:
                found.add(node.name)

    # Temp tables and table variables are created at runtime, not in the schema.
    found = {
        f
        for f in found
        if f not in declared
        and not f.startswith("#")
        and not f.startswith("@")
        and f.lower() not in SQL_KEYWORDS
    }

    # A bracketed identifier containing a space is legal T-SQL and the corpus
    # has real ones. It is only damage if removing the space produces a name
    # the schema knows and the spaced form is unknown — which needs the
    # dictionary, so the test belongs here rather than in the lexical scan.
    if schema:
        for m in BRACKET_SPACE.finditer(mask_noncode(sql)):
            spaced, joined = m.group(0)[1:-1], f"{m.group(1)}{m.group(2)}"
            lower = {s_.lower() for s_ in schema}
            if spaced.lower() in lower or joined.lower() not in lower:
                continue
            findings.append(
                Finding(
                    severity="error",
                    check="space_in_identifier",
                    line=sql[: m.start()].count("\n") + 1,
                    detail=f"{m.group(0)!r} is not in the schema, but [{joined}] is",
                    suggestion=f"Injected space. Should be [{joined}].",
                )
            )

    unknown: list[str] = []
    if schema:
        for ident in sorted(found):
            if ident in schema:
                continue
            # Case-insensitive match is fine; SQL Server is usually CI.
            if any(ident.lower() == s.lower() for s in schema):
                continue
            unknown.append(ident)
            match = fuzz_process.extractOne(ident, list(schema))
            if match and match[1] >= NEAR_MISS_THRESHOLD:
                findings.append(
                    Finding(
                        severity="error",
                        check="identifier_near_miss",
                        line=None,
                        detail=(
                            f"{ident!r} is not in the schema but is {match[1]:.0f}% similar "
                            f"to {match[0]!r}"
                        ),
                        suggestion=f"Almost certainly OCR damage. Expected {match[0]!r}.",
                    )
                )
            else:
                findings.append(
                    Finding(
                        severity="warn",
                        check="identifier_unknown",
                        line=None,
                        detail=f"{ident!r} is not in the schema dictionary and resembles nothing in it",
                        suggestion="Either a genuinely dropped object, a temp table, or severe OCR damage.",
                    )
                )
    return findings, sorted(found), unknown


def check_sql(
    path: Path, schema: set[str] | None = None, dialect: str = "tsql"
) -> SqlReport:
    rep = SqlReport(path=str(path))
    sql = path.read_text(encoding="utf-8", errors="replace")

    rep.findings += _char_checks(sql)
    parse_findings, trees = _parse_checks(sql, dialect)
    rep.findings += parse_findings
    rep.statements_parsed = len(trees)
    rep.statements_failed = 1 if parse_findings else 0

    ident_findings, found, unknown = _identifier_checks(trees, schema, sql)
    rep.findings += ident_findings
    rep.identifiers_found = found
    rep.unknown_identifiers = unknown

    errors = sum(1 for f in rep.findings if f.severity == "error")
    warns = sum(1 for f in rep.findings if f.severity == "warn")
    if errors:
        rep.verdict = "DO_NOT_EXECUTE"
    elif warns:
        rep.verdict = "REVIEW_REQUIRED"
    elif schema is None:
        rep.verdict = "PARSES_BUT_UNVERIFIED"
    else:
        rep.verdict = "VERIFIED_AGAINST_SCHEMA"
    return rep


def main(argv: list[str] | None = None) -> int:
    import argparse

    ap = argparse.ArgumentParser(description="Detect OCR damage in recovered SQL.")
    ap.add_argument("paths", type=Path, nargs="+", help=".sql files or directories")
    ap.add_argument(
        "--schema",
        type=Path,
        default=None,
        help="INFORMATION_SCHEMA.COLUMNS export (.json or .csv) as ground truth",
    )
    ap.add_argument("--dialect", default="tsql")
    ap.add_argument("--json-out", type=Path, default=None)
    args = ap.parse_args(argv)

    schema = load_schema_dictionary(args.schema) if args.schema else None
    if schema:
        print(f"Schema dictionary: {len(schema)} known identifiers\n")
    else:
        print(
            "No --schema given: running parse and character checks only.\n"
            "Identifier verification is the highest-value check here; supply a\n"
            "schema export to enable it.\n"
        )

    files: list[Path] = []
    for p in args.paths:
        files.extend(sorted(p.rglob("*.sql")) if p.is_dir() else [p])

    reports = [check_sql(f, schema, args.dialect) for f in files]

    worst = {"DO_NOT_EXECUTE": 0, "REVIEW_REQUIRED": 0}
    for rep in reports:
        print(f"=== {Path(rep.path).name}  ->  {rep.verdict}")
        if rep.verdict in worst:
            worst[rep.verdict] += 1
        for f in rep.findings:
            loc = f"L{f.line}" if f.line else "—"
            print(f"  [{f.severity.upper():5}] {loc:>5} {f.check}: {f.detail}")
            if f.suggestion:
                print(f"          -> {f.suggestion}")
        if not rep.findings:
            print("  no findings")
        print()

    print(
        f"{len(reports)} file(s): "
        f"{worst['DO_NOT_EXECUTE']} must not be executed, "
        f"{worst['REVIEW_REQUIRED']} need review."
    )

    if args.json_out:
        args.json_out.parent.mkdir(parents=True, exist_ok=True)
        args.json_out.write_text(
            json.dumps([asdict(r) for r in reports], indent=2), encoding="utf-8"
        )
    return 1 if worst["DO_NOT_EXECUTE"] else 0


if __name__ == "__main__":
    raise SystemExit(main())
