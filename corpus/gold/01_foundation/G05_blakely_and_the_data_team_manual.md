---
doc_id: G05
title: "Blakely and the Data Team (reference manual)"
scope: global
phase: foundation
artifact_type: reference_manual
authority_rank: 2
source_fidelity: ocr_layer_unverified
source_lineage:
  - "M1- Blakely and the data team.pdf (6 pages, Module 1 manual)"
see_also: ["G01 (the Module 1 deck)"]
last_verified: 2026-12-04
---

# Blakely and the Data Team

Module 1. Week 1, about 4 hours reading plus setup with your trainer.

## 1. What the data team does — three service lines

### Segmentation

| Task | Clients |
| --- | --- |
| Log into the client's CRM, build queries, download into our warehouse | DC, GSC, NCC, THS, VON, CMHA (Salesforce, **since September 2026**) |
| Extract from a client database backup or "big files" | ACF, CHT, CNHF, MODC, UNHCR, WWF |
| Write queries on those extracts to segment: identify audiences, put them in priority order | The clients above |
| Segment from files the client has already summarized | CI, FBW, OFB, OHF |
| Map files the client has already segmented onto the data plan | FBC, KHP, OC, SBF, TCT, WRHNF |
| Apply variable information (paragraphs, ask amounts, tangibility), package splits and coding | All data clients |
| Apply exclusions, suppressions and ID-based kill files | All data clients |
| Prepare data for campaign-specific e-mail deployments | CMHA, CNHF, GSC, MODC, THS |

### DEX (Data Execution)

Everything between an approved IPR and the file the lettershop prints from.

- Compiling client data, external (rented) lists and name-and-address suppression files. **Applies to all data clients except CHT**
- Formatting names and addresses: address accuracy (Canada Post standardization; for **US clients such as CI and CNHF, USPS CASS**) and NCOA
- **Merge-purge** at one of four levels:
  - **Individual** — full name and address (most common for donor mailings)
  - **Individual + Spousal** — also matches "Mr. A" with "Mr. A and Mrs. B" at the same address
  - **Household** — last name and address (most common for acquisition mailings)
  - **Organization** — organization name and address, for records with no personal addressee
- Final work: scanlines (the machine-readable code line on the reply coupon) and special variable items such as supporter cards or labels
- Quality control (the "checkfile") and preparing the data for the lettershop

### Data Solutions

Affinity Survey data work · E-mail automation (DC, KHP Walk, UNHCR) · Data cleanup, e.g. patient data (SBF) · Other data processing, on demand.

## 2. Who you work with

| Role | Where you cross paths |
| --- | --- |
| **Account Director (AD)** | Owns the strategy. **Decides cuts when counts exceed budget**, and resolves data plan questions |
| **Account Manager (AM)** | Keeps the PMX up to date, seeds included. Gets budget information to the AD for cut strategies. Runs the CVR meetings and works with Ops on schedules |
| **Strategist** | Writes the data strategy that the data plan carries out |
| **Data plan creator** | Builds the data plan, presents it to the client, makes the revisions (R2, R3 …) |
| **Operations (Ops)** | Trafficking and schedules. **Tell Ops early if a deliverable will be late.** The Production Meeting is the main place to give schedule updates |
| **Print Production Specialists** | Need the field information for every variable element in the data |
| **CR (Client Relations)** | Some clients are comfortable with programmers contacting their data people directly; for others, contact goes through CR. **CR means the AM and AD above, not a separate team** |

Who plays which role per client: the **Client Assignments chart** in the Blakely All Staff Teams channel.

## 3. A direct mail job, start to finish

| Stage | What happens |
| --- | --- |
| **Extraction** (Data Pull) | Pull from the client's CRM or portal, or receive files and backups |
| **Segmentation** | Assign every record to a data plan segment by priority. Apply exclusions and kill files, split packages, build grids and variables |
| **Gross counts** | Counts before merge-purge, usually checked before the IPR goes out. Programmers flag anything over budget: the AD approves or gives a cut strategy. **If counts differ a lot from expectations, investigate** |
| **IPR** | Initial Process Report: counts by package and panel, sample records, QC views. Goes to the client for approval; **clients typically have 48 hours**. Dates are in **Function Point**; your manager sets priorities |
| **DEX** | Name and address formatting, address correction and NCOA, merge-purge, final work |
| **Post-MP counts** | Counts after merge-purge. **The cut strategy is applied here** if needed |
| **Checkfile** | Final QC of the lettershop file |
| **Lettershop** | The data goes to the lettershop. **"Laser lives" (LL)** are sample pieces with real data merged into the artwork, checked before mailing |
| **Net counts** | The lettershop sends back a **backfeed file**, used to generate a net mailing file. Net counts come from the final DEX counts, are compared with the backfeed counts (**after removing seeds**) and the PMX, and go to the client when everything agrees |
| **Killfile** | Last-minute suppressions (the **LMKF**), applied before the mail drops. Suppression files arriving earlier are applied during segmentation or DEX |

