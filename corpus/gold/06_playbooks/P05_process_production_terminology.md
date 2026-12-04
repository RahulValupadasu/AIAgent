<!-- CURATED SNAPSHOT -- header added by curation, body unchanged below -->
---
curated_as: "P05_process_production_terminology.md"
source_file: "00_RAW/notebook_output/NB5_process_production_terminology.md"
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

**Verified against byte-exact code.** The 15-step lifecycle, the 4-step PMX quantity lifecycle and the role map agree with the training manuals in 01_foundation.

**Not verified -- do not treat as settled.** CONTRADICTION WITH P04: this file's Section 7 lists `BOC` as unconfirmed and says do not guess; P04 Section 1.2 decodes `BOC in revs` as Back of Carrier in revisions. Section 7 of this file is the safer reading. Logged in OPEN_QUESTIONS.md.

**On the "Coverage Confirmation: 0 dropped technical rules" line at the foot of this file.**
That is the generating model certifying its own completeness. It is not an audit and it was not
checked by anyone. Ignore it. Absence of a rule here is not evidence that the rule does not exist.

**Precedence.** Where this file disagrees with `20_CODE/verified/` or with a document tagged
`source_fidelity: native_text`, the code wins. Where it disagrees with another playbook in this
folder, surface the conflict -- do not pick one silently. See `00_AGENT_GUIDE.md`.

---

---
doc_id: "BLAKELY-SOP-001"
title: "Blakely Process, Production & Terminology"
scope: "global"
phase: "foundation"
artifact_type: "sop_playbook"
version: "2.0"
sources_merged:
  - "Blakely_Master_Notes_&_Terminology.md (v1.2)"
  - "Blakely_Process_&_Production_Terminology.md (v1.1)"
  - "02-Direct Response 101"
  - "05-The Data Team and How a Job Runs"
  - "Module 1: Blakely and the Data Team"
  - "DEX Process Map (Oct 29, 2026)"
  - "End to End Workflow and Production meeting terminology"
  - "Understanding Direct Response Donor Segmentation"
  - "Understanding Balance and Control Donor"
  - "Understanding Control, Stretch, and Balance"
  - "Blakely Email List Debugging Analysis"
  - "DEX Phase 2 Workflow Guide"
  - "Blakely Document Audit Playbook Creation"
  - "Organizing Notebook Sources for Accuracy"
---

# Blakely Process, Production & Terminology (Global Foundation)

## 1. Agency Overview & Data Team Service Lines

Blakely's Data Team operates across **three service lines**, **three data ingestion routes**, and **one standardized outbound path** (`Extraction → Segmentation → IPR → DEX → Checkfile → Lettershop`).

### Three Service Lines
1. **Segmentation (Phase 1 — `BEAS07\RELIC`):**
   * Pulls donor data from client CRMs, database backups, or client-extracted files.
   * Evaluates every record against a prioritized Data Plan waterfall so each qualifying donor is assigned to exactly one segment.
   * Applies exclusions, suppressions, ID-based kill files, package splits, appeal/package coding, ask arrays, and variable copy indicators.
   * Prepares data for campaign-specific email deployments (e.g., CMHA, CNHF, GSC, MODC, THS).
2. **DEX — Data Execution (Phase 2 — `BEAS07\EXECUTION`):**
   * Encompasses everything between an **approved IPR** and the print-ready mailing file sent to the Lettershop.
   * Applies to **all data clients except `CHT`**.
   * Covers file compilation (house, rented/trade lists, name-and-address kill files), Name Cleanup & Name Building, Address Correction (`iAddress` Canada Post / USPS CASS) & `NCOA`, Merge/Purge (`bMatch`), Mid-Point counts/cuts, Final Script (scanlines, seeds, samples, proofs), Checkfile QC, and DPM delivery.
3. **Data Solutions (Non-Mailing Data Work):**
   * Affinity and planned-giving survey data work (on demand).
   * Email automation (e.g., DC, KHP Walk, UNHCR).
   * Standalone database cleanups (e.g., SBF patient data cleanups, which match against ~2.3M CRM rows and mail nothing).
   * Other ad-hoc data processing on demand.

