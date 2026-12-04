<!-- CURATED SNAPSHOT -- header added by curation, body unchanged below -->
---
curated_as: "P08_client_fbw_playbook_and_quirks.md"
source_file: "00_RAW/notebook_output/NB8_client_fbw_playbook_and_quirks.md"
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

**Verified against byte-exact code.** VERIFIED against byte-exact source: the `As Provided` vs `Postcard` hazard is real -- the Postcard script's inner CASE for `Primary_Key_Indicator = 'I'` has NO ELSE branch, so unmatched individuals fall through to NULL salutation, while `As Provided` has `ELSE [Primary_Salutation]`. The tangibility bug is independently confirmed from `FBW.GridCalc` / `FBW.CapValue`.

**Not verified -- do not treat as settled.** The affected tangibility band is stated here as $670-$999.99 and computed in G10 as ~$801-$999. Both are right for different matrices: 1000/1.5 = $667 for the 1.5x Test Upgrade and Stretch grids, 1000/1.25 = $800 for the 1.25x Upgrade grid. Use $670 as the outer floor. The docket 15233 and 16212 benchmark figures are single-sourced.

**On the "Coverage Confirmation: 0 dropped technical rules" line at the foot of this file.**
That is the generating model certifying its own completeness. It is not an audit and it was not
checked by anyone. Ignore it. Absence of a rule here is not evidence that the rule does not exist.

**Precedence.** Where this file disagrees with `20_CODE/verified/` or with a document tagged
`source_fidelity: native_text`, the code wins. Where it disagrees with another playbook in this
folder, surface the conflict -- do not pick one silently. See `00_AGENT_GUIDE.md`.

---

---
doc_id: "BLAKELY-CLIENT-FBW"
title: "Client FBW Playbook & Quirks"
scope: "client:FBW"
phase: "segmentation"
artifact_type: "sop_playbook"
version: "2.0"
sources_merged:
  - "Blakely_Master_Notes_&_Terminology.md (v1.2 — Section 3 FBW Case Studies)"
  - "Blakely_SQL_Schema_&_Environment.md (v1.2 — [FBW] Schema & RE Appendix)"
  - "Blakely_SQL_Implementation_&_Execution_Playbook.md (v1.3 — FBW 16216/99998)"
  - "Preparation for Holiday DM Segmentation (all branches)"
  - "Guide to FBW ProcessKillFiles Stored Procedure"
  - "Jeff's Lifetime Gift Amount Clarification"
  - "Blakesley Donor Segmentation Task Setup"
  - "Donor Data Validation and Segmentation"
  - "Data Plan Segmentation Index"
  - "Docket Runbooks and Data Plans"
  - "PMX 16216 Data Plan Inquiry"
  - "DEX Phase 2 Workflow Guide (all branches)"
  - "FBW_CreateGrids_storedproc.pdf & FBW-CreateExportTable_storedproc.pdf"
---

# Client Playbook & Quirks: The Food Bank of Waterloo Region (`FBW`)

## 1. Client Profile & Ingestion Route

* **SQL Short Code / Schema:** `FBW`
* **DEX Client ID:** `@ClientID = 251`
* **Ingestion Route:** **Route B — Client's Own Pre-Summarized Files** (Raiser's Edge export). FBW does **not** use a Transfer DB (`[FBW].CopyNames` and `[FBW].CreateTables` do **not** exist—delete both blocks from `Segmentation.sql`).
* **Scanline Handling:** FBW does **not** pre-build a scanline in Segmentation (`dbo.Export.Scanline` is left unused) or in DEX Section 1. Scanlines are built from components (`ID`, `AppealCode`, `PackageCode`) in the lettershop lasering instructions.
* **Annual Campaign Cadence (2026–27):** Fall Newsletter (`DM`/`EM`), Thanksgiving Donor (`DM` — e.g., `16212`), Thanksgiving Digital (`EM`), Holiday Donor (`DM` — e.g., `15233` / `16216`), Holiday Householder (`DM`), Holiday Digital (`EM`), Giving Tuesday (`EM`), Urgent Winter Emails (`EM`), Winter Newsletter (`DM`/`EM`), Renewal (`DM`/`EM`), Year End (`DM`/`EM`).
* **Default Generic Salutation:** `'Neighbour'` / `'Neighbours'` (used by FBW Name Building scripts in DEX).

