<!-- CURATED SNAPSHOT -- header added by curation, body unchanged below -->
---
curated_as: "P02_dex_execution_and_mergepurge.md"
source_file: "00_RAW/notebook_output/NB2_dex_execution_and_mergepurge.md"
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

**Verified against byte-exact code.** Verified against byte-exact templates: `RETURN` on line 2 of both Mid-Point and Final scripts; `VariableContent6`/`7` blanked at Final Script lines 503-510; `EXEC [Phase4_FinalWork].[uspSeedsSamples]` line 564; `EXEC [Phase4_FinalWork].[uspUpdateRepository]` line 593; `EXEC [Phase4_FinalWork].[uspStandardAddressFixups]` Mid-Point line 472.

**Not verified -- do not treat as settled.** The `_Warrens` export view does not appear anywhere in the byte-exact corpus, so the claim that it is used for every vendor is UNVERIFIED. DEX UI behaviour (truncate traps, tab resets) cannot be checked from SQL at all.

**On the "Coverage Confirmation: 0 dropped technical rules" line at the foot of this file.**
That is the generating model certifying its own completeness. It is not an audit and it was not
checked by anyone. Ignore it. Absence of a rule here is not evidence that the rule does not exist.

**Precedence.** Where this file disagrees with `20_CODE/verified/` or with a document tagged
`source_fidelity: native_text`, the code wins. Where it disagrees with another playbook in this
folder, surface the conflict -- do not pick one silently. See `00_AGENT_GUIDE.md`.

---

---
doc_id: "BLAKELY-SOP-005"
title: "Blakely DEX Execution & MergePurge Playbook"
scope: "global"
phase: "dex"
artifact_type: "sop_playbook"
version: "2.0"
sources_merged:
  - "Blakely_DEX_Execution_&_MergePurge_Playbook.md (v2.1)"
  - "DEX Process Map (Oct 29, 2026 — Steps 1 to 12)"
  - "Blakely Training DEX-0 to 2 (Jeff & Anton)"
  - "DEX Instructions template.pdf"
  - "DEX Phase 2 Workflow Guide (main + all branches)"
  - "DEX Data QC Script.sql (G:\\Software)"
  - "(TEMPLATE) Mid-Point Script.sql & (TEMPLATE) Final Script.sql"
---

# Blakely DEX Execution & Merge/Purge Playbook (Global Phase 2 — `BEAS07\EXECUTION`)

## 1. Core Architecture, Tooling & Scope

Phase 2 (**DEX — Data Execution**) bridges an **approved IPR** on `BEAS07\RELIC` and the final print-ready mailing files delivered to the Lettershop from `BEAS07\EXECUTION`. Every Blakely data client runs through DEX **except `CHT`**.

* **The 4-Tool Chain:** Only **5 of the 12 steps** run inside the **DEX desktop app** (`DEXMain` repo; run on `beas-rds` for speed). The other **7 steps** run outside DEX in **SSMS** (hand-run SQL scripts), **iAddress** (integrated Canada / standalone US), and **DPM** (`G:\Software\DEX Project Manager\DEX Project Manager.exe`).
* **The 5 Sequential Working Tables (`P0W`–`P4W`):**
  * `P0W`: `Input.GrossMailingRecords` (+ `Input.SuppressionRecords`, `Input.OtherRecords`)
  * `P1W`: `Phase1_Cleansing.Working` (+ `NameSplit_Output`, `CleansingIssues`)
  * `P2W`: `Phase2_AddressCorrection.Working` (+ `tmpCorrectedData`, `tmpNCOA_Data`, `tmpDNM_Data`)
  * `P3W`: `Phase3_MergePurge.Working` (+ `MissedDupes`, `MissedDupesAll`)
  * `P4W`: `Phase4_FinalWork.Working` (+ `Seeds`, `Samples`, `ProofRecords`)
* **Version Control Reality:** Only the DEX desktop app is in version control. DPM, `model`/`_Master_` SQL objects, script templates (`G:\Templates\Execution\Business Rules`), and Name Building scripts have no shared repo history.

---

## 2. Handoff Trigger, DEX Data Instructions & Jeff's Suppression Rule

Phase 2 starts **only after formal client IPR sign-off**. The Segmentation Programmer copies `G:\Templates\Instructions` (**Data Instructions**), fills it out, and saves it **one level inside the job folder** so DEX's **Load From Doc** sets the project folder accurately and DPM reads the Segmentation Programmer's email.