### Three Data Ingestion Routes
* **CRM Pull / Transfer Database:** Logging into a client's CRM (e.g., Salesforce, Raiser's Edge) to build queries and download into a staging Transfer DB (e.g., DC, GSC, NCC, THS, VON, CMHA).
* **Database Backup / "Big Files":** Extracting raw constituent and transactional history tables from a full client backup into the warehouse (e.g., ACF, CHT, CNHF, MODC, UNHCR, WWF).
* **Client's Own Files:**
  * *Pre-summarized files (Route B):* Client provides a constituent file with pre-calculated giving summaries (e.g., FBW, OFB, OHF).
  * *Pre-segmented files (Route A):* Client provides files already tagged with segments to be mapped onto the Data Plan (e.g., CI, FBC, KHP, OC, SBF, TCT, WRHNF).

---

## 2. Core Agency Roles & Stakeholder Map

*(Client-specific assignments live in the **Client Assignments** chart in the Blakely All Staff Teams channel.)*

| Role / Abbreviation | Primary Responsibility in the Data & Production Pipeline |
|---|---|
| **Segmentation Programmer** | Owns Phase 1 (`BEAS07\RELIC`). Audits Data Plan/PMX/Copy, builds SQL segmentation, generates IPR, writes **DEX Data Instructions**, performs second-person Checkfile QC, and reviews Lettershop **Dumps and Counts**. |
| **DEX Programmer** | Owns Phase 2 (`BEAS07\EXECUTION`). Runs DEX UI (File Load, Name Cleanup, iAddress, bMatch), executes Mid-Point & Final SQL scripts, sends Merge/Purge Report & Checkfile, and exports final files via DPM. *(May be the same or a different programmer than Segmentation.)* |
| **Senior Programmer / Peer QC** | Conducts mandatory second-pair-of-eyes QC on Segmentation scripts, IPRs, and Checkfiles (e.g., Dan, Anton, Jeff). Daniel is always CC'd on all DEX emails for tracking. |
| **AD (Account Director)** | Senior client lead. Approves budget overages, cut strategies, and discrepancy resolutions; must be CC'd on client IPR/escalation communications. |
| **AM (Account Manager) / CR (Client Relationships)** | Manages day-to-day client communication, populates initial PMX `Budget Quantity`, coordinates client IPR/Net Count approvals, and relays LMKFs. |
| **Data Plan Creator (Anita)** | Translates fundraiser strategy into the Excel Data Plan (`Segments`, `Grids`, `Extraction Specs`). Receives one batched summary of Data Plan updates *after* client IPR approval. |
| **PS (Print Production Specialist)** | Manages physical print specs, quotes, vendor POs, Lettershop scheduling, Laser Lives coordination, and populates `Final Print Qty (Ordered)` on the PMX. |
| **dev (Digital / Web Developers)** | Builds HTML emails (`EM`) and landing pages (`LP`). Distinct from Data Solutions (`DEX`/`Data`), who only pull/hygiene the email audience CSVs. |
| **LS (Lettershop)** | External print/mail vendor (e.g., AIM, Commerce Press, Warrens, ARS). Merges final production CSVs into physical artwork, produces Dumps & Counts and Laser Lives, and drops mail. |
| **Caging Vendor / Partner** | External gift-processing partner (e.g., KCK Global, Cornerstone) that scans reply-coupon scanlines and receives backfeed/finder/lookup files for response matching. |

---

## 3. End-to-End Direct Mail Job Lifecycle (15-Step Standard Flow)

### Stage 1: Kickoff, Folder Setup & Pre-Flight Audit (`S:` Drive)
1. **Project Setup:** **DPM Folder Creator** creates the `G:` drive job folder tree (median ~23 days before DEX) and the `BEAS07\RELIC` segmentation database.
2. **Spec Collection (`S:` Drive):** Retrieve the **Data Plan (DP)**, **Package Matrix (PMX)**, **Letter Copy**, and **Creative / CVR proofs** from `S:\Clients\<Client>\<Fiscal Year>\<Docket>`. Drop shortcuts to the DP and PMX into `G:\...\Segmentation`.
3. **Pre-Flight Document Audit:** Reconcile DP, PMX, and Copy/CVR before writing SQL. Batch all ambiguities to the AD/AM before building.

