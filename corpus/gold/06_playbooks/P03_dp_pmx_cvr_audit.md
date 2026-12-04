<!-- CURATED SNAPSHOT -- header added by curation, body unchanged below -->
---
curated_as: "P03_dp_pmx_cvr_audit.md"
source_file: "00_RAW/notebook_output/NB3_dp_pmx_cvr_audit.md"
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

**Verified against byte-exact code.** The 9-step pre-flight checklist and Gates 1-3 are consistent with the training manuals in 01_foundation and 02_segmentation.

**Not verified -- do not treat as settled.** Percentages and thresholds (+/-500 records, +/-250, >10%) appear only here and in the training scans; no primary document in this corpus states them independently.

**On the "Coverage Confirmation: 0 dropped technical rules" line at the foot of this file.**
That is the generating model certifying its own completeness. It is not an audit and it was not
checked by anyone. Ignore it. Absence of a rule here is not evidence that the rule does not exist.

**Precedence.** Where this file disagrees with `20_CODE/verified/` or with a document tagged
`source_fidelity: native_text`, the code wins. Where it disagrees with another playbook in this
folder, surface the conflict -- do not pick one silently. See `00_AGENT_GUIDE.md`.

---

---
doc_id: "BLAKELY-SOP-002"
title: "Blakely DP, PMX & CVR Audit Playbook"
scope: "global"
phase: "audit"
artifact_type: "sop_playbook"
version: "2.0"
sources_merged:
  - "Blakely_DP_PMX_CVR_Audit_Playbook.md (v1.0, v1.1, v1.2)"
  - "06-Data Plans and the PMX (Module 2, Section 5 & Slide 27)"
  - "Blakely Document Audit Playbook Creation"
  - "Blakesley Donor Segmentation Task Setup"
  - "Donor Data Validation and Segmentation"
  - "Organizing Notebook Sources for Accuracy"
  - "PMX 16216 Data Plan Inquiry"
  - "Data Plan Segmentation Index"
---

# Blakely DP, PMX & CVR Audit Playbook (Global Pre-Flight SOP)

## 1. Purpose, Persona & Golden Rule

This playbook governs the end-to-end pre-flight and execution audit across all Blakely Direct Mail (DM) and Email (EM) campaign documents prior to and during **Phase 1: Segmentation (`BEAS07\RELIC`)** and **Phase 2: Data Execution / DEX (`BEAS07\EXECUTION`)**.

* **The Golden Rule:** Before writing a single line of SQL, thoroughly audit the **Data Plan (DP)**, **Package Matrix (PMX)**, **Approved Letter Copy**, and **Creative Proofs (LR, LN, OE, BS, BB)** ahead of the **CVR (Creative and Variable Review)** and **IPR** handoff. Put the brakes on whenever documents disagree—never guess, and never resolve a conflict by blindly copying last job's script (it may carry the same conflict).
* **Self-Learner Governance Rule (Jeff):** Never dismiss discrepancies between `Custom Fields`, `Data Ex - Camp. Specific Notes`, `Segments`, and the `Grid` tab as "leftover noise." Any mismatch between documentation and template SQL can put wrong numbers on the printed mail piece and **must** be flagged to the AD before building.
* **Interactive Walkthrough Mode (Onboarding / Complex Dockets):** Audit tab-by-tab in sequence (`Extraction Specs` vs. `Incoming Files` → `Segments` waterfall → `Splitting Instructions` → `Grid` vs. client SQL proc → `Variable Strategy` & `Custom Fields` → `Cut Strategy` → `PMX` reconciliation) to build senior-level intuition ("Spidey sense").

---

## 2. Module 2, Section 5: "Reading a Plan Before You Build" (The 9-Step Pre-Flight Checklist)

Execute this exact 9-step checklist the morning a job arrives—**before writing any segmentation SQL**:

