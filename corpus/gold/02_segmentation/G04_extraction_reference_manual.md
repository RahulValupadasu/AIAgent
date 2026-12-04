---
doc_id: G04
title: "Extraction — Getting Client Data In (reference manual)"
scope: global
phase: extraction
artifact_type: reference_manual
authority_rank: 2
source_fidelity: ocr_layer_unverified
source_lineage:
  - "M3-Extraction.pdf (10 screens, written reference manual)"
see_also: ["G03 (the Module 3 deck — same ground, less depth)"]
last_verified: 2026-12-04
---

# Extraction — Getting Client Data In

Week 2, alongside Module 4. Before you can segment, the client's data has to be in our warehouse, complete and in a shape you understand. A real job for each route lives in `G:\Clients`.

> `G:\Clients` is the historical record: **read from it, never save into it.**

## 1. How data arrives: six routes

Most clients sit firmly on one of six routes; **CHT mixes two (C and E)**. Identify the route before anything else: look at the last job's `Segmentation\Incoming Files` folder and the top of its segmentation script.

| Route | Clients (2025-26 jobs) | How you recognise it |
| --- | --- | --- |
| **A.** Client sends pre-segmented files | OC, TCT, FBC, WRHNF, KHP, SBF | One file per segment, or one large file with a segment / "Mailing Segment" column. The script has **no real `CASE`** |
| **B.** Client sends pre-summarized donor files; we segment | FBW, OFB, OHF, CI | One row per donor with first/last/largest gift already calculated. The standard template flow. **FBW is the worked example** |
| **C.** Client exports feed a standing Transfer database | UNHCR (Salesforce, weekly FTP), MoDC (Salesforce), WWF (Dynamics), CNHF (Raiser's Edge, migrating 2027; posted to BEASOS RAZOR), ACF (raw Salesforce exports) | A `[Transfer-<Client>]` database and a `"<Client>- Data Extraction.sql"` |
| **D.** We pull from the client's CRM | **RE NXT:** GSC, NCC, THS, VON · **Blackbaud CRM:** DC · **Salesforce:** CMHA | Query exports named with the docket, transaction bands by year, older history copied from earlier job databases |
| **E.** Database backup | CHT | A client CRM backup restored on our servers. An automation script builds `[Transfer-<Client>]`, so day to day this works like route C |
| **F.** Survey pulls | THPF, ADA, CAMH, CCS, BB | No DEX. Survey URLs, responder files. E-mail jobs extract the same way as the client's direct mail jobs |

Whatever the route, the output is tables in the job database: usually **Names** (one row per constituent) and, where you have transactions, **History** (or **Transactions**, depending on the client; one row per gift).

Pre-segmented clients usually go straight to **Segmented**. Clients with their own automation go to **Segmented** or **FinalData** and skip Names.

**Module 1 groups clients differently** — by service line, which maps onto these routes: "Log into the client's CRM" is route D (plus THS and CMHA, which we pull into a Transfer database); "Extract data from a client database backup or big files" is routes C and E; "Segment from files the client has already summarized" is route B; "Map files the client has already segmented" is route A.

## 2. Route A: pre-segmented client files

The client has already decided who gets what. Your job is to map their segments onto the data plan, apply our rules, and prove nothing was lost.

| Client | Where the segment comes from |
| --- | --- |
| FBC | One file per segment (`DM <code>.csv`). A cursor loads every `DM %` table into Names and takes the package from the file name |
| WRHNF | One CSV per segment; WRHNF `UNION`s the files with a hard-coded priority per file |
| TCT | "Campaign Name" in a Salesforce export, with the scanline already in the data |
| OC | One file. "All Segments for Blakely"; Segmented is the client file as sent |
| SBF | Client priorities 1–6 (i.e. VIPs, not included with every mailing) plus model scores; the score is appended to the package code |

### Checks that matter more on this route

- Every client segment maps to exactly one plan row, **and back**
- **Incoming = Export + Suppressed**, by segment. SBF's script has an "incoming vs export" query — use one on every job
- **No silent deletes.** Write every removal to Suppressed with a reason, and flag bad source rows to C/R rather than contacting the client yourself
- **Our suppressions may still apply.** If a client doesn't provide a suppression file **and** there is no indication in the documentation that suppressions have been applied, flag this to C/R immediately. **Get the response in writing, every job**

## 3. Route C: standing Transfer databases

The client's exports are loaded into a permanent `[Transfer - <Client>]` database, outside any one job, by a client-level extraction script. Each job then copies what it needs.

1. **Load the new extract.** UNHCR pulls arrive weekly by FTP into dated folders. **THS appends history incrementally**: it deletes rows from the new file's earliest gift date onward and re-appends, so an overlap is replaced, not doubled. MoDC and CNHF rebuild each pull.
2. **Run the extraction script, if present.** Current copies are in `G:\Automation Scripts`, one folder per client (CHT, CMHA, CNHF, MODC, UNHCR, VON, WWF). **It is a Git repository: commit and push after every change.** THS is the exception: its script is in its project folders under `G:\Clients\Toronto Humane Society`.
3. **In the job, copy Names across.** Usually `EXEC <Client>.CopyNames` (UNHCR, MODC, WWF, CNHF). THS uses a `SELECT INTO` behind an `@CopyTables` toggle; VON joins the Transfer table directly. UNHCR's `CopyNames` re-copies when counts or the latest gift date are out of sync with the Transfer database. **Check the latest gift date yourself** — CHT's script prints it when it copies (its stop for data more than 8 days old is commented out).

### Traps on this route

- **Salesforce IDs are case-sensitive.** MoDC's extraction compares IDs with `COLLATE Latin1_General_CS_AS` and its job scripts with `Latin1_General_BIN`. **Without a case-sensitive collation, two different IDs that differ only by case match each other.**
- **Line breaks inside address fields (`CHAR(10)`)** are split out into lines 2–5 by MoDC (and by UNHCR for its third-party file). Check for them on every Salesforce client.
- MoDC's extraction shows the structure to follow for any raw-transaction client: **standardize, build transactions, validate, summarize.**

## 4. Route D: CRM pulls

### Building history across job databases

CRM clients rarely re-pull all history. Old transaction bands are copied from earlier job databases and only new bands are pulled. This saves hours, but when source tables aren't named with the docket (e.g. only `Import-X`) it can cause a **cross-job failure**: the script names a database from a previous job. When you copy one forward, **list every database it reads from and confirm each is the one you mean.**

**When a client changes CRM, the IDs change too.** Check the match count on every join to older data — **an unmapped join matches nothing and raises no error.**

### Raiser's Edge NXT (worked example: Good Shepherd 16171)

Watch the whole Raiser's Edge video before your first pull. The viewing guide lists chapter start times, which are a little earlier than these.

| Video time | Topic |
| --- | --- |
| 00:00:04 | Logging in through the RDS (Citrix); two-factor authentication |
| 00:13:50 | Query types; static queries for segmentation, dynamic for reporting |
| 00:33:46 | Gift Import ID vs Gift ID; appeal split amount to avoid counting split gifts twice |
| 00:42:44 | Package ID from the root node (the one under Appeals repeats rows) |
| 00:47:53 | Query options: **check the soft credit setting every time** |
| 00:53:00 | Solicit codes and kill-file queries |
| 00:54:10 | Exports that time out: M drive plus Hosted Files; then pull transactions in 5–10 year bands |
| 01:31:19 | Head of household settings (avoid household duplicates) |
| 01:39:45 | Repeat campaigns: Save As the previous query and change only the dates |

**How a real NXT job is put together** — GSC 16171's Thanksgiving segmentation script shows the pattern:

- Constituents export (one row per donor), plus a Solicit Codes export, combined into **Names**
- Transactions pulled in bands named by year and date of extraction, e.g. `"16171 - Transactions (2025-DoE)"` and `"(2024-DoE)"`. Older history isn't pulled again: it is copied from the previous year's job database (**15092F**) and the new bands appended. **Check that the bands meet without a gap or an overlap**
- Recurring gift transactions loaded separately into **History-Monthly**, which drives the monthly segments (active, lapsed, recent upgrade)
- A **Summary** table built from History (first and last gift, yearly totals), which segmentation then uses. *This is the step that clients who send pre-summarized files do for us*

> **Pull it the same way every time.** Name the queries with the docket number, save them in the Blakely folder, and Save As from the last campaign rather than rebuilding. **Record the date of extraction** — every "to date of extraction" rule depends on it.

### Blackbaud CRM (worked example: Diabetes Canada)

Reference only; study when assigned to DC. DC is different: much of the segmentation happens **inside the CRM** as selections, smart fields and a marketing effort, and we export the result.

| Video | Topic |
| --- | --- |
| Q&E 00:02:31 | Logging in to DHub (separate browser profile; MFA from the account holder) |
| Q&E 00:11:35 / 00:50:01 | Smart fields: pre-calculated, refreshed overnight; new ones refresh only once DC schedules them |
| Q&E 00:27:30 | "For DM asks" excludes tributes, "for selects" includes them; **don't edit client-maintained queries** (~00:30:40) |
| Q&E 00:37:07 | Getting exports onto your machine (TS client → Downloads) |
| SP&M 00:14:28 | Split percentages apply to the remainder (33/50/100) |
| SP&M 00:41:38 | Export for the IPR; activate only after approval; remove members afterwards |
| SP&M 00:46:08 | Compare the exclusions report with last year's |

DC reference material is in `G:\Clients\Diabetes Canada`: Addressee/Salutation rules, solicit code lists, and the Smart Fields folder.

## 5. Raw-transaction extraction and backups

Reference only; not required in week 2.

### Salesforce exports into a Transfer database (worked example: March of Dimes)

MODC sends a set of Salesforce exports per pull (donor files, gift transactions, soft credits, monthly donations and more) into a dated folder under `Salesforce Segmentation Template\Incoming Data`. `MODC-Data Extraction [JJE].sql` (in `G:\Automation Scripts\March of Dimes Canada`) processes them in a fixed order:

1. Standardize the two donor files into one **Constituents** table
2. Build transactions (hard and soft credits, each credited to the right account)
3. **Validate** — appeal IDs not in the master table, and a gap between the file's latest date and the run date. **A failed check blocks the Segmented build but the summary steps still run, so read the messages**
4. Log suppressions and load Names
5. Classify and summarize into History

Use that structure for any raw-transaction client, but check the code against section 6 before reusing it. Each pull leaves a run log (`MODC.log`) beside the incoming data.

### Database backup into a Transfer database (worked example: Covenant House)

Since 2014, CHT's Raiser's Edge backup is restored on our servers and an automation script builds `[Transfer - Covenant]` (Segmented, history and solicitation tables). Each job is then a set of SQL scripts in its `Segmentation\SQL Scripts` folder:

- **`DB & Data Plan Prep.sql`** — builds `tblSegments`, `tblPackages` and `tblParameters` (docket, run date = mail date, appeal sequence, match factor, finder field). The other scripts read their settings from `tblParameters`
- **`Segmentation.sql`** — run in **SQLCMD mode**; it calls the scripts in its `Create Tables` folder. Copies Segmented from `[Transfer - Covenant]` and prints the latest gift date; raises a **`DB MISMATCH`** error if the database name doesn't match the docket (**the batch carries on, so read the messages**); then runs the CHT procedures: `CreateExportTable`, `ProcessKillFiles`, `DataHygiene`, `ApplyClientChanges`, `ApplyRFMCodes` and `ApplyRFMCuts` (from the approved RFM workbook, loaded with the RFMReader app), the `CreateGrid_*` procedure for the appeal sequence, the OCR scanline (a **SQL CLR function with a mod-10 check digit**; see `G:\Clients\Covenant House\Build OCR Scanline README.md`) and the `CreateIPR_*` tables
- **`Process IPR Feedback.sql`** — loads the client's change files into `CHT.ClientChanges` and `CHT.ClientAskChanges`, which `ApplyClientChanges` uses on the next run. **The files' format isn't consistent: check them carefully**
- **`Final Data.sql`** — adds seeds and creates the final export. **There is no Blakely DEX for CHT**

> The lesson for every client: if a client has its own pipeline, read its scripts' header notes and its procedures before touching the job, and **copy the previous campaign's scripts instead of starting fresh.** The backup date should match the latest gift date; report it when you submit.

## 6. Checks before you segment, on every route

Many of these are already in the QC script; this explains what each checks and why.

| Check | How |
| --- | --- |
| **Row counts match the source** | Compare table counts with the file's line count. Large CSVs can hide line breaks inside fields; the archive has a PowerShell line counter (`CountFileLines.ps1`, e.g. in the FBW 16212 and MoDC incoming folders) |
| **Date of extraction recorded** | Latest gift date in the data extraction, or the backup date. No gap between transaction bands |
| **Every code is known** | Appeal, fund and solicit codes all exist in the client's lists or master tables (as MoDC's validation does) |
| **Dates parse the right way round** | **OHF and KHP send dd/mm/yyyy.** KHP 16184 converts with `TRY_CONVERT(..., 103)` and notes that "AMBIGUOUS DATES CANNOT BE FIXED". Don't guess — flag to C/R and ask them to request an unambiguous format |
| **First ≤ last** | For every first/last pair (gift date, gift amount, year), count records where first > last. It should be 0. **NCC's extraction computes the one-time-gift and recurring first dates with `MAX` and last dates with `MIN`; CNHF's has the same swap.** The *overall* first/last dates in both are right, which is why it went unnoticed |
| **Formats understood** | Money as `"$1,234.56"`, negatives as `"(3000.00)"`; dates as `M/D/YYYY`; postal codes with and without spaces; encoding (cp1252 vs UTF-8) so accents load correctly |
| **Fields are what they say** | RE exports often put e-mails in the phone fields. Check what each column really holds |
| **IDs unique** | One row per constituent ID in the donor table |
| **Client rules read** | `"<Client> Client Data Specifics"` (e.g. TCT, OHF), `"<Client> Data Pulls"` (KHP), scanline format documents (ACF, TCT), and lookup, finder or backfeed layouts. **Read them before the first query** |
| **Job name is plain ASCII** | One job's name contained an en-dash, which garbled the `USE` statement and report names. Use a plain hyphen in folder and database names |

## 7. Exercises

1. Watch the Raiser's Edge video chapters in section 4. Explain in two sentences each: why Package ID from the root node; why the appeal split amount; why check the soft credit option.
2. Open GSC 16171's segmentation script (read-only). List every source table it loads, and say which come from the previous job.
3. Open the MODC extraction script. Find the two validation checks that stop the process, and describe what would happen without them.
4. Open CHT 16393F's `Segmentation.sql` (read-only). List what it copies from `[Transfer - Covenant]`, which `tblParameters` values it reads, and what it checks before building Export.
5. Open `"NCC - Data Extraction [DM].sql"` in NCC 16256F (read-only) and read the Historical Grouping calls around **lines 260–270**. Two pairs of fields will be wrong for every donor who has those gifts. Which, and how would the segmentation show it?
6. Open UNHCR 15894F's segmentation script. Find the `CopyNames` call and say what it checks before re-copying. Name two tables it uses that live in the Transfer database.
7. Open TCT 16233F's segmentation script. Find the commented-out query that checks every client campaign against `tblSegments`, and explain what each side of the `FULL OUTER JOIN` catches.