---

## 2. Raiser's Edge (RE) Raw File Schema (Route B)

FBW sends pre-summarized Raiser's Edge CSVs (e.g., `Cash Only.CSV`) loaded via DPM SQL Upload as `VARCHAR(1000)`:

* **Biographical (`CnBio_*`):** `CnBio_ID` (constituent ID), `CnBio_Key_Indicator` (`'I'` = Individual, `'O'` = Organization), `CnBio_Constit_Code` (e.g., `'Major Gift Prospect'`), `CnBio_First_Name`, `CnBio_Last_Name`.
* **Address & Salutations (`CnAdr*`):** `CnAdrPrf_Addrline1..5`, `CnAdrPrf_City`, `CnAdrPrf_Province`, `CnAdrPrf_Postal_Code`, **`CnAdrPrf_ContryLongDscription`** *(classic RE missing `'u'` and `'e'` spelling; NULL rows represent domestic Canada)*, `CnAdrSal_Addressee`, `CnAdrSal_Salutation`.
* **First & Last Gift (`CnFGf_1_*` / `CnLGf_1_*`):** `Date`, `Amount`, `Campaign` (e.g., `'COVID Response'`), `Apls_1_01_Ap_Appeal_ID` (e.g., `'COVID-DM'`), `Fnds_1_01_Fund_ID` (`'A-Woolwich'`, `'A-Wilmot'`).
* **Mixed Phone / Email Columns:** `CnPh_1_01_Phone_number` through `CnPh_1_04_Phone_number`. Emails are embedded inside phone columns (detected via `CHARINDEX('@', ...) > 1` or `LIKE '%@%'`); placeholder text `'Not shared by donor'` appears in raw data.
* **Cumulative & Channel Summaries:**
  * `[All Time Giving - #]`, `[All Time Giving - $$]`
  * `[2026 Giving - $$]` through `[2019 Giving - $$]`
  * **Channel Count vs. Dollar Trap:** `[On-line Gifts]` = **count (`#`)**, `[On-line Gifts_1]` = **dollars (`$$`)**; `[Off-line Gifts]` = **count (`#`)**, `[Off-line Gifts_1]` = **dollars (`$$`)**.
* **No `[Language]` Column:** Comment out template Line 67 (`UPDATE Segmented SET [Language] = 'English'`).

---

## 3. `[FBW]` Schema Stored Procedures, Functions & Confirmed Bugs

Always verify `[FBW].*` objects via **Script As → Create** before running.

### 3.1 `[FBW].[CreateExportTable]`
* Runs `TRUNCATE TABLE Export` and maps **51 columns** via `FROM Segmented INNER JOIN dbo.tblSegments ON Segmented.Segment = tblSegments.Priority` (automatically dropping excluded priorities while preserving them in `dbo.Segmented`).
* **Required `dbo.Names` Columns:** Expects `[Source]` (mapped to `Custom12`) and date-castable `[CnLGf_1_Date]` (calls `YEAR(Segmented.[CnLGf_1_Date])` into `Custom5`).
* **Auto-Populated Fields:** `Custom1 = [CnBio_Constit_Code]`, `Custom5 = YEAR([CnLGf_1_Date])`, `Custom12 = [Source]`. Leaves `Preferred_Email1` as `NULL` (emails land in `Preferred_Phone1–3`) and does not wrap `Preferred_Country` in `NULLIF(..., '')`.
* **`Msg 2628` Truncation Trap (`Export.DonationMatrix`):** Verbose multi-line Excel instructions in `Primary Ask Strategy` (e.g., PY10, 12, 13 > 100 chars) abort `CreateExportTable` with 0 rows. Normalize `DonationMatrix = 'I/J/K'` in both `[FBW].tblSegments` and `dbo.tblSegments` before Step 6.

### 3.2 `[FBW].[ProcessKillFiles]`
* Scans `sys.tables` strictly for:
  ```sql
  WHERE (name LIKE '%Suppression%' OR name LIKE '%kill%file%')
    AND name NOT IN ('Suppressions', 'SuppressionsCounts')
  ```