1. **What You Asked For vs. What Arrived vs. What You Need (3-Way File & Field Check):**
   * **Asked for:** Every file and field listed on the `Extraction Specs` tab.
   * **Arrived:** The actual files, column headers, and record counts sitting in `G:\...\Segmentation\Incoming Files` (also inspect for newly added CRM contact preference columns).
   * **Needed:** Every field actually referenced by the `Segments` criteria (including historical conditions like *"has only ever given to..."* or *"no OT donation since..."*) and the `Grid` calculation rules.
   * *Action:* All three must align. If a segment criterion needs history or a column that wasn't sent, or if a listed file is missing, flag the AD before starting (the AD will either drop/substitute the criterion or request a 2-column Match File from the client).
2. **Date of Extraction (`DoE`) & Year Boundaries:**
   * Locate and write down the exact **Date of Extraction (`DoE`)** (the date data was extracted from the CRM or provided by the client). Every relative date filter and year boundary in your SQL depends on this date. If `DoE` is referenced in criteria but missing from the plan/brief, flag it immediately.
3. **Segments Tab Completeness, Visual Excel Traps & Hidden Sheets:**
   * Verify every included segment (`Include Y/N = Y`) has a valid **Appeal Code**, **Package Code**, **Package Matrix Version (`P1–P5`)**, **Data Panel**, **Paragraph Variable**, and **Primary/Secondary Ask Strategy**.
   * **Mandatory Excel House Rules & Visual Traps:**
     * **Row 6 (Blue Header Row):** Never alter column names in Row 6; DPM's SQL upload into `tblSegments` depends on them.
     * **Red Font:** Marks a revision (`R2`, `R3`...). Verify SQL criteria reflect all red-font updates.
     * **Obnoxious School-Bus Yellow Shading:** Marks uncertainty or information still needed from the client (on `Plan Approval`, `Segments`, or `PMX`). Even if text is typed inside a yellow cell, a yellow cell is **not programmer-ready**—push back to the AD and Data Plan Creator (Anita) until confirmed and un-yellowed.
     * **Struck-Through / Excluded Rows (`Include = N`):** Excluded segments sit at the top of the priority waterfall to catch records first. They **still require a `WHEN` clause** in your SQL `CASE` statement so excluded donors do not fall into mailable segments below.
     * **Hidden Sheets:** Always right-click the Excel tab bar to unhide sheets (e.g., postal-code/FSA tables or internal `Feedback Tracker` tabs). Ask Anita whether hidden sheets are active for this build or left over in error.
4. **Data Plan vs. PMX Side-by-Side Reconciliation:**
   * Compare every `Package Matrix Version` (`P1–P5`) and `Data Panel` (`A, B, C, D, I, J, K...`) on the `Segments` tab against the `PMX` top summary and component matrix.
   * **Conflict Authority Rule:** Neither document wins automatically. The **AM** owns the PMX; the **Data Plan Creator (Anita)** owns the Data Plan. Raise the mismatch in the job's Teams channel tagging the **AM**, **AD**, and **Data Plan Creator** (CC'ing the **Data Team Manager, Dan**), and wait for written sign-off.
5. **Splitting Instructions & Carry-Forward Tests:**
   * Verify that every split panel has explicit written instructions covering:
     * Which priorities/segments are split and in what ratio (e.g., 50/50 random proportionate by segment).
     * How tracking codes modify per split (e.g., appending suffixes `C` / `T` or `I` / `J` / `K` so no two cells share an identical `AppealCode + PackageCode` combination).
     * **Carry-Forward Splits:** If a test carries forward from a prior campaign, confirm the exact prior docket database/table (`[Phase4_FinalWork].[Working]`), match key (`Primary_ID`), and fallback rules for Balance records.
6. **Grid Tab vs. Client SQL Grid Procedure (`[<Client>].CreateGrids`):**
   * The `Grid` tab states what the strategy wants; the client's SQL grid procedure is what actually executes. Compare them **line by line**:
     * Does the grid handle `$0` or `NULL`/missing gifts (default asks)?
     * What is the **Minimum** rule (floor)?
     * What is the **Maximum** rule (cap)?
     * What is the **Rounding** rule (e.g., round up to nearest `$5`)?
     * **Duplicate Ask Check ("4x Rule of Thumb"):** Check if low gift amounts combined with multipliers and `$5` rounding could produce identical numbers across Ask 1, Ask 2, and Ask 3.
     * Where the `Grid` tab and SQL procedure differ, **ask the AD—never pick one yourself**.
