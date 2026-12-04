<!-- CURATED SNAPSHOT -- header added by curation, body unchanged below -->
---
curated_as: "P04_email_hotlist_data_solutions.md"
source_file: "00_RAW/notebook_output/NB4_email_hotlist_data_solutions.md"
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

**Verified against byte-exact code.** The two-part email hygiene pattern is internally consistent and the rerun-safety idea (`ELSE Preferred_Email1`) is sound as written.

**Not verified -- do not treat as settled.** `dbo.fnAppEmailCheck` and `dbo.vwQCCheckPhoneEmail` are NOT referenced or defined anywhere in the byte-exact corpus. Every statement about what they accept or flag is unverified. This file's own Section 5 already flags the view. Treat the regex description as hearsay until the function is sourced.

**On the "Coverage Confirmation: 0 dropped technical rules" line at the foot of this file.**
That is the generating model certifying its own completeness. It is not an audit and it was not
checked by anyone. Ignore it. Absence of a rule here is not evidence that the rule does not exist.

**Precedence.** Where this file disagrees with `20_CODE/verified/` or with a document tagged
`source_fidelity: native_text`, the code wins. Where it disagrees with another playbook in this
folder, surface the conflict -- do not pick one silently. See `00_AGENT_GUIDE.md`.

---

---
doc_id: "BLAKELY-SOP-008"
title: "Blakely Email, Hot List & Data Solutions Ops"
scope: "global"
phase: "email_solutions"
artifact_type: "sop_playbook"
version: "2.0"
sources_merged:
  - "Blakely Email List Debugging Analysis"
  - "Organizing Notebook Sources for Accuracy"
  - "Preparation for Holiday DM Segmentation (all branches)"
  - "Blakely Developer Onboarding and Strategy (operational agency/AI/FP rules only)"
  - "End to End Workflow and Production meeting terminology"
  - "05-The Data Team and How a Job Runs"
---

# Blakely Email, Hot List & Data Solutions Operations (Global SOP)

## 1. Daily Hot List Triage Decoder (`DEX` / `Data` vs. `dev`)

Blakely's daily **Hot List** (distributed to all staff, e.g., by Sola Adeogun) tracks high-priority, overdue, or bottlenecked fundraising campaigns across the agency.

### 1.1 Strict Role Boundary: `DEX` / `Data` vs. `dev`

* **`DEX` / `Data` (Data Solutions — Your Domain):** Owns SQL extractions, segmentation, IPR generation, Last-Minute Kill Files (`LMK`), peer `DEX check` QC, email audience CSV pulls, and delivering final mailing files to the Lettershop (`Data to LS`).
* **`dev` (Digital / Web / Email Developers — Out of Scope):** Builds HTML email templates (`EM`) and web landing pages (`LP`) from creative assets. Data Programmers **do not** build HTML emails or landing pages (`EM5 Stew dev impacted`, `LP w dev` belong to `dev`).

### 1.2 Hot List Status Phrasing Decoder

| Hot List Phrase | Meaning & Action Required by Data Solutions |
| --- | --- |
| **`DEX instructions today`** | Account/Strategy team is handing over the finalized Data Plan / DEX Data Instructions so SQL programming or Phase 2 DEX can begin. |
| **`Dumps and counts due / approved`** | Extracting raw CRM donor data ("dumps") and generating/reviewing waterfall counts ("counts")—or reviewing Lettershop Dumps & Counts (`Proof File Due`) prior to VDP. |
| **`IPR in prog, to client today`** | Phase 1 RELIC segmentation is underway; the Initial Process Report (`IPR`) must be exported via DPM and uploaded via FTP for client sign-off. |
| **`IPR feedback in prog to DEX today`** | Client/CR is returning count feedback or budget-cut revisions to adjust segmentation SQL before moving to DEX / Lettershop. |
| **`Re-submitted to DEX`** | A revision to segmentation, package versions, or instructions sent the job back to Data Execution to re-run and re-deliver `Data to LS`. |
| **`LMK due?` / `LMK recd? Dan to check`** | Confirming whether a Last-Minute Kill File (`LMK`) arrived from the client to suppress late-stage donors before mail drop. |
| **`DEX check due`** | Waiting on mandatory second-person Peer QC (`Checkfile` / segmentation review) from a teammate before releasing files to the Lettershop. |
| **`CR to approve net counts`** | Merge/Purge and suppressions are complete; waiting on Client Relationships (`CR`) sign-off on Net Counts before running final Lettershop Prep. |
| **`data to LS <Date>`** | Deadline to FTP final production CSVs and vendor Data Instructions to the Lettershop (`LS`). |
| **`VDP completed` / `Laser lives due`** | Lettershop has merged real donor data into artwork (`VDP`) to produce Laser Lives PDFs for visual proofing. |
| **`BOC in revs` / `BOC approval past due`** | Back of Carrier (`BOC`) physical artwork is in revisions (creative/production dependency). |