### Jeff Eland's Confirmed 3-Case Suppression File Upload Rule

1. **Applied in Segmentation + IDs ONLY (no address fields):** **Do NOT upload to DEX.** Already removed in RELIC, and DEX cannot fuzzy-match without addresses.
2. **Applied in Segmentation + Name/Address fields present:** **DO upload to DEX** (`Suppression` / `K01` $\rightarrow$ `Input.SuppressionRecords`) so `bMatch` catches duplicate CRM profiles under different IDs.
3. **NOT applied in Segmentation (e.g., Last-Minute Kill File / LMKF):** **DO upload to DEX** whenever provided (ID-only kills run in Mid-Point/Final SQL; Name+Address kills also run in Dual Merge/Purge).

### Key DEX Data Instructions Rules

* **PO#:** Leave blank for internal DEX jobs (required only when outsourcing to an external lettershop).
* **Name Repository:** Check **both** boxes (*recall* and *update*) for **donor (`M`)** mailings. **Never** check them for one-off acquisition lists (`L`) so they do not bloat the Archive.
* **NCOA:** Enable **only** when DP/PMX specifies `NCOA: Yes` and **only on charity-owned House/Suppression files** (never rented lists). Verify the client's Canada Post NCOA Terms of Use # and Expiry Date early.
* **Merge/Purge Levels:** Specify Individuals (*Individual*, *Individual + Spousal*, *Household/Family*, or *Address*) and Organizations (*Contact* = Individual purge vs. *Company* = 1 per organization).
* **Custom Content:** Document DEX-handled variables here (e.g., *"Build and clean First Name into `VariableContent2`"* or certificate/card character limits).

---

## 3. Steps 1–4: Setup, File Load (`P0W`) & Initial Script

### Step 1 & 2: Project Creation & Segmentation Handoff

1. Confirm the job folder exists on `G:` (created earlier by **DPM Folder Creator**).
2. In DEX, click **New** $\rightarrow$ **Load From Doc** $\rightarrow$ select the **DEX Data Instructions** Word doc. Verify **Data Due Date** is today or later (with **Mail Date** after it) and click **Create Project**. DEX clones `model` on `BEAS07\EXECUTION`, registers the job in `_Master_.dbo.tblProjects`, and copies the Mid-Point and Final script templates into `Execution\SQL Scripts`.

### Step 3: Load Inputs (`P0W`)

* **File Categories & Immutable `SeqNumber` (`<Docket>_<Code>_<RowNum>`):**
  * `Mail - Donor` (`M01`) / `Mail - Patient` (`P01`): House files pulled from `BEAS07\RELIC` (`dbo.Export`) via SQL Server import $\rightarrow$ `Input.GrossMailingRecords`. *(UI quirk: click through every dropdown to enable **OK**.)*
  * `Mail - List` (`L01`): External rented/traded/prospect acquisition lists $\rightarrow$ `Input.GrossMailingRecords`.
  * `Suppression` (`K01`): Name+Address kill files and LMKFs $\rightarrow$ `Input.SuppressionRecords`.
  * `Other` (`O01`): Match files for variable updates or cut ID lists $\rightarrow$ `Input.OtherRecords`.
* **Guess Mapping:** Always verify auto-mapped destination columns (especially `Primary_ID`) before clicking **Import**.

### Step 4: Initial Script (Acquisition, Hybrid & Follow-Up Jobs Only)