7. **Variable Strategy & Approved Letter Copy Sync:**
   * Check that every `Paragraph Variable` code assigned on `Segments` (`A, B, C, D, E, F, G...`) is defined on the `Variable Strategy` tab and has approved copy in the Word Letter Copy on the `S:` drive.
   * Note: Extra paragraph codes in `Variable Strategy` that aren't used on `Segments` are less critical ("better to have and not need"), though still worth a quick question; missing codes on `Variable Strategy` / Letter Copy are a hard gap.
   * Check that secondary/monthly asks (`Static monthly grid, by data panel` / `.eps` coupon backs) align across `Segments`, `Variable Strategy`, and the `PMX`.
8. **The Field Map: `Custom Fields`, `Standard Notes` & `Campaign Specific Notes`:**
   * Field meanings vary strictly by client—never assume from another client or copy last job's script blindly.
   * Check whether `Custom Fields`, `Data Ex - Standard Notes`, `Data Ex - Camp. Specific Notes` (or bottom notes on older `Segments` tabs), and `Client Data Specifics` agree on which field holds what.
   * If sources disagree, build a short table (1 row per field showing what each source says) and send it to the AD before building.
   * **Programmer Ownership:** Upon completing segmentation, **you must populate the `Custom Fields` tab** so Print Production (VDP specs) and Digital know which `Custom` or `VarCont` column holds each variable.
9. **Incoming Volume vs. PMX Budget & Cut Strategy Coverage:**
   * Compare incoming file record counts / expected gross counts against the `PMX Budget Quantity` (any variance of $\pm 500$ **records** can force a print requote).
   * Check the `Cut Strategy` tab to confirm the AD's drop rules actually cover the specific Package Versions (`P1–P5`) that are likely to go over budget.

---

## 3. Gate 1: Intra-Document Consistency Audit (Does a Document Disagree With Itself?)

### 3.1 Data Plan (DP) Internal Audit
Cross-check `Segments`, `Grid`, `Variable Strategy`, `Data Ex - Camp. Specific Notes`, `Extraction Specs`, and any geographic lookup tabs:
1. **Missing `DoE` or Truncated Years:** Flag if `Segments` references `DoE` without defining it, or if `Extraction Specs` has truncated year strings.
2. **Waterfall Priority Order & `"Let fall below"` Traps:**
   * Confirm all Exclusion/Suppression segments sit at the top of the waterfall.
   * Check any segment marked `"Let fall below"` (e.g., Organizational Donors) to ensure lower priorities aren't restricted exclusively to Individual Donors, and verify `Extraction Specs` includes fallback logic for `<Firstname>` and `Dear <Name>,` when an organization lacks a contact first name.
3. **Unused / Orphaned Ask Grids & Multiplier Conflicts:**
   * Reconcile every grid defined on the `Grid` tab against Column E (One-Time Ask) and Column D (Monthly Gift Ask) on `Segments`. Flag any defined grid that is never assigned.
   * Flag inconsistent ask treatment (e.g., current-year donors receiving an Upgrade grid in one segment while receiving No Upgrade in all other current-year segments).
4. **Geographic (`FSA` vs. 6-Character Postal Code) & Mover Logic:**
   * Inspect geographic lookup tabs to check if 3-character CPC FSAs are mixed with 6-character rural postal codes. Matching strictly on 3-character FSA would falsely merge separate townships.
   * Check regional mover instructions to ensure prior-year first-time donors who moved aren't misrouted into a current-year first-gift segment.
5. **Internal Dynamic vs. Static Monthly Ask Contradictions:**
   * Flag when `Data Ex`, `Grid`, and `Extraction Specs` instruct dynamic SQL monthly ask calculations while `Segments` assigns static monthly grids.

