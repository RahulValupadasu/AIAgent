# Corpus findings — Drive folder `1K1oD5WpkAcByAUSi9Zk84YfwXMgNRYLK`

Scanned 2026-12-04. 70 files.

## Composition

| Type | Count | Fidelity |
| --- | --- | --- |
| Scanned PDF | 36 | OCR-derived, unverified |
| Google Doc (copy-pasted) | 32 | **native text — exact characters** |
| Spreadsheet (.xlsx) | 1 | native |
| Markdown | 1 | derived (LLM output) |

## Headline finding: the 14 SQL PDFs are not recoverable

The stored-procedure PDFs are **screenshots of the SSMS editor window**, printed
to PDF. Evidence in the OCR output: editor tab names (`SQLQuery5.sql`), the
status bar (`Ln: 1, Ch: 1  TABS  CRLF  UTF-16 LE`), the connection string
(`BEAS07\RELIC (15.0 RTM)`), the zoom control (`110%`), and `No issues found`.

Three independent defects, each sufficient on its own to make the text unusable
as executable code:

### 1. The line-number gutter destroys statement order

OCR reads the gutter as a separate column, so line numbers and code are emitted
in different blocks and the mapping between them is lost. From
`dbo_uspGrossCounts_storedproc.pdf`:

```
1  USE [99998F        <- truncated, closing bracket gone
2  GO
3 4 5  GO
6 7 8 9 10  SET ANSI_NULLS ON / SET QUOTED_IDENTIFIER ON / GO / ALTER Procedure ...
11  SET NOCOUNT ON
12  DECLARE @cols varchar(max)
```

`SET NOCOUNT ON` and `DECLARE @cols` appear in the output *after* the statement
that uses `@cols`. In `FBW_SplitField_storedproc.pdf` the gutter itself is
misread (`38` for 30, `341` for 34, `46` for 40) and the `BEGIN`/`ELSE`/`END`
tokens are fully detached from the statements they bracket — **which branch of
the `IF (@Justification = 'L')` each `SET @Count` belongs to cannot be
determined from the document.** That is the core business logic of the language
split.

### 2. Window clipping means content was never captured

SSMS clips long lines at the window edge. From `dbo_uspGrossCounts`:

```sql
select @cols = STRING_AGG(quotename(isnull(packageversion,'Missing')),',') WITHIN Group (order by cast(
```

The line ends mid-expression. The remainder is not damaged — it is *absent from
the image*. No OCR engine, VLM, or verification loop can recover text that was
never photographed.

### 3. OCR destroys operators and identifiers

Dominant failure mode here is **space injection**, not character substitution:

| In the PDF | Should be |
| --- | --- |
| `[uspGross Counts]` | `[uspGrossCounts]` |
| `E. Unique ID`, `E. Priority`, `S. priority` | `E.UniqueID`, `E.Priority`, `S.priority` |
| `Ron Number()` | `ROW_NUMBER()` |
| `string.split(...)` | `STRING_SPLIT(...)` |
| `where RN @Count` | `where RN >= @Count` — **operator gone** |
| `select @FCol COALESCE(@FCol+'/',)` | `select @FCol = COALESCE(@FCol+'/','')` — **`=` gone, argument gone** |

The last two are unrecoverable: the operator is simply not in the source. Which
means the recovered procedure would run — and silently split packages the wrong
way.

### Verdict

**All 14 must be re-sourced.** Running `sqlcheck` on the OCR output of the two
sampled files returns `DO_NOT_EXECUTE` on both, with the specific damage located.

## Re-source worklist (14 files)

Replace each with a Google Doc containing copy-pasted text from SSMS:

| # | File | Size |
| --- | --- | --- |
| 1 | `dbo_uspGrossCounts_storedproc.pdf` | 718 KB |
| 2 | `dbo_SelectSamples_storedpric.pdf` | 757 KB |
| 3 | `FBW_CapValue_Scalarfunction.pdf` | 835 KB |
| 4 | `dbo_processSamples_storedproc.pdf` | 870 KB |
| 5 | `FBW_SplitField_storedproc.pdf` | 955 KB |
| 6 | `dbo_uspFinalPMXCounts_storedproc.pdf` | 1.1 MB |
| 7 | `FBW_GridCalc_scalarfunction.pdf` | 1.4 MB |
| 8 | `FBW-DataHygiene_storedproc.pdf` | 1.6 MB |
| 9 | `FBW_SplitPackage_storedproc.pdf` | 1.7 MB |
| 10 | `FBW_CreateExportTable_storedproc.pdf` | 2.5 MB |
| 11 | `FBW-CreateExportTable_storedproc.pdf` | 3.9 MB |
| 12 | `dbo_createpackagecounts_storedproc.pdf` | 4.1 MB |
| 13 | `dbo_finalcounts_storedproc.pdf` | 4.3 MB |
| 14 | `FBW_CreateGrids_storedproc.pdf` | 4.6 MB |

**Rows 10 and 11 are the same procedure name** differing only in separator
(`FBW_` vs `FBW-`) and in size by 1.4 MB. Either two versions or a duplicate
scan — resolve which is authoritative before re-sourcing.

Also note `dbo_SelectSamples_storedpric.pdf` — "stored**pric**" is a filename
typo, not a different object type.

## Already clean: 7 native SQL scripts

These are copy-pasted Google Docs. Verified exact; `Name building-FBW
(postcard) script` parses and returns no findings.

- `DEX Data Quality QC script`
- `Name building-FBW (postcard) script`
- `Name building-FBW(As provided) script`
- `Segmentation_QC_Script`
- `Template-segmentation-QC-Script`
- `Template -Final script`
- `Template-Mid-Point-Script`

**These are the ground truth that replaces the database access we do not have.**
`kbforge.harvest` extracts their identifier spellings into a dictionary that
`sqlcheck --schema` then uses to validate everything else. One script alone
yielded 76 identifier spellings.

## Duplicate / overlapping sources

The training corpus carries two parallel numbering schemes for what appears to
be the same course:

| `0X-` series | `MX-` series |
| --- | --- |
| `02-direct response 101` | `M0- direct mail fundraising` |
| `05- The data team and how a job runs` | `M1- Blakely and the data team` |
| `06- Data Plans and the PMX` | `M2 - Data Plans and the PMX` |
| `07- Module 3 Getting Client Data In` | `M3-Extraction` |
| `08-M4 PART 1- SETTING UP THE JOB` | `M4- Segmentation to IPR` |

Other overlaps:

- `Blakely_KT_Master_1-17_Transcripts` vs. the ~20 individual `Blakely KT N`
  docs — the master is likely a concatenation. Keeping both double-weights
  every transcript statement in retrieval.
- `Blakely_DP_PMX_CVR_Audit_Playbook.md v1.2` exists as **both** a Google Doc
  and a `.md` file.
- `Blakely Training DEX-0 to 2`, `Blakely training DEX -02`, and
  `Copy of Blakely Training DEX - 1` — three overlapping training docs.
- Inconsistent naming throughout (`Blakely` vs `Blakley`, `Product meeting`
  vs `Production meeting`).

## Fidelity vs. authority are different axes

The KT transcripts are **native text** (high fidelity) but **verbal
recollection** (low authority). The training PDFs are **scanned** (low
fidelity) but **official course material** (high authority). A single ranking
cannot express this; tag both:

```yaml
authority_rank: 2        # 1=live code, 2=official map, 3=playbook, 4=transcript
source_fidelity: native_text   # native_text | ocr_layer_unverified | ocr_raw | derived
```

## Open question

`99998_FBW_16216_Master_Discrepancy_Log.xlsx` is the only spreadsheet and the
only file that looks like live job data rather than documentation. Worth
confirming it contains no donor PII before it goes anywhere near an LLM index.