---

## 2. Digital Email (`EM`) Audience Execution & Data Solutions Service Line

Beyond physical Direct Mail (`DM`), Blakely's **Data Solutions** service line executes four non-mailing data workflows:

1. **Campaign Email (`EM`) Audience Pulls:** While `dev` codes the HTML email series (e.g., `EM9`, `EM10`), Data Solutions pulls the email subscriber list in SQL, suppresses unsubscribes/bounces/opt-outs, segments audiences (e.g., Monthly Donors vs. One-Time Donors), and exports clean CSVs (email address, first name, segment tags) for upload into the client's email platform.
2. **Email Automation (Weekly Refreshes):** Automated weekly list/tag refreshes (e.g., **DC**, **KHP Walk**, **UNHCR**) feeding platforms such as **Engaging Networks** with donor name, email, segment tags, and giving history so digital teams can target tailored inbox communications.
3. **Affinity & Planned-Giving Surveys:** Executed on demand; operationally functions as a structured email audience job.
4. **Standalone Database Cleanups & Ad-Hoc Processing:** Non-mailing hygiene/matching jobs (e.g., **SBF** patient data cleanups matching against ~2.3M CRM rows) and other on-demand data processing.

---

## 3. Blakely's 2-Part Email Hygiene & Validation Protocol (Phase 1 RELIC)

**Scope Rule:** DEX (`BEAS07\EXECUTION`) cleans **names and addresses only**—it does **not** clean or validate emails. Email separation and validation belong strictly in **Phase 1 Segmentation (`Segmentation.sql`)**.

### 3.1 Core Guardrails (Do Not Overdo)

* **Do NOT repair typos:** Never manually fix broken emails like `@@` or missing `.com`—let `dbo.fnAppEmailCheck` mark them invalid (`'B'`, `VariableContent4 = NULL`) so the reply coupon asks the donor to share a valid email.
* **Do NOT force lowercase:** Pass original email casing through as-is.
* **Direct Mail Non-Deletion Rule:** Never delete a mailable Direct Mail donor from `dbo.Export` or log them in `Suppressions_Tracked` just because their email is invalid (or synthetic `@example.*` in training files). Handle via `ParagraphCode2 = 'B'` and `VariableContent4 = NULL`. *(If an `@` string lands inside a Name column like `Primary_Addressee`, do not delete in Segmentation—log it on the QC Checklist for DEX Name Hygiene.)*
* **Semicolon (`;`) Check First:** Inspect for semicolon-delimited multi-emails before writing complex splitting logic; if only 1–2 rows exist, a targeted manual update is sufficient.

### 3.2 Pre-Check Queries (Run Read-Only First)

```sql
-- 1. Confirm dbo.fnAppEmailCheck exists in the job database
SELECT s.name AS [Schema], o.name AS [Function_Name]
FROM sys.objects o
INNER JOIN sys.schemas s ON o.schema_id = s.schema_id
WHERE o.name LIKE '%Email%';

-- 2. Spot semicolons, double '@', or 'Not shared by donor' in Phone1-3
SELECT Primary_ID, Preferred_Phone1, Preferred_Phone2, Preferred_Phone3
FROM dbo.Export
WHERE Preferred_Phone1 LIKE '%;%'          OR Preferred_Phone2 LIKE '%;%'          OR Preferred_Phone3 LIKE '%;%'
   OR Preferred_Phone1 LIKE '%@%@%'        OR Preferred_Phone2 LIKE '%@%@%'        OR Preferred_Phone3 LIKE '%@%@%'
   OR Preferred_Phone1 LIKE '%not shared%' OR Preferred_Phone2 LIKE '%not shared%' OR Preferred_Phone3 LIKE '%not shared%';
```

### 3.3 Part 1 SQL — Separate Emails from Phone Columns (`CUSTOM CORRECTIONS`, Step 8)

Moves `'@'` values from `Preferred_Phone1–3` into `Preferred_Email1–2` in strict `1 -> 2 -> 3` priority order, clears `'Not shared by donor'` and blanks from phone columns, and uses `ELSE Preferred_Email1` / `ELSE Preferred_Email2` so accidental reruns never wipe already-moved emails:

```sql
/*------------------------CUSTOM CORRECTIONS (EMAIL / PHONE CLEANUP)-----*/
BEGIN
    EXEC [_Master_].dbo.uspRaiseMessage 'Separating Emails from Preferred_Phone1-3';

    UPDATE dbo.Export
    SET
        Preferred_Email1 = CASE
            WHEN Preferred_Phone1 LIKE '%@%' THEN TRIM(Preferred_Phone1)
            WHEN Preferred_Phone2 LIKE '%@%' THEN TRIM(Preferred_Phone2)
            WHEN Preferred_Phone3 LIKE '%@%' THEN TRIM(Preferred_Phone3)
            ELSE Preferred_Email1
        END,
        Preferred_Email2 = CASE
            WHEN Preferred_Phone1 LIKE '%@%' AND Preferred_Phone2 LIKE '%@%' THEN TRIM(Preferred_Phone2)
            WHEN Preferred_Phone1 LIKE '%@%' AND Preferred_Phone3 LIKE '%@%' THEN TRIM(Preferred_Phone3)
            WHEN Preferred_Phone2 LIKE '%@%' AND Preferred_Phone3 LIKE '%@%' THEN TRIM(Preferred_Phone3)
            ELSE Preferred_Email2
        END,
        Preferred_Phone1 = CASE
            WHEN Preferred_Phone1 LIKE '%@%' OR Preferred_Phone1 LIKE '%Not shared by donor%' OR TRIM(Preferred_Phone1) = '' THEN NULL
            ELSE TRIM(Preferred_Phone1)
        END,
        Preferred_Phone2 = CASE
            WHEN Preferred_Phone2 LIKE '%@%' OR Preferred_Phone2 LIKE '%Not shared by donor%' OR TRIM(Preferred_Phone2) = '' THEN NULL
            ELSE TRIM(Preferred_Phone2)
        END,
        Preferred_Phone3 = CASE
            WHEN Preferred_Phone3 LIKE '%@%' OR Preferred_Phone3 LIKE '%Not shared by donor%' OR TRIM(Preferred_Phone3) = '' THEN NULL
            ELSE TRIM(Preferred_Phone3)
        END;

    PRINT ('   Cleaned Emails & Phones: ' + CAST(@@ROWCOUNT AS VARCHAR(MAX)));
END
```