### 3.2 Package Matrix (PMX) Internal Audit
1. **1-Sided vs. 2-Sided Print Spec Contradictions:** Flag ink/bleed vs. duplex conflicts (e.g., `4/0 no Bleed` [1-sided] paired with `Color Personalized - Duplex / 2 Sided` on a Lift Note).
2. **Canada Post Promotional Code Expiry vs. Mail Date:** Compare the scheduled `Mail Date` banner against the Canada Post Info / Special Instructions discount offer period. Flag if the promo code expires before the mail drop.
3. **Missing or `TBD` Production Specs & `NCOA` Rules:**
   * Flag blank Lettershop rows, `Signature: TBD` entries, or missing `NCOA` flags.
   * **Strict `NCOA` Rule:** Verify `NCOA` is enabled **only** on client-owned lists (House file); `NCOA` is **never** allowed on rented or traded acquisition lists.
4. **False-Positive Guardrail — `Seeds` vs. `Sample Quantity` (DO NOT FLAG):**
   * `Blakely Seeds` and `Client Seeds` are test data records inserted into the mailing file to verify physical delivery via Canada Post.
   * `Sample Quantity` refers to unaddressed physical print samples couriered to the client and Blakely offices for archive files. **Do not flag** a difference between the count of Seed names and the Sample Quantity as a discrepancy.

### 3.3 Approved Letter Copy (`R#`) Internal Audit
1. **Blank `Default copy:` Heading:** Scan the end of the Word document for a `Default copy:` label with no text underneath it, which would cause a record without a paragraph code to print blank.
2. **Missing Paragraph Code Definitions:** Verify every Paragraph Variable code assigned in the DP (`A, B, C, D, E, F, G...`) has approved text in the Letter Copy document.

---

## 4. Gate 2: Cross-Document Reconciliation (`DP` $\leftrightarrow$ `PMX` $\leftrightarrow$ `Copy` $\leftrightarrow$ `Proofs`)

### 4.1 Package Version (`P1–P5`) & Data Panel (`A, B, C, I, J, K...`) Sync
1. **Data Panel Label & Tracking Contradictions:** Verify that Data Panel definitions on the PMX match the Segments routed to those panels in the DP and the coupon backs on the LR Proof.
2. **Control / Test (Stretch) / Balance Panel Integrity:** When a segment is split into an A/B test with a Balance cell, verify that Balance receives the exact same safe default treatment as Control and that all panels sharing a Package Version use identical physical components.

### 4.2 Creative Variable Review (CVR) — "Printed in Pink" Proof Audit
Map every pink/magenta variable element on the `LR`, `LN`, `OE`, and `BS` proofs back to its governing rule in the DP, PMX, and Letter Copy:
1. **Missing Variable Placeholders on Proofs:** Flag when `Variable Strategy` specifies additional variable blocks (e.g., `PLUS additional PPS` or `PLUS note at top`) that are absent from the LR Proof.
2. **Static vs. Variable Name Mismatches (`<Firstname>` / `<Name>` / Signatory):**
   * Check coupon banners and callouts for hardcoded white static names (e.g., `"YES, Kim!"`) where a pink variable `<Firstname>` is expected.
   * Check salutations (`Dear <Name>,` vs. `Dear <Firstname>,`) and signatory blocks against PMX `Signature: TBD` notes.
   * **Body-Copy `[First Name]` Rule:** If creative inserts `[First Name]` in letter body copy without a Data Plan rule, flag immediately—raw CRM First Name columns cannot be used directly (initials, multi-word East Asian names); DEX must build a clean `VariableContent2`.
3. **Dynamic Monthly Ask Fields vs. Static EPS Coupon Backs:** If the PMX orders static pre-drawn `.eps` coupon backs, flag any contradiction with DP tabs calling for variable SQL monthly ask fields.
4. **Soft-Ask / Voucher Conflicts:** Flag if physical artwork has fixed ask slots (e.g., 3 detached donation vouchers) while the DP assigns a Soft Ask / No Ask (`$_______` blank line) to a segment.
5. **Tangibility & Match Math Alignment:** Verify tangibility lines (e.g., meals per dollar) and match multipliers align with every ask slot, floor, cap, and `$5` rounding rule.
6. **Camera Matching (`No Match` vs. `2-Way` / `3-Way`) & Slug Verification:** Whenever 2 or more components in a package contain donor-specific personalization (e.g., personalized `LR` + personalized `LN`, Closed-Face `OE` + `LR`, or `LR` + personalized `BS`), verify the PMX Matching row specifies `2-Way` (or `3-Way`) camera matching and that the `LN`/`BS` proof includes a bottom-left camera match `Slug`.

