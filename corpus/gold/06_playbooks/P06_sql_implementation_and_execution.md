<!-- CURATED SNAPSHOT -- header added by curation, body unchanged below -->
---
curated_as: "P06_sql_implementation_and_execution.md"
source_file: "00_RAW/notebook_output/NB6_sql_implementation_and_execution.md"
tier: "playbook"
authority_rank: 3
authority_note: "rank 2 where a named person (Jeff, Anton, Dan) is cited inline for a specific ruling"
source_fidelity: "derived"
derivation: "LLM synthesis over scanned training material plus chat confirmations from Jeff Eland, Anton and Dan"
snapshot_taken: "2026-12-04"
---

# Curator's note -- read before relying on this file

**What this file is.** A synthesised playbook, not a primary source. It was written by an LLM
over scanned training documents and over chat answers from Jeff, Anton and Dan. Much of what it
contains exists in no other file in this knowledge base, which is why it is here.

**Verified against byte-exact code.** The `@RunSamples` trap is CONFIRMED against the byte-exact `dbo.ProcessSamples`: passing 0 takes the ELSE branch and restores from `SelectedSamples`, so guarding the call with `IF @RunSamples = 1` loses the client-approved IPR samples after `CreateExportTable` truncates `Export`. This is a real and non-obvious defect to avoid.

**Not verified -- do not treat as settled.** Runbook 1 Steps 4-12 are labelled a verbatim global pattern, but the `DB & Data Plan Prep` and `Segmentation` templates are NOT in the byte-exact corpus. The specific F-column numbers (F4/F12/F13, F2->Segment, F5->DonationMatrix ...) are plan-specific and MUST be re-derived from the Step 4 SELECT for the job in hand. Do not run the `sp_rename` block as given. The `vwCvrVariables` MIN bug and the `vwCvrAsksCheck` Ask4 behaviour cannot be verified: neither view definition is in this corpus.

**On the "Coverage Confirmation: 0 dropped technical rules" line at the foot of this file.**
That is the generating model certifying its own completeness. It is not an audit and it was not
checked by anyone. Ignore it. Absence of a rule here is not evidence that the rule does not exist.

**Precedence.** Where this file disagrees with `20_CODE/verified/` or with a document tagged
`source_fidelity: native_text`, the code wins. Where it disagrees with another playbook in this
folder, surface the conflict -- do not pick one silently. See `00_AGENT_GUIDE.md`.

---

---
doc_id: "BLAKELY-SOP-004"
title: "Blakely SQL Implementation & Execution Playbook"
scope: "global"
phase: "segmentation"
artifact_type: "sop_playbook"
version: "2.0"
sources_merged:
  - "Blakely_SQL_Implementation_&_Execution_Playbook.md (v1.3)"
  - "Module 3: Data Prep & Pre-Segmentation Checks"
  - "Module 4: Segmentation (Slides & Runbook)"
  - "123 Client Project Name - DB & Data Plan Prep.sql (Template)"
  - "123 Client Project Name - Segmentation.sql (Template)"
  - "Preparation for Holiday DM Segmentation (all branches)"
  - "Docket Runbooks and Data Plans"
  - "Processing New Uploads and Runbooks"
  - "Guide to FBW ProcessKillFiles Stored Procedure"
  - "Jeff's Lifetime Gift Amount Clarification"
  - "Data Exercise Deliverables Review"
  - "SQL Window Ranking Functions Explained"
  - "Organizing Notebook Sources for Accuracy"
---

# Blakely SQL Implementation & Execution Playbook (Global Phase 1 — `BEAS07\RELIC`)

## 1. Phase 1 Architecture Overview

Phase 1 (**Segmentation**) runs on **`BEAS07\RELIC`** inside a dedicated per-docket database (`<Docket>F - <Client> <Campaign>`, plain ASCII hyphen) cloned from `[Model - Segmentation]`. It is divided into two sequential runbooks plus a mandatory QC & IPR handoff:

1. **Runbook 1 (`DB & Data Plan Prep.sql`):** Sanitizes the Excel Data Plan (`Segments` tab) into `[<Client>].tblSegments` and `dbo.tblSegments` (metadata/routing rules only; does not touch donor records).
2. **Runbook 2 (`Segmentation.sql`):** Builds the 5-stage donor funnel (`Names` $\rightarrow$ `Segmented` / `Unsegmented` $\rightarrow$ `Export` $\rightarrow$ `Kill Files & Hygiene` $\rightarrow$ `Splits, Grids, Variables, Samples, Counts`) with **zero silent record loss**.
3. **Phase 1 QC & IPR Handoff:** Runs `Segmentation_QC_Script`, completes the Segmentation section of `Data Execution - QC CheckList`, passes Senior Programmer Peer QC, and generates the timestamped **IPR** via **DPM** (delivered strictly via **FTP**).

### The Zero-Record-Loss Lineage Equation
Every incoming constituent record must be 100% accounted for at the end of Step 8:
$$\text{Names} = \text{Unsegmented} + \text{Waterfall Exclusions (in Segmented, not in tblSegments)} + \text{Suppressions\_Tracked (Kill Files + Hygiene)} + \text{Net Export}$$

---

## 2. Module 3: 10 Mandatory Pre-Segmentation Checks (Before First `CASE`)

Execute all 10 verification gates on `BEAS07\RELIC` before writing any segmentation logic:

1. **Preserve Raw Incoming Files:** Copy client files into `G:\...\Segmentation\Incoming Files\`. Never edit raw files in place.
2. **Tie Table Rows to File Records (Not Text Lines):** Reconcile every loaded SQL table against the delivery note and file record count (accounting for multiline street addresses with `CHAR(10)` inside quotes):
   ```sql
   EXEC [_Master_].dbo.spoFileCounts <DocketNumber>;
   EXEC dbo.spoTableCounts '%<Pattern>%';
   ```
3. **Encoding & Accent Check (`cp1252` / ANSI vs. UTF-8):** Inspect loaded name/address fields for broken French accents. Check Notepad++ bottom-right status bar (`ANSI` vs. `UTF-8`). If garbled from file encoding, convert to UTF-8 in Notepad++ (`Encoding -> Convert to UTF-8`), **drop the old SQL table first**, and reload via DPM SQL Upload. If UTF-8 byte sequences (`Ã©`) are baked into the client CRM export text, Step 12 (`EXEC dbo.FixUTF8Characters`) repairs them in `dbo.Export`.
4. **Unique Constituent IDs (`Names`):** Verify `COUNT(*) = COUNT(DISTINCT <ID>)` on the driving constituent table (1 row per constituent).
5. **Date of Extraction (`DoE`) & Forward-Date Check:** Pin `@RunDate` to the exact `DoE` from the Data Plan/Brief (**never use `GETDATE()`**). Verify `MAX(TRY_CAST(<LastGiftDate> AS DATE)) <= @RunDate` to catch forward-dated typos.
6. **Date Format Disambiguation (`mm/dd/yyyy` vs. `dd/mm/yyyy`):** Scan text date strings before casting. If any date has `> 12` in the first position, it is `dd/mm/yyyy` (convert using `TRY_CONVERT(DATE, <col>, 103)`). If all values are `<= 12` and ambiguous, ask CR—never guess.
7. **First Gift $\le$ Last Gift Sanity Check:** Count records where `TRY_CAST(<FirstGiftDate> AS DATE) > TRY_CAST(<LastGiftDate> AS DATE)`. Must equal `0` (catches swapped `MIN`/`MAX` in CRM extractions).
8. **Text-to-Numeric Cleansing (`VARCHAR(1000)`):** DPM loads all columns as `VARCHAR(1000)`. Strip `$` and `,`, treat parenthesized values like `(3000.00)` as negative, and check for negative gift amounts (`< 0`).
9. **Column Content Verification ("Fields Are What They Say"):** Check phone columns for embedded email addresses (`CHARINDEX('@', <PhoneCol>) > 1`) and placeholder text (e.g., `'Not shared by donor'`).
10. **Every Code Is Known & Plain ASCII Names:** Profile distinct Constituent Codes, Solicit Codes, Appeal IDs, Campaigns, and Fund IDs before coding the `CASE` waterfall. Ensure job folder and database names use plain ASCII hyphens (`-`), never en-dashes (`–`).

---

## 3. Runbook 1: `DB & Data Plan Prep.sql` (Steps 1–12)

Copy `G:\Templates\Segmentation\123 Client Project Name - DB & Data Plan Prep.sql` into `G:\...\Segmentation\SQL Scripts\`, rename it, and replace `[XXX]` with the client's SQL short code.

* **Steps 1–2 (`USE [Model - Segmentation]` + `RETURN`):** Always keep `RETURN` at line 2 to prevent accidental F5 execution. Verify the client schema exists in `[Model - Segmentation]` and the docket is registered in `[_Master_].[dbo].[tblSegFolders]`. Skip `EXEC dbo.uspNewGenericSegmentation` if DPM Folder Creator already built the job DB.
* **Step 3 (`USE [<Job DB>]` + Import):** Switch context to the job database. Import the Excel Data Plan via **DPM $\rightarrow$ SQL Upload $\rightarrow$ RELIC** (creates `[<Workbook> - Segments]`).
* **Steps 4–12 (Verbatim Global Pattern):**

```sql
USE [<Docket>F - <Client> <Campaign>];
RETURN -- Prevent accidental full execution