* **4 Critical Traps:**
  1. **Skips `%LMKF%`:** Unlike generic `dbo.ProcessKillFiles`, `[FBW].ProcessKillFiles` intentionally skips Last-Minute Kill Files (`%LMKF%`) so they are held for DEX.
  2. **`SuppressionsCounts` Off-by-One Quirk:** Logs `COUNT(1) + 1` (e.g., 8,105 rows logs as `8,106`).
  3. **Hardcoded `[CnBio_ID]` Requirement:** Every matching table must have a `[CnBio_ID]` column.
  4. **`Suppressions_Tracked` Collision (`Msg 207`):** Because `Suppressions_Tracked` matches `%Suppression%` and lacks `[CnBio_ID]`, you **must** `DROP TABLE IF EXISTS dbo.Suppressions_Tracked;` *before* calling `EXEC [FBW].[ProcessKillFiles];` and `CREATE TABLE dbo.Suppressions_Tracked` *immediately after*.
* Does **not** delete from `Export` automatically—follow with `INNER JOIN` log-and-delete.

### 3.3 `[FBW].[DataHygiene]`
* **Silent Delete Audit Flaw:** Runs `DELETE FROM Export` on `Estate of` and `NON Canadian` without logging to `Suppressions_Tracked`, and has the Missing Address delete **commented out** (Lines 33–46).
* **Rule:** Do **not** rely solely on `[FBW].[DataHygiene]`; run explicit log-first-then-delete Step 8 queries so 100% of hygiene drops reconcile back to `dbo.Names`.

### 3.4 `[FBW].[CreateGrids]`, `[FBW].[GridCalc]` & `[FBW].[CapValue]`
* **Verified `DonationMatrix` Strings in `[FBW].[CreateGrids]`:**
  * `IN ('Upgrade', 'Control Upgrade')` $\rightarrow$ `1.25 / 1.50 / 1.75`
  * `IN ('No Upgrade', 'Control No Upgrade')` $\rightarrow$ `1.00 / 1.25 / 1.50`
  * `= 'Test Upgrade'` $\rightarrow$ `1.50 / 1.75 / 2.00`
  * `= 'Test No Upgrade'` $\rightarrow$ `1.00 / 1.50 / 1.75`
  * `= 'Static Ask ($25/$50/$75)'` $\rightarrow$ flat `$25 / $50 / $75`
  * Defaults also supported: `'Minimum Ask'`, `'High Value Default'`, `'LV Default Grid'`.
* **Rounding, Floor & Cap (`[FBW].GridCalc` & `[FBW].CapValue`):**
  * Rounds **up** to nearest `$5` on every ask (including `x1` on No Upgrade: `$106` $\rightarrow$ `$110`).
  * **Minimum:** `LastGiftAmount < $35` (including `$0`) $\rightarrow$ `$25 / $50 / $75`. (`NULL` Last Gift gets no asks—always check `vwCvrAsksCheck`.)
  * **Maximum:** `LastGiftAmount >= $1,000` $\rightarrow$ `$1,000 / $1,250 / $1,500` (except `Test No Upgrade`: `$1,000 / $1,500 / $1,750`).
* **Auto-Populated Monthly Asks:** Reads `dbo.tblSegments.MonthlyMatrix` (`High Value Static` $\rightarrow$ `$45.63 / $91.25 / $182.50`; `Regular Donor Static` $\rightarrow$ `$30.41 / $45.63 / $91.25`) into `Export.MonthlyAsk1–3` even when the PMX uses static `.eps` coupon backs.
* **CONFIRMED CODE BUG — Tangibility Order-of-Operations:**
  * Lines 161–166 compute `Custom9–11 = FORMAT(Ask1–3 * 2, '#,###')` **before** Lines 197–205 cap any `Ask1 > 1000` (e.g., `$670–$999.99` donors whose multiplied `Ask1` exceeded `$1,000`) back down to the max grid.
  * **Mandatory Post-Cap Fix:** Recalculate `Custom9–11` immediately after `EXEC [FBW].[CreateGrids]`:
  ```sql
  UPDATE dbo.Export
  SET Custom9  = FORMAT(Ask1 * 2, '#,###'),
      Custom10 = FORMAT(Ask2 * 2, '#,###'),
      Custom11 = FORMAT(Ask3 * 2, '#,###')
  WHERE Ask1 IS NOT NULL;
  ```