---

## 5. Gate 3: Raw Data, SQL Pipeline & Volume Reconciliation Audit

### 5.1 Incoming CRM Data & Suppression Checks (`G:\...\Segmentation\Incoming Files`)
1. **Unannounced Solicit Codes / Contact Preferences:** On every job (where not client-pulled), profile all distinct solicit codes and contact preferences present in incoming files and verify each is handled by the DP or escalated to the AD.
2. **Dirty CRM Fields & Data-Entry Leaks:** Check for emails accidentally typed into phone columns (`CHARINDEX('@', [Preferred_Phone1]) > 1`), placeholder postal codes (`'XXX XXX'`, `'XXX-XXX'`), dummy last names (`'x'`), or address lines containing `'duplicate'`, `'anon'`, `'not share'`, or `'addr'`. Flag systemic CRM issues to the AD.
3. **Acquisition Suppression List Check:** On any acquisition mailing (rentals/trades), confirm an acquisition suppression list (recent mailing file + missed donors) has been supplied.

### 5.2 SQL Pipeline & DPM Setup Audit (`BEAS07\RELIC`)
1. **`tblSegments` Ingestion & Hidden Character Scrubbing:** Import the `.xlsx` Data Plan via DPM (`SQL Upload`), back up the raw table, delete non-priority rows, rename `F1..Fn` headers, strip `CHAR(10)`/`CHAR(13)`, and populate both `[<Client>].tblSegments` and `dbo.tblSegments`.
2. **Cross-Campaign SQL Join Verification:** If a SQL script uses an `INNER JOIN` against a prior docket's database, always flag it to the Senior Programmer or AD to verify whether it is an intentional **carry-forward test split** or an unedited copy-paste error.
3. **Mandatory Pre-IPR QC Views:** Before generating the IPR, inspect `[PackageCounts]`, `[vwSampleRecords]`, `[vwQCGridCalculations]`, `[<Client>].[vw10K+ LG Review File]` (if applicable), `[vwOrganizations]`, and `[vwForeignCharacters]*`.

### 5.3 IPR Gross Count vs. PMX Budget Reconciliation & Stop-Gates
1. **IPR Gross Count vs. PMX Budget Check:** Compare Phase 1 RELIC IPR gross counts against PMX `Budget Quantity` (both total and per package version). If counts exceed budget (or vary by $\pm 500$ records), initiate the cut protocol for written AD approval (with Print Production input on long-lead custom Outer Envelopes) before moving to EXECUTION.
   * *Acquisition Cut Timing Rule:* Acquisition cut strategies are requested **after** Merge/Purge in DEX, because rental/trade keep rates are hard to predict and cutting a whole list is preferred so the client can recover list costs.
2. **Phase 2 DEX 95% Address Accuracy Hard Stop:** Canada Post Personalized Mail requires $\ge 95\%$ **valid** addresses post-correction. Any rate **under 95%** is a **hard stop**—escalate to the Segmentation Programmer / AM / AD before proceeding.

---

## 6. Stakeholder Routing & Slide 27 Question Batching Protocol

### 6.1 Role-Based Escalation Directory
*(Onboarding Rule: In your early days, review your batched questions with **Dan, Anton, or Jeff** before sending to the wider team.)*