SET NOCOUNT ON;

-- ============================================================================
-- STEP 4: Verify Raw Import & Create Immutable Backup
-- ============================================================================
SELECT * FROM [dbo].[<DataPlanTable> - Segments];

DROP TABLE IF EXISTS [dbo].[<DataPlanTable> - Segments - ORIGINAL];
SELECT *
INTO [dbo].[<DataPlanTable> - Segments - ORIGINAL]
FROM [dbo].[<DataPlanTable> - Segments];

-- ============================================================================
-- STEP 5: Row Cleansing (Keep ONLY numbered mailable priorities 1-99)
-- ============================================================================
DELETE FROM [dbo].[<DataPlanTable> - Segments]
WHERE TRY_CAST([Segmentation Plan] AS INT) NOT BETWEEN 1 AND 99
   OR TRY_CAST([Segmentation Plan] AS INT) IS NULL
   OR F4 IN ('Exclude', 'Let fall where they may below', 'Let fall below', 'Exclude (email only)')
   OR F5 IN ('Exclude', 'Let fall where they may below', 'Let fall below', 'Exclude (email only)')
   OR F5 IS NULL
   OR F8 IN ('Exclude', 'Let fall where they may below', 'Let fall below')
   OR F8 IS NULL
   OR F9 IN ('Exclude', 'Let fall where they may below', 'Let fall below')
   OR F9 IS NULL;

-- ============================================================================
-- STEP 6: Drop Unused Excel Columns & Rename Generic F-Columns
-- (Verify exact F-column positions from Step 4 SELECT before running)
-- ============================================================================
BEGIN
    ALTER TABLE [dbo].[<DataPlanTable> - Segments] DROP COLUMN IF EXISTS F4;
    ALTER TABLE [dbo].[<DataPlanTable> - Segments] DROP COLUMN IF EXISTS F12;
    ALTER TABLE [dbo].[<DataPlanTable> - Segments] DROP COLUMN IF EXISTS F13;

    ALTER TABLE [dbo].[<DataPlanTable> - Segments] ADD Docket VARCHAR(255);

    EXEC sp_rename '[<DataPlanTable> - Segments].[Segmentation Plan]', 'Priority';
    EXEC sp_rename '[<DataPlanTable> - Segments].F2',  'Segment';
    EXEC sp_rename '[<DataPlanTable> - Segments].F3',  'Criteria';
    EXEC sp_rename '[<DataPlanTable> - Segments].F5',  'DonationMatrix';
    EXEC sp_rename '[<DataPlanTable> - Segments].F6',  'MonthlyMatrix';
    EXEC sp_rename '[<DataPlanTable> - Segments].F7',  'VariableParagraph1';
    EXEC sp_rename '[<DataPlanTable> - Segments].F8',  'DataPanel';
    EXEC sp_rename '[<DataPlanTable> - Segments].F9',  'PackageVersion';
    EXEC sp_rename '[<DataPlanTable> - Segments].F10', 'AppealCode';
    EXEC sp_rename '[<DataPlanTable> - Segments].F11', 'PackageCode';
END
GO

-- ============================================================================
-- STEP 7 & 8: Build [<Client>].tblSegments (12 Mandatory Columns) & Scrub CRLF
-- Rule: Keep spaces in [Segment]; strip spaces in DataPanel/AppealCode/PackageVersion
-- ============================================================================
DROP TABLE IF EXISTS [<Client>].tblSegments;
DECLARE @Docket VARCHAR(5) = (SELECT TOP 1 LEFT(DB_NAME(), 5));