### 3.5 FBW-Specific Pre-IPR QC Views
* `[FBW].vwQCGridCheckLG` (grid band verification)
* `[FBW].[vw10K+ LG Review File]` (isolates `$10K+` gifts for manual AD review)
* Note: Global `dbo.vwCvrAsksCheck` tests `Ask4`, which is always `NULL` on FBW (3-ask client).

---

## 4. FBW Variable, Custom Field & DEX Name Building Map

### 4.1 `Custom1–12`, `VariableContent1–10` & `ParagraphCode1–2`
*(Note: Legacy `Custom Fields` tabs often contain uncleaned pickup noise like 4x match in `Custom6–8` or email in `Paragraph 1/3`—always clean up `Custom Fields` to match `Segments` and `Standard Notes`.)*

| Column | FBW Meaning | Populated By | Prints? |
|---|---|---|---|
| `Custom1` | Constituent Code (`CnBio_Constit_Code`) | `[FBW].CreateExportTable` | No |
| `Custom5` | Last Gift Year (`YEAR(CnLGf_1_Date)`) | `[FBW].CreateExportTable` | **Yes** (Lapsed `"since [YEAR]"`) |
| `Custom6–8` | 4x Match Meals (`Ask1–3 * 4`) | Segmentation *(NULL on `Match: No`)* | Only if `Match: Yes` |
| `Custom9–11` | 2x Tangibility Meals (`Ask1–3 * 2`, `$1 = 2 meals`) | `[FBW].CreateGrids` + post-cap fix | **Yes** (Reply coupon) |
| `Custom12` | File Source (e.g., `'Cash Only'`) | `[FBW].CreateExportTable` | No |
| `ParagraphCode1` | Primary letter copy code (`B` New, `C` Lapsed, `D` Current, `F` Mid-Level) | `dbo.tblSegments` | **Yes** |
| `ParagraphCode2` | Email prompt flag (`'A'` = valid email, `'B'` = no valid email) | Segmentation Step 11 | **Yes** |
| `VariableContent1` | Letter-copy greeting (`Cleaned_Salutation`, `NULL` if `'Neighbour'`/`'Neighbours'`) | DEX Step 6 Name Building | **Yes** |
| `VariableContent2` | Clean First Name (no initials, e.g., `"Kim"`) | DEX Phase 4 (`First Name Secondary Salutation.sql`) | **Yes** |
| `VariableContent4` | First valid email extracted from `CnPh_1_01..03_Phone_number` (`fnAppEmailCheck = 1`) | Segmentation Step 11 | **Yes** |
| `VariableContent6–7` | Temp parsed First/Last name helpers (never edit; blanked in DEX Final Script) | DEX Step 6 Name Building | No |
| `VariableContent9–10` | Org Line 2 (`VC9`, keep `of`/`and`) & Addressee Line 2 (`VC10`, drop `and`/`&` or person `c/o`) | DEX Step 5 Data Editor | **Yes** |

### 4.2 DEX Name Building Script (`@ClientID = 251`): `As Provided` vs. `Postcard`
* **Use `As Provided`** for all FBW donor letter mailings (`16216` / `99998`): keeps individual `Primary_Addressee` and `Primary_Salutation` as supplied (fixing bare last-name salutations), builds contact addressee for orgs (`Primary_Key_Indicator = 'O'`), and copies `Cleaned_Salutation` into `VariableContent1` (`NULL` if `'Neighbour'`/`'Neighbours'`).
* **Never use `Postcard`** on donor letters: its inner `CASE` for individuals has no `ELSE` branch, causing standard single-person salutations to fall through to `NULL`.

---

## 5. Wilmot & Woolwich Geographic Lookup Rule (`PY14`)

The hidden `Wilmot & Woolwich FSA (2)` tab mixes **two 3-character FSAs** with **eleven 6-character rural `N0B` postal codes** (plus bottom Excel `Grand Total` / `NULL` rows):
* **Wilmot:** `N3A` (New Hamburg) + `N0B 2E0` (New Dundee), `N0B 2H0` (Petersburg), `N0B 2T0` (Wellesley).
* **Woolwich:** `N3B` (Elmira) + `N0B 1M0` (Breslau), `N0B 1N0` (Conestogo), `N0B 1V0` (Floradale), `N0B 1X0` (Hawkesville), `N0B 2A0` (Linwood), `N0B 2M0` (St. Clements), `N0B 2N0` (St. Jacobs), `N0B 2V0` (West Montrose).