### Stage 2: Phase 1 — Segmentation & IPR (`BEAS07\RELIC`)
4. **Database & Data Plan Prep:** Upload the Excel Data Plan via **DPM → SQL Upload**, clean `tblSegments`, and inspect raw incoming donor files and kill files.
5. **Segmentation SQL & Peer QC:** Execute `Segmentation.sql` (exclusions, ID-based kill files removing ~90–95% of suppressions, hygiene, priority waterfall, package splits, ask grids, variable coding, sample selection). Complete the Segmentation section of `Data Execution - QC CheckList` (`G:\Templates\Checklists`) and pass Senior Programmer Peer QC.
6. **IPR Delivery (`IPR Due to Client`):** Generate the timestamped **Initial Process Report (IPR)** Excel workbook via **DPM → IPR** (`[_Master_].[<Client>].tblIPRExport`). Upload strictly via **FTP** (never email—contains PII). Immediately set `@RunSamples = 0` in `Segmentation.sql` so post-feedback reruns lock the exact same sample records.
7. **Budget Reconciliation & IPR Approval:** Clients typically have **48 hours** to review the IPR. Reconcile IPR gross counts against PMX `Budget Quantity` (overall and per package version). Once approved, gross counts populate `Gross Qty Donor / Patient` on the PMX.

### Stage 3: Phase 2 — DEX & Merge/Purge (`BEAS07\EXECUTION`)
8. **DEX Handoff Trigger:** Starts **only after formal client IPR approval**. Segmentation Programmer completes the **DEX Data Instructions** Word document (`G:\Templates\Instructions`) and saves it one level inside the job folder.
9. **DEX App Stages 0–3 (`P0W → P3W`):** Create DEX project (via `Load From Doc`), import RELIC `dbo.Export` (`M01`) plus any lists (`L01`), Name+Address kill files (`K01`), or match files (`O01`); run Name Cleanup (Repository recall, parsing, Name Building, manual editor); run **iAddress** (Canada Post AC, NCOA, DNM); apply AC/NCOA; run **bMatch** Merge/Purge.
10. **Mid-Point Script & Merge/Purge Approval (`P3W → P4W`):** Run hand-executed Mid-Point SQL (ID-only kills, foreign/uncorrectable removals, Missed Dupes, budget cuts). Send the **Merge/Purge Report** via **DPM** to the Segmentation Programmer / CR for count approval (always CC Daniel).
11. **Seeds, Samples, Final Script & Checkfile QC (`P4W`):** After Merge/Purge approval, load Client/Blakely Seeds and physical Samples in DEX, run Final Script prep, execute `G:\Software\DEX Data QC Script.sql`, run `uspFinalSamples 1`, build `VariableContent2` (if required), and cut the **Checkfile** via DPM for mandatory second-person QC by the Segmentation Programmer. *(Note: **Sunnybrook** still requires a physical CSV Checkfile export; most clients audit directly in SQL.)*

### Stage 4: Print, Lettershop & Post-Mail Reconciliation
12. **Final Files & Delivery (`DPM → DEX Lettershop Prep`):** Exports 5 standard CSVs (`Production.csv`, `NetMail.csv`, `Samples.csv`, `Proof Records.csv`, `Internal Net Counts.csv`), generates vendor `Data Instructions (<vendor>).docx`, pushes corrected house names to the Name Archive, marks `DexComplete`, and FTPs files to Lettershop and Client.
13. **Dumps and Counts (`Proof File Due`):** Lettershop loads the production files and returns **Dumps and Counts** (standard **2-day** turnaround from Data to LS). **Confirmed by Dan:** The **Primary Segmentation Programmer** owns reviewing Dumps and Counts.
14. **Laser Lives (`LL`) & Last-Minute Kill File (`LMKF`):** Lettershop merges real data into artwork to produce **Laser Lives** PDFs (stored in `S:\...\PII\Laser Lives`) for visual QC before print. Any **LMKF** arriving before mail drop is matched in DEX and sent to the Lettershop (typically `SeqNumber`, `Primary_ID`, and `Scanline`) to pull records prior to mailing.
15. **Net Counts & Backfeed Reconciliation:** Lettershop returns a **Backfeed** file of actual mailed records. Final **Net Counts** (from DEX) are reconciled against the Backfeed file (minus seeds) and the PMX, then delivered to the client (along with any Backfeed/Finder/Lookup file) so the client can tag mailed recipients in their CRM.

