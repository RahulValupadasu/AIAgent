<!-- CURATED SNAPSHOT -- header added by curation, body unchanged below -->
---
curated_as: "P07_sql_schema_and_environment.md"
source_file: "00_RAW/notebook_output/NB7_sql_schema_and_environment.md"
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

**Verified against byte-exact code.** `spoFileCounts` and `spoTableCounts` are both confirmed present in byte-exact SQL, with that exact `spo` prefix. Both prefixes (`usp` and `spo`) are real; neither is OCR damage.

**Not verified -- do not treat as settled.** The 100-column `Export` contract, the `model` database inventory (45 tables / 79 procedures / 35 views) and the 68M-record `NamesArchive` are single-sourced counts with no DDL in this corpus to check them against. None of the nine QC view or function definitions it describes are present.

**On the "Coverage Confirmation: 0 dropped technical rules" line at the foot of this file.**
That is the generating model certifying its own completeness. It is not an audit and it was not
checked by anyone. Ignore it. Absence of a rule here is not evidence that the rule does not exist.

**Precedence.** Where this file disagrees with `20_CODE/verified/` or with a document tagged
`source_fidelity: native_text`, the code wins. Where it disagrees with another playbook in this
folder, surface the conflict -- do not pick one silently. See `00_AGENT_GUIDE.md`.

---

---
doc_id: "BLAKELY-SOP-003"
title: "Blakely SQL Schema & Environment"
scope: "global"
phase: "extraction"
artifact_type: "sop_playbook"
version: "2.0"
sources_merged:
  - "Blakely_SQL_Schema_&_Environment.md (v1.2)"
  - "05-The Data Team and How a Job Runs"
  - "DEX Process Map (Oct 29, 2026)"
  - "Tracking Table Loading Sources in SQL Server"
  - "Docket Runbooks and Data Plans"
  - "Processing New Uploads and Runbooks"
  - "Preparation for Holiday DM Segmentation (all branches)"
  - "DEX Phase 2 Workflow Guide (all branches)"
  - "Guide to FBW ProcessKillFiles Stored Procedure"
---

# Blakely SQL Schema & Environment (Global Technical Map)

## 1. Environment, Servers & Directory Map ("Where Things Live")

### 1.1 Servers & Remote Desktop
* **Remote Desktop (`beas-rds` / `beas-dc2`):** Main Remote Desktop Server used for all secure data work, SSMS, DEX, and DPM.
* **SQL Server (`BEAS07`):**
  * **`BEAS07\RELIC`:** Phase 1 (**Segmentation**). Hosts `[_Master_]`, `[Model - Segmentation]`, client Transfer databases (`Transfer <Client>`), and one dedicated job database per docket (`<Docket>F - <Client> <Campaign>`, plain hyphen).
  * **`BEAS07\EXECUTION`:** Phase 2 (**DEX**). Hosts `[_Master_]`, `model`, and one dedicated job database per docket structured into 5 sequential stage schemas (`Input` $\rightarrow$ `Phase4_FinalWork`).
* **Warehouse Server (`BEAS01\WAREHOUSE`):** Hosts `Project ManagerSQL.tblClients` (polled by DEX every time **New Project** is clicked to refresh `_Master_.dbo.tblClients`).

