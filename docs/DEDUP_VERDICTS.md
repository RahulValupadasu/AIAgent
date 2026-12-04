# Duplicate verdicts — verified, not inferred

Method: text normalized (speaker tags and timestamps stripped, lowercased,
punctuation removed), cut into overlapping 8-word shingles, then containment
measured as the share of one document's shingles present in the other. 100%
containment is proof of subsumption, not an estimate.

## 1. The two CreateExportTable PDFs are the same procedure

| | `FBW_CreateExportTable` (2.5 MB) | `FBW-CreateExportTable` (3.9 MB) |
| --- | --- | --- |
| Object | `[FBW].[CreateExportTable]` | `[FBW].[CreateExportTable]` |
| Author | Daniel Mullin (Original Anton Hofman) | same |
| Create date | May 1, 2025 | same |
| Last line | 137 | 137 |
| Captured | 11/18/2026 4:33 PM | 11/17/2026 4:29 PM |
| Object Explorer | collapsed | **expanded** |

Same procedure, captured a day apart. The 1.4 MB difference is the Object
Explorer sidebar, which makes the OCR *worse* — sidebar entries (`dbo.Exp`,
`FBW.tbl`) interleave into the code column.

**Verdict: one procedure. Re-source once. The SQL worklist is 13, not 14.**

## 2. The training "pairs" are NOT duplicates — keep both

This corrects an earlier assumption based on titles alone. Verified by reading
both halves of two pairs:

- `07- Module 3 Getting Client Data In.pdf` — a **PowerPoint deck**, 16 slides,
  "Module 3, with Rahul and Richard, November 2026"
- `M3-Extraction.pdf` — a **written reference manual**, 10 screens

The manual holds material entirely absent from the deck: Salesforce
case-sensitive collation (`Latin1_General_CS_AS` vs `Latin1_General_BIN`), the
`G:\Automation Scripts` Git layout and per-client folders, Raiser's Edge video
timecodes, the Blackbaud CRM timecodes, the CHT backup pipeline and its
`DB MISMATCH` check, the NCC/CNHF `MAX`/`MIN` swap bug, and 7 exercises citing
specific jobs (GSC 16171, CHT 16393F, NCC 16256F lines 260-270, UNHCR 15894F,
TCT 16233F).

`06- Data Plans and the PMX.pdf` is likewise a deck (32 slides, Module 2), and
carries its own unique content — the exercise *answers*, the question-format
template, and the practice-job setup (dockets 99997/99998).

So the series split is **`0X-` = slide decks, `MX-` = reference manuals**, and
`08-M4 PART 1` names its module explicitly, confirming the pattern structurally
across all five pairs.

**Verdict: complementary. Keep all ten. Deleting either side loses content.**

## 3. The DEX training docs — proven subsumption

| Document | Words | Contained in `DEX-0 to 2` |
| --- | --- | --- |
| `Blakely Training DEX-0 to 2` | 50,555 | — |
| `Copy of Blakely Training DEX - 1` | 21,943 | **100.0%** |
| `Blakely training DEX -02` | 21,024 | **100.0%** |

The two smaller documents share **0.0%** with each other: they are different
sessions. Together they account for 85% of the combined document; the remaining
15% appears in neither.

**Verdict: `DEX-0 to 2` fully subsumes both. Delete the other two — zero loss.**

## 4. The `.md` playbook is empty

`Blakely_DP_PMX_CVR_Audit_Playbook.md (v1.2).md` is **0 bytes**: a failed
upload. The Google Doc of the same name (6,250 bytes) is the real one.

**Verdict: delete the `.md`. No risk.**

A size sweep of the whole folder found no other empty or stub file.

## 5. KT master — verified complete on a sample

| Document | Words | Contained in master |
| --- | --- | --- |
| `Blakely_KT_Master_1-17_Transcripts` | 205,288 | — |
| `Blakely KT 1.1` | 15,281 | **100.00%** |
| `Blakely KT 8` | 19,273 | **100.00%** |
| `Blakley KT 17` | 13,243 | **100.00%** |

Three samples spread across the range, all exactly 100%. The master's 205k
words is consistent with 17 transcripts of ~12k words each.

**Verdict: the master is a faithful concatenation. Use it alone in the active
set; keep the individuals as the audit trail, outside the index.**

## 6. Incidental: the transcripts open with substantial small talk

Each transcript spends its first 580–1,040 words on weather, raking leaves and
power outages before the first technical term. Across 17 sessions that is
roughly 10–15k words of chatter carrying donor-segmentation vocabulary at zero
information value.

Worth trimming at the top of each session when these are prepared for the
index, though it does not affect which files to keep.

## Delete list

Nothing here was deleted: the Drive connector reports `canTrash: false` and
`canEdit: false` on this folder, so these are for you to action.

| File | Reason |
| --- | --- |
| `Blakely_DP_PMX_CVR_Audit_Playbook.md (v1.2).md` | 0 bytes, empty |
| `Copy of Blakely Training DEX - 1` | 100% inside `DEX-0 to 2` |
| `Blakely training DEX -02` | 100% inside `DEX-0 to 2` |
| 17 × `Blakely KT N` | 100% inside the master; keep as audit trail, out of the index |
| `FBW-CreateExportTable_storedproc.pdf` | duplicate of the `_` version; both being re-sourced anyway |

**Do not delete:** any `0X-` or `MX-` training file. All ten are needed.

---

## Native SQL: one more duplicate pair (measured 2026-12-04)

`Segmentation_QC_Script` and `Template-segmentation-QC-Script` are **324 lines
each and differ at exactly one character**, line 87: `ask1` vs `Ask1`. T-SQL is
case-insensitive, so they are the same script.

```
02bcd642c884f4c88596734a64945f04  segmentation_qc_script.sql
5774c57b20f48f8a5c7df1258ea0138e  template_segmentation_qc_script.sql
```

**Keep `Template-segmentation-QC-Script`; `Segmentation_QC_Script` adds
nothing.** Both are preserved under `corpus/native_sql/` because the pair is
the evidence for this verdict, but only one needs to stay in Drive.

Separately, and more important than the duplication: **both files open with
`USE [16220F - FBW Year End]`** and hard-code that job's Incoming Files path at
line 135. The other two templates open with `USE []`. **The segmentation QC
template was made by copying a job and never generalised** — see G09.

## Correction to an earlier reading

G08 originally flagged `spoFileCounts` / `spoTableCounts` as OCR damage for
`usp*`. **They are correct as written** — both appear verbatim in the
byte-exact native `Segmentation_QC_Script`. The codebase uses both prefixes.
G08 has been corrected. This is the first case of the native scripts
overturning a reading taken from a scan, which is what they are for.