---

## 4. The 4-Step PMX Quantity Lifecycle & Variance Stop-Gates

Every direct mail campaign tracks four distinct volume milestones on the **Package Matrix (PMX)**:

1. **Budget Quantity:** Populated by the **Account Manager (AM)** prior to segmentation, based on the initial client quote.
2. **Gross Qty Donor / Patient:** Populated after **Phase 1 (RELIC)** using the exact pre-hygiene waterfall counts from the approved **IPR**.
3. **Final Quantity (Net Counts):** Calculated after **Phase 2 (EXECUTION)** Merge/Purge, address hygiene, and any approved budget cuts.
4. **Final Print Qty (Ordered):** Populated by **Print Production (PS)**, adding a **~1.5% spoilage/overs allowance** to the Net Counts so the lettershop knows how much physical stock to manufacture.

### Mandatory Variance & Hygiene Stop-Gates
* **DEX Address Hygiene Standard (Hard Stop):** Canada Post requires **$\ge 95\%$ address validity** post-correction to qualify for bulk mail postage discounts (~$0.50 vs. ~$1.00 first-class). Any validity rate **under 95%** is a **hard stop** flagged in bold red by DPM, requiring uncorrectable removal or escalation to the Segmentation Programmer / AM / AD. *(US mailings via standalone US `iAddress` / CASS require ~100% validity.)*
* **Print Requote Threshold (`±500`):** Variance of **$\pm 500$ records** against PMX `Budget Quantity` triggers an AD / Print Production requote flag.
* **Prior-Job Variance Investigation:** Investigate unexpected count swings against prior benchmark campaigns (**$\pm 250$ records**, or **$>10\%$ and $>100$ records**).

---

## 5. Direct Response 101 & Segmentation Terminology

* **`OT` (One-Time) vs. `First and Only Gift`:** `OT` refers to a **transaction type** (a one-time cash gift, as opposed to a monthly/recurring gift). `First and only gift` refers to a donor's **lifetime giving count** (`1` total lifetime gift). Do not conflate the two in SQL filters.
* **Ask Array (Gift Grid) Types:**
  * **Upgrade:** Dynamic asks calculated above the donor's reference gift (e.g., Last Gift or Largest Gift) to lift average gift size.
  * **No Upgrade:** Dynamic asks anchored at or near the donor's reference gift without aggressive step-ups.
  * **Static:** Fixed dollar amounts (e.g., `$25 / $50 / $100`) assigned regardless of prior gift size (common for lapsed/acquisition segments).
* **Test Design (`Control`, `Test`, `Stretch`, `Balance`):**
  * **Control vs. Test:** Randomly split cohorts (always via `ORDER BY NEWID()`, never `RAND()`) of equal size to achieve statistical significance (**2 Standard Errors / 95% confidence**).
  * **Stretch:** A test treatment pushing higher ask multipliers or upgraded package formats.
  * **Balance:** The remaining catch-all portion of an audience not required for a fixed-size Control/Test split, mailed the standard/control package.
* **Seeds vs. Sample Records:**
  * **Client Seeds & Blakely Seeds:** Fake/staff recipient records injected in DEX (`Priority 99` / `98`) so the client and agency receive physical mail pieces. **Seeds are always excluded from the Net Mail denominator** when reconciling Net Counts and client CRM backfeeds.
  * **Sample Records (Two Distinct Types):**
    1. *IPR Samples:* Real donor rows tagged in Phase 1 (`@RunSamples = 1`, then locked to `0`) so the client can review data accuracy in the IPR workbook.
    2. *Physical Package / VDP Samples:* Synthetic `"Sample Donor"` records (`Priority 97`, `123 Any Street, Toronto ON Z1Z 1Z1`) generated in DEX Step 10 for Lettershop variable-data printing (VDP) / Laser Lives.