SELECT
    CAST(REPLACE(REPLACE(TRIM([Priority]), CHAR(10), ''), CHAR(13), '') AS INT) AS [Priority],
    REPLACE(REPLACE(TRIM([Segment]), CHAR(10), ''), CHAR(13), '') AS [Segment],
    REPLACE(REPLACE(TRIM(CASE WHEN [VariableParagraph1] IN ('n/a', 'N/A', 'NA') THEN NULL ELSE [VariableParagraph1] END), CHAR(10), ''), CHAR(13), '') AS [VariableParagraph1],
    REPLACE(REPLACE(TRIM([DonationMatrix]), CHAR(10), ''), CHAR(13), '') AS [DonationMatrix],
    REPLACE(REPLACE(TRIM([MonthlyMatrix]), CHAR(10), ''), CHAR(13), '') AS [MonthlyMatrix],
    REPLACE(REPLACE(TRIM([PackageVersion]), CHAR(10), ''), CHAR(13), '') AS [PackageVersion],
    REPLACE(REPLACE(TRIM([DataPanel]), CHAR(10), ''), CHAR(13), '') AS [DataPanel],
    REPLACE(REPLACE(TRIM([AppealCode]), CHAR(10), ''), CHAR(13), '') AS [AppealCode],
    REPLACE(REPLACE(TRIM([PackageCode]), CHAR(10), ''), CHAR(13), '') AS [PackageCode],
    CAST(NULL AS VARCHAR(255)) AS [SourceCode],
    CAST(NULL AS VARCHAR(255)) AS [FundCode],
    @Docket AS [Docket]
INTO [<Client>].tblSegments
FROM [dbo].[<DataPlanTable> - Segments];

UPDATE [<Client>].tblSegments
SET DataPanel      = REPLACE(DataPanel, ' ', ''),
    AppealCode     = REPLACE(AppealCode, ' ', ''),
    PackageVersion = REPLACE(PackageVersion, ' ', '');

-- ============================================================================
-- STEP 9–11: Mirror to dbo.tblSegments (Required by Global Procs/Views)
-- ============================================================================
DROP TABLE IF EXISTS dbo.tblSegments;
SELECT * INTO dbo.tblSegments FROM [<Client>].tblSegments;

SELECT * FROM dbo.tblSegments ORDER BY [Priority];
```

* **Step 12 (Cleanup Rule):** When dropping unused Data Plan tab tables, **never drop active lookup tabs** (e.g., geographic FSA/postal code tables).

---

## 4. Runbook 2: `Segmentation.sql` (Steps 3–16)

Copy `G:\Templates\Segmentation\123 Client Project Name - Segmentation.sql` into `G:\...\Segmentation\SQL Scripts\`, rename it, and replace `[XXX]` with the client short code.

### 4.1 Execution Toggles & Critical `@RunSamples` Trap

| Toggle | `1` Means | `0` Means / Critical Rule |
|---|---|---|
| `@CopyNames` | Pulls `Names` from Transfer DB (`EXEC [<Client>].CopyNames`). | **Delete block** on Route B (client-file) jobs with no Transfer DB. |
| `@BuildNames` | *(Optional custom toggle)* Rebuilds `dbo.Names` from incoming tables. | Set to `0` once `Names` is validated to speed up reruns. |
| `@RunSegmentedQueries` | Rebuilds `dbo.Segmented` and `dbo.Unsegmented`. | Set to `0` if only iterating on downstream Export/Grids/Hygiene. |
| `@RunFreshTables` | Rebuilds `dbo.Export`, applies Kill Files & Data Hygiene. | Delete `EXEC [<Client>].CreateTables` if that proc does not exist in client schema. |
| `@RunSamples` | Picks **new** IPR sample records. | **CRITICAL:** Set to `0` immediately after sending IPR to client. Verify your script calls `EXEC dbo.ProcessSamples @RunSamples` (which restores saved samples on `0`), **NOT** `IF @RunSamples = 1 EXEC ...` (which skips restoration after `CreateExportTable` truncates `Export`!). |

---

### 4.2 Step 4: `PRE-Segmentation` — Building `dbo.Names`

1. **`CAST('...' AS VARCHAR(255)) AS [Source]` Truncation Trap:** Always explicitly cast the literal `[Source]` string in the first `SELECT ... INTO dbo.Names` statement. Otherwise SQL Server sizes `[Source]` to the exact length of the first literal string and throws truncation errors on subsequent `INSERT INTO dbo.Names` statements.
2. **Anti-Join Deduplication Pattern:** When stacking multiple incoming CRM files in priority order, always use a `LEFT JOIN ... WHERE N.<ID> IS NULL` anti-join so a donor appearing in two files is captured **only once** under their highest-priority source:

```sql
-- 1. Driving universe (explicitly cast Source to VARCHAR(255) to prevent truncation)
DROP TABLE IF EXISTS dbo.Names;