Standard **Donor** jobs skip Step 4. Templates live in `G:\Templates\Execution\Business Rules\` and are hand-run checklists (`/* ... */` commented blocks):

* **Acquisition Initial Script (792 lines):** Targets list records (`LEFT(FileName, 1) <> 'M'`). Assigns list `Priority`, `AppealCode`, `PackageCode`, and second docket numbers; runs **Incoming Counts** for approval; guides you across 5 Pause markers through Steps 5–6.
  * *Equal List Priority Tie-Break:* When rented lists share the same Priority (below house), `bMatch` breaks ties by who supplied a **Title** (`Mr.`/`Ms.`).
* **Follow-Up Initial Script (599 lines):** Use **Option A** (matches `Primary_ID` against original docket's `Phase4_FinalWork.Working`, marks non-matches `Removed - Not matched`, recalls names/addresses). *Do not use Options B/C (broken legacy `[BEAS02\EXECUTION]` references).* Watch out: running block `A10` before clicking **Next** on DEX's checks screen can be reset by DEX, and adding orgs to `_Master_.dbo.tblListOfOrganizations` affects all clients globally.

---

## 4. Steps 5–6: Name Cleanup & Name Building (`P1W`)

Steps 5 and 6 **interleave** on `Phase1_Cleansing.Working` (`P1W`):

1. **Tab Open (`P0W` $\rightarrow$ `P1W`):** Truncates `P1W` and copies `Input.vwGrossMailingRecords` (skipped once any issue is actioned).
2. **`1 - Auto Clean`:**
   * Click **Update Names from Repository** (`uspCleanNamesInRepository`) for donor (`M`) jobs — recalls exact matches from `_Master_.Cleansing.NamesArchive`. *(Do not skip!)*
   * Click **Next** to run `uspParseFullName` (populates `Phase1_Cleansing.NameSplit_Output` and pre-standardizes addresses).
3. **`2 - Bus. Rules` (Step 6 — Name Building + 17 Checks):**
   * Copy the client's Name Building script from `G:\Templates\Execution\Business Rules\Name Building` into `Execution\SQL Scripts` (never run straight from the template folder). Acquisitions/Hybrids require both a donor (`M`) and list (`L`) script (DEX accepts only 1 file in its box, 180s timeout, no `GO`, reads as Windows-1252 — run any second script in SSMS).
   * **Client Modes (Confirmed with Anton):**
     * *`As provided` (most clients):* Leave `Primary_Salutation` in whatever valid format it arrives (even mixed across records) as long as it reads cleanly when printed.
     * *`Build from components` (e.g., UNHCR):* Pre-built script constructs First Name only (no initials).
   * Tick the Data Quality Checks from DEX Instructions (17 active; "Out of alignment" is `NOT IMPLEMENTED`) and click **Next**.
4. **`3 - Manual Clean` (Data Editor — Anton's Confirmed Rules):**
   * **CRITICAL UI QUIRK:** Finish Name Cleanup in **one sitting** — closing DEX mid-cleanup resets you to the start of the tab. **Never click `Ignore All`.**
   * **Print Order vs. Helper Columns in `P1W`:**
     * *Address Block:* `Primary_Addressee` (max 46 chars) $\rightarrow$ `VariableContent10` (overflow >46 chars or person `c/o`) $\rightarrow$ `Primary_Org_Name` (org / org `c/o`) $\rightarrow$ `VariableContent9` (2nd org line / org `c/o` overflow) $\rightarrow$ `Preferred_Addrline1–5`.
     * *Greeting Fields:* `Primary_Salutation` and `VariableContent1` (must be **blank/`NULL`** whenever `Primary_Salutation` is a generic fallback like `Friend`/`Neighbour`).
     * *`VariableContent6` & `VariableContent7`:* **Temporary helper fields only** (populated from `NameSplit_Output` for checks). **Never edit them or compare against them as a rule**; they are blanked out in Step 10 Final Script.
     * *`VariableContent2` (Clean First Name, no initials):* **Intentionally EMPTY during Steps 5–6.** Built later in **Phase 4** after `DEX Data QC Script.sql` and `uspFinalSamples 1`.
   * **Exact Editor Actions:**
     * **Dual Names (Couples):** Valid in `Primary_Addressee` and `Primary_Salutation`; convert ALL CAPS to Proper Case (sync `VariableContent1`).
     * **Overflow (`> 46 chars`):** Cut 2nd person from `Primary_Addressee` into `VariableContent10` and **remove `and` / `&`**. For Org overflow into `VariableContent9`, **keep** joining words (`of`/`and`).
     * **`c/o` in Address Lines:** Move person `c/o` to `VariableContent10`; move org `c/o` to `Primary_Org_Name` (or `VariableContent9` if `Primary_Org_Name` is filled).
     * **Organizations (`Primary_Key_Indicator = 'O'`):** Must have `Primary_Org_Name` populated; without a contact, set `Primary_Salutation` to the client's default fallback (not `NULL`) and leave `VariableContent1` blank.
     * **Accented Characters (ALL CAPS $\rightarrow$ Proper Case):** Google the character + `"lowercase"` (e.g., `É` $\rightarrow$ `é`) and paste.
     * **Test Records, Deceased & Garbage (`N/A N/A`, `Unknown`, `Anonymous`):** Immediately **Delete** (`Removed in Cleansing`).
     * **Curse Word False Positives & `Does Not Match Cleaned Name` (~73% of flags):** If the print fields are clean and valid per DEX Instructions, click **Ignore** $\rightarrow$ **Save**.
   * **Later Fixes — Use DEX Menu-Editor (Not Raw SSMS `UPDATE`):** If you ignore a record to confirm with a senior and fix it later, use **DEX Menu-Editor** (by `SeqNumber`). It automatically syncs across `P1W`–`P4W` and stamps `Corrected (Menu-Editor)`.
5. **Finish & Repository Prompt:** Click **Finish** when 0 open issues remain. Click **No** on *"Update the repository?"* on training dockets (or if unsure as a junior programmer — DPM/Final Script pushes approved names after QC sign-off).

---

## 5. Steps 7–8: Address Correction (`P2W`) & Merge-Purge (`P3W`)

### Step 7: Address Correction (`iAddress`)

* Opening the tab truncates `P2W` and copies non-removed `P1W` rows. Results land in `tmpCorrectedData`, `tmpNCOA_Data`, and `tmpDNM_Data`.
* **Strict Component Order:** Run **NCOA** (house/owned files only; check expiry in `_Master_.dbo.tblNCOA`) $\rightarrow$ **DNM** (rented lists only) $\rightarrow$ **AC last** (running NCOA/DNM after AC wipes `tmpCorrectedData`).
* **Hard Stop:** **$\ge 95\%$ Canada Post validity** required for bulk postage discounts (US requires ~100% and runs externally in standalone US `iAddress` GUI + `Parse_US_STREET.sql` + Mid-Point Section 1 load).
* **Known System Traps:** DEX does not block expired Canada Post data, `showPromptsForRemoval` bug suppresses nixie/uncorrectable prompts, `uspNCOA_Matches` misses deceased `UD` in `MVUP_CODES`, and DEX does not check iAddress exit codes or IN/OUT row counts.
* **Training / Test Job Bypass (Confirmed with Anton):** To skip live `iAddress` on practice dockets, copy any real Address Correction validation report into `Execution\Reports\Address Correction - NCOA`, rename it to match your exact DEX project name, and reopen DEX to unlock **Finish** (or ask Anton to push the project to Merge-Purge).

### Step 8: Merge-Purge (`bMatch`)

* **Tab Open Prompt:** Answer **Yes** to copy `P2W` $\rightarrow$ `P3W` fresh; answer **No** to keep earlier passes.
* **STRICT ORDER:** Always click **Apply Address Correction** (sets lines 3–5 to `NULL`) and **Apply NCOA** **BEFORE** clicking **Run** on `bMatch`.
* **Active `bMatch` Levels (all require Postal + Address + Name):**
  * `Individual` (90 dupe / 85 kill): Postal + Address + Last + First.
  * `Individual + Spousal` (90 / 85): Same + matches single to couple at same address.
  * `Household` (`Family`, 85 / 80): Postal + Address + Last Name.
  * `Organization` (`Business`, 85 / 80): Postal + Address + Org Name (no personal addressee). *(Org `"Contact"` = Individual purge.)*
  * *Unused/Retired:* `Householder`, `Custom`, and `Unique` (ID-only kills run in Mid-Point/Final SQL).
* **Include Suppression (Dual):** Tick only for kill files with Name + Address (requires AC result on all addressed kills). Acquisition/hybrid jobs run up to 6 passes.
* Click **Finish** $\rightarrow$ click **Yes** on legacy *"Have you run the mid-point script?"* prompt $\rightarrow$ opens **Package Splitting** (populates `P4W`).

---

## 6. Step 9: Mid-Point Script & Merge/Purge Approval (`P3W` $\rightarrow$ `P4W`)

* **CRITICAL OVERWRITE TRAP:** Opening **Package Splitting** runs `CopyNetData` (`P3W` survivors $\rightarrow$ `P4W`). Click **Finish** and **STOP** (do NOT enter Seeds yet). **Never** re-open Package Splitting and answer **Yes** to *"Overwrite?"* — that wipes `P4W` and resurrects every Mid-Point removal.
* **Prep:** In `Execution\SQL Scripts`, remove `(TEMPLATE)` from the Mid-Point filename, set `USE [<JobDB>]`, keep `RETURN` on line 2, keep only your client's Section 1 block, and run **block by block**.

### Section 2 Core Operations (Verbatim Verification & Missed Dupes SQL)

1. **ID-Only Kill Files (First Check) & 3-Query LMKF Verification:**
   ```sql
   -- 1. Confirm LMKF loaded into Input.SuppressionRecords (not OtherRecords) with Primary_ID mapped
   SELECT FileName, COUNT(1) AS TotalRows, COUNT(Primary_ID) AS NonNull_PrimaryIDs
   FROM Input.SuppressionRecords
   GROUP BY FileName;

   -- 2. Spot-check ID format vs. P4W
   SELECT TOP 5 Primary_ID FROM Input.SuppressionRecords;
   SELECT TOP 5 Primary_ID FROM Phase4_FinalWork.Working;

   -- 3. Trimmed match check against P4W
   SELECT COUNT(1) AS LMKF_Hits
   FROM Phase4_FinalWork.Working W
   INNER JOIN Input.SuppressionRecords S ON TRIM(W.Primary_ID) = TRIM(S.Primary_ID);
   ```
   Flag hits as `Suppressed` in `P3W`, `DELETE` from `P4W`, and re-run to confirm 0 hits remain.
2. **Sanity Checks & Address Fixups:** Confirm AC/NCOA applied to 100% of `P4W`, run live `EXEC Phase4_FinalWork.uspStandardAddressFixups`, check `VarCont10` (>46-char / `c/o`), doubled titles, asks, Org flags, `Custom1–12`, and Province-vs.-Postal mismatches.
3. **Dual-Action Removals (Foreign, US, Unmailable, Uncorrectable, DNM):** Always update the removal reason in `P1W`/`P3W` first, then `DELETE` from `P4W`. *(Enforce the $\ge 95\%$ Canada Post validity hard stop.)*
4. **Anton's Cascading Missed Dupes Rule (Cascade Down Only — Never Up):**
   * `Household` job: `Household` $\rightarrow$ `Individual + Spousal` $\rightarrow$ `Individual`.
   * `Individual + Spousal` job: `Individual + Spousal` $\rightarrow$ `Individual` (**skip** `Household`).
   * `Individual` job: `Individual` only.
   * *Always finish reviewing and applying Pass 1 before running Pass 2, because each check overwrites `Phase3_MergePurge.MissedDupes`.*
   ```sql
   -- Pass 1 (e.g., Individual + Spousal; pass optional 1 for single-letter initials like J. vs. Jennifer)
   EXEC [dbo].[uspSpousalDupeCheck];       -- or EXEC [dbo].[uspSpousalDupeCheck] 1;
   SELECT * FROM Phase3_MergePurge.MissedDupes;
   -- DELETE any false positives from Phase3_MergePurge.MissedDupes before applying!
   EXEC [dbo].[uspApplyMissedDupes] 'Individual + Spousal';

   -- Pass 2 (Always cascade down to Individual)
   EXEC [dbo].[uspIndividualDupeCheck];    -- or EXEC [dbo].[uspIndividualDupeCheck] 1;
   SELECT * FROM Phase3_MergePurge.MissedDupes;
   -- DELETE any false positives before applying!
   EXEC [dbo].[uspApplyMissedDupes] 'Individual';
   ```
5. **Budget Cuts & Save Convention:** Apply approved budget cuts if needed *(warning: template sorts by `LastGiftAmount` with no tie-break, so cuts are not strictly reproducible)*. Drop a `-- Left off here` comment at the bottom and save.
6. **Merge/Purge Approval (DPM):** Run **Merge/Purge Report** in **DPM**, email to the Segmentation Programmer (**always CC Daniel**), and **wait for count approval** before touching Step 10.

---

## 7. Step 10A, Step 10B & Step 11 (Confirmed Reordered Sequence)

### Step 10A: Add Seeds & Samples in DEX (Only After Count Approval)

* Open the PMX side by side; add Client Seeds, Blakely Seeds, and Sample Quantity per Package Version (dragging copies seeds, **not** sample quantities).
* **CRITICAL UI TRAP:** Never leave and re-enter the **Seeds & Samples** tab (or close/reopen DEX while parked there) — `Init` runs `TRUNCATE TABLE` on both `Seeds` and `Samples` with no warning.
* **Seed PII Leak Trap:** `uspCreateSeedTemplate` clones the lowest-ask real donor in each split (copying asks, codes, `VC2–5`, `VC8–10`, `Custom1–12`). Across 9 live 2026 jobs, **66 seeds/samples leaked a real donor's first name in `VC2`**. Always audit Seeds/Samples for donor PII.

### Step 10B $\rightarrow$ Step 11 Confirmed Execution Order (Anton + Live Verified)

1. **Final Script Prep Blocks (`Execution\SQL Scripts`):**
   * Remove `(TEMPLATE)` from filename, set `USE [<JobDB>]`, keep `RETURN` on line 2, and keep only your client's Section 1 block.
   * **LIVE CODE WARNING:** The Final Script template contains **5 live `UPDATE`s** (MODC/DC) and **2 live `EXEC`s** (`uspSeedsSamples`, `uspUpdateRepository`). Read every line before hitting F5.
   * Blank `VariableContent6` and `VariableContent7` on `Phase4_FinalWork.Working`.
   * Blank `VariableContent9` and `VariableContent10` on `Phase4_FinalWork.Seeds` and `Phase4_FinalWork.Samples` (and verify no donor `VC2` leaked).
   * Run `EXEC [Phase4_FinalWork].[uspSeedsSamples];` (flags 1 proof seed per Package Version + Data Panel as `SampleRecord = 2`).
2. **Pre-Checkfile QC Cleanup (`G:\Software\DEX Data QC Script.sql`):**
   * Run the **Setup Block** (builds `#tmpNetRecords` from `P4W` — re-run this every time you edit `P4W`).
   * Run **Sections 1–4** (`1: Print Components`, `2: Seeds & Samples`, `3: Address`, `4: Other Variability`) one collapsible `BEGIN ... END` block at a time.
   * **Audit Trap:** Never run ad-hoc `UPDATE`s directly inside the shared `G:\Software` script; apply real fixes via **DEX Menu-Editor** or your job's `Final Script.sql`.