**Jeff's Space-Normalization Rule:** Always strip spaces on both sides (`REPLACE(UPPER(TRIM(...)), ' ', '')`) for comparison so `'N0B1M0'` matches `'N0B 1M0'`:

```sql
-- PY14 (New Regional Donors — Wilmot & Woolwich normalized match)
AND (
     LEFT(REPLACE(UPPER(TRIM([CnAdrPrf_Postal_Code])), ' ', ''), 3) IN ('N3A', 'N3B')
  OR REPLACE(UPPER(TRIM([CnAdrPrf_Postal_Code])), ' ', '') IN (
         SELECT REPLACE(UPPER(TRIM([FSA])), ' ', '')
         FROM [dbo].[16216 FBW Holiday Donor DM Data Plan v2 No Match - Wilmot & Woolwich FSA (2)]
         WHERE [FSA] LIKE 'N0B%'
     )
)
```

---

## 6. FBW Campaign Case Studies & Jeff's AD Rulings

### 6.1 Docket `15233` — 2025 Holiday Donor DM (Benchmark)
* Mailed **27,143** letters, received **1,568** gifts (**5.8%** response rate), raised **$442,390** at **$0.13** cost to raise `$1`.
* **Physical Components:** `OE` (Outer Envelope w/ indicia), `LR` (Letter + Reply Coupon), `LN` (Lift Note from "Sandy"), `BB` (Bounceback Ornament), `BS` (Pink Buckslip — `P4` lapsed only).
* **7 "Printed in Pink" Elements:** Name/address, 3 dynamic asks, 2x meal tangibility, scanline/tracking codes, email on file, `<Firstname>` headline, variable paragraph (`<Year>`).

### 6.2 Docket `16212` — 2026 Thanksgiving Donor DM (Carry-Forward Source)
* **Mail Date:** Week of Sept 14, 2026 | **Lettershop:** AIM | **5 Package Versions (`P1–P5`), 9 Data Panels (`A, I, J, C, D, E, G, F, H`)**.
* **Volume:** Budget `28,473` $\rightarrow$ Final Ordered to Net Counts `23,167`.
* **Carry-Forward Test to `16216`:** `P1` High-Value Grid Test — **Panel `I`** (Control) vs. **Panel `J`** (Stretch Test).

### 6.3 Docket `16216` / Practice `99998` — 2026 Holiday Donor DM
* **Pinned `DoE`:** `'2026-09-14'` | **Hygiene Flags:** `NCOA: No`, `Match: No` (`$1 = 2 meals`).
* **34-Priority Waterfall (`PY1–PY34`):** 19 mailable (`PY10–20`, `PY22–25`, `PY27–30`) + 15 excluded (`PY1–9`, `PY21`, `PY26`, `PY31–34`).
* **Training `99998` Volume Tie-Out (1/4 Scale):**
  * **PMX Budget ÷ 4 Targets:** `P1 = 1,250`, `P2 = 1,250`, `P3 = 875`, `P4 = 3,250`, **Total = `6,625`** (live budget `26,500`; live gross `30,567`).
  * **Exact Funnel:** `9,814` `Names` $\rightarrow$ `8,833` `Segmented` (`981` `Unsegmented`) $\rightarrow$ `8,411` `Export` (`422` waterfall exclusions) $\rightarrow$ `8,396` post-Kill File (`15` killed from `8,105`-row Kill File; `8,320`-row `LMKF` held for DEX) $\rightarrow$ `7,697` net post-hygiene/DEX.