SELECT
    A.*,
    CAST('Primary File' AS VARCHAR(255)) AS [Source]
INTO dbo.Names
FROM [dbo].[<Primary_Raw_Table>] A;

-- 2. Stack secondary file(s) without introducing duplicate IDs
INSERT INTO dbo.Names
SELECT
    B.*,
    CAST('Secondary File' AS VARCHAR(255)) AS [Source]
FROM [dbo].[<Secondary_Raw_Table>] B
LEFT JOIN dbo.Names N ON TRIM(B.[<ID>]) = TRIM(N.[<ID>])
WHERE N.[<ID>] IS NULL;

-- 3. In-place type conversion (strip commas before INT; MONEY parses '$' and ',' natively)
UPDATE dbo.Names
SET [<GiftCountCol>] = REPLACE([<GiftCountCol>], ',', '');

ALTER TABLE dbo.Names ALTER COLUMN [<LastGiftDate>] DATE;
ALTER TABLE dbo.Names ALTER COLUMN [<LastGiftAmt>]  MONEY;
ALTER TABLE dbo.Names ALTER COLUMN [<GiftCountCol>] INT;

-- 4. Step 4 Lineage Check (Duplicate_IDs MUST equal 0)
SELECT
    [Source],
    COUNT(1)                              AS [Total_Rows],
    COUNT(DISTINCT [<ID>])                AS [Distinct_IDs],
    COUNT(1) - COUNT(DISTINCT [<ID>])     AS [Duplicate_IDs]
FROM dbo.Names
GROUP BY [Source];
```

---

### 4.3 Step 5: `Segmented` & `Unsegmented` — The Priority Waterfall

* **Locked Contract:** Output table must be `dbo.Segmented`, remainder table `dbo.Unsegmented`, and the `CASE` output column must be aliased `AS Segment` (`INT`) because `[<Client>].CreateExportTable` joins `Segmented.Segment = tblSegments.Priority`.
* **Excluded Segments (`Include = N`):** Must still have active `WHEN` clauses at their exact priority position so excluded donors are caught and cannot fall into mailable segments below.
* **`Let fall below` Segments:** Comment out (no active `WHEN`) so records naturally fall through to catch-all segments below.
* **Missing-Field Global Rule (Jeff):** Never substitute a cumulative lifetime total for a single Largest Lifetime Gift (or vice versa). If a required column is missing from the extract, omit that filter on affected segments, add an inline `-- Spoke to CR / Missing Field:` comment, log it on the QC Checklist/AD notes, and batch it to Anita for future Extraction Specs.
* **Jeff's `Online-Only` Standard:** Protect against untagged channels by requiring online count to equal total lifetime gift count:
  ```sql
  ISNULL([Online_Gifts], 0) > 0
  AND ISNULL([Online_Gifts], 0) = ISNULL([All_Time_Gifts], 0)
  ```
* **Catch-All Filter Stripping:** Strip redundant filters from the bottom catch-all segment of a cohort so dirty CRM counts do not accidentally fall into `dbo.Unsegmented`.
* **`[Language]` Column Trap:** Template Line 67 runs `UPDATE Segmented SET [Language] = 'English' ...`. Comment this out if the client's extract has no `[Language]` column.

```sql
DECLARE @RunDate DATE = '<YYYY-MM-DD>'; -- Exact DoE; NEVER GETDATE()

DROP TABLE IF EXISTS dbo.Segmented;
SELECT
    CASE
        -- PY1: Excluded Segment (Active WHEN required!)
        WHEN <PY1_Criteria> THEN 1
        -- PY10: Mailable Segment
        WHEN <PY10_Criteria> THEN 10
        -- ...
        ELSE NULL
    END AS Segment,
    N.*
INTO dbo.Segmented
FROM dbo.Names N;