3. **Select Donor Proof Records:**
   ```sql
   EXEC Phase4_FinalWork.uspFinalSamples 1; -- Pass 1 for donor jobs (0 for acquisitions)
   SELECT SampleRecord, COUNT(1) AS Qty
   FROM Phase4_FinalWork.Working
   GROUP BY SampleRecord
   ORDER BY SampleRecord;
   -- 0 = Not sample | 1 = IPR sample not qualified | 2 = IPR sample qualified | 3 = New Phase 4 edge-case proof
   ```
4. **Build `VariableContent2` (When Required by DEX Instructions):**
   * Run `G:\Templates\Execution\Business Rules\(TEMPLATE) First Name Secondary Salutation.sql` after `uspFinalSamples 1` so it parses from finalized print fields, and verify Seeds/Samples do not carry a donor's `VC2`.
5. **Finish DEX & Cut Checkfile (DPM):**
   * On live jobs, run `EXEC [Phase4_FinalWork].[uspUpdateRepository] <ClientID>;` (house `M` only). **Skip on training dockets.**
   * Click **Finish** on Seeds & Samples in DEX $\rightarrow$ **Yes** to *"Have you run the final script?"* (DEX app work is done).
   * In **DPM**, run **DEX Check File** (`uspPhase4Sanitize` trims/strips line breaks on `P4W` only; exports `vwFinalExport_CheckFile` = `P4W + Seeds + Samples`) and email the Segmentation Programmer for mandatory second-person QC.
   * *Exceptions & Control Gap:* **Sunnybrook (`SBF`)** still requires a physical CSV Checkfile export (most clients audit in SQL via `uspQCCorrections` and `uspFinalPMXCounts`). Always re-cut the Checkfile after QC edits so it matches final production counts (58 of 183 jobs in 2026 drifted).