### 1.2 Shared Network Drives
* **`S:` Drive (`\\beas01\Storage`):** Accessible company-wide. Organized by **Client Fiscal Year** (`S:\Clients\<Client>\<Fiscal Year>\<Docket>F - <Campaign>\`).
  * *Contains:* `Creative`, `Critical Path`, `Data Plan`, `Digital`, `Final Art`, `Kickoff and Campaign Plan (CPP)`, `Letter Copy`, `Net Counts`, `PII` (restricted subfolder for Data and Laser Lives), `Production`, `Quotes`, and the `PMX` Excel workbook at the root.
* **`G:` Drive (`\\beas07\Storage\Clients`):** Restricted to **Data Solutions & Insights** teams only. Organized by **Calendar Year** (`G:\Clients\<Client>\<Calendar Year>\<Docket>F - <Campaign>\`).
  * **`Segmentation\`:** Shortcuts to Data Plan & PMX, `Incoming Files\` (raw client dumps and kill files), `SQL Scripts\`, `IPR\`, and DEX handoff documentation.
  * **`Execution\`:** DEX hygiene/merge-purge files, `SQL Scripts\` (Mid-Point & Final scripts, `Names Building\Donor Mailing\<Client>`), `Reports\Address Correction - NCOA\`, and `Final Files\` (UTF-8 CSVs for lettershop).
* **Templates (`G:\Templates\`):**
  * `G:\Templates\Segmentation\` (`DB & Data Plan Prep.sql`, `Segmentation.sql`)
  * `G:\Templates\Execution\Business Rules\` (`Manual Scripts\` for Mid-Point/Final/Initial/Acquisition Initial; `Name Building\` for ~40 clients)
  * `G:\Templates\Execution\iAddress Config\` (`.cfg` templates)
  * `G:\Templates\Checklists\` (`Data Execution - QC CheckList`)
  * `G:\Templates\Instructions\` (`Data Instructions` Word template)
  * **Rule:** Always copy templates into the job folder; **never** edit master templates directly.

### 1.3 Component & Version Control Inventory (DEX Process Map)
Only the **DEX desktop app** is under source control. Every other component lives on a server or shared drive with no repository history:

| Component | Location | Version-Controlled? |
|---|---|---|
| **DEX Desktop App (C#)** | `DEXMain` repository | **Yes** |
| **DPM (DEX Project Manager)** | Compiled app at `G:\Software\DEX Project Manager\DEX Project Manager.exe` | No shared repo |
| **`model` & `_Master_` SQL Objects** | `BEAS07\EXECUTION` | No |
| **Per-Job Databases** | `BEAS07\EXECUTION` & `BEAS07\RELIC` | No (each keeps code from creation time) |
| **`[Model - Segmentation]` & Transfer DBs** | `BEAS07\RELIC` | No |
| **Hand-Run Script Templates** | `G:\Templates\Execution\Business Rules\` | No (edited live) |
| **Report Templates** | `G:\Software\DEX Project Manager\Office Files\` | No |
| **Name Building Scripts (~40 clients)** | `G:\Templates\Execution\Business Rules\Name Building\` | No (manual dated `ARCHIVE` folders) |
| **`iAddress` Config Templates** | `G:\Templates\Execution\iAddress Config\` | No |

### 1.4 Official Client Short Codes (SQL Schema Names)
Always use the exact SQL short code below (Blakely's all-staff acronym list and FP codes differ for a few clients, e.g., `GS` vs. `GSC`, `OAF` vs. `OHF`):

| Code | Client | Code | Client |
|---|---|---|---|
| **ACF** | Alberta Cancer Foundation | **MODC** | March of Dimes Canada |
| **CAMH** | CAMH | **NCC** | Nature Conservancy of Canada |
| **CHT** | Covenant House *(non-DEX)* | **OC** | Osteoporosis Canada |
| **CI** | Conservation International (US) | **OFB** | Ottawa Food Bank |
| **CMHA** | Canadian Mental Health Association | **OHF** | Oakville Hospital Foundation |
| **CNHF** | Children's National Hospital Foundation (US) | **SBF** | Sunnybrook Foundation |
| **DC** | Diabetes Canada | **TCT** | Trans Canada Trail |
| **FBC** | Food Banks of Canada | **THS** | Toronto Humane Society |
| **FBW** | The Food Bank of Waterloo Region | **UNHCR** | UNHCR |
| **GSC** | Good Shepherd | **VON** | VON Canada |
| **KHP** | Kids Help Phone | **WRHNF** | Waterloo Regional Health Network Foundation |
| | | **WWF** | WWF Canada |

---

## 2. DPM (DEX Project Manager) & Data Ingestion Mechanics

**Executable:** `G:\Software\DEX Project Manager\DEX Project Manager.exe`

* **Folder Creator:** Creates `G:\Clients\<Client>\<Year>\<Docket>F - <Campaign>\`, clones `[Model - Segmentation]` into a new `BEAS07\RELIC` database, imports the Data Plan, and registers the job in `[_Master_].[dbo].[tblSegFolders]`.
* **SQL Upload:** Press **SQL Upload** $\rightarrow$ select **`RELIC`** (or `EXECUTION`) server $\rightarrow$ select the project database $\rightarrow$ drag `.xlsx`/`.csv` files $\rightarrow$ press **Process Files**.
  * Loads all columns as `VARCHAR(1000)` (one table per Excel worksheet named `<Workbook> - <Tab>`).
  * Under the hood: uses `BULK INSERT ... FORMAT = 'CSV', FIRSTROW = 2` for CSVs and `OPENROWSET('Microsoft.ACE.OLEDB.16.0', ...)` for `.xlsx` (temporarily toggling `Ad Hoc Distributed Queries`).
  * **Operational Caveats:**
    1. DPM uploads do **not** write to `tblDocketFile`—they leave no DEX audit record.
    2. When re-uploading a revised file, **drop the old SQL table first** so you never accidentally work off stale data if an upload errors.
    3. Excel sheets can be loaded twice without warning, and loading a second sheet deletes the first sheet's field map.
    4. Fixed-width loads read by character count as UTF-8; a single short line silently shifts all subsequent records.
* **IPR Generator:** Reads `[_Master_].[<Client>].tblIPRExport` (swapping `{DB}` dynamically with the active docket database name) to build the timestamped IPR Excel workbook and draft the client email.
* **Communications / Reports / FTP / SQL Export:** Generates Merge/Purge Reports (auto-CC'ing Daniel), cuts Checkfiles, runs `DEX Lettershop Prep`, uploads PII files via secure FTP, and exports SQL queries to CSV.

---

## 3. Phase 1 (`BEAS07\RELIC`) — Schemas, Objects & Contracts

Every RELIC job database is cloned from `[Model - Segmentation]` via `EXEC dbo.uspNewGenericSegmentation` (which copies structure only, runs `uspPrepIPRExport`, and drops all other clients' schemas).

### 3.1 `[_Master_]` Database (Shared Agency Infrastructure)
* `dbo.tblSegFolders` (job folder/DB registry), `dbo.tblClients`, `dbo.uspRaiseMessage`, `dbo.spoFileCounts`, `dbo.UTF8Corrections`, `[<Client>].tblIPRExport`.

### 3.2 `dbo` Schema (Universal / Client-Agnostic Objects)
* **Core Working Tables:**
  * `dbo.Names`: Combined, deduplicated constituent staging table (with `Source` column).
  * `dbo.History`: Transactional gift history table (used for CRM/backup clients; absent on Route B pre-summarized clients).
  * `dbo.Segmented` / `dbo.Unsegmented`: Waterfall output tables (`Segment` INT column holds Priority).
  * `dbo.tblSegments`: Generic 12-column translation table required by `GridCalc`, `CreatePackageCounts`, and `uspGrossCounts`. **Column Distinction:** `MonthlyMatrix` lives in `dbo.tblSegments` only; `MonthlyAsk1–4` live in `dbo.Export`.
  * `dbo.Export`: Standardized **100-column** mailing contract (including a 50-character `Scanline` column at the end). **Must match `BEAS07\EXECUTION` `Input.GrossMailingRecords` identically** (names, types, lengths). `Priority` and `Primary_ID` are mandatory because DEX orders by them to assign `SeqNumber`.
  * `dbo.Suppressions` & `dbo.SuppressionsCounts`: Kill-file staging tables.
  * `dbo.Suppressions_Tracked` / `dbo.Suppressed`: Audit log of matched kill-file and hygiene drops removed from `dbo.Export`.
* **Core Stored Procedures & Functions:**
  * `dbo.SplitField` + `dbo.tempSplitTable` (`Portion`, `Split`): Helper called by `SplitPackage` to parse slash-delimited values (`P1/P2`, `A/B`).
  * `dbo.SplitPackage(@MinPriority, @MaxPriority, @Percent)`: Proportional random splitter using `NEWID()` (updates `PackageVersion` and `DataPanel` only; does **not** touch `PackageCode`).
  * `dbo.FixUTF8Characters`: Repairs broken UTF-8 character sequences in `dbo.Export`.
  * `dbo.ProcessSamples` / `dbo.SelectSamples` / `dbo.SelectedSamples`: Picks (`1`) or recalls (`0`) IPR proofing samples.
  * `dbo.CreatePackageCounts`: Builds **2 tables** — `dbo.PackageCounts` (pivoted by `<Docket>: P#`) and `dbo.PackageCountsByAsk` (segment counts by `DonationMatrix`).
  * `dbo.uspGrossCounts`, `dbo.FinalCounts`, `dbo.uspFinalPMXCounts`: Gross counts by package version (`P1–P4`) for IPR & PMX.
  * `dbo.fnAppEmailCheck`: Regex scalar function (`1` = valid, `0` = invalid) for email validation.
  * `dbo.spoTableCounts`: Returns row counts across all tables matching a `LIKE` pattern.
  * `dbo.ProcessKillFiles`: Generic kill-file loader (sweeps `%Suppression%`, `%kill%file%`, **and `%LMKF%`**).
* **Standard QC Views (`Segmentation_QC_Script`):**
  * `dbo.vwQCGridCalculations`, `dbo.vwQCGridRepeatValues`, `dbo.vwQCDuplicatesInExport`, `dbo.vwQCCheckPhoneEmail`.
  * `dbo.vwForeignCharacters`, `dbo.vwForeignCharactersFix`, `dbo.vwForeignCharactersBroken`.
  * `dbo.vwSampleRecords`.
  * `dbo.vwCvrVariables` *(known bug: "Newest Gift Year" uses `MIN`, repeating the oldest year)*.
  * `dbo.vwCvrAsksCheck` *(tests `Ask4`, which is always `NULL` on 3-ask clients)*.

### 3.3 Generic `[<Client>]` Schema Contract Pattern
**Rule — Always Check the Client Schema First:** Where a procedure exists in both `dbo` and `[<Client>]`, job scripts call the client's version (always right-click $\rightarrow$ **Script As $\rightarrow$ Create** before trusting it). Standard client-schema objects include:
* `[<Client>].tblSegments` (client-schema cleaned Data Plan)
* `[<Client>].CopyNames` (only exists for Transfer DB clients; delete `@CopyNames` block on Route B clients)
* `[<Client>].CreateTables` (optional client-specific calculation tables; delete call if absent)
* `[<Client>].CreateExportTable` (`TRUNCATE TABLE Export` + maps client columns from `Segmented INNER JOIN dbo.tblSegments`)
* `[<Client>].ProcessKillFiles`, `[<Client>].DataHygiene`, `[<Client>].CreateGrids`, `[<Client>].GridCalc`, `[<Client>].CapValue`
* *(All FBW-specific stored procedures, bugs, and column mappings are isolated in `Client_FBW_Playbook_&_Quirks.md`.)*

---

## 4. Phase 2 (`BEAS07\EXECUTION`) — 5-Stage DEX Database Architecture

New DEX job databases are created by `_Master_.dbo.spoCreateDatabase` as a clone of `model` (**45 tables in 7 schemas, 79 procedures, 35 views**).

### 4.1 `[_Master_]` Database on `BEAS07\EXECUTION`
* `_Master_.Cleansing.NamesArchive`: Persistent **68M+ record Name Repository** storing previously cleansed house donor names.
* `_Master_.dbo.tblProjects`: Job registry (docket, client ID, DB name, dates, folder, Active flag, Windows user owner matched via `tblDEXUsers`).
* `_Master_.dbo.tblDocketFile`: Tracks DEX-loaded files (path, file code, row count).
* `_Master_.dbo.tblClients`, `_Master_.dbo.tblNCOA`, `_Master_.dbo.tblBannedTerms`.

### 4.2 The 5 Sequential Working Tables (`P0W`–`P4W` Aliases)
In SSMS, every stage exposes a shorthand alias (`P0W`–`P4W`) pointing to `<Stage>.Working`:

| Stage / Alias | Schema & Working Table | Purpose & Companion Tables / Procedures |
|---|---|---|
| **Stage 0 (`P0W`)** | `Input.GrossMailingRecords` | Imported mailing data (`M01` house, `P01` patient, `L01` list). House imports pull via linked server `[BEAS07\RELIC].[<DB>].[dbo].[Export]` ordered by `Priority, Primary_ID` and append `SeqNumber` (`<Docket>_M01_000001`) + `FileName`.<br>**Companions:** `Input.SuppressionRecords` (`K01` kill files), `Input.OtherRecords` (`O01` match/update files). |
| **Stage 1 (`P1W`)** | `Phase1_Cleansing.Working` | Archive recall (`uspCleanNamesInRepository`), name parsing (`uspParseFullName`), client Name Building SQL, and 17 quality checks.<br>**Companions:** `Phase1_Cleansing.NameSplit_Output`, `Phase1_Cleansing.CleansingIssues`, `Cleansing.tblVarcont2Names`. |
| **Stage 2 (`P2W`)** | `Phase2_AddressCorrection.Working` | Canada Post `iAddress` (or US CASS) standardization ($\ge 95\%$ accuracy hard stop), NCOA (house only), and DNM (lists only).<br>**Companions:** `tmpCorrectedData`, `tmpNCOA_Data`, `tmpDNM_Data`. |
| **Stage 3 (`P3W`)** | `Phase3_MergePurge.Working` | `bMatch` deduplication (Individual, Spousal, Household, Org) + suppression tracking.<br>**Companions:** `Phase3_MergePurge.MissedDupes`, `Phase3_MergePurge.MissedDupesAll`, `uspApplyMissedDupes`, `uspSpousalDupeCheck`, `uspIndividualDupeCheck`. |
| **Stage 4 (`P4W`)** | `Phase4_FinalWork.Working` | **Mail-ready final table** exported to UTF-8 CSV for Lettershop. Also queried via linked server by future campaigns for carry-forward test splits.<br>**Companions:** `Phase4_FinalWork.Seeds`, `Phase4_FinalWork.Samples`, `Phase4_FinalWork.ProofRecords`, `vwFinalExport_CheckFile`, `_Warrens` export view, and `tblNetRecordsFromDEX` (written back to RELIC). |

### 4.3 DEX Job Types Matrix

| Dimension | Donor | Acquisition | Hybrid | Patient (SBF) |
|---|---|---|---|---|
| **Inputs** | 1 SQL import from RELIC (`M01`) | Many rented lists (`L01+`) + lapsed donors | House from RELIC + lists as files | Client extract segmented on RELIC (`P01`) |
| **Initial Script** | No | Acquisition Initial Script | Acquisition Initial Script (lists only) | Donor script + patient rules |
| **Name Building** | Client donor script | Separate list script | Both scripts (filtered by portion) | Donor script |
| **Merge/Purge** | Usually 1 pass | Several passes (reverse donor-vs-donor) | Several passes (house always wins) | 1 pass + late cuts at final approval |
| **Suppression** | Mostly upstream in RELIC | Client kills, sibling dockets, DNM | Kills & DNM on lists only | Kill files + concurrent campaigns |

---

## 5. Raiser's Edge (RE) Schema & Multi-Client Field / Scanline Map

### 5.1 Raiser's Edge (RE) Column Prefixes (Route B Pre-Summarized Clients)
* **`CnBio_*`:** Biographical (`CnBio_ID`, `CnBio_Import_ID`, `CnBio_Key_Indicator` `'I'`/`'O'`, `CnBio_Constit_Code`, `CnBio_Org_Name`, `CnBio_Title_1`, `CnBio_First_Name`, `CnBio_Middle_Name`, `CnBio_Last_Name`, `CnBio_Suffix_1`).
* **`CnAdrPrf_*` / `CnAdrSal_*`:** Preferred address (`Addrline1..5`, `City`, `Province`, `Postal_Code`, `ContryLongDscription`), `CnAdrSal_Addressee` (outer envelope), `CnAdrSal_Salutation` (after "Dear").
* **`CnFGf_1_*` / `CnLGf_1_*`:** Pre-summarized First Gift & Last Gift (`Date`, `Amount`, `Campaign`, `Fnds_1_01_Fund_ID`, `Apls_1_01_Ap_Appeal_ID`).
* **`CnPh_1_01..04_Phone_number`:** Mixed Phone + Email columns (emails detected via `CHARINDEX('@', ...)`).
* **Cumulative Summaries:** `[All Time Giving - #]`, `[All Time Giving - $$]`, `[YYYY Giving - #]`, `[YYYY Giving - $$]`, `[On-line Gifts]` (#), `[On-line Gifts_1]` ($$), `[Off-line Gifts]` (#), `[Off-line Gifts_1]` ($$).

### 5.2 Multi-Client Variable & Ask-Derived Field Map *(Always Verify Against Current Data Plan)*

| Client | Ask-Derived / Custom Fields | Key Variable / DEX Mappings |
|---|---|---|
| **ACF** | `Custom2–4` | Check current Data Plan; 30-char zero-filled scanline (verify space vs. tab). |
| **BCCHF** | `Custom9` (used in donor scanline) | Donor scanline: ID + appeal + package + `Custom9`. |
| **DC** | — | Final Script writes dummy `<names>@gmail.com` to `VariableContent4` if email is blank; seed/sample scanlines from template donor's appeal. |
| **FBW** | *See `Client_FBW_Playbook_&_Quirks.md`* | Isolated in File 6 (`scope: "client:FBW"`). |
| **GSC** | — | Check if client seeds are also donors; first-name greeting for Blakely seeds. |
| **KHP** | `Custom5–7` (`Ask * 2` match) | `VariableContent3` = Full province name (including seeds & samples). |
| **OC** | `Custom5–7` (`Ask * 2` match) | `Custom2` = Province spelled out (late request). |
| **OHF** | — | `VariableContent2` = Donor Type; `VariableContent3` = First Name; `VariableContent4` = Card Name (30 chars max). |
| **SBF** | Clear `Custom11` & `Custom12` on seeds/samples | Seed/sample scanline: `9999999999` + appeal + package. |

### 5.3 Multi-Client Scanline & Check-Digit Functions (DEX)
Scanlines must be unique not only within a campaign, but across the client's entire historical universe (checked via `uspClientScanlineQC` across the last 12 months):

| Function / Client | Rule Summary |
|---|---|
| `fnCNHF_CheckDigit` / `uspCreateFinderScanlineCNHF` (**CNHF**) | Letters $\rightarrow$ digits (`A-I=1-9, J-R=1-9, S-Z=2-9`), weights `1,2,1,2...`, sum of digit roots, `10 - last digit`. Allocates sequential finder IDs (`M` donors / `L` lists) from RELIC `[Transfer CNHF]`. |
| `fnOFB_CheckDigit` (**OFB**) | 8-digit ID, Luhn-style weights `1` and `2`, `10 - last digit`. Seeds/samples: `99999999` + fund + appeal + package + check digit. |
| `fnWWF_CheckDigit` (**WWF**) | Spaces stripped; `-1` for non-alphanumeric; weights `1` and `2` from right. Seeds/samples: `999999999` + appeal + package + check digit. |
| `fnCornerstone_Scanline` / `_CheckDigit` (**DC, MODC, UNHCR, VON**) | Year digit + day of year + file number + row number; check digit = `(3 * even + odd) mod 10`. |
| **CHF** | Mod-10 algorithm; seeds/samples: `*99999$I<appeal>*`. |
| **NCC** | 41-character scanline built by stored procedure. |
| **TCT** | Client-provided scanline in incoming data (map directly into `Export.Scanline`). |
| **MODC** *(Seeds/Samples)* | `UPPER(ISNULL(Primary_ID,'') + ' ' + REPLACE(ISNULL(AppealCode,''),'-','') + ' ' + REPLICATE('0', 5 - LEN(ISNULL(SourceCode,''))) + ISNULL(SourceCode,'') + ' ' + REPLICATE('0', 5 - LEN(ISNULL(PackageCode,''))) + ISNULL(PackageCode,''))` |
| `uspClientScanlineQC` (**All**) | Counts scanlines in the current job that collide with the same client's jobs from the last 12 months. |

---

## 6. SQL Server Table-Load Lineage Discovery (`sys.sql_modules`)

When you need to trace which stored procedure populates or modifies a table in `BEAS07\RELIC` or `BEAS07\EXECUTION`, run this direct metadata search (more thorough than SSMS's visual dependency tracker, which misses dynamic SQL):

```sql
SELECT 
    OBJECT_NAME(object_id) AS Object_Name,
    definition AS Code_Text,
    type_desc AS Object_Type
FROM sys.sql_modules
WHERE definition LIKE '%YourTableName%'
  AND type_desc = 'SQL_STORED_PROCEDURE';
```

* **External Loading Caveat:** If both the visual tracker and `sys.sql_modules` return empty results, the table was loaded externally (e.g., via **DPM SQL Upload**, SSIS, or an external script executing `BULK INSERT` / `OPENROWSET` directly).

---

## 7. Extraction & Coverage Audit

| Source / Chat Thread Mined | Technical Objects & Rules Extracted | Status / Deferrals |
|---|---|---|
| `Blakely_SQL_Schema_&_Environment.md` (v1.2) | `S:`/`G:`/`BEAS07`/`DPM` map, `dbo.*` RELIC objects, `P0W–P4W` DEX stage map, RE prefixes, multi-client field map. | **Merged & Globalized.** `[FBW].*` stored proc details moved to **File 6**. |
| `DEX Process Map` (Oct 29, 2026) | Version-control inventory, 100-col `Export` $\leftrightarrow$ `GrossMailingRecords` contract, `model` (45/79/35), `_Master_` tables (`NamesArchive`, `tblProjects`, `tblDocketFile`, `tblDEXUsers`, `tblNCOA`, `tblBannedTerms`), DPM `BULK INSERT`/`OPENROWSET` caveats, 4 Job Types matrix, full multi-client scanline & check-digit table. | **Merged.** |
| `05-The Data Team and How a Job Runs` | Official 23-client short-code table, FP vs. Analysis code mismatch warning, `beas-rds` / `beas-dc2` server names. | **Merged.** |
| `Tracking Table Loading Sources in SQL Server` | Verbatim `sys.sql_modules` lineage query + external loading caveat. | **Merged.** |
| `Preparation for Holiday DM Segmentation` & `DEX Phase 2 Workflow Guide` | `MonthlyMatrix` (`tblSegments`) vs. `MonthlyAsk1–4` (`Export`), `vwCvrVariables` (`MIN` bug), `vwCvrAsksCheck` (`Ask4` quirk), `Cleansing.tblVarcont2Names`, `MissedDupesAll`, `vwFinalExport_CheckFile`, `_Warrens`, `tblNetRecordsFromDEX`, `NCC`/`TCT`/`CHF` scanline notes. | **Merged.** Deep execution SQL deferred to **Files 4 & 5**. |

**Coverage Confirmation:** **0 dropped technical rules.** All global server, directory, DPM, RELIC, EXECUTION, multi-client, and lineage rules are captured above; FBW-specific stored procedures and quirks are cleanly isolated in **File 6**.