### How long it takes, by data source

| Source | Typical time, including QC |
| --- | --- |
| Client provides pre-segmented data | 2–3 days |
| Client provides raw data (we segment) | 3–4 days |
| Raiser's Edge backup | 4–5 days |
| Client portal (Salesforce, NXT, other) — two tasks: pull, then segment and build the IPR | 5+ days |

### E-mail jobs are different

- Extraction and segmentation are similar, and most e-mail jobs do have an IPR (check the client's last one). But **there is no DEX or lettershop after you, so you are the last data check**
- **Nothing else removes duplicates**: you dedupe on the e-mail address yourself
- Very little buffer. E-mail jobs are now trafficked alongside direct mail so they stay visible

### What causes delays

Volume (many records, segments, splits, overlays or variables) · a data plan or PMX that is wrong, missing information, out of date, contradictory or not approved on time · late client data or kill files, or backup glitches · rework from last-minute strategy changes · a bottleneck at QC · acquisition jobs, which need extra time in DEX, and slow or complex cut strategies.

> **The rule that saves the most rework:** if the PMX, the data plan and the letter copy disagree, **stop and raise it.** Don't guess, and don't quietly "fix" the data to match one of them.

Schedule templates **build in buffer on purpose**: DEX usually takes less time than the schedule allows. We manage the schedule to the **final data delivery date**, so an IPR a few days late doesn't move the mail date.

## 4. Where things live

| What | Where / how |
| --- | --- |
| **SQL Server** | Blakely's own servers, separate instances for analysis, data activation and client source data. Segmentation job databases on **`BEAS07\RELIC`**; DEX/execution on **`BEAS07\EXECUTION`** |
| **Job database** | One per job, named `<Docket>F - <Client> <Campaign>` (**plain hyphen, not a dash**), e.g. `16216F - FBW Holiday Donor`. DPM's Folder Creator creates it |
| **`[Master]`** | Shared tables and procedures: `tblSegFolders` (job set-up), `tblClients`, `uspRaiseMessage`, `spoFileCounts` and others |
| **`[Model-Segmentation]`** | The model database every job is cloned from. Generic objects in `dbo`. Each client has a schema named with its short code (e.g. `FBW`) holding its own versions of objects such as `CreateExportTable`, `CreateGrids`, `ProcessKillFiles`. **When both exist, the job scripts call the client version — always check the client schema first** |
| **DPM** (DEX Project Manager) | In-house tool at `G:\Software\DEX Project Manager\DEX Project Manager.exe`. Folder Creator sets up the job folders and database and imports the data plan automatically. SQL Upload loads a data plan or file into the job database; **choose server "RELIC" for data plans** |
| **Job folders** | `G:\Clients\<Client>\<Year>\<Docket>F <Campaign>` with `Segmentation\Incoming Files` and `Execution\` beneath. Data plans can be uploaded straight from the S: drive |
| **bMatch** | In-house SQL matching engine for merge-purge, run inside the DEX app. **It replaced mSQL** |
| **iAddress** | A third-party library Blakely licenses, licensed to work directly with Canada Post (and USPS) data. Address correction, NCOA and do-not-mail (DNM) processing, driven by the `.cfg` templates in `G:\Templates\Execution\iAddress Config` |
| **Client CRMs** | Raiser's Edge NXT through the RDS (Citrix); Blackbaud CRM (DC's "DHub") through a remote Windows session. URLs are in the Blakely passwords file. Salesforce: CMHA's data is extracted by Blakely |
| **Templates** | `G:\Templates\Segmentation` (DB & Data Plan Prep, Segmentation), `G:\Templates\Execution` (Mid-Point and Final scripts, configs), Checklists (QC checklist), Instructions (Data Instructions). **Always copy a template into the job; never edit the template itself** |

### Client codes

The short code is the client's SQL schema and appears in every job database name. **Use the code exactly as SQL has it** — Blakely's all-staff acronym list differs for a few clients (on that list **GS** is Good Shepherd and **OAF** is Oakville). The client abbreviation in DPM (**the FP code**) also does not always match the **Analysis code** used in DEX, which can trip up folder creation and file copying.

| Code | Client |
| --- | --- |
| ACF | Alberta Cancer Foundation |
| CAMH | CAMH |
| CHT | Covenant House |
| CI | Conservation International (US) |
| CMHA | Canadian Mental Health Association |
| CNHF | Children's National Hospital Foundation (US) |
| DC | Diabetes Canada |
| FBC | Food Banks of Canada |
| FBW | The Food Bank of Waterloo Region |
| GSC | Good Shepherd |
| KHP | Kids Help Phone |
| MODC | March of Dimes Canada (written MoDC in these modules) |
| NCC | Nature Conservancy of Canada |
| OC | Osteoporosis Canada |
| OFB | Ottawa Food Bank |
| OHF | Oakville Hospital Foundation |
| SBF | Sunnybrook Foundation |
| TCT | Trans Canada Trail |
| THS | Toronto Humane Society |
| UNHCR | UNHCR |
| VON | VON Canada |
| WRHNF | Waterloo Regional Health Network Foundation |
| WWF | WWF Canada |

Other client folders (e.g. **ADA, CCS, HRHF, NYGH, THPF**) have only placeholder or e-mail jobs: check the job database name for their code.

Inside a job database, DEX work moves through schemas named by phase: `Phase1_Cleansing`, `Phase3_MergePurge`, `Phase4_FinalWork`. **Later jobs read the previous job's `Phase4_FinalWork.Working` table** — that is how test panels carry forward.

## 5. Week 1 setup checklist

1. SQL Server login with access to `BEAS07\RELIC`, `BEAS07\EXECUTION`, `[Master]` and `[Model-Segmentation]`
2. DPM installed, and Folder Creator and SQL Upload demonstrated
3. Access to `\\beas07\Storage\Clients` (usually the G: drive) and the main Blakely file server (S: drive)
4. Read Section 11 (Confidential Data Policy) of the Employee Handbook, then Module 0 section 9 for what it means in data work. **Blakely's Privacy Officer is Jeff Eland (VP, Insights & Analytics)**
5. Read the Client Assignments sheet and find your first three clients' most recent jobs on the file share
6. Watch the CRM training videos, using the viewing guide to pick sections

**Later, not Week 1:**

7. At Extraction training: the Blakely passwords file; your own CRM logins where clients issue them (for DC, a personal DHub account and MFA); RDS access for Raiser's Edge NXT with two-factor set up with the account holder
8. In DEX week: iAddress installed and licensed on your machine or a shared execution box. **Licences are limited, so confirm one is available before that week**

## 6. Glossary

| Term | Meaning |
| --- | --- |
| **Docket** | Blakely's job number (e.g. 16216). Starts every database, folder and file name |
| **Data plan** | The spreadsheet that turns strategy into data instructions: segments, exclusions, grids, variables, splits |
| **PMX** | Package matrix: package versions, components, data panels, seeds, quantities and lettershop |
| **Segment / priority** | An audience in the data plan. **A record goes to the first segment it qualifies for, in priority order** |
| **Appeal / package / source code** | Client codes (also called tracking codes) identifying the campaign, the package or cell, and the combination, so the client can track who gave to what |
| **Package version** | A distinct physical package (P1, P2 …) on the PMX |
| **Data panel** | A subdivision within a package version (A, B, I, J …), used for tests, variable elements or grouping for analysis |
| **Gift array / grid** | The ask amounts printed on the coupon, calculated from giving history using the Grid tab |
| **Tangibility** | Copy that turns a gift into an outcome, e.g. "$12 = meals", stored as calculated custom fields |
| **Variable paragraph** | Letter copy that changes by segment, driven by a paragraph code (e.g. `ParagraphCode1` = B/C/D/F) |
| **Kill file** | The client's list of records not to mail (do not mail, do not solicit …). **LMKF** is a later, last-minute version |
| **Seeds / samples** | **Seeds** are names added so staff and the client receive the mailing. **Samples** are records pulled for the IPR and for physical samples |
| **IPR** | Initial Process Report: counts, samples and QC views sent to the client for approval before DEX |
| **DEX** | Data execution: everything after IPR approval until the lettershop file is ready |
| **NCOA** | National Change of Address: Canada Post's file of people who registered a move. Updates movers' addresses and flags **nixies** (moved, no forwarding address). **Run only when the plan says NCOA: Yes, and only on lists the client owns** |
| **Merge-purge (MP)** | Removing duplicates and suppressing records across files |
| **Gross / post-MP / net counts** | Before merge-purge / after merge-purge / final mailed quantities from the lettershop |
| **Cut strategy** | The AD's rules for which records to drop when counts exceed budget |
| **Checkfile** | Final QC of the lettershop file |
| **CVR** | Creative and Variable Review: the meeting where creative and variable elements are reviewed against the data |
| **Lettershop** | The print and mail house. Each client uses one or two: **AllM, Commerce Press, Parker, Warrens, SJC, RWT, ARS, Address-All.** Each returns different count reports |