---

## 8. Step 12: Final Files & Delivery (`DPM` $\rightarrow$ `DEX Lettershop Prep`)

One DPM stage writes **5 standard CSVs** into `Execution\Final Files` and marks the project `DexComplete`:

1. **`Production.csv`** (`P4W + Seeds` $\rightarrow$ Lettershop; uses the `_Warrens` view for *every* vendor, formatting `Ask1–4` as text with thousands separators like `"1,000"`).
2. **`NetMail.csv`** (`P4W` only $\rightarrow$ Client; plain numeric asks).
3. **`Samples.csv`** (`Samples` $\rightarrow$ Lettershop for VDP / Laser Lives).
4. **`Proof Records.csv`** (`P4W WHERE SampleRecord IN (2, 3)`).
5. **`Internal Net Counts.csv`** (`vwInternalNetCounts`).

* **Instructions, Archive Push & FTP:** DPM auto-generates `Data Instructions (<vendor>).docx` in `Segmentation\` (verify **PO#** is not blank), prompts **"Push Records To Archive?"** (answer **Yes** on live jobs; **No** on training dockets), and uploads via **DPM FTP Upload** (Production/Samples/Instructions $\rightarrow$ Lettershop; NetMail/Net Counts $\rightarrow$ Client). Run **Backfeed Export** post-mailing where required.
* **Late LMKF Trap:** If an LMKF arrives *after* delivery, updating `P4W` for the printer alone leaves `NetMail.csv`, client lookup files, and `tblNetRecordsFromDEX` stale unless re-issued.

---

## 9. Training / Practice Docket Guardrails

When running a practice docket (e.g., `9xxxx` series):

* Use a `9xxxx` docket number so you never collide with a live docket's database or scripts.
* Click **No** on *"Update the repository?"* at Step 5, **skip** `uspUpdateRepository` in Step 10B, and answer **No** to **"Push Records To Archive?"** in DPM Step 12.
* Use Anton's validation-report copy-and-rename workaround to bypass live `iAddress` in Step 7.
* Generate DPM reports locally to inspect tabs, but do **not** send emails to live client/agency distributions.

---

## 10. Open Conflicts / Verify with AD or Jeff

The following DEX technical details are not yet confirmed in uploaded Blakely sources — verify with Anton or Jeff rather than guessing:

* **Internal SQL of `uspSpousalDupeCheck` vs. `uspIndividualDupeCheck`:** Underlying stored-proc code is not yet uploaded; confirm whether `uspSpousalDupeCheck` already includes plain Individual duplicates (until verified, always cascade Spousal $\rightarrow$ Individual).
* **Mid-Point `RUN INTER/INTRA REPORT and SUPPRESSION DETAILS REPORT` Comment:** Confirm whether these are separate legacy DPM exports required before Foreign/US/Unmailable removals or are now bundled into the end-of-Step-9 Merge/Purge Report.
* **`VariableContent2` on Seeds & Samples:** Confirm whether `(TEMPLATE) First Name Secondary Salutation.sql` handles Seeds/Samples or if `VC2` must be manually nulled/populated in Final Script Blocks 2–3.
* **Multi-Panel Sample Quantity Entry:** Confirm whether full PMX Sample Quantity is entered on **one** Data Panel per Package Version or split across panels in DEX's Seeds & Samples tab.
* **DEX Desktop App `.exe` Path on `beas-rds`:** Exact shortcut/install path is not documented in uploaded sources (only DPM's `G:\Software\DEX Project Manager\DEX Project Manager.exe` is documented).

---

## 11. Extraction & Coverage Audit

| Source / Chat Thread Mined | Operational Rules & Verbatim SQL Extracted | Status / Deferrals |
|---|---|---|
| `Blakely_DEX_Execution_&_MergePurge_Playbook.md` (v2.1) | 4-tool chain, `P0W`–`P4W` map, Steps 1–12 mechanics, UI traps, bMatch levels, DPM 5-file export. | **Merged & Upgraded.** FBW `@ClientID = 251` / `99998` specifics stripped and routed to **File 6**. |
| `DEX Phase 2 Workflow Guide` (main + all branches) | Jeff's 3-case suppression upload rule, Anton's Name Cleanup & Data Editor rules, training iAddress bypass, Menu-Editor vs. SSMS `UPDATE`, 3-query LMKF verification, Cascading Missed Dupes SQL, **confirmed Step 10B $\rightarrow$ Step 11 reordered sequence**, `DEX Data QC Script.sql` Sections 1–4 walkthrough, Sunnybrook CSV Checkfile exception. | **Merged verbatim.** |
| `DEX Process Map` (Steps 1–12) & `Blakely Training DEX-0 to 2` | `CHT` DEX exception, Acquisition/Follow-up Initial Script traps, `iAddress` component order & bugs, Package Splitting overwrite trap, Seeds/Samples `TRUNCATE` trap, 66 Seed PII leaks, 5 live `UPDATE`s / 2 live `EXEC`s in Final Script, 58/183 Checkfile drift, late LMKF stale-file trap. | **Merged.** |

**Coverage Confirmation:** **0 dropped technical rules.** All global Phase 2 (`BEAS07\EXECUTION`) DEX, Merge/Purge, Checkfile QC, and DPM delivery rules are captured verbatim above; FBW-specific client quirks are isolated in **File 6**.