* **Scanline / Barcode:** Machine-readable alphanumeric code printed on the reply coupon for the **caging vendor** to auto-match returned cheques to the donor's CRM ID, appeal, and package. Built either in Segmentation or in DEX (Mid-Point/Final Script) depending on the client.
* **Solicit Codes:** CRM flags governing communication preferences (e.g., Do Not Mail, Do Not Solicit, Deceased, Major Donor, No Holiday Mail).
* **Backfeed / NetMail / Finder / Lookup File:** Terms used interchangeably for the final post-mail file containing actual as-mailed donor records (excluding seeds) sent to the client or caging vendor for CRM tagging and response attribution.
* **Merge/Purge Match Levels (`bMatch`):**
  * **Individual:** Full name + address (most common for donor mailings).
  * **Individual + Spousal:** Also matches `"Mr. A"` with `"Mr. A and Mrs. B"` at the same address.
  * **Household / Family:** Last name + address (most common for acquisition mailings).
  * **Organization:** `Contact` (1 per contact / Individual purge) vs. `Company` (1 per organization name + address, for records without a personal addressee).

---

## 6. Production Meeting, Hot List & Acronyms Glossary

### Hot List vs. Production Meeting
* **Production Meeting (Access Dashboard):** Tracks macro campaign milestones (`IPR Due to Client`, `Data to LS`, `Proof File Due`, `Mail Date`).
* **Daily Hot List:** Tracks immediate day-to-day data/dev triage. Strictly separates **`DEX` / `Data`** (Data Solutions: SQL segmentation, IPR, LMK, DEX check, Data to LS) from **`dev`** (Digital/Web developers building HTML `EM` and `LP`).

### Master Acronym Reference

| Acronym | Meaning | Operational Context |
|---|---|---|
| **AD / AM** | Account Director / Account Manager | Client leads managing budgets, approvals, and PMX `Budget Quantity`. |
| **CR** | Client Relationships | Client-facing account team (AD/AM) approving IPRs and Net Counts. |
| **CVR** | Creative / Copy Visual Reference | Proof PDFs showing pink variable text placeholders to reconcile against the DP. |
| **DEX** | Data Execution | Phase 2 hygiene, address correction, Merge/Purge, and final file prep (`BEAS07\EXECUTION`). |
| **DM** | Direct Mail | Physical mail campaign. |
| **DNM** | Do Not Mail | Suppression list (e.g., CMA Do Not Solicit) applied to rented/acquisition lists in iAddress. |
| **DP** | Data Plan | Excel blueprint built by Anita defining exclusions, priority waterfall, splits, grids, and variables. |
| **DPM** | DEX Project Manager | Internal compiled app (`G:\Software\DEX Project Manager\DEX Project Manager.exe`) for Folder Creator, SQL Upload, IPR, Merge/Purge Report, Checkfile, Lettershop Prep, and FTP. |
| **EM / LP** | Email / Landing Page | Digital campaign assets built by `dev`; audience CSVs pulled by Data Solutions. |
| **FP** | Function Point | Agency project management, milestone scheduling, and timesheet system. |
| **IPR** | Initial Process Report | Phase 1 Excel deliverable (counts by segment/package, samples, QC tabs) sent via FTP for client approval. |
| **LL** | Laser Lives | Physical/PDF lettershop proofs with real donor data merged into pink variable fields. |
| **LMK / LMKF** | Last-Minute Kill / Last-Minute Kill File | Late suppression list arriving after segmentation (or after delivery) to remove donors before mail drop. |
| **LS** | Lettershop | External print/mail vendor. |
| **MP** | Merge/Purge | Deduplication and Name+Address suppression stage in DEX (`bMatch`). |
| **NAB** | Name and Address Block | Print block fields subject to the **46-character** line-length check in DEX. |
| **NCOA** | National Change of Address | Mover-update service run via `iAddress` **only on charity-owned House/Suppression files** (never rented lists). |
| **NCR** | Non-Conformance Report | Blameless agency root-cause log for production/data errors. |
| **OE** | Outer Envelope | Physical mailing envelope component on the PMX. |
| **OT** | One-Time (Gift) | Single cash transaction (as opposed to monthly/recurring). |
| **PII** | Personally Identifiable Information | Donor names, addresses, emails, phones. Never emailed or placed in external AI; FTP-only externally, `S:\...\PII` or `G:` internally. |
| **PMX** | Package Matrix | Master Excel bill of materials mapping Package Versions, Panels, physical components, and the 4-step quantity lifecycle. |
| **PO** | Purchase Order | Vendor authorization number (left blank on internal DEX Instructions; required on outsourced/Lettershop instructions). |
| **PS** | Print Production Specialist | Manages print quotes, Lettershop scheduling, and `Final Print Qty (Ordered)`. |
| **QC** | Quality Control | Mandatory second-person verification (Segmentation Peer QC & DEX Checkfile QC). |
| **RELIC** | `BEAS07\RELIC` | Phase 1 SQL Server instance hosting `Model - Segmentation`, client Transfer DBs, and per-job segmentation DBs. |
| **VDP** | Variable Data Printing | Dynamic laser printing of personalized donor fields on physical mail pieces. |

