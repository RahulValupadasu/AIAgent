---
doc_id: G01
title: "The Data Team and How a Job Runs"
scope: global
phase: foundation
artifact_type: training_deck
authority_rank: 2          # official course material
source_fidelity: ocr_layer_unverified
source_lineage:
  - "05- The data team and how a job runs.pdf (26 slides, Module 1, Nov 2026)"
ocr_notes: "Screen capture of PowerPoint in Protected View. Prose OCR is good; UI chrome stripped."
last_verified: 2026-12-04
---

# The Data Team and How a Job Runs

Module 1. Delivered Nov 2026 to Rahul and Richard.

## The three service lines

| Line | Scope |
| --- | --- |
| **Segmentation** | Get the client's data in, then decide who gets which version of the mailing. Pull from CRMs, backups or client files; assign every record to a segment by priority; codes, splits, asks, variables; exclusions, suppressions and kill files. |
| **DEX** (data execution) | Everything between an approved IPR and the file the lettershop prints from. Compile client, rented and suppression files; clean names; correct addresses; NCOA; merge-purge; counts, cuts, final work and the checkfile. |
| **Data Solutions** | Data work that isn't a mailing. Affinity and planned-giving surveys; e-mail automation (DC, KHP Walk, UNHCR); data clean-ups (e.g. SBF patient data); other processing on demand. |

## How client data reaches us — three routes

| Route | What happens | Clients |
| --- | --- | --- |
| We pull from their CRM | We log in, run queries, download into our warehouse | DC, GSC, NCC, THS, VON, CMHA (Salesforce) |
| They send a backup or "big files" | We extract from a database backup or large raw files | ACF, CHT, CNHF, MODC, UNHCR, WWF |
| They send their own files | The client does the extract; we segment or map from their files | **Summarized:** CI, FBW, OFB, OHF · **Already segmented:** FBC, KHP, OC, SBF, TCT, WRHNF |

The practice job, FBW 16216, is the third route.

## The DM data journey

Extraction (data pull) → Segmentation → **Gross counts before the IPR** (flag anything over budget) → IPR (counts, samples, QC views; client approves) → DEX (clean, correct, merge-purge) → **Post-merge-purge counts** (cut if needed) → Checkfile (final QC of the print file) → Lettershop (laser lives checked, then it mails).

A kill file / LMKF can arrive right up to the mail drop.

## DEX in one picture

Load → Names → Address correction → Merge-purge → Mid-Point and Final → Checkfile and files.

- House file from RELIC; lists and kill files through the DEX file wizard
- Name Archive: recall, parsing and review; the client's name-building script
- iAddress: Canada Post correction, NCOA, Do Not Mail
- bMatch, inside DEX: duplicates and suppressions
- Hand-run SQL: removals, missed dupes, cuts; seeds, samples, scanlines
- Second-person QC, then DPM builds and sends the files

**Only some of this runs in the DEX app.** The rest is hand-run SQL, iAddress and DPM — and the scripts are run **block by block, never top to bottom**.

## Merge-purge: four ways to call two records the same

bMatch's four levels, strictest on the left:

| Level | Match key | Example (invented names) |
| --- | --- | --- |
| Individual | First and last name + address | Pat Lee, 12 Oak St = Pat Lee, 12 Oak Street |
| Spousal | Individual + Spousal: one partner also matches | Pat and Sam Lee, 12 Oak St = Sam Lee, 12 Oak St |
| Household | Last name + address: one piece per family | Jordan Lee, 12 Oak St |
| Organization | Organization name + address | Lee Hardware Ltd., 12 Oak St = Lee Hardware, 12 Oak Street |

## How long a job takes, by data source

| Data source | Duration |
| --- | --- |
| Client sends pre-segmented data | 2–3 days |
| Client sends raw data; we segment | 3–4 days |
| Raiser's Edge backup | 4–5 days |
| Client portal (Salesforce, NXT…): pull, then segment and IPR | 5+ days |

The practice job is the top row: three working days including QC.

## E-mail jobs are different

- **No DEX after you** — you are the last data check before it goes out
- **You remove the duplicates** — nothing else de-duplicates, so dedupe on the e-mail address yourself
- Usually still an IPR; check what the client's last e-mail job did
- Very little buffer: e-mail jobs are now trafficked with direct mail

## Delays, and the rule that prevents rework

Causes of delay: volume (records, segments, splits, overlays, variables); a plan or PMX that is wrong, missing, contradictory or late; late client data, kill files or backup glitches; rework from last-minute strategy changes; a bottleneck at QC; acquisition jobs and complex cuts.

> **The rule that saves the most rework:** if the PMX, the data plan and the letter copy disagree — **stop and raise it.** Don't guess, and don't quietly "fix" the data to match one of them.

Simple case: make the change and post a screenshot in the job's Teams channel. Anything more: back to the plan creator, the AD and the strategist.

## Who answers what

| Situation | Who |
| --- | --- |
| Gross counts are 4,000 over budget — who decides what to cut? | **The AD.** You post the counts; the AM brings the budget; Production says what's already ordered. |
| The PMX lists a seed you've never heard of | **The AM** — they keep the PMX current, seeds included. |
| A proof shows a variable element that isn't in the data plan | Raise it in the job's Teams channel with the plan creator and the AD. It usually surfaces at the CVR, which the AM runs. |

## Where things live

| Location | Path | Holds |
| --- | --- | --- |
| **S: drive** | `\\beas01\Storage` | Campaign documents: PMX, data plan, proofs, letter copy, results |
| **G: drive** | `\\beas07\Storage\Clients` | Job folders: incoming client files and DEX output. Templates in `G:\Templates` |
| **SQL Server** | `BEAS07` | `RELIC`: segmentation job databases. `EXECUTION`: DEX |
| **DPM** | DEX Project Manager | Folder Creator sets up a job and imports the plan; SQL Upload loads files |

> Data never leaves these places: **no desktop copies, no e-mail, no USB.**

## How a job database is born

`[Model - Segmentation]` — the model every job is cloned from: generic `dbo` objects plus a schema per client (FBW, KHP, DC…).

Clone → `16216F - FBW Holiday Donor`: `dbo` **plus the FBW schema only**. Every other client's objects are dropped.

`[Master_]` holds shared tables and procedures: `tblSegFolders` (job set-up), `tblClients` and more.

**Check the client version first.** Where a procedure exists in both `dbo` and the client's schema (e.g. `CreateExportTable`), the job scripts call **the client's version**.

**Phases carry forward.** DEX works through `Phase1_Cleansing` … `Phase4_FinalWork`. The next job reads `Phase4_FinalWork.Working` — that is how 16216 picks up 16212's test panels.

## Client codes

Codes seen in this module: FBW, DC, MODC, CHT, KHP, CI, GSC, CMHA.

> Use the code **exactly as SQL has it**. The all-staff acronym list differs for a few clients.

## Module 1 in six lines

1. Three service lines: Segmentation, DEX, Data Solutions
2. Three routes in: CRM pull, backup or big files, or the client's own files
3. One path out: Extraction → segment → IPR → DEX → checkfile → lettershop
4. Raise disagreements: PMX, plan and copy disagree? Stop and ask
5. Two drives, one server: S: for documents; G: and SQL Server for data
6. Copy, never edit, templates — and check the client's version of a procedure first
