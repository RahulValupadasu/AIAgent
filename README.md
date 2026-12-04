# kbforge — scanned-corpus curation for the Blakely knowledge base

Phase 1 of the knowledge-base pipeline, built for a corpus that is almost
entirely **scanned** rather than born-digital.

## Why this exists

The original plan promised "100% verbatim SQL" extracted from the source
documents. That is unobtainable when the source is a scanned image: OCR cannot
guarantee characters, and SQL identifiers get none of the dictionary-based error
correction that rescues prose, because `tblSegments` and `LMKF` are not words.

So this does not claim fidelity. It **measures** it, and refuses to let
unverified SQL be mistaken for executable SQL.

## Tools

### `kbforge.inventory` — corpus triage (no OCR, no LLM, no network)

Classifies every file by how much its text can be trusted:

| verdict | meaning |
| --- | --- |
| `native_text` | real text layer — exact characters |
| `ocr_layer_unverified` | someone already OCR'd it; quality unknown |
| `ocr_raw` | image only — OCR required |
| `mixed` | per-page handling needed |
| `empty_or_vector` | blank, or a vector diagram with no extractable text |
| `derived` | LLM/notebook output — **not a source** |

Also reports effective scan DPI, flagging anything under 200 DPI where
rescanning beats any amount of OCR tuning.

```bash
PYTHONPATH=src python3 -m kbforge.inventory /path/to/raw_corpus \
    --json-out out/inventory.json --md-out out/inventory.md
```

Run this first: it is pure measurement and it tells you how large the OCR
problem actually is. Many nominally-scanned PDFs carry a usable text layer.

### `kbforge.sqlcheck` — OCR-damage detection in recovered SQL

Three deterministic checks, no LLM:

1. **Parse** — sqlglot either parses it or it does not. OCR damage frequently
   lands on punctuation and breaks parsing outright: a free, certain signal.
2. **Characters** — smart quotes, `≥`/`≤`/`≠` glyphs, unicode dashes, and
   digit/letter substitutions, reported with line and column.
3. **Identifiers** — every table and column cross-checked against ground truth
   from `INFORMATION_SCHEMA`. An identifier that is *close to but not equal to*
   a real one is the signature of OCR damage, and is the highest-value finding.

```bash
# Ground truth, run once against the real database:
#   SELECT TABLE_SCHEMA, TABLE_NAME, COLUMN_NAME, DATA_TYPE
#   FROM INFORMATION_SCHEMA.COLUMNS ORDER BY TABLE_SCHEMA, TABLE_NAME, ORDINAL_POSITION;

PYTHONPATH=src python3 -m kbforge.sqlcheck recovered_sql/ \
    --schema schema_dict.csv --json-out out/sqlcheck.json
```

Verdicts: `VERIFIED_AGAINST_SCHEMA`, `PARSES_BUT_UNVERIFIED`,
`REVIEW_REQUIRED`, `DO_NOT_EXECUTE`. Exit code is non-zero if any file must not
be executed, so it works as a gate.

**Without `--schema` only checks 1 and 2 run.** Check 3 is the one that matters;
it is what converts an untrustworthy blob into a short list of lines to verify
by eye.

## Known limits

- Identifier checking cannot find damage that happens to land on a *valid*
  identifier (`JobID` misread as another real column). Only a diff against the
  page image catches that class.
- Scan DPI is inferred from the placed raster, which assumes one scan per page.
- The keyword list is a cheap local set, not the full T-SQL reserved list.

## Tests

`tests/fixtures/make_fixtures.py` synthesizes a corpus hitting every branch:
born-digital PDF, clean 300 DPI scan, poor 150 DPI scan, already-OCR'd scan,
blank page, native `.docx`, notebook-derived `.md`, and clean vs
OCR-damaged SQL.

```bash
cd tests/fixtures && python3 make_fixtures.py
cd ../.. && PYTHONPATH=src python3 -m kbforge.inventory tests/fixtures
PYTHONPATH=src python3 -m kbforge.sqlcheck tests/fixtures/proc_clean.sql \
    tests/fixtures/proc_ocr_damaged.sql --schema tests/fixtures/schema_dict.csv
```

### `kbforge.harvest` — identifier dictionary from native-text SQL

With no database access, `sqlcheck`'s identifier check needs ground truth from
somewhere else. The corpus already has it: the SQL scripts stored as Google Docs
are copy-pasted, so their characters are exact. Harvesting their identifiers
gives a dictionary of known-good spellings good enough to catch OCR damage in
the scanned copies.

```bash
PYTHONPATH=src python3 -m kbforge.harvest corpus/native_sql/ \
    --schema-out corpus/identifier_dict.json
PYTHONPATH=src python3 -m kbforge.sqlcheck corpus/ocr_recovered/ \
    --schema corpus/identifier_dict.json
```

It is narrower than `INFORMATION_SCHEMA` — only objects those scripts touch —
but it is real ground truth and costs nothing.

See `docs/FINDINGS.md` for what the actual corpus scan found.
