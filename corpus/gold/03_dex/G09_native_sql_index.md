---
doc_id: G09
title: "The seven exact scripts (native SQL index)"
scope: global
phase: all
artifact_type: index
authority_rank: 1
source_fidelity: native_text
source_lineage:
  - "7 Google Docs exported as text/plain, byte-exact: see the table below"
see_also: ["G07 (M4 runbook)", "G08 (M4 part 1 deck)", "G04 (M3 extraction)"]
identifier_warning: false
last_verified: 2026-12-04
---

# The seven exact scripts

**These are the only files in the corpus whose characters are certain.** Everything else is a scan. They are stored as `.sql` under `corpus/native_sql/`, exported with `text/plain` straight to disk — the text never passed through a transcription step, so there is nothing to verify.

**That makes them the ground truth.** `kbforge.harvest` reads all seven and produces `corpus/identifier_dict.json` — **577 identifier spellings** — which is what `kbforge.sqlcheck --schema` validates scanned SQL against. We have no database connection; this is the substitute, and it is real rather than inferred.

> **When a scanned document and one of these scripts disagree about a name, the script wins.** That has already happened once: `spoFileCounts` / `spoTableCounts` looked like OCR damage for `usp*` and are not — see G08.

| File | Lines | What it is |
| --- | --- | --- |
| `dex_data_quality_qc_script.sql` | 1,832 | **DEX Quality Check**, dated 19 June 2024, by Anton Hofman and Jeff Tomlinson. The largest script in the corpus. Sections for print components, control characters, invalid characters in `Primary_Addressee` / `Primary_Org_Name` / `Primary_Salutation`, non-standard titles, stray `Mc`, middle-name leakage into first/last, `VariableContent10`, and the Unknown/Deceased/Anonymous/TEST sweep **before** the merge-purge report |
| `template_mid_point_script.sql` | 887 | **Mid-Point template.** Per-client sections; NCOA fields; scanline build and clearing; the archive-timeout recovery path; `uspUpdateRepository` after Phase 1 |
| `template_final_script.sql` | 623 | **Final Script template.** Section 1 per-client (selected by `DB_NAME() LIKE '% CNHF %'` and similar), Section 2 for final updates; Canadian seeds, sample relocation, NCOA carrier route / delivery point / check digit / return code, scanlines |
| `segmentation_qc_script.sql` | 324 | **Segmentation QC**, the FBW 16220F Year End instance |
| `template_segmentation_qc_script.sql` | 324 | **The same script as the template.** Differs from the above by **one character** — see the note below |
| `name_building_fbw_as_provided.sql` | 177 | FBW name building, **"as provided"** variant |
| `name_building_fbw_postcard.sql` | 172 | FBW name building, **postcard** variant |

## Three structural habits worth knowing

1. **Every long script starts with a stop.** `RETURN`, or `PRINT 'NOTICE: Script stopped to avoid running entire thing'` then `RETURN`. **Running the file as a whole does nothing on purpose.** You execute one block at a time. G07 step 15 says the same thing about the QC script; it is the house convention, not a quirk of one file.
2. **Templates carry every client's code, and you delete what doesn't apply.** From the Final Script's own header:
   > `1. DO NOT EDIT THIS DOCUMENT, MAKE A COPY INTO EACH CAMPAIGN.`
   > `2. Only retain code that applies, delete all other code to not cause confusion.`
   Two of them also self-select by database name — `IF EXISTS (SELECT 1 WHERE DB_NAME() LIKE '% CNHF %')` — so a block can be inert rather than wrong when left in.
3. **`-- Note -- Make sure to Archive Phase1 and Phase4 at the end`** heads both the Mid-Point and Final templates.

## The two QC scripts are the same file

`segmentation_qc_script.sql` and `template_segmentation_qc_script.sql` are **324 lines each and differ at exactly one character**, line 87:

```sql
select * from export where ask1 > 1000   -- segmentation_qc_script.sql
select * from export where Ask1 > 1000   -- template_segmentation_qc_script.sql
```

T-SQL is case-insensitive, so **they are the same script.** Keep the template; the instance adds nothing.

> ### But the template is not clean
>
> **Both files begin `USE [16220F - FBW Year End]`** — a specific job's database — and line 135 hard-codes a full path into that job's Incoming Files folder:
>
> ```
> \\beas07\Storage\Clients\The FoodBank of Waterloo Region\2026\16220F - Year End\Segmentation\Incoming Files
> ```
>
> **The template was made by copying a job and was never generalised.** `template_final_script.sql` and `template_mid_point_script.sql` both open with `USE []` — blank, waiting to be filled — which is what a template should look like. This one does not.
>
> This is precisely the copy-forward hazard G07 lists (THPF 13505 pointing at another client's database). Here it is **in the template itself**, so every job that starts from it inherits a wrong `USE` and a wrong path. **Fixing `USE []` and blanking that path in the template is a one-line change that removes a whole class of error.**

## How to use these files

```bash
# Rebuild the dictionary after any new native script arrives
PYTHONPATH=src python3 -m kbforge.harvest corpus/native_sql --schema-out corpus/identifier_dict.json

# Check a recovered procedure against it
PYTHONPATH=src python3 -m kbforge.sqlcheck <file.sql> --schema corpus/identifier_dict.json
```

**`sqlcheck` is calibrated against these seven files**: it must report zero errors on all of them, because they are known-good. It currently does. If a change to the checker makes one of them fail, the change is wrong — see `docs/SQLCHECK_CALIBRATION.md`.

**A `parse` warning on these files is expected.** Five of the seven do not parse with sqlglot, because real T-SQL batches (`USE [db]`, a bare `RETURN`, batch-level control flow) are outside its coverage. **That is a limitation of the parser, not a defect in the script** — which is exactly why a parse failure is a warning and never on its own a reason to distrust a file.