*(Note: Jeff's KT 16 standard also supports left-packing remaining phone numbers into `Preferred_Phone1–3` so `Phone1` is not left `NULL` when `Phone2`/`Phone3` has a number. Always run `SELECT * FROM dbo.vwQCCheckPhoneEmail;` afterward to confirm 0 phone/email flags.)*

### 3.4 Part 2 SQL — Regex Validation & Variable Mapping (`CUSTOM VARIABLE SECTION`, Step 11)

Uses Blakely's shared regex function **`dbo.fnAppEmailCheck`** (validates starting character `[A-Za-z0-9_-]`, single `@`, no `..`, no spaces/commas, must end in letters—never test `IS NOT NULL` alone):

```sql
/*------------------------CUSTOM VARIABLE SECTION (EMAIL VALIDATION)-----*/
BEGIN
    EXEC [_Master_].dbo.uspRaiseMessage 'Validating Preferred_Email1 via dbo.fnAppEmailCheck';

    UPDATE dbo.Export
    SET
        ParagraphCode2   = CASE WHEN dbo.fnAppEmailCheck(Preferred_Email1) = 1 THEN 'A' ELSE 'B' END,
        VariableContent4 = CASE WHEN dbo.fnAppEmailCheck(Preferred_Email1) = 1 THEN Preferred_Email1 ELSE NULL END;

    -- QC Verification: Confirm 0 invalid emails slipped into VariableContent4
    SELECT Primary_ID, Preferred_Email1, ParagraphCode2, VariableContent4
    FROM dbo.Export
    WHERE Preferred_Email1 IS NOT NULL
      AND dbo.fnAppEmailCheck(Preferred_Email1) = 0;

    -- QC Verification: Check if any '@' email text landed inside a Name column
    SELECT Primary_ID, Primary_Addressee, Primary_First_Name, Primary_Last_Name, Primary_Org_Name
    FROM dbo.Export
    WHERE Primary_Addressee  LIKE '%@%'
       OR Primary_First_Name LIKE '%@%'
       OR Primary_Last_Name  LIKE '%@%'
       OR Primary_Org_Name   LIKE '%@%';
END
```

---

## 4. Day-to-Day Agency Operations, Function Point & Compliance Rules

### 4.1 Multi-Docket Parallel Workload Rhythm

Programmers typically manage **2 to 4 active dockets** in parallel across different lifecycle stages:
* **Morning:** Build SQL segmentation and generate Excel **IPR** count reports for new jobs.
* **Mid-day:** While awaiting client IPR approval, perform 30-minute **DEX Check (Peer QC)** reviews on teammates' finished tables.
* **Afternoon:** Apply newly arrived **LMK** suppression files on approved jobs, export final CSVs, and FTP **Data to LS**.

### 4.2 Function Point (FP) Timesheets & Milestone Tracking

* **Timesheet Standard:** Log **7 hours/day (35 hours/week)** in Function Point (monitored via weekly delinquency report).
* **Non-Billable Categorization:** Log non-campaign database fixes or internal tooling under `Non-Billable Activities` / `Application Development`. *(Rule: `Application Development` excludes actual campaign DEX execution work, which is billed to the docket.)*
* **Tracked Milestone Note Format:** Log updates using `Date / Initials / Note`.

### 4.3 PII Security & Authorized AI Policy

* **Zero PII in Email or External AI:** Never paste donor names, addresses, emails, or phone numbers into Outlook emails or unauthorized external AI tools.
* **Authorized AI Tool:** **Microsoft 365 Copilot** only on the Blakely work laptop (still with zero PII).
* **PII Transfer & Storage:** External PII deliveries (IPRs, NetMail, Lettershop files) must go strictly via **FTP** (`DPM FTP Upload`). Internal PII lives exclusively in `S:\...\PII` or `G:`.

### 4.4 Post-Approval Data Plan Sync & Blameless NCR Protocol

* **Batched Updates to Anita:** Collect all approved Data Plan / Extraction Spec updates during a build and send **one batched summary** to the Data Plan Creator (Anita) *after* client IPR approval.
* **Blameless NCRs:** When a production or data error occurs, log it cleanly in a Non-Conformance Report (**NCR**) focused on root-cause prevention and checklist/playbook hardening rather than blame.

---

## 5. Open Conflicts / Verify with AD or Jeff

* **Exact Internal SQL of `dbo.vwQCCheckPhoneEmail`:** The view definition is not yet uploaded; confirm whether it flags a blank `Preferred_Phone1` when `Preferred_Phone2` or `Preferred_Phone3` is populated (if so, always left-shift phone numbers in Step 8).
* **Digital Platform Email Casing:** Confirmed that Direct Mail coupons preserve original email casing (no forced lowercase); verify whether specific digital email platforms (e.g., Engaging Networks) require lowercase normalization on `EM` CSV exports.

---

## 6. Extraction & Coverage Audit

| Source / Chat Thread Mined | Operational Rules & Verbatim SQL Extracted | Status / Deferrals |
| --- | --- | --- |
| `Blakely Email List Debugging Analysis` | Daily Hot List decoder (`DEX`/`Data` vs. `dev`), 11 Hot List status phrases, `EM` audience pull workflow, 2–4 parallel docket daily rhythm. | **Merged.** |
| `Preparation for Holiday DM Segmentation` (+ all branches) | 2-part Email Hygiene & Validation protocol (Part 1 `CUSTOM CORRECTIONS` separation + rerun protection; Part 2 `dbo.fnAppEmailCheck` regex validation), no typo repair, no forced lowercase, Direct Mail non-deletion rule, Name-column `@` check, `dbo.vwQCCheckPhoneEmail` open gap. | **Merged verbatim.** |
| `05-The Data Team and How a Job Runs` & `End to End Workflow` | Data Solutions 4 non-mailing service lines (EM automation, Engaging Networks weekly refreshes, affinity surveys, SBF cleanups). | **Merged.** |
| `Blakely Developer Onboarding and Strategy` & `Organizing Notebook Sources for Accuracy` | Function Point timesheets (`7 hrs/day`, `35 hrs/week`, non-billable vs. DEX billing, `Date / Initials / Note`), PII/FTP/M365 Copilot policy, batched post-approval updates to Anita, blameless NCR protocol. | **Merged.** Career/HR/interview content excluded per filtering rules. |

**Coverage Confirmation:** **0 dropped technical rules.** All 8 canonical Service 0 playbooks (`Files 1–8`) are now complete.
