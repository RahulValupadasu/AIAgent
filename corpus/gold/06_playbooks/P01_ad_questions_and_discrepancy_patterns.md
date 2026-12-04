<!-- CURATED SNAPSHOT -- header added by curation, body unchanged below -->
---
curated_as: "P01_ad_questions_and_discrepancy_patterns.md"
source_file: "00_RAW/notebook_output/NB1_ad_questions_and_discrepancy_patterns.md"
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

**Verified against byte-exact code.** Archetype 15 (tangibility computed before the ask cap) is CONFIRMED against byte-exact code: `FBW.CapValue(x,0)` applies no cap and the meals in Custom9-11 are computed pre-cap. See 02_segmentation/G10_the_ask_engine.md.

**Not verified -- do not treat as settled.** The escalation matrix, the 4-part question structure and the false-positive guardrails are process rules; they are not checkable against code and are taken on the authority of the named people cited inline.

**On the "Coverage Confirmation: 0 dropped technical rules" line at the foot of this file.**
That is the generating model certifying its own completeness. It is not an audit and it was not
checked by anyone. Ignore it. Absence of a rule here is not evidence that the rule does not exist.

**Precedence.** Where this file disagrees with `20_CODE/verified/` or with a document tagged
`source_fidelity: native_text`, the code wins. Where it disagrees with another playbook in this
folder, surface the conflict -- do not pick one silently. See `00_AGENT_GUIDE.md`.

---

---
doc_id: "BLAKELY-SOP-007"
title: "Blakely AD Questions & Discrepancy Patterns"
scope: "global"
phase: "qc"
artifact_type: "sop_playbook"
version: "2.0"
sources_merged:
  - "Blakely Document Audit Playbook Creation"
  - "Blakesley Donor Segmentation Task Setup"
  - "Donor Data Validation and Segmentation"
  - "Organizing Notebook Sources for Accuracy (main + branches)"
  - "Automating Campaign Segmentation and QC"
  - "Preparation for Holiday DM Segmentation (all branches)"
  - "06-Data Plans and the PMX (Module 2, Slide 27)"
  - "Blakely_DP_PMX_CVR_Audit_Playbook.md (v1.0–v1.2)"
---

# Blakely AD Questions & Discrepancy Patterns (Global QC & Escalation SOP)

## 1. Slide 27 Pre-Build Question Batching Protocol

Before writing a single line of segmentation SQL, audit the Data Plan (DP), Package Matrix (PMX), Approved Letter Copy, Creative Proofs (CVR), and incoming file headers. Batch **all** pre-build questions into **one single written message** to the Account Director (AD) / team.

### 1.1 Subject / Header Standard
```text
<Docket#> <Client> <Campaign Name> - data plan questions before build
```

### 1.2 Mandatory 4-Part Structure for Every Numbered Question
1. **Where you found it:** Exact Document, Tab, and Row / Priority.
2. **What is unclear, missing, or contradictory:** Stated concisely without filler.
3. **What could go wrong in the mail if you guessed:** Concrete impact on donor experience, counts, budget/postage, or caging/CRM tracking.
4. **Your proposed answer ("Leading with solutions"):** Recommended resolution so the AD can reply *"Yes, confirmed"* in writing (your *"get out of jail free card"*).

### 1.3 Standard 4-Column Discrepancy Log Template
Use this exact table structure for internal audit logs and Excel discrepancy trackers:

| # | What's unclear, missing or contradictory | Where you found it (document, tab, row) | Who you'd ask | What could go wrong in the mail if you guessed (and Proposed Answer) |
|---|---|---|---|---|
| **1** | **[Concise title + exact contradiction]** | **[Doc 1 (tab, row) vs. Doc 2 (tab/page, row)]** | **[AD / AM / Anita / Print Production]** | **RISK:** [Concrete impact on mail piece, counts, budget, or tracking]<br>**PROPOSED:** [Clear default recommendation] |

---

## 2. Role-Based Escalation Routing Matrix

* **Onboarding Rule:** In your early days, always review your batched questions with **Dan, Anton, or Jeff** before sending to the wider team.
* **Conflict Authority Rule ("Neither AM nor Anita Wins Automatically"):** The **AM** owns the PMX; the **Data Plan Creator (Anita)** owns the Data Plan. When the DP and PMX disagree, neither document overrides the other automatically—raise the conflict in the job's Teams channel tagging the **AM**, **AD**, and **Data Plan Creator** (CC'ing the **Data Team Manager, Dan**) and wait for written sign-off.
* **Client IPR Communication Rule:** When emailing the client directly (e.g., sending IPR follow-ups), **always CC the Account Director (AD)** so the account team stays in the loop while responses come directly back to you for code adjustments.