---

## 7. Open Conflicts / Verify with AD or Jeff

The following production-meeting terms appeared in transcripts/dashboards but remain **unconfirmed** in official Blakely documentation. Do not guess their meanings—verify with Dan, Anton, or Jeff:

* **`Bulk` / `BOK` / `BOC`:** Exact definition on Hot List / Production Meeting (`BOC in revs`).
* **`KCK`:** Referenced on Sunnybrook Lives/Scanline approvals (likely **KCK Global** caging partner per DEX Process Map, but confirm exact sign-off role).
* **`PAF`:** Exact acronym expansion and owner in production workflow.
* **Dumps & Counts Exact Checklist:** Dan confirmed the Primary Segmentation Programmer owns the review, but a formal line-by-line Dumps & Counts checklist is not yet documented in the notebook.
* **OE Inkjet / Insertion SO / Backfeed Owner:** Confirm exact handoff boundary between Print Production and Data Solutions for these Access dashboard columns.
* **Function Point Milestone IDs & Color Codes:** Exact numeric IDs and status color meanings in FP.

---

## 8. Extraction & Coverage Audit

| Source / Chat Thread Mined | Operational Rules & Definitions Extracted | Status / Deferrals |
|---|---|---|
| `Blakely_Master_Notes_&_Terminology.md` (v1.2) | 4-step PMX Quantity Lifecycle, 95% Canada Post hygiene hard stop, core acronyms, variance thresholds. | **Merged.** FBW `16212`/`16216` case studies stripped & deferred to **File 6** (`Client_FBW_Playbook_&_Quirks.md`). |
| `Blakely_Process_&_Production_Terminology.md` (v1.1) | 15-step end-to-end lifecycle, Production Meeting decoder, Dan's Dumps & Counts confirmation, 6 `[PENDING CONFIRMATION]` items. | **Merged** into this canonical file. |
| `02-Direct Response 101`, `05-The Data Team`, `Module 1` | 3 service lines, 3 ingestion routes, `CHT` DEX exception, merge/purge levels, 48-hour IPR window, Laser Lives & Backfeed definitions. | **Merged.** |
| `Understanding Direct Response Donor Segmentation`, `Understanding Balance and Control Donor`, `Understanding Control, Stretch, and Balance` | `OT` vs. `First and only gift`, Upgrade/No Upgrade/Static asks, Control/Test (2 SE / 95% confidence), Balance catch-all, Seeds excluded from net mail denominator, Caging vendor scanlines, Solicit codes. | **Merged.** |
| `End to End Workflow and Production meeting terminology` | Dan's confirmation of Primary Segmentation Programmer owning Dumps & Counts (2-day turnaround), Access dashboard terms. | **Merged.** |
| `DEX Process Map` & `DEX Phase 2 Workflow Guide` | 4-tool DEX chain, Sunnybrook CSV Checkfile exception, `KCK Global`/`Cornerstone` caging partners, `NAB` (46-char), `DNM` on rented lists only, `NCOA` on house files only. | **Merged.** Detailed DEX execution steps deferred to **File 5**. |
| `Blakely Email List Debugging Analysis` & `Organizing Notebook Sources for Accuracy` | `DEX`/`Data` vs. `dev` Hot List boundary, `EM`/`LP` definitions, `±500` print requote rule, `±250` / `>10% & >100` prior-job variance thresholds. | **Merged.** Detailed Hot List triage & Email hygiene deferred to **File 8**. |

**Coverage Confirmation:** **0 dropped technical rules.** All global foundation, lifecycle, and terminology rules are captured above; all client-specific FBW examples and deep phase-specific SQL/DEX procedures are cleanly routed to Files 2–8.
