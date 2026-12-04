---
doc_id: G08
title: "Setting up the job (Module 4 part 1 deck)"
scope: global
phase: segmentation
artifact_type: training_deck
authority_rank: 2
source_fidelity: ocr_layer_unverified
source_lineage:
  - "08-M4 PART 1- SETTING UP THE JOB.pdf (18 slides, Module 4 part 1, November 2026)"
see_also: ["G07 (M4 runbook, steps 1-16)", "G06 (M2 manual)", "G02 (data plans deck)", "G09 (native SQL index)"]
identifier_warning: true
last_verified: 2026-12-04
---

# Setting up the job — Module 4, part 1

Taught November 2026 (Rahul and Richard). 18 slides. This is the **classroom companion to G07**: G07 is the full 16-step runbook, this deck covers only the set-up (steps 1–3) and spends its time on *why* each check exists.

> ## ⚠️ Object names are OCR-derived
>
> The source is a scan of PowerPoint **in Protected View**, so slide chrome ("Previous", "Display Settings", the clock, the weather widget) is mixed into the text layer and object names are damaged. Specific items to verify before use:
>
> - **`spoFileCounts` / `spoTableCounts` are correct as written.** I first read them as OCR damage for `usp*`; they are not. Both appear verbatim in the byte-exact native `Segmentation_QC_Script`: `exec [_Master_].dbo.spoFileCounts '...'` and `exec [dbo].[spoTableCounts] 'YEDM%'`. **The codebase uses both prefixes** — `spo` for these two, `usp` for `uspInputSamples`, `uspFinalSamples`, `uspUpdateRepository` and the rest. Do not "fix" them.
> - **`LMaster_]`** is **`[_Master_]`**.
> - **`FG2025`** in the tblSegments table is probably **`LG2025`** (the same table's other rows use `LG####`), but the row is "2025 New Donors", so it may genuinely be an FG (first gift) code. **Check the plan.**
> - **`Pl.`** is **`P1`**; **`1.166`** is **`1,166`**; **`e`** in the toggle comment is **`0`**.
> - **`@LPackage`** in the SplitPackage body: letter or digit is not determined by the scan.
> - **`FBC`** appears in the template-path table. G07 flags `FBC`/`CFB` as scan-confusable. **Confirm which client.**

> **Worked example: job 15233, FBW Holiday Donor.** G07's runbook uses **16216**. Both are real FBW jobs and they behave differently in at least one documented place (see the `@RunSamples` note below). **Numbers quoted in this document belong to 15233.**

## Module 4 is taught in four sessions

| Part | Day | Steps |
| --- | --- | --- |
| **Part 1** (this deck) | Tue 17 Nov | Set up: the job database, **steps 1–3** |
| Part 2 | Wed 18 Nov | Names to suppressions, **steps 4–8** |
| Part 3 | Thu 19 Nov | Splits, grids, variables, **steps 9–11** |
| Part 4 | Mon 23 Nov | QC and the IPR, **steps 12–16** |

**All 16 steps are written up in G07.** Only part 1's deck survives in the corpus; parts 2–4 exist as the manual (M4 → G07), not as decks.

## What you produce

Three deliverables, and the deck is explicit that the third is a deliverable:

1. **The IPR workbook** — counts, sample records, grid calculations, review lists. **Tabs are set per client.**
2. **The QC checklist** — the Segmentation section complete, **and checked by a second programmer.**
3. **Your open questions** — anything still open for the AD, **in writing.**

Example, 15233's IPR *Counts By Package* tab (first rows):

| Priority | Segment | Package | P1:A | P1:B | P2:C | P2:D | Total |
| --- | --- | --- | --- | --- | --- | --- | --- |
| 5 | New Donors – Woolwich | WOOL | | 80 | | | 80 |
| 7 | Recent High Value Donors | HVD-AT | 1,166 | | | | 1,166 |
| 10 | Lapsed High Value Donors | HVD-C | | | | 495 | 495 |
| 16 | Recent Donors | LG2025 | | | 2,771 | | 2,771 |
| 19 | Lapsed Donors | LG2023 | | | 4,805 | | 4,805 |
| **Total** | **20 segments** | | **3,836** | **10,235** | **13,109** | **495** | **27,675** |

> **The total ties to Export: 27,675.** That tie is the point of the tab. If the IPR total and the Export row count disagree, the IPR is wrong.

## How a job database is put together

**Every job database is a clone.** `dbo.uspNewGenericSegmentation` copies `[Model - Segmentation]` — **structure only, no data** — into the new job database, e.g. `[15233F FBW Holiday Donor]`.

What the clone contains, by schema:

| Schema | What it is | Contents | Named in the deck |
| --- | --- | --- | --- |
| `dbo` | What **every** client uses | **20 procedures, 21 views, 24 functions** | `SplitPackage`, `ProcessSamples`, `CreatePackageCounts`, `fnAppEmailCheck`, `FixUTF8Characters` |
| `FBW` (the client schema) | What **differs for this client** | **4 procedures, plus `FBW.tblSegments`** | `CreateExportTable`, `CreateGrids`, `DataHygiene`, `ProcessKillFiles` |
| `Input` | Samples | **2 procedures, 1 table** | `uspInputSamples`, `GrossMailingRecords` |

**So a client override is only ever four or five objects.** Everything else is shared — which is why reading the wrong one is such an easy mistake.

### Check the client schema first

The deck's worked case: **`dbo.ProcessKillFiles` and `FBW.ProcessKillFiles` are not the same procedure.**

| | `dbo.ProcessKillFiles` | `FBW.ProcessKillFiles` |
| --- | --- | --- |
| Table-name patterns matched | `%Suppression%`, `%kill%file%`, **`%kill%`, `%LMKF%`** | `%Suppression%` and `%kill%file%` **only** |
| ID column | Looks for **any ID-like column** | Reads **`[CnBio_ID]`** — a matching table without it **stops the procedure** |
| Counts | — | Records each file's count as **`COUNT + 1`** |

```sql
EXEC [dbo].ProcessKillFiles   -- the template
EXEC [FBW].ProcessKillFiles   -- FBW jobs
```

> **Before you trust a step, open the exact object your script calls: right-click → Script As → Create.**

### Exercise: would `FBW.ProcessKillFiles` load it?

| Table name | Answer |
| --- | --- |
| `WDM-25 Kill File` | **Yes** — matches `%kill%file%`. |
| `WDM-25 LMKF` | **No.** Skipped **silently** by the FBW version; the generic one would take it. **Rename it, or apply it yourself.** |
| `Lapsed monthly donors to exclude WDM-25` | **Neither version matches it.** 15233 applied it with its own `DELETE`. |
| `Suppression - Deceased` | **Yes** — matches `%Suppression%`. |

**A silently skipped kill file is the failure mode this slide exists to prevent.** Nothing errors; the suppression simply does not happen.

## Which path is your client on?

**Two templates are in use, plus clients who have left them behind.** Five paths:

| Path | Clients | How to tell |
| --- | --- | --- |
| **Older template** | FBW, CMHA, KHP, OFB, THS | Toggles at the top; a `Segmentation QC.sql` that **starts with `RETURN`** |
| **Newer template** | MODC, NCC, OHF, UNHCR, SBF, WRHNF, OC | **Named sections** (`CopyNames`, `Custom Grids`, `Custom Cuts`…); a **`QC CheckList.sql`** |
| **Client-segmented, thin** | OC, TCT, **FBC**, WRHNF | **No real `CASE`:** segments map straight from the file (route A) |
| **Client-built procedures** | ACF, CHT, DC | Template procedure names **missing or replaced — read theirs first** |
| **E-mail and survey** | THPF, ADA, CAMH, CCS, BB; e-mail jobs | **No DEX.** Covered at the end of Module 4 |

> **Before you start: open the last job's segmentation script and match it to a row.**

**`OC` and `WRHNF` each appear in two rows.** That is in the source, not a transcription error — those clients use the newer template *and* send pre-segmented files, so both rows apply. **Treat the path as a description of the script you are holding, not a property of the client.**

## Step 1 — set up the job and load the files

1. **Confirm the job exists** in `[_Master_].dbo.tblSegFolders`, and that its job database is there.
2. **Files in Incoming Files, loaded with DPM SQL Upload** — one table per file.
3. **Name suppression tables so they are found** — match the patterns of **the procedure your script calls** (see the table above).
4. **Count both sides:**

```sql
-- Verified against the native Segmentation_QC_Script, which calls both:
exec [_Master_].dbo.spoFileCounts '\\beas07\Storage\Clients\<Client>\<Year>\<Job>\Segmentation\Incoming Files'
exec [dbo].[spoTableCounts] 'YEDM%'    -- the incoming-file prefix
exec [dbo].[spoTableCounts] '%match%'  -- the match files
select count(1) from Names
```

**`spoFileCounts` moved to `[_Master_]`** — the script carries the comment `--Moved function to _master_`. A job-local call will not resolve.

> **Every file's record count must match its table. If one doesn't, stop and find out why.**

**QC checklist — File Loading:** record counts match · accents imported correctly · every incoming field mapped.

### Know your tools' quirks

| Figure | Value |
| --- | --- |
| Rows in 15233's kill-file table, and in `Suppressions` | **29,755** |
| What `SuppressionsCounts` reports for the same file | **29,756** |

**Why:** `FBW.ProcessKillFiles` records `COUNT + 1`. **Every figure it reports is one too high.**

> **Check one number against another, every time. A tool's report is a claim; the table count is the evidence.**

## Step 2 — load the data plan into `tblSegments`

15233's `dbo.tblSegments`: **20 rows, priorities 5 to 25.** Selected rows:

| Priority | Segment | DonationMatrix | Version | Panel | Package |
| --- | --- | --- | --- | --- | --- |
| 5 | New Donors – Woolwich | No Upgrade | P1 | B | WOOL |
| 7 | Recent High Value Donors | No Upgrade | P1 | A | HVD-AT |
| 8 | Current High Value Donors | **Upgrade** | P1 | A | HVD-B |
| 13 | Inactive 3 High Value Donors | No Upgrade | P2 | C | HVD-F |
| 15 | 2025 New Donors | No Upgrade | P1 | B | FG2025 |
| 20 | Inactive 1 Year | **Minimum Ask** | P2 | C | LG2022 |
| 25 | Lapsed Monthly Donors | No Upgrade | P2 | C | LPSDPRAD |

**Three DonationMatrix values appear here: `No Upgrade`, `Upgrade`, `Minimum Ask`.** These strings must match `CreateGrids` exactly — see G07 step 10.

> ### Priorities 1 to 4 and 14 have no row. Why?
>
> **Because the plan has gaps, and that is normal.** Priority numbers come from the data plan and are not renumbered when a segment is dropped — a segment removed in planning, or reserved for a mailing that isn't in this job, leaves its number unused. **A gap is not a missing row; a gap you cannot account for is.** Check every gap against the plan and note the reason.

**Then compare `tblSegments` with the plan, row by row.** That comparison is the deliverable of step 2, not the insert.

## Step 3 — copy the Segmentation template

From `Templates\Segmentation\123 Client Project Name - Segmentation.sql`, lines 3–8:

```sql
-- Values should be 1 if you want to run the code, 0 if you don't want to run the code.
DECLARE @CopyNames            int = 1
DECLARE @RunSegmentedQueries  int = 1
DECLARE @RunFreshTables       int = 1
DECLARE @RunSamples           int = 1  -- should be 0 when IPR goes to client and feedback is provided
```

Three rules:

1. **Copy it into the job folder, and rename it.**
2. **Replace `[XXX]` with the client code:** `FBW`.
3. **Never edit the template itself.**

| Toggle | `1` means |
| --- | --- |
| `@CopyNames` | Rebuild `Names` from the incoming tables |
| `@RunSegmentedQueries` | Rebuild `Segmented` |
| `@RunFreshTables` | Rebuild extra working tables |
| `@RunSamples` | **Pick new samples** (`0`: restore the saved ones) |

### A rerun is not a replay

**Splits reshuffle.** Inside `dbo.SplitPackage`, as it is in 15233's database:

```sql
UPDATE EXPORT SET PACKAGEVERSION = @LPackage
WHERE PRIMARY_ID IN (
    SELECT TOP (@SELECTCOUNT) PRIMARY_ID
    FROM EXPORT
    WHERE Priority = @PRIORITY
    ORDER BY NEWID()
)
```

**`NEWID()` is random: every full rerun puts different donors in A and B.** `@RunSamples` does **not** protect the splits.

**Samples can vanish.** And here the two FBW jobs differ:

| Script | The call | On `@RunSamples = 0` |
| --- | --- | --- |
| **Template** | `EXEC dbo.ProcessSamples @RunSamples` | **Restores the saved samples** |
| **16216's script** | `IF @RunSamples = 1 EXEC ...` | **Nothing runs** |

And `CreateExportTable` **truncates Export**, so every sample flag is lost.

> **Read the call, not the toggle's comment.**

### What happens if…

| Situation | What happens |
| --- | --- |
| The IPR has gone to the client. You fix one appeal code, then rerun the whole script with `@RunSamples = 1`. | **Splits reshuffle and new samples are picked: the IPR the client approved no longer matches.** Rerun only what has to change. |
| Your script says `IF @RunSamples = 1 EXEC dbo.ProcessSamples`. You set it to `0` and rerun. | **Nothing restores the samples.** `CreateExportTable` truncated Export, so the sample flags are gone. |
| You forgot to replace `[XXX]` before running. | `EXEC [XXX].CreateExportTable` fails: **no such schema.** It is a loud failure, **which is the good kind.** |

## Exercise (the afternoon of part 1)

1. **Confirm your job is set up, and step 1's checks** — your database (with your initials) is in `tblSegFolders`; your count table from yesterday ties.
2. **Run the DB & Data Plan Prep script.** Then **compare `tblSegments` with the plan, row by row.** Note anything that doesn't match.
3. **Copy the Segmentation template.** Rename it, replace `[XXX]` with `FBW`, set the toggles.
4. **Copy the QC checklist into your job.** Fill in File Loading.
5. **Read Module 4, steps 4 to 8** (G07) for tomorrow's session.