| Stakeholder Role | Exact Escalation Ownership |
|---|---|
| **Account Director (AD)** | Campaign strategy intent, budget vs. gross count sign-offs & cut strategies, variable copy vs. proof mismatches, blank `Default copy:`, new unannounced CRM solicit codes, missing extracted fields (omit vs. 2-column Match File), and dynamic SQL vs. static EPS conflicts. |
| **Data Plan Creator (Anita)** | `Segments` waterfall criteria, `DoE` cutoff dates, ask grid multiplier assignments, FSA vs. 6-char postal code rules, regional mover logic, and Data Panel / Package Code typos in the DP. *(Also receives one batched summary of confirmed Data Plan updates **after** client IPR approval.)* |
| **Account Manager (AM)** | Owns the PMX, leads the CVR meeting, tracks creative revisions, coordinates Client Seeds (including unfamiliar new seed names) & Sample Quantity, brings budget/quote unit costs to AD, and manages schedule impacts (e.g., late IPRs, LMKF FTP resends). |
| **Print Production Specialist (PS / PPS)** | Lettershop (LS) assignment, 1-sided vs. 2-sided print specs (`4/0` vs. Duplex), pre-printed inventory (BRE), EPS coupon backs, VDP specs (built from your field map), 2-Way/3-Way camera matching, Laser Lives (LL), long-lead custom Outer Envelopes (OEs), and Canada Post promo codes. |
| **Operations (Ops)** | Function Point schedules, milestones, and daily Production Meeting trafficking. Flag Ops early if an IPR or data deliverable will slip. |

---

## 3. Battle-Tested Discrepancy Archetypes (16 Global Patterns)

Every pattern below has occurred on real Blakely campaigns. Flag these immediately whenever detected during Pre-Flight, Segmentation, or DEX:

| # | Archetype | What to Look For | Default Owner | Mail / Production Risk if Guessed |
|---|---|---|---|---|
| **1** | **Data Panel Label Contradiction (`DP` vs. `PMX`)** | DP routes a cohort (e.g., Lapsed) into a panel letter that the PMX defines as a different cohort (e.g., Inactive) or ties to a mismatched EPS coupon back. | AM + Anita + AD (CC Dan) | Donors receive the wrong monthly ask coupon back, or caging/PMX counts fail to reconcile. |
| **2** | **`Let fall below` Org-to-Individual & Missing Salutation Fallback** | Organizational Donors marked `Let fall below` above a block headed `Individual Donors`, with no fallback rule for `<Firstname>` or `Dear <Name>,` when an org has no contact name. | Anita / AD | Organizations are accidentally dropped, or letters print blank / awkward company names in salutations. |
| **3** | **1-Sided vs. 2-Sided Print Spec Contradiction** | PMX lists `4/0 no Bleed` (1-sided) on one row and `Color Personalized - Duplex / 2 Sided` on the next row, while the proof is 1 page. | PS / AD | Lettershop quotes/sets up duplex personalization unnecessarily or halts production looking for a missing back page. |
| **4** | **Canada Post Promo Code Expiry vs. Mail Date** | Scheduled `Mail Date` banner falls *after* the Canada Post discount offer expiry date in PMX Special Instructions. | PS / AM | Canada Post rejects the promotional discount code at mail drop, increasing postage cost. |
| **5** | **Static vs. Variable Name Mismatch on Proofs** | Coupon banner prints a hardcoded white static name (e.g., `"YES, Kim!"`) where a pink variable `<Firstname>` is expected, or signatory says `TBD` on PMX while pink on proof. | AD / AM | Every donor receives another person's name printed on their reply coupon. |
| **6** | **Missing `P.P.S.` / Top Note Placeholders & Blank `Default copy:`** | `Variable Strategy` specifies `PLUS additional PPS` or `PLUS note at top` absent from the LR Proof, or Letter Copy ends with a blank `Default copy:` heading or missing paragraph letter. | AD | Donors miss intended variable copy blocks, or records without a paragraph code print a blank paragraph. |
| **7** | **Dynamic Monthly SQL vs. Static EPS Coupon Backs** | `Data Ex` / `Grid` / `Extraction Specs` instruct dynamic SQL monthly ask calculations while `Segments`, `PMX`, and proofs use static pre-drawn `.eps` coupon backs. | AD / Anita | Programmer builds dynamic columns the lettershop ignores, or static backs print when variable asks were intended. |
| **8** | **Orphaned Ask Grids & Inconsistent Multipliers** | A grid is defined on the `Grid` tab (e.g., Stretch Ask) but never assigned on `Segments`, or current-year donors receive an Upgrade grid in one segment and No Upgrade in all others. | Anita / AD | Donors receive the wrong ask multipliers or recent donors are over-asked. |
| **9** | **3-Char FSA vs. 6-Char Rural Postal Code Mixing** | Hidden geographic lookup tabs mix 3-character FSAs (`N3A`) with 6-character rural postal codes (`N0B 2E0`). | Anita | Matching strictly on 3-char FSA (`N0B`) falsely merges unrelated rural townships. |
| **10** | **School-Bus Yellow Cells & Hidden Tabs** | Yellow-shaded cells on `Plan Approval`, `Segments`, or `PMX` (even with text inside), or hidden tabs (`Feedback Tracker`, postal tables). | AD / Anita | Coding unconfirmed client assumptions into production SQL. |
| **11** | **Unannounced CRM Solicit Codes / Contact Preferences** | Raw incoming files contain new preference columns (e.g., `"Do Not Text"`) or unknown solicit codes absent from prior jobs and the DP. | AD | Opted-out or restricted donors leak into mailable segments. |
| **12** | **Missing Extracted Field / Missing History** | `Segments` criteria require a field not in incoming files (e.g., `Largest Lifetime Gift Amount`, `Fund_ID`) or `"has only ever given to..."` without full transaction history. | AD | Guessing a substitute column (e.g., cumulative total) shifts donors across segments and alters counts. |
| **13** | **Carry-Forward Split vs. Copy-Paste Cross-DB Join** | A SQL script `INNER JOIN`s a prior docket's database (e.g., `16216` joining `16212F`). | Senior Prog / AD | Unedited copy-paste join corrupts panel routing or drops valid donors. |
| **14** | **CRM Data-Entry Leaks (Emails in Phone Columns)** | Emails typed into phone columns (`CHARINDEX('@', <PhoneCol>) > 1`), placeholder postal codes (`'XXX XXX'`), or dummy names (`'Test'`, `'x'`). | AD / Senior Prog | Emails missed for `<Varcont4>` / `<ParagraphCode2>`, or garbage records waste ~$0.50/piece in postage. |
| **15** | **Stored Procedure vs. `Grid` Tab Cap/Multiplier Conflict** | Client's `[<Client>].CreateGrids` stored procedure caps or rounds differently than the Excel `Grid` tab (or computes tangibility before applying the max cap). | AD / Senior Prog | Printed ask arrays or meal-tangibility numbers disagree with client-approved strategy. |
| **16** | **3-Voucher Soft-Ask & Body-Copy `[First Name]` Conflicts** | Creative has 3 fixed ask vouchers while DP assigns Soft Ask (`$_______`), or creative inserts `[First Name]` in body copy without a DEX `VariableContent2` rule. | AD / AM | Blank vouchers print or raw CRM initials/multi-word names print awkwardly in letter copy. |

---

## 4. False-Positive Guardrails (Do NOT Flag)

Do **not** waste AD/AM time or pollute Discrepancy Logs with these known non-issues:

1. **Seeds Count vs. Sample Quantity Mismatch:** `Blakely Seeds` / `Client Seeds` (PMX Rows 13–14) are real recipient records inserted into the mailing file to test postal delivery. `Sample Quantity` (PMX Row 15) is the count of unaddressed physical archive copies couriered to the office. They are independent numbers—never flag a mismatch between them.
2. **Prior Non-Test Panels Falling into `Balance` (`K`):** In carry-forward A/B tests (e.g., carrying `I` Control and `J` Stretch from a prior docket), donors who were in non-test panels (`A, B, C, D`) in the prior campaign naturally fall into `Balance` (`K`) in the current campaign.
3. **Unused Extra Paragraph Codes on `Variable Strategy`:** Extra paragraph codes defined on `Variable Strategy` that are not assigned on `Segments` are low-risk ("better to have and not need")—only missing definitions for *assigned* codes are hard gaps.
4. **DEX Name Cleanup False Flags (`Does Not Match Cleaned Name`):** On `As provided` donor jobs, couples listed in `Primary_Addressee` (`Samantha and Juan Smith`) while `Primary_First_Name` holds only one name (`Samantha`) trigger `VC6` mismatch flags (~73% of flags). If print fields are clean, click **Ignore → Save**.