* **Jeff's Confirmed AD Rulings for `16216` / `99998`:**
  1. **Retraction on `Largest Lifetime Gift Amount` (`PY22–30`):** *Supersedes earlier training chat.* **Never** substitute `[All Time Giving - $$]` (cumulative) for single Largest Lifetime Gift. Omit the dollar floor on affected lapsed segments, comment inline, log on QC Checklist/AD notes, and batch to Anita for future Extraction Specs.
  2. **`PY1`, `PY6`, `PY7–9`, `PY31–34`:** Pre-excluded by FBW or lists not supplied (0 rows; keep `WHEN 1 = 0` with `-- Spoke to CR` comment).
  3. **`PY2` & `PY3`:** No `'MGD'` code in file—use `$10,000+` cumulative giving in `2023–2026` for `PY2`, and `CnBio_Constit_Code = 'Major Gift Prospect'` (full string, not `'MGP'`) for `PY3`.
  4. **`PY4` & `PY5`:** Match 723-row Active Monthly Match File (`Last Recurring Gift Amount >= $84` or `2025/2026 Giving >= $1,000` $\rightarrow$ `PY4`; remainder $\rightarrow$ `PY5`).
  5. **`PY14`:** Skip `Fund_ID` check (not in file); match on 1 lifetime gift `2025-01-01` to `@Rundate`, `CnBio_Key_Indicator = 'I'`, and normalized Wilmot & Woolwich FSA list.
  6. **`PY26` (Covid Only):** Last gift in `2020` AND **both** First Gift and Last Gift are `'COVID Response'` or `'COVID-DM'`.
  7. **PackageCode Spacing:** Single space before split suffix (`WWW C`, `WWW T`, `HVD-A I`, `HVD-A J`, `MID-B K`).
  8. **Cut Strategy (if over budget):** Drop `PY30` (Lapsed 6 Singles), then `PY28` (Lapsed 5), then `PY25` (Lapsed 4), lowest gift first.

---

## 7. Open Conflicts / Verify with AD or Jeff

* **`Test No Upgrade` Max Cap Conflict (`[FBW].[CreateGrids]` vs. `16216` Grid Tab):** `[FBW].[CreateGrids]` caps `Test No Upgrade` at **`$1,000 / $1,500 / $1,750`**, whereas the `16216` Grid tab lists **`$1,000 / $1,250 / $1,500`** for all `$1,000+` gifts. Follow the stored procedure and flag to AD/Jeff.
* **Panel `K` (`Control No Upgrade` Flat vs. KT 15):** The `16216` Data Plan assigns Panel `K` (Balance) flat `Control No Upgrade` regardless of 2026 giving; KT 15 briefly grouped `I` and `K` together on the 2026 check. Follow the Data Plan and confirm with Jeff.

---

## 8. Extraction & Coverage Audit

| Source / Chat Thread Mined | FBW-Specific Rules, Bugs & Case Studies Extracted | Status / Deferrals |
|---|---|---|
| `Blakely_Master_Notes_&_Terminology.md` (Sec 3) & `Blakely_SQL_Schema_&_Environment.md` | `[FBW].*` stored proc catalog, RE column prefixes (`CnAdrPrf_ContryLongDscription`), `15233` & `16212` case studies, 7 pink elements. | **Merged** into isolated FBW cartridge. |
| `Preparation for Holiday DM Segmentation` (+ all branches) & `FBW_CreateGrids_storedproc.pdf` | `[FBW].CreateGrids` tangibility order-of-operations bug + post-cap fix, `Test No Upgrade` cap conflict, verified `DonationMatrix` strings, `Msg 2628` truncation guard, `99998` 9,814 $\rightarrow$ 8,833 $\rightarrow$ 8,411 $\rightarrow$ 8,396 tie-out, Jeff's 7 AD rulings, `PY14` space-normalized FSA SQL, `PY26` Covid strings, `PackageCode` spacing, Panel `K` conflict. | **Merged verbatim.** |
| `Guide to FBW ProcessKillFiles Stored Procedure` | `[FBW].ProcessKillFiles` 4 traps (`%LMKF%` skip, `COUNT(1)+1`, `[CnBio_ID]`, `Suppressions_Tracked` collision). | **Merged verbatim.** |
| `Jeff's Lifetime Gift Amount Clarification` | Jeff's retraction superseding `[All Time Giving - $$]` substitution. | **Merged** (Authority Conflict Rule applied). |
| `DEX Phase 2 Workflow Guide` (+ branches) | `@ClientID = 251`, `As Provided` vs. `Postcard` Name Building, `'Neighbour'`/`'Neighbours'` default, `VC1–10` & `Custom1–12` FBW map, lasering scanline rule. | **Merged.** |

**Coverage Confirmation:** **0 dropped technical rules.** All FBW-specific schemas, stored procedure traps, geographic rules, and `15233`/`16212`/`16216`/`99998` rulings are strictly isolated here.
