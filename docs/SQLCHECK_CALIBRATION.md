# Calibrating sqlcheck against known-good input

A checker that condemns correct files is worse than no checker: it trains you
to ignore it. `sqlcheck` is therefore calibrated against the seven byte-exact
native scripts in `corpus/native_sql/`, which are known-good by construction —
they were exported as `text/plain` and never transcribed.

**The standing requirement: zero `error`-severity findings on all seven.**

```bash
PYTHONPATH=src python3 -m kbforge.harvest corpus/native_sql --schema-out corpus/identifier_dict.json
PYTHONPATH=src python3 -m kbforge.sqlcheck corpus/native_sql/*.sql --schema corpus/identifier_dict.json
# must print: 0 must not be executed
```

## What the first calibration run found

Before this, running the seven files through the checker returned
**`DO_NOT_EXECUTE` on five of them.** Every finding was a false positive, from
four distinct causes.

| Finding on a correct file | Actual source text | Root cause | Fix |
| --- | --- | --- | --- |
| `space_after_qualifier: 'a. Killfiles'` | `--1.a. Killfiles check if applied` | A **comment**: outline numbering read as a qualified name | Mask comments |
| `homoglyph_shape: 'to _m'` | `--Moved function to _master_` | A **comment** | Mask comments |
| `suspect_char: U+007C pipe` | `'\|\|' AS '\|\|'` | A **string literal**: a real column separator | Mask literals |
| `space_in_identifier: '[Constituent ID]'` | `O.[Constituent ID]` | **Brackets exist so identifiers may contain spaces.** The corpus has real ones | Decide against the schema, not lexically |
| `missing_assignment_operator: '@TotalRows'` | `SELECT @TotalRows as TotalRows, ...` | `SELECT @v x` is a **legal alias**, not a lost `=` | Restrict the pattern to `SET` |
| `parse: Could not parse` (5 files) | `USE [db]`, bare `return`, batch control flow | **sqlglot's T-SQL coverage is incomplete** | Severity `warn`, never a verdict on its own |

## The four changes

1. **`mask_noncode()` blanks comment text and string-literal contents before
   every lexical check**, replacing them with spaces so line and column
   numbers stay correct. OCR damage inside a comment cannot break a run, and a
   literal's contents are data, not identifiers. This removed four of the six
   classes at once.
2. **`MISSING_ASSIGNMENT` matches `SET` only.** `SELECT @v AS x` and `SELECT @v x`
   are both legal display queries, so `SELECT` can never be evidence of a lost
   `=`. `SET` has no alias form, so there the inference holds.
3. **The bracketed-space test moved out of the lexical scan** into
   `_identifier_checks`, where the dictionary is available. It now fires only
   when the spaced form is absent from the schema *and* the de-spaced form is
   present — the only condition under which a space is demonstrably injected.
4. **A parse failure is `warn`, not `error`**, and cannot by itself produce
   `DO_NOT_EXECUTE`. Five of seven correct files do not parse; treating that as
   damage made the verdict meaningless.

## After

| Input | Verdict |
| --- | --- |
| 7 native scripts (known good) | **0 `DO_NOT_EXECUTE`**, 5 `REVIEW_REQUIRED` (parse warning only) |
| `dbo_uspGrossCounts.ocr.sql` (real OCR) | `DO_NOT_EXECUTE` — 7 injected spaces after qualifier dots |
| `FBW_SplitField.ocr.sql` (real OCR) | `DO_NOT_EXECUTE` — `Ron Number()`, three `string.split`, **a lost comparison operator** |
| `proc_clean.sql` (fixture) | `VERIFIED_AGAINST_SCHEMA` |
| `proc_ocr_damaged.sql` (fixture) | `DO_NOT_EXECUTE` — 7 character defects, 5 identifier near-misses |

Sensitivity is unchanged; the false positives are gone.

## Rule for future changes

**Run the seven native scripts after any change to a check.** If one of them
produces an error, the check is wrong — not the script. The temptation is to
add the offending construct to a skip-list; prefer understanding why a correct
file matched, because that usually reveals the pattern is testing the wrong
thing.