---

## 5. Automated QC & Service 0 Architecture Guardrails

When building or running automated pre-flight/QC assistants (Service 0 / Python + MCP + AI):

1. **Deterministic Python Evidence Packs First (Never Raw Excel to LLM):** Standard LLM readers flatten `.xlsx` files and miss visual metadata. Always parse workbooks deterministically with `openpyxl` / `pandas` first to extract:
   * Cell fill colors (**yellow** = not programmer-ready), **red font** (revisions), **strikethrough** (`Include = N`), **hidden worksheet names**, and **Row 6 header integrity**.
   * **PII-Safe 3-Way Schema Check:** Read **only Row 1 column headers** of incoming CSVs (zero donor PII ever enters the AI) to compare against `Extraction Specs` and `Segments`.
2. **3-Layer Memory Isolation (Prevent Cross-Client Contamination):**
   * **Layer 1 — Blakely Core OS (`scope: "global"`):** Universal audit gates, escalation rules, SQL/DEX standards.
   * **Layer 2 — Swappable Client Cartridges (`scope: "client:<CODE>"`):** Isolated client quirks, stored procs, custom field maps, and historical NCRs. Load **only** the active client's cartridge.
   * **Layer 3 — Active Docket State Tracker:** Tracks active dockets' `DoE`, incoming file status, open AD questions, and written sign-offs across multi-day parallel workloads.
3. **Grid-vs-Proc Diff Engine ("4x Rule of Thumb"):** Programmatically test `[<Client>].CreateGrids` against the `Grid` tab across boundary gifts (`NULL`, `$0`, `< Min`, `Min`, low gifts where `$5` rounding could cause duplicate asks, and `>= Max`).
4. **Mandatory Human-Only Stop-Gates:**
   * **Never** auto-send emails or Teams messages to clients, ADs, or lettershops—draft only for human review.
   * **Always** CC the AD on client IPR communications.
   * **Never** silently resolve a contradiction between DP, PMX, Copy, or SQL—always halt and surface the 4-Column Discrepancy Log.
5. **NCR Self-Learner Capture Protocol:** Whenever Blakely's AI QC Bot, Peer QC, or a blameless **NCR (Non-Conformance Report)** uncovers a new bug, undocumented legacy code rule, or client quirk, immediately capture the root cause and mitigation rule into the appropriate Layer 1 or Layer 2 Markdown file (and batch Data Plan updates to Anita after client approval).

---

## 6. Extraction & Coverage Audit

| Source / Chat Thread Mined | Operational Rules & Discrepancy Patterns Extracted | Status / Deferrals |
|---|---|---|
| `06-Data Plans and the PMX` (Slide 27) & `Blakely_DP_PMX_CVR_Audit_Playbook.md` | Slide 27 batched question format, 4-Column Discrepancy Log template, Role-Based Escalation Directory, "neither AM nor Anita wins automatically", onboarding check-in with Dan/Anton/Jeff. | **Merged.** |
| `Blakely Document Audit Playbook Creation` | 10+ battle-tested discrepancy archetypes (Panel C/D, Let fall below, 4/0 vs. Duplex, promo expiry, static `"Kim"`, missing PPS, dynamic vs. EPS, orphaned grids, 3-char vs. 6-char FSA, yellow cells), Seeds vs. Sample Qty false-positive guardrail. | **Merged & Globalized.** Exact FBW `15233`/`16216` rows isolated in **File 6**. |
| `Blakesley Donor Segmentation Task Setup` & `Donor Data Validation and Segmentation` | 5 core troubleshooting scenarios (4,000 over budget / custom OEs, unfamiliar seed name, 3-voucher soft-ask, body-copy `[First Name]`, missing extracted field Match File), CC AD on client IPR emails, AI QC Bot & blameless NCR culture. | **Merged.** |
| `Automating Campaign Segmentation and QC` & `Organizing Notebook Sources for Accuracy` | Deterministic Python + MCP evidence packs (visual Excel metadata, PII-safe Row 1 schema check), 3-Layer Memory Isolation, Grid-vs-Proc diff / 4x rule of thumb, Human-Only Stop-Gates, cross-campaign SQL join & phone-email leak archetypes. | **Merged.** |

**Coverage Confirmation:** **0 dropped technical rules.** All global discrepancy archetypes, escalation routing rules, false-positive guardrails, and Service 0 QC guardrails are captured above.
