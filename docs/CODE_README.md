# 20_CODE — exact SQL

**Not for a notebook.** These are files for a person to open. SQL retrieves
badly in a RAG index, and a model that finds half a procedure will quote it as
though it were runnable.

Every file here is **character-exact**: pasted or exported as plain text, never
scanned. The scanned copies stay in `00_RAW/procedures` as provenance and
should not be used — see `90_PROCESS/FINDINGS.md` for why they are
unrecoverable.

## `verified/`

Passed `kbforge.sqlcheck` against a dictionary of 903 identifier spellings
harvested from this corpus's own exact SQL, with **zero damage findings**.

| File | What it is |
| --- | --- |
| `dex_data_quality_qc_script.sql` | DEX Quality Check, 1,832 lines, June 2024 |
| `template_mid_point_script.sql` | Mid-Point template |
| `template_final_script.sql` | Final Script template |
| `template_segmentation_qc_script.sql` | Segmentation QC template |
| `name_building_fbw_postcard.sql` | FBW name building, postcard |
| `name_building_fbw_as_provided.sql` | FBW name building, as provided |
| `FBW.CreateExportTable.sql` · `FBW.CapValue.sql` · `FBW.GridCalc.sql` | FBW client procedures |
| `dbo.CreatePackageCounts.sql` · `dbo.FinalCounts.sql` · `dbo.SelectSamples.sql` · `dbo.SplitField.sql` · `dbo.SplitPackage.sql` · `dbo.uspFinalPMXCounts.sql` · `dbo.uspGrossCounts.sql` | Shared `dbo` procedures |

`Segmentation_QC_Script` is **not** here: it differs from the template by one
character (`ask1` / `Ask1`) and T-SQL is case-insensitive, so it is the same
script. See `90_PROCESS/DEDUP_VERDICTS.md`.

**Two cautions on the verified files.** Both are properties of the real
scripts, not of the capture:

1. **`template_segmentation_qc_script.sql` opens `USE [16220F - FBW Year End]`**
   and hard-codes that job's Incoming Files path. The other two templates open
   `USE []`. It was copied from a job and never generalised.
2. **The `GO` batch separators are welded to the preceding keyword** in the
   procedure files (`SET ANSI_NULLS ONGO`), because pasting into a Google Doc
   lost the line breaks. The bodies are intact and complete; the header block
   needs its newlines put back before the file will run as a batch.

## `quarantine/`

**Do not run these.** Same cause as above — line breaks lost on paste — but
here it reached the body, and in T-SQL a `--` comment with no newline after it
**comments out the rest of the line.**

| File | Live statements sitting inside a comment |
| --- | --- |
| `FBW.CreateGrids.NEEDS-RESUPPLY.sql` | **20** — the whole grid-assignment logic |
| `FBW.DataHygiene.NEEDS-RESUPPLY.sql` | **3** |
| `dbo.ProcessSamples.NEEDS-RESUPPLY.sql` | **1** |

Nothing is *missing* from these files — every character is present. Only the
newlines are gone, and the damage could be repaired by inferring where each
comment ends. **That inference is the hazard:** get one boundary wrong and you
silently disable a statement, which is exactly the failure being guarded
against. So they are quarantined rather than repaired.

**To fix: save the procedure to a `.sql` or `.txt` file and upload the file,
rather than pasting into a Doc.** The bytes then arrive untouched.