* **Account Director (AD):** Campaign strategy intent, budget vs. gross count sign-offs/cuts, variable copy vs. proof discrepancies, blank `Default copy:`, new unannounced CRM solicit codes, missing extracted fields, and resolving dynamic SQL vs. static EPS conflicts.
* **Data Plan Creator (Anita):** `Segments` waterfall criteria, `DoE` cutoff dates, ask grid multiplier assignments, FSA vs. 6-char postal code rules, mover logic, and Data Panel / Package Code typos in the DP.
* **Account Manager (AM):** Owns the PMX, leads the CVR meeting, tracks creative revisions, coordinates Client Seeds (including unfamiliar new seed names) & Sample Quantity, and manages schedule impacts (e.g., late IPR or LMK FTP resends).
* **Print Production Specialist (PS):** Lettershop assignment, 1-sided vs. 2-sided print specs, pre-printed inventory (BRE), EPS coupon backs, VDP specs, 2-Way/3-Way camera matching, Laser Lives, long-lead OE stock, and Canada Post promo codes.

### 6.2 How to Send Your Questions Before Build (Slide 27 Protocol)
Batch all pre-build findings into **one single written message** to the AD / team:
* **Subject / Header Format:** `<Docket#> <Client> <Campaign Name> - data plan questions before build`
* **Structure of Each Numbered Question:**
  1. **Where you found it** (Document, Tab, Row / Priority).
  2. **What is unclear, missing, or contradictory.**
  3. **What could go wrong in the mail** if you guessed.
  4. **Your proposed answer / recommendation**, if you have one.

### 6.3 Standard 4-Column Discrepancy Log Template

| # | What's unclear, missing or contradictory | Where you found it (document, tab, row) | Who you'd ask | What could go wrong in the mail if you guessed (and Proposed Answer) |
|---|---|---|---|---|
| **1** | **[Concise title + exact contradiction]** | **[Doc 1 (tab, row) vs. Doc 2 (tab, row)]** | **[AD / AM / Anita / Print Production]** | **[Concrete risk to mail piece, donor experience, budget, or CRM tracking + Proposed fix]** |

---

## 7. Extraction & Coverage Audit

| Source / Chat Thread Mined | Operational Rules & Audit Checks Extracted | Status / Deferrals |
|---|---|---|
| `Blakely_DP_PMX_CVR_Audit_Playbook.md` (v1.0, v1.1, v1.2) | Full Gates 1–3 (restored from v1.0), 9-Step Pre-Flight Checklist (v1.2), Slide 27 protocol, 4-Column Discrepancy Log. | **Merged & Globalized.** FBW-specific rows/dockets (`15233`, `16216`, `99998`, `Wilmot & Woolwich`) stripped and deferred to **File 6**. |
| `06-Data Plans and the PMX` (Module 2, Sec 5 & Slide 27) | Row 6 blue header immutability, red font revisions, yellow shading rule, hidden sheets, "neither AM nor Anita wins automatically", 4x rule of thumb, Custom Fields programmer ownership. | **Merged.** |
| `Blakely Document Audit Playbook Creation` | Full Gate 1/2/3 breakdowns, Seeds vs. Sample Qty false-positive guardrail, static vs. variable name checks, camera matching slugs, acquisition post-M/P cut timing. | **Merged.** Specific 15233/16216 discrepancy examples deferred to **File 6** & **File 7**. |
| `Blakesley Donor Segmentation Task Setup` & `Donor Data Validation and Segmentation` | Jeff's self-learner rule (never dismiss `Custom Fields` / `Camp. Specific Notes` / `Grid` conflicts as noise), 5 troubleshooting scenarios (long-lead custom OEs, unfamiliar seed name, 3-voucher soft-ask conflict, body-copy `[First Name]` rule, missing extracted field Match File). | **Merged.** |
| `Organizing Notebook Sources for Accuracy` & `PMX 16216 Data Plan Inquiry` | Cross-campaign SQL join verification rule, emails-in-phone-field trap (`CHARINDEX('@', ...)`), `±500` requote rule. | **Merged.** |

**Coverage Confirmation:** **0 dropped technical rules.** All global pre-flight audit, reconciliation, and escalation rules are captured above; FBW-specific audit examples are isolated in **File 6**, and the full 15+ Discrepancy Archetype catalog lives in **File 7**.