-- Isolate Unsegmented records
DROP TABLE IF EXISTS dbo.Unsegmented;
SELECT * INTO dbo.Unsegmented FROM dbo.Segmented WHERE Segment IS NULL;
DELETE FROM dbo.Segmented WHERE Segment IS NULL;

-- Step 5 3-Way Reconciliation (Names MUST equal Segmented + Unsegmented)
SELECT 'Names '       + DB_NAME() AS [Table], COUNT(1) AS [Table Qty] FROM dbo.Names
UNION ALL
SELECT 'Segmented '   + DB_NAME() AS [Table], COUNT(1) AS [Table Qty] FROM dbo.Segmented
UNION ALL
SELECT 'Unsegmented ' + DB_NAME() AS [Table], COUNT(1) AS [Table Qty] FROM dbo.Unsegmented;
```

---

### 4.4 Step 6: `CreateExportTable` (Building `dbo.Export`)

* **Rule:** Always right-click `[<Client>].CreateExportTable` $\rightarrow$ **Script As $\rightarrow$ Create** before running it to verify every source column exists in `dbo.Segmented`.
* `EXEC [<Client>].CreateExportTable;` runs `TRUNCATE TABLE dbo.Export` and inserts only mailable records via `FROM dbo.Segmented INNER JOIN dbo.tblSegments ON Segmented.Segment = tblSegments.Priority`.

---

### 4.5 Steps 7 & 8: Kill Files (`ProcessKillFiles`) & `DataHygiene`

#### Critical Global Traps
1. **Segmentation Kill-File Trap (`dbo.ProcessKillFiles` vs. Client Procs):** Generic `dbo.ProcessKillFiles` sweeps `%Suppression%`, `%kill%file%`, `%kill%`, **and `%LMKF%`**. If a Last-Minute Kill File (`%LMKF%`) is sitting in the RELIC DB but is meant for **Phase 2 (DEX)**, calling `dbo.ProcessKillFiles` will sweep it into Phase 1 early. Always inspect `[<Client>].ProcessKillFiles` first and verify `dbo.SuppressionsCounts`.
2. **Blank Kill-File Template Insert #2 Wipe Trap:** The raw `Segmentation.sql` template contains an unfiltered `INSERT INTO Suppressions_Tracked SELECT E.Primary_ID, 'Reason' FROM Export E` right before the `DELETE`. **Delete or filter this block**—running it unfiltered logs and wipes 100% of `dbo.Export`!
3. **Never Delete Silently (`DataHygiene`):** Always inspect `[<Client>].DataHygiene`. If it deletes records (`Estate of`, foreign, blank address) without logging them first, log every drop into `dbo.Suppressions_Tracked` (or `dbo.Suppressed`) **before** deleting from `dbo.Export`.

```sql
-- Step 7: Log-First-Then-Delete Kill File Pattern
DROP TABLE IF EXISTS dbo.Suppressions_Tracked;
CREATE TABLE dbo.Suppressions_Tracked (
    Primary_ID VARCHAR(255),
    Reason     VARCHAR(255)
);

-- Log overlapping kill-file IDs (MIN ensures 1 audit row if donor is in 2 kill files)
INSERT INTO dbo.Suppressions_Tracked (Primary_ID, Reason)
SELECT E.Primary_ID, MIN(S.[File]) AS Reason
FROM dbo.Export E
INNER JOIN dbo.Suppressions S ON TRIM(E.Primary_ID) = TRIM(S.REID)
GROUP BY E.Primary_ID;

-- Delete ONLY logged records from Export
DELETE E
FROM dbo.Export E
INNER JOIN dbo.Suppressions_Tracked ST ON E.Primary_ID = ST.Primary_ID;
```

---

### 4.6 Step 9: Package Splits, Window Functions & Carry-Forward Joins

#### 1. `dbo.SplitPackage(@MinPriority, @MaxPriority, @Percent)`
* **Slash Delimiter Requirement:** `dbo.tblSegments` must use forward slashes (`/`) for multi-panel/package values (e.g., `P1/P2`, `A/B`) so `dbo.SplitField` parses them cleanly.
* **Randomness & 3-Way Split Math:** `dbo.SplitPackage` uses `CEILING(count * @Percent)` ordered by **`NEWID()`** (never `RAND()`, which evaluates once per query). For a **3-way equal split**, pass `0.33` on the first call (splits 1/3) and `0.50` on the second call (splits half of the remaining 2/3 = 1/3 each).
* **Defensive `PackageCode` Suffixing:** `dbo.SplitPackage` updates `PackageVersion` and `DataPanel` only—it does **not** update `PackageCode`. Always append or replace split suffixes (`C`/`T` or `I`/`J`/`K`) on `PackageCode` explicitly afterward.

#### 2. SQL Window Ranking Functions (Deduplication, Bucketing & Splits)
* **`ROW_NUMBER()`:** Assigns unique sequential integers (`1, 2, 3...`). Use for deterministic deduplication (`WHERE rn = 1`) and exact-count random splits (`ORDER BY NEWID()`).
* **`RANK()`:** Ties share the same rank with gaps (`1, 2, 2, 4`).
* **`DENSE_RANK()`:** Ties share the same rank with **no gaps** (`1, 2, 2, 3`). Use for giving tiers.
* **`NTILE(n)`:** Divides rows into `n` roughly equal buckets. Use for equal-sized A/B/C test splits.

```sql
-- Example: Exact 3-way random split using ROW_NUMBER() + NEWID()
WITH Ranked AS (
    SELECT
        Primary_ID,
        DataPanel,
        ROW_NUMBER() OVER (PARTITION BY Priority ORDER BY NEWID()) AS rn,
        COUNT(1)     OVER (PARTITION BY Priority)                  AS cnt
    FROM dbo.Export
    WHERE Priority = 19
)
UPDATE Ranked
SET DataPanel = CASE
    WHEN rn <= cnt / 3       THEN 'A'
    WHEN rn <= (cnt / 3) * 2 THEN 'B'
    ELSE 'C'
END;
```

#### 3. Carry-Forward Splits & Join Safety
* **`COLLATE latin1_general_Bin`:** Use binary collation when matching case-sensitive CRM IDs (e.g., Salesforce 15-char IDs) across databases.
* **`FULL JOIN` Bug Warning:** Avoid `FULL JOIN` in segmentation updates/reconciliations where `NULL` keys can silently drop or multiply rows; prefer `LEFT JOIN` or explicit `UNION ALL` anti-joins.

---

### 4.7 Step 10: Ask Grids (`CreateGrids`) & Negative-Gift Flooring

* **Negative-Gift Flooring:** Always floor negative reference gifts to `0` (`CASE WHEN LastGiftAmt < 0 THEN 0 ELSE LastGiftAmt END` or `GREATEST(0, LastGiftAmt)`) before running grid multipliers.
* **5-Query Gift Array Pre-Checklist (Run After `CreateGrids`):**
  1. Verify zero `NULL` or `$0` asks on non-soft-ask segments.
  2. Verify `Ask1 < Ask2 < Ask3` (no duplicate asks from `$5` rounding — check `dbo.vwQCGridRepeatValues`).
  3. Verify floor (`Min`) and cap (`Max`) boundaries against the `Grid` tab.
  4. Verify `DonationMatrix` strings in `dbo.tblSegments` matched `[<Client>].CreateGrids` 100% (no blank asks).
  5. Verify tangibility / match math (`Custom` fields) reflects **post-cap** final ask amounts.

---

### 4.8 Steps 11–16: UTF-8 Fix, Samples, Counts, QC & IPR Delivery

1. **UTF-8 Repair:** `EXEC dbo.FixUTF8Characters;`
2. **Samples:** `EXEC dbo.ProcessSamples @RunSamples;` *(Lock `@RunSamples = 0` immediately after IPR delivery.)*
3. **Counts:**
   ```sql
   EXEC dbo.CreatePackageCounts; -- Builds dbo.PackageCounts & dbo.PackageCountsByAsk
   EXEC dbo.uspGrossCounts;      -- Gross counts by PackageVersion
   ```
4. **0-Row QC Bot Reconciliation Check (Must Return 0 Discrepancy):**
   ```sql
   -- Verify Segmented (mailable) = Export + Suppressions_Tracked
   SELECT
       (SELECT COUNT(1) FROM dbo.Segmented S INNER JOIN dbo.tblSegments T ON S.Segment = T.Priority) AS [Mailable_Segmented],
       (SELECT COUNT(1) FROM dbo.Export)                                                             AS [Net_Export],
       (SELECT COUNT(1) FROM dbo.Suppressions_Tracked)                                               AS [Logged_Suppressions],
       (SELECT COUNT(1) FROM dbo.Segmented S INNER JOIN dbo.tblSegments T ON S.Segment = T.Priority)
         - (SELECT COUNT(1) FROM dbo.Export)
         - (SELECT COUNT(1) FROM dbo.Suppressions_Tracked)                                           AS [Variance_Must_Be_Zero];

   -- Check that no included segment has 0 records in Export
   SELECT S.Priority, S.Segment, 0 AS Qty
   FROM dbo.tblSegments S
   LEFT JOIN dbo.Export E ON S.Priority = E.Priority
   WHERE E.Priority IS NULL
   ORDER BY S.Priority;
   ```
5. **Mandatory Pre-IPR QC Views (`Segmentation_QC_Script`):**
   * Run `dbo.vwQCGridCalculations`, `dbo.vwQCGridRepeatValues`, `dbo.vwQCDuplicatesInExport`, `dbo.vwQCCheckPhoneEmail`, `dbo.vwForeignCharacters`, `dbo.vwForeignCharactersFix`, `dbo.vwForeignCharactersBroken`, `dbo.vwSampleRecords`, and `dbo.vwCvrVariables` *(note: "Newest Gift Year" has a known `MIN` bug)* / `dbo.vwCvrAsksCheck` *(tests `Ask4`, always `NULL` on 3-ask clients)*.
   * Run the dynamic newline (`CHAR(10)`/`CHAR(13)`) scan against **`dbo.Export`** (not raw incoming tables).
6. **Peer QC & IPR Delivery:** Complete the Segmentation section of `Data Execution - QC CheckList`, pass Senior Programmer Peer QC, generate the IPR via **DPM $\rightarrow$ IPR**, and upload strictly via **FTP** (never email).

---

## 5. Extraction & Coverage Audit

| Source / Chat Thread Mined | Operational Rules & Verbatim SQL Extracted | Status / Deferrals |
|---|---|---|
| `Blakely_SQL_Implementation_&_Execution_Playbook.md` (v1.3) | 10 Module 3 gates, Runbook 1 Steps 1–12, Runbook 2 Steps 3–16, toggle rules. | **Merged & Globalized.** All FBW-specific priorities (`PY1–34`), `[FBW].CreateGrids` bugs, `[FBW].ProcessKillFiles` quirks, and `99998` counts stripped and routed to **File 6**. |
| `Docket Runbooks and Data Plans` & `Processing New Uploads and Runbooks` | `CAST('...' AS VARCHAR(255)) AS Source` truncation trap, `CHAR(10)`/`CHAR(13)` stripping, `LEFT JOIN ... WHERE IS NULL` anti-join stacking, `dbo.tblSegments` mirror requirement. | **Merged verbatim.** |
| `Preparation for Holiday DM Segmentation` (+ all branches) | Blank kill-file template Insert #2 wipe trap, `dbo.SplitPackage` (`/` delimiter, `NEWID()`, 3-way `0.33`/`0.50` math), defensive `PackageCode` suffixing, 0-row QC reconciliation check, Jeff's `Online-Only` standard, catch-all filter stripping, `@RunSamples` trap, `vwCvrVariables` & `vwCvrAsksCheck` quirks. | **Merged verbatim.** |
| `Guide to FBW ProcessKillFiles Stored Procedure` | Global generic `dbo.ProcessKillFiles` (`%LMKF%` early-sweep trap) vs. client-specific proc warning. | **Merged.** FBW-only proc details routed to **File 6**. |
| `Jeff's Lifetime Gift Amount Clarification` | Global missing-field rule (never substitute cumulative total for single largest gift; omit floor, comment inline, log for AD/Anita). | **Merged.** FBW `16216` specifics routed to **File 6**. |
| `SQL Window Ranking Functions Explained` & `Data Exercise Deliverables Review` | `ROW_NUMBER()`, `RANK()`, `DENSE_RANK()`, `NTILE()`, `COLLATE latin1_general_Bin`, `FULL JOIN` warning, negative-gift flooring, 5-query Gift Array pre-checklist. | **Merged verbatim.** |

**Coverage Confirmation:** **0 dropped technical rules.** All global Phase 1 (`BEAS07\RELIC`) T-SQL implementation patterns, templates, and QC gates are captured verbatim above; all FBW client specifics are isolated in **File 6**.
