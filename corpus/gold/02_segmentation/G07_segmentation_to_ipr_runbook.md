---
doc_id: G07
title: "Segmentation to IPR (runbook)"
scope: global
phase: segmentation
artifact_type: runbook
authority_rank: 2
source_fidelity: ocr_layer_unverified
source_lineage:
  - "M4- Segmentation to IPR.pdf (20 screens, Module 4 runbook)"
see_also: ["G06 (M2 manual)", "G04 (M3 manual)", "G08 (Module 4 part 1 deck)"]
identifier_warning: true
last_verified: 2026-12-04
---

# Segmentation to IPR — runbook

Weeks 2–3. From incoming client files to an IPR ready to send. Worked example: the real FBW 16216 job — every procedure named here exists in the 16216 job database, and the behaviour described is what the code actually does.

> ## ⚠️ Object names in this document are OCR-derived
>
> The source is a scan. Prose survived well, but **SQL object names did not** — the scan produced `ProcessKilFiles`, `CreateExportffable`, `SpitPackage`, `tbisegments`, `Nomes` and similar. Where the intended name is unambiguous it is written correctly below, but **every object name here must be verified against the actual database before you rely on it.** Two specific risks:
>
> - **`FBC` and `CFB` are confused by the scan.** These are different things (Food Banks of Canada vs. a scan error). Check which is meant.
> - **Numeric thresholds rendered as `£250` and `£500`** are almost certainly **±250** and **±500**.
>
> Job numbers quoted in the "other clients" boxes are also OCR-derived and may be off by a digit.

> **FBW is one client, not the standard.** Each step ends with an "Other clients do it differently" box drawn from the 2025-26 jobs in `G:\Clients`. When the box and the FBW text disagree, **your client's last job and its Client Data Specifics decide, not this module.**

## What you produce

- An **IPR workbook** (Initial Process Report). Tabs are set per client: FBW has Counts By Package, Sample Data, Grid Calculations and a `$10K+ LG Review File`; TCT and VON have a `$5K+` review list instead; CHT's are built by about a dozen `CHT.CreateIPR_*` procedures
- A completed **Data Quality Check List** (Segmentation section)
- A short list of open questions for the AD, if any are still open

## How the database is put together

Every job database is cloned from `[Model - Segmentation]` by `dbo.uspNewGenericSegmentation`. **The clone copies structure only, no data.** The procedure then runs `uspPrepIPRExport` and drops every other client's objects. What is left:

- **`dbo` objects** — the generic procedures, functions and views every client uses (e.g. `dbo.SplitPackage`, `dbo.ProcessSamples`, `dbo.CreatePackageCounts`)
- **The client's schema** (here `FBW`) — that client's own versions of objects that differ by client (e.g. `FBW.CreateExportTable`, `FBW.CreateGrids`, `FBW.ProcessKillFiles`)

### Rule: check the client schema first

**Which version runs depends on what the script calls, not on a rule.** The template calls `dbo.ProcessKillFiles`, but the 16216 script was edited to call `FBW.ProcessKillFiles`. **The two behave differently: the `dbo` version picks up a table named `LMKF…`; the FBW version does not.** Before you trust a step, open the exact object your script calls (right-click → Script As → Create).

| Object used in 16216 | Version called | What it does |
| --- | --- | --- |
| `CreateExportTable` | FBW | Builds the Export table from Segmented + `tblSegments` |
| `ProcessKillFiles` | FBW | Loads every suppression table into Suppressions |
| `SplitPackage` | dbo | Random split of A/B-type panels |
| `CreateGrids` / `GridCalc` / `CapValue` | FBW | Ask amounts, tangibility, monthly asks |
| `FixUTF8Characters` | dbo | Repairs broken accented characters |
| `ProcessSamples` / `SelectSamples` | dbo | Picks IPR sample records |
| `CreatePackageCounts` / `uspGrossCounts` | dbo | Counts by package and panel |
| `fnAppEmailCheck` | dbo | E-mail validity test (available; **16216 didn't call it**) |

### Which path is your client on?

Two generations of the segmentation template are in use, plus clients who left it. **Open the last job's segmentation script and match it to a row before you start.**

| Path | Clients (2025-26) | How to tell |
| --- | --- | --- |
| **Older template** | FBW, CMHA, KHP, OFB, THS | Toggles at the top; a Segmentation QC script that starts with `RETURN`; kill files through `<Client>.ProcessKillFiles` (FBW, CMHA), in an inline block (THS), or not at all (KHP, OFB) |
| **Newer template** | MoDC, NCC, OHF, UNHCR, WRHNF, OC | Named sections: CopyNames, Suppressions Tracked, Custom Corrections, Split Language, Custom Splitting, Pre-Grids, Custom Grids, Custom Variables, Custom Cuts. QC is a `QC Checklist.sql` laid out heading by heading like the checklist |
| **Client-segmented, thin script** | OC, TCT, FBC, WRHNF | **No real `CASE`**: segments map straight from the client file |
| **Client-built procedures** | ACF (`ACF.uspExportTable`, `ACF.uspGridCalculations`); CHT (SQL pipeline from `[Transfer - Covenant]`); DC (maps a Blackbaud marketing-effort export through `DC.tblSegmentJunction`) | The template procedure names are missing or replaced. **Read the client's own procedures before changing anything** |
| **E-mail and survey jobs** | THPF, ADA, CAMH, CCS, CBP; GSC, MoDC, THS and CMHA e-mail jobs | No DEX |

## Step 1 — Set up the job and load the files

1. Confirm the job is in `[_Master_].dbo.tblSegFolders`, and that the job database exists (`16216F - FBW Holiday Donor`)
2. Put the client files in `\\beas07\Storage\Clients\<Client>\<Year>\<Docket>F - <Campaign>\Segmentation\Incoming Files` and load each one with **DPM SQL Upload**
3. **Name suppression tables so the kill-file procedure finds them.** `FBW.ProcessKillFiles` only loads tables whose name matches `%Suppression%` or `%kill%file%` (so "Kill File", "Killfile" and "Kill_File" all match). **The generic version also matches `%kill%` and `%LMKF%`. A table named "LMKF WDM-26" is skipped silently by the FBW version**
4. **Check the counts:** `[_Master_].dbo.spoFileCounts` on the Incoming Files folder, and `dbo.spoTableCounts '<pattern>'` on the loaded tables. **Pass a pattern: the default only looks for `'Import - %'`.** Every file's row count must match its table

**QC checklist:** File Loading (record counts match; accents imported correctly; every incoming field mapped).

## Step 2 — Load the data plan into `tblSegments`

Run the **DB & Data Plan Prep** script (see G06 §4). When it finishes, `dbo.tblSegments` must have one row per included segment, with Priority, Segment, VariableParagraph1, DonationMatrix, MonthlyMatrix, PackageVersion, DataPanel, AppealCode and PackageCode. **Compare it with the plan row by row.**

## Step 3 — Copy the Segmentation template

Copy `Templates\Segmentation\123 Client Project Name - Segmentation.sql` into the job folder, rename it, and replace the schema placeholder `[XXX]` with the client short code. **Never edit the template itself.**

| Toggle | Use |
| --- | --- |
| `@CopyNames` | 1 rebuilds Names from the incoming tables |
| `@RunSegmentedQueries` | 1 rebuilds Segmented |
| `@RunFreshTables` | 1 rebuilds any extra working tables (declared but unused in 16216) |
| `@RunSamples` | 1 picks new sample records; 0 restores the saved ones. **Set it to 0 once the IPR has gone to the client** |

> **Reruns reshuffle the random splits.** `dbo.SplitPackage` picks records at random (`ORDER BY NEWID()`), so every full rerun puts different records in A and B. **`@RunSamples` does not protect the splits.**
>
> Check the call the template runs: `EXEC dbo.ProcessSamples @RunSamples`, which restores on 0. **The 16216 script wraps it in `IF @RunSamples = 1`, so on 0 nothing runs — and because `CreateExportTable` truncates Export, every sample flag is lost.**

**Other clients do it differently.** Newer template: sections run in a fixed order and each prints its row count. Fill the section, or leave it empty — **don't move code between sections.** KHP 16184 restores Export from a saved copy (`[Export-Original]`) at the top, but then runs `KHP.CreateExportTable` and `dbo.SplitPackage` again, so **the restore is overwritten and the splits still reshuffle.** A saved copy only protects splits and samples if the steps that rebuild Export are skipped on rerun — don't copy the pattern without checking that. One inherited script declared `@CopyNames`, `@RunSegmentedQueries` and `@RunSamples` **twice in one batch**, so it only ran in highlighted blocks. **If a script won't run whole, find out why before you run pieces of it.**

## Step 4 — Build Names

Union every incoming donor file into **Names**, with a **Source** column saying which file each row came from (e.g. "Cash Only"). **Source matters:** segments such as Stewardship or Active Monthly test it, and it ends up in `Custom12`. Add rows from a second file only where the ID isn't already in Names (`LEFT JOIN … WHERE N.ID IS NULL`), and finish with a count by Source.

> **If an exclusion depends on a file you didn't receive** (e.g. active monthly donors), find another way to identify those records, such as a match file, **before you segment. Otherwise they fall into mailing segments.**

**Match files.** A match file is a **lookup list, not a mailing source** — for example a client's list of active monthly donors, sent so you can exclude them. **Join it to Names by ID to flag the records; don't union it into Names.** Expect only part of it to match, and **note the match rate (records matched ÷ rows in the file) in your QC notes** so a reviewer can see the file was applied.

**Missing files.** Before you segment, compare what you received with the Extraction Specs. For each file that didn't arrive, list the segments whose criteria depend on it and send the list to the AD. **A `WHEN` that tests a value no loaded file contains (a Source name, a fund, a code) can never be true, so the segment stays at zero and those donors fall into the next segment that fits. Run each `WHEN` on its own and confirm it can find records before you trust a zero.**

**Other clients do it differently.** Transfer-database clients don't union files: Names comes from `[Transfer - <Client>]` (`EXEC <Client>.CopyNames` for UNHCR, MODC, WWF, CNHF; a `SELECT INTO` for THS; VON joins the Transfer table directly) — **check the copy is current (latest gift date) before you segment.** Separate language files: OFB sends English and French files and unions them with a Language column. Duplicate IDs in the source: SBF removes repeated IDs from Export with `ROW_NUMBER` in its suppression block — **check for repeated IDs on every client, not just the ones known to have them.** History from other jobs: GSC, CMHA and ACF read older history from previous job databases. **CMHA's history is keyed by RE ID and its data since September 2026 by Salesforce ID: map them before joining.**

## Step 5 — Segment (the CASE statement)

**Segmented** is one `SELECT` with a `CASE` that returns the priority number. **The first `WHEN` that is true wins, so the `WHEN`s must be in exactly the plan's priority order, excluded segments included.** `Let Fall` segments are the exception: **they get no `WHEN`**, so their records fall through to later segments. Records that match nothing go to **Unsegmented**.

**Where excluded and unsegmented records go.** Records in an excluded segment get that segment's priority in Segmented, but **excluded segments have no row in `tblSegments`, so `CreateExportTable` leaves them out of Export.** Unsegmented holds records that matched no `WHEN`. **Neither appears on the IPR Counts tab, which shows mailed packages only.** Keep a status count (mailed, suppressed by reason, excluded by priority, unsegmented) **that adds back to the incoming total**, and put it in your QC notes.

### How to write it so it's right first time

- **One `WHEN` per plan row**, with the plan's priority and name in a comment above it. Mark excluded rows "EXCLUDED"
- **Pin the date.** Declare `@ExtractionDate` as the real date of extraction. **Don't use `GETDATE()`: `YEAR(GETDATE())` shifts every segment by a year if the script is rerun after 31 December**
- **SQL Server's wildcard is `%`, not `*`.** Raiser's Edge uses `*`, which makes this an easy slip. **`LIKE 'N3B*'` matches nothing**
- **Normalize before you compare:** `UPPER(REPLACE(postal_code,' ',''))`. Client files mix `"N3B 1A1"`, `"N3B1A1"` and lower case
- **Cast once, in one place.** Amount and date columns arrive as text when using DPM (`"$1,234.56"`, `"9/14/2026"`)
- **Use thresholds exactly as the plan writes them:** "between $500 and $999.99" is `BETWEEN 500 AND 999.99`, **per year unless the plan says combined. Beware of gaps and flag any you find**
- **Test as you go.** After each change, look at the count per segment, then a few records from each segment **and from Unsegmented**

**QC checklist:** Segment Queries (every query matches the plan; no zero-count segments unless OK'd).

**Other clients do it differently.** **Pinning the date is a fix you will apply to most inherited scripts** — FBC, SBF, THS, UNHCR, CMHA, CNHF, ACF, MoDC, NCC and KHP all set `@RunDate = GETDATE()` or test `YEAR(GETDATE())` directly. **Search the whole script for `GETDATE`, replace each with one declared date, and record that date in the change log.** Rolling year tests (`YEAR(@RunDate)-8`) are easy to misnumber when you copy a block — **check each copied `WHEN` changed every number it should have.**

## Step 6 — Create the Export table

`<Client>.CreateExportTable` **truncates Export** and fills it from Segmented joined to `tblSegments` on priority. **From then on, everything works on Export.** For FBW:

| Export field | Comes from |
| --- | --- |
| Priority / Segment | Segment number from Segmented; name from `tblSegments` |
| ParagraphCode, DonationMatrix, PackageVersion, DataPanel, AppealCode, PackageCode | `tblSegments` |
| Names, addressee, salutation, spouse, org contact | The client file's name fields |
| `Preferred_Addrline1-5`, City, ProvinceState, Postal Code, Country | Preferred address (**blank lines become NULL**) |
| `Preferred_Phone1-3` | Phone 1–3. **In RE exports these often hold e-mail** |
| FirstGiftDate/Amount, LastGiftDate/Amount | First and last gift |
| `Custom1` / `Custom5` / `Custom12` | Constituent code / year of last gift / Source |

## Step 7 — Apply kill files

The script calls `<Client>.ProcessKillFiles`. It reads every table whose name matches its patterns into **Suppressions** (ID + file name) and counts each file in **SuppressionsCounts**. Matching Export records are written to **Suppressed** with `Reason = 'Killfile'`.

- **Check that SuppressionsCounts lists every suppression file you loaded.** A missing file means its table name didn't match
- **The FBW version records `COUNT + 1`, so each figure is one higher than the true count**
- The FBW version reads `[CnBio_ID]` from every matching table; **a matching table without that column stops the procedure with an error.** The generic version looks for any ID-like column
- **Template trap:** the template's kill-file block contains a placeholder `INSERT INTO Suppressions_Tracked SELECT … FROM Export` **with no `WHERE` clause**, followed by a `DELETE`. **Left unedited, it suppresses the whole file**

Kill files are applied again by ID in DEX merge-purge, which is **a second line of defence, not a reason to skip this check.** A file missed here only gets caught later, **after the IPR counts have gone to the client.**

**QC checklist:** Suppressions (all suppression files run against the data).

**Other clients do it differently.** Flag-based suppressions in `Suppressions_Tracked` (newer template): MoDC writes CRM flags (Do Not Mail, Once Per Year, Major Donor, Employee…) and UNHCR writes ExclusionTags flags with a reason — **here the table is the intended mechanism, so every `INSERT` needs its `WHERE` clause.** Inline suppressions in the script: OC and TCT build their own Suppressions table; **THS switches about 15 solicit-code suppressions on or off per appeal by commenting them in or out**; CMHA excludes solicit codes, all of Quebec, and organizations. **Write each one down in the plan, because the next programmer only sees what is uncommented.** Other ID column: ACF bypasses `ProcessKillFiles` and deletes on two IDs (Contact ID and Account ID) — **one of its QC checks joins the Account-ID column to the Contact-ID file, so it can never find anything: a QC query that can't fail is not a check.** Absent: FBC 16124's kill-file block is commented out and no suppression file was loaded at DEX either; KHP 16104 has no kill-file step at all, **yet its checklist ticks "All suppression files run"**; WRHNF assumes the client applied them. **Get "no suppressions" confirmed in writing.** Hard-coded standing rules: SBF keeps a list of relationship managers in the script, marked "perpetual according to client" — **standing rules belong in the Client Data Specifics.** Other jobs as suppressions: SBF loads the previous job's gross as a suppression file; DC dedupes against another live job's Export. **Confirm the job you reference is the right one.**

## Step 8 — Data hygiene

In 16216 the hygiene is written into the segmentation script; `FBW.DataHygiene` holds an older version. Each rule writes to Suppressed with a reason, then the records are deleted from Export:

- Addressee or org name contains **"Estate of"**
- **Country is not Canada:** `ISNULL(Preferred_Country,'Canada')`. **A NULL country counts as Canada, but an empty string does not**, and `FBW.CreateExportTable` doesn't convert empty to NULL. **If the upload loads blank countries as empty strings, they are suppressed as "NON Canadian". Check this on every job**
- **Blank address:** lines 1 and 2 and postal code all empty; postal code containing `XXX`; address line 1 starting "n/a" or "123 Street"; address line 1 containing "addr", "Anon" or "Not Share" **anywhere** (so a street like "Canon St" is caught too — **review this list, don't just delete it**); address line 1 equal to the city; or address line 2 containing "Duplicate"
- Address line 1 blank, or postal code blank (NULL), `"XXX XXX"` or `"XXX-XXX"`

Then the phone fields are cleaned. **The first e-mail found in Phone 1, 2 or 3 becomes `Preferred_Email1`.** Later e-mails go to Email2, **but not consistently: an e-mail in Phone 2 overwrites Email2, and one in Phone 3 is discarded if both e-mail fields are full.** "Not shared by donor" is cleared from **Phone 1 and 2 only**. Also check for **line breaks (`CHAR(10)`/`CHAR(13)`) inside address lines**; the QC script looks for them.

**Other clients do it differently.** Where hygiene lives: CMHA and CNHF call `<Client>.DataHygiene`; ACF has none; MoDC's saved scripts have it commented out; CI disabled it on the client's instruction (use data as provided). **Know which applies before you assume a rule ran.** A saved script is a snapshot: **a block commented out now may have been live when the job ran, and the reverse. To learn what a past job did, check its outputs (Suppressed reasons, counts, logs), not just the script.** Country: WWF keeps US records; CI and CNHF are US clients. **CNHF also removes three states (WI, ND, AL) for compliance in segmentation — check whether NCOA moves bring any back.** Address line breaks: MoDC splits `CHAR(10)` inside address line 1 into lines 2–5; UNHCR does the same for its third-party file. **Flag but don't delete (raise with the AD):** "Test", "Deceased", c/o, all-caps names, addressee over 46 characters. These are on the Data Instructions quality list.

## Step 9 — Split packages

### Test panels carried from a previous job (I/J/K)

Join Export to the previous job's `Phase4_FinalWork.Working` table (for 16216, job **16212** on `BEAS07\EXECUTION`) and **update only records whose package code still contains `"(I/J/K)"`**:

- **Panel I or J in the previous job:** keep that panel, replace `"(I/J/K)"` with the letter, and set the Donation Matrix from "gave in 2026?". **I is Control Upgrade or Control No Upgrade; J is Test Upgrade or Test No Upgrade**
- **Everyone else still on `(I/J/K)`:** panel **K**, Control No Upgrade
- **Records that were I/J in the previous job but aren't High Value now are not touched**, because the `WHERE` clause only looks at `(I/J/K)` codes

### Random A/B split

`EXEC dbo.SplitPackage @Min, @Max, 0.5` works through each priority in the range **whose DataPanel contains `"/"`** (e.g. `"A/B"`). It sends `CEILING(count × 0.5)` random records to the left value (A, P1) and the rest to the right (B, P2). **Priorities in the range without a `"/"` panel are untouched, so a range of 14–24 is safe. An odd count gives A the extra record.**

Then replace `"(C/T)"` in the package code: **C if the panel is A, otherwise T. Check that every `(C/T)` record has a panel of A or B first, because any other value also gets T.**

**Check the result against the previous job's IPR.** The completed 16212 job has a space before the C/T suffix but no space before the panel letter; **the 16216 script produced a different spacing. Code formats must not drift between jobs.** Also check that the plan's splitting instructions say how every panel is coded, **including any balance panel**; if one isn't covered, ask.

**Other clients do it differently.** Panel and package-code schemes are per client — **I/J/K carry-forward and `(C/T)` are FBW's.** KHP parses A/B/D/E panels from `tblSegments` with custom code; NCC suffixes `-EN`/`-FR` and uses an "ON" online flag; OFB sets a B/G panel for monthly donors by business rule; FBC takes the package from the source code in each file name; SBF appends a model score. Language splits: `dbo.SplitLanguage` (OFB, UNHCR, newer template). **Compare codes with the client's last net file, whatever the scheme. Gift processing keys on them.**

**QC checklist:** Package / Splitting (splits present and proportional by segment; panel and package version applied; **appeal + package combination unique per segment and split**).

## Step 10 — Gift arrays (grids)

`<Client>.CreateGrids` clears Ask 1–4, then runs **one `UPDATE` per Donation Matrix value**. The FBW rules:

| Rule | Behaviour |
| --- | --- |
| **Multipliers** | Upgrade / Control Upgrade: ×1.25, ×1.5, ×1.75 · No Upgrade / Control No Upgrade: ×1, ×1.25, ×1.5 · Test Upgrade: ×1.5, ×1.75, ×2 · Test No Upgrade: ×1, ×1.5, ×1.75 |
| **Rounding** | `FBW.GridCalc` divides by 5. If the result is a whole number it keeps the value; otherwise it **rounds up to the next $5**. **This applies to every ask, including the ×1 ask on No Upgrade grids** |
| **Minimum** | Last Gift under $35, **including $0**: $25 / $50 / $75. **A NULL Last Gift gets no asks at all** |
| **Maximum** | Last Gift ≥ $1,000: $1,000 / $1,250 / $1,500 (Test No Upgrade: $1,000 / $1,500 / $1,750). **Then any record whose Ask1 still comes out over $1,000 is reset to the same max grid** |
| **Static** | Static Ask: $25 / $50 / $75 |
| **Tangibility** | `Custom9-11` = Ask1–3 × 2, formatted |
| **Monthly asks** | From `tblSegments.MonthlyMatrix`. High Value Static: $45.63 / $91.25 / $182.50. Regular Donor Static: $30.41 / $45.63 / $91.25. **A matrix name that isn't in `CreateGrids` gets no asks** |

> **The `UPDATE`s match on exact DonationMatrix text.** If `tblSegments` carries a value `CreateGrids` doesn't know — such as a long I/J/K description left over from the plan — **those records end up with blank asks.** Check the asks-check view and the grid views every time.

**Other clients do it differently.** **Grid procedures are client code and drift from the plan.** A reviewer found OFB's monthly grid procedure selected priorities that no longer matched the data plan (a PY missing). **Read the procedure against the current plan on every job.** Different shapes: CHT runs about 15 `CHT.CreateGrid_*` procedures; ACF uses `ACF.uspGridCalculations`; CI has no grids; **CNHF fills four asks and forces asks near match thresholds to $155 and $1,550** (e.g. Ask1 between $140 and $145, or $150, becomes $155). Ask-derived fields move — see the appendix. **Copied formula bugs:** OC 16426 sets a Custom field from Ask3 **but tests whether Ask2 is null. Every derived field should test the field it uses.**

> These are the rules `FBW.CreateGrids` applies. **Compare them with the plan's Grid tab and raise every difference with the AD before the IPR; don't silently follow either one.**

**QC checklist:** Gift Arrays (calculations per plan; defaults for zero or missing bases; no duplicate asks; caps applied).

## Step 11 — Variables and custom fields

- **E-mail:** `VariableContent4` = `Preferred_Email1`, and `ParagraphCode2` = **A** if there is a valid e-mail, otherwise **B**. Use `dbo.fnAppEmailCheck(Preferred_Email1) = 1` as the test for "valid". **The 16216 script only tested for not-null**
- **`Custom5` = year of last gift.** `Custom6-8` (×4) only if the plan asks for them. **The 16216 script also fills `Custom6-8` and recalculates `Custom9-11` with no `WHERE` clause**, and sets `Custom2` from the monthly match file. **Fill only what your plan documents**
- Anything else on the Custom Fields tab and the Standard and Campaign notes. **Every variable field you fill must be documented in the plan**

**Other clients do it differently.** VarCont and Custom meanings are per client, **and the documents disagree.** OHF's Client Data Specifics put Donor Type in `VarCont2` and first name in `VarCont3`, but its 16831 DEX instructions put first name in `VarCont2`. VON's Client Data Specifics put the supporter-card name in `Custom4` and the last tributee in `VarCont4`; its 16092 DEX used a different Custom field for the card name, and its acquisition job put the province in `VarCont3`. **When documents disagree, ask.** KHP puts the province spelled out in `VarCont1`. French amounts: OFB formats with the `fr-CA` culture (`FORMAT(…, 'N0', 'fr-CA')`); TCT specifies one format for French and another for English — **TCT 16233 formatted its Custom fields against its own spec.** Length limits: **supporter card names have a 30-character maximum with an overflow report** (OHF, VON).

### Scanlines

**FBW has no scanline in segmentation, but most clients do.** It is the machine-readable line on the reply coupon that the gift processor (often KCK) scans. **Get it wrong and gifts can't be matched to donors.**

| When | Examples |
| --- | --- |
| **In segmentation** | ACF (18+10+5 characters, zero-filled, space-separated, per its scanline format document); OFB (`OFB.uspBuildScanline`, with a check digit); NCC (`NCC.CreateScanlines`, 41 characters); DC (`DC.BuildScanline`); UNHCR (37 characters, from a Campaign IDs table); CHT (a CLR function with a mod-10 check digit) |
| **Provided by the client** | TCT: **keep the client's scanline exactly as sent** |
| **After DEX** | WWF (Mid-Point, check digit `dbo.fnWWFCheckDigit`); CNHF (sequential, mod-10, in the Final Script); ACF finder IDs for list names |

- **Read the client's scanline format document every time; build to it exactly.** ACF's older scanline code used a **tab instead of a space**, and the Final Script now carries the comment "Incorrect; uses tab instead of space"
- **Check length and check digit on every record, not a sample**
- **Seeds and samples need dummy IDs** (OFB uses `99999999`)
- `MODC.BuildScanlines` is commented **"not ready for prime time"**. **If a client's procedure carries a warning, ask before you use it**

**QC checklist:** Variables (codes applied per plan; variable content created; all variable elements documented in the plan).

## Step 12 — Fix broken characters

`dbo.FixUTF8Characters` finds Export records with characters outside the normal set in names and addresses, repairs them using `[_Master_].dbo.UTF8Corrections`, and records the changes. Review them in `vwForeignCharacters`, `vwForeignCharactersFix` and `vwForeignCharactersBroken`. **Anything still broken goes in the Custom Corrections section of your script.**

## Step 13 — Pick samples

With `@RunSamples = 1`, `dbo.ProcessSamples` calls `dbo.SelectSamples`, which copies Export into `Input.GrossMailingRecords` and runs `Input.uspInputSamples`. That picks **"worst case" records for proofing**:

- Longest addressee, org name, address line 1 and city
- Most complete address, and most characters in print fields
- An accented address
- Each salutation style (Mr, Ms, Mrs, Miss, no title, Friend(s), Neighbour(s)), plus an organization with contact info
- **Null, minimum and maximum Ask1**
- Unique paragraph-code and data-panel combinations, topped up as needed

The picks are flagged `SampleRecord = 1` and saved in `SelectedSamples`, so they can be restored with `@RunSamples = 0`.

## Step 14 — Counts

`dbo.CreatePackageCounts` builds **PackageCounts**: one row per priority, segment, appeal and package code, with a column per `"<Docket> P#:Panel"` (e.g. `"16216 P3:I"`) and a total. **This becomes the IPR Counts By Package tab.**

`dbo.uspGrossCounts` gives the same counts by package version. **Compare the totals with the PMX budget and gross, and flag overages to the AD.**

## Step 15 — Run the QC script

**Run each block of the job's Segmentation QC script one at a time. The script starts with `RETURN`, so running it as a whole does nothing. Look at every result; don't just run it.**

| Check | What you're looking for |
| --- | --- |
| File counts; all files applied; Suppressed by reason | Every file loaded and every suppression file counted. Reasons and quantities make sense |
| Compare with the previous job | Segment counts against the last similar job. **More than ±250 is flagged "High Variance": explain it or fix it** |
| Foreign characters | Nothing broken left in print fields |
| Segments with 0 records | **Each one must be expected and OK'd** |
| E-mail vs `VarCont4` / `ParagraphCode2` | Every **A** has a valid e-mail in `VarCont4`, every **B** has none |
| Custom5 by year | Matches the last gift year range of each segment |
| Grid assignment | Donation Matrix by panel and by "LG in 2026". **I/J/K logic correct** |
| Monthly grids | The right static grid per segment |
| Missing addresses; LG ≥ $10,000; LG < $10 | Review lists. **The $10K+ list is also an IPR tab for FBW** |
| Panels vs previous job | Lists I/J records **not in the previous job's Working table at all** — it should return nothing. **It doesn't check that the panel letter matches. Spot-check a few** |
| Grid calculations / `FBW.vwQCGridCheckLG` | Asks per sample and per last-gift band look right **at every boundary ($35, $1,000, the cap)** |
| Grid repeat values | **No record with two equal asks** |
| Duplicates in Export | **No ID appears twice in Export** |
| Check phone / e-mail | No text in phone fields; no malformed e-mail |
| Variables | Paragraph codes by segment for the CVR. **Known bug: "Newest Gift Year" also uses `MIN`, so it repeats the oldest year** |
| Asks check | Records with a blank ask. **It also tests Ask4, which FBW never fills, so every record shows. Read the Ask1–3 columns only** |

Then complete the **Segmentation section of the Data Quality Check List** (the job copy of the `Templates\Checklists` "Data Execution - QC CheckList" template) **and have it checked by a second programmer.**

**Other clients do it differently.** Newer jobs use `QC Checklist.sql`, one block per checklist heading (MoDC, SBF, UNHCR, WRHNF, CMHA's e-mail job). **Use whichever your client's last job used; if both exist, the Checklist version.** Previous-job comparison takes several forms: segment counts (the ±250 above), `Phase4_FinalWork.Working` counts over a linked server (KHP, ACF, CMHA, OFB, OC, NCC, CI), and record-level priority movement (CNHF). **Check what you are comparing against — CMHA 16161's QC compares with an Osteoporosis Canada job.**

**Second-programmer review** is recorded in scripts prefixed with the reviewer's initials, e.g. `[JA] IPR QC.sql` (OFB) and `[AH] Checkfile QC.sql`. **Leave yours in the job folder.**

## Step 16 — Build and send the IPR

The IPR tabs and their queries are set up per client in `[_Master_].[<client>].tblIPRExport`. `uspPrepIPRExport` turns them into `vwIPRExport` in your job, and the export creates **one tab per row**.

**Check every tab before it goes:** counts total correctly, samples cover every package and panel, the grid tab shows every matrix.

- **Clients typically have 48 hours** to review the IPR. Job dates are in Function Point; your manager sets priorities
- **After it goes: set `@RunSamples = 0`**, and log every client change as a dated note at the top of your script

**Other clients do it differently.** How feedback is applied varies, and **the safe pattern is a table.** CHT loads the client's change files into `CHT.ClientChanges` and `CHT.ClientAskChanges` (`Process IPR Feedback.sql`), which `CHT.ApplyClientChanges` applies on the next run. **CI and OC hard-code ID lists and per-donor fixes in the script: that works once and is invisible next job.**

> **`Input` is the source of truth for recovery.** At OC, a late request (province spelled out in a Custom field) **overwrote ask data**; it was recovered from `Input.GrossMailingRecords`. **Before an `UPDATE` on a live field, check what it overwrites.**

## Gotchas from real jobs

| What goes wrong | How to avoid it |
| --- | --- |
| `LIKE 'N3B*'` | **SQL wildcard is `%`.** Test every `LIKE` against known records |
| Postal codes with and without spaces | Normalize before comparing |
| A kill file silently not applied | Name the table to match the procedure's patterns; **check SuppressionsCounts** |
| Segments shift after New Year | Feed `@ExtractionDate`, not `GETDATE()` |
| A/B changes on rerun | **Know that `SplitPackage` is random**; agree how splits are frozen after approval |
| Client override behaves differently from `dbo` | **Read the version the script actually calls** |
| Exclusion depends on a file you didn't get | Ask before segmenting; find another identifier |
| Blank asks | **DonationMatrix text must exactly match `CreateGrids`** |
| Misleading QC views | The Variables view's "newest year" bug; the asks view's Ask4 column |
| Copying a previous job's script | **Its bugs come with it.** The 16216 script has `GETDATE()`, a `LIKE 'N3B*'`, Active Monthly segments that can never fire, and samples lost on rerun. **Start from the template and use old jobs as reference only** |
| Blank country suppressed | **Empty string is not NULL**; check what the upload produced |
| Template placeholder wipes Export | **Edit or delete the `Suppressions_Tracked` placeholder before the first run** |

## Copy-forward hazards from across the archive

**Copying the last job is how most jobs start, and it is where most cross-job errors come from.** Real examples:

| Job | What was carried forward |
| --- | --- |
| THPF 13505 | `USE [Segmentation-13259 CCS Affinity Survey]` — **the script points at another client's database** |
| WRHNF 16687, OC 16426 | The IPR block includes a (commented) query on a Toronto Humane view; the block was copied from THS |
| NCC 16439 | The docket-file insert names a **Trans Canada Trail** file path, and it writes to `[_Master_]` |
| CMHA 16161 | QC compares counts with an **Osteoporosis Canada** job |
| DC 16612 | A "Not Mailed" view points at another job |
| CBP 16352 | The 22 June responder round **joins the 12 May suppression table** |
| NCC, CNHF extraction | One-time and recurring first/last gift dates computed with **`MAX` and `MIN` the wrong way round** |

> **Before the first run of any copied script: search it for every database name, docket number, schema prefix, file path and date, and confirm each one belongs to this job. It takes ten minutes.**

## E-mail, affinity and survey jobs

These **end at a file, not at DEX.** The segmentation work is similar; what changes is the suppressions, the dedupe and the output.

| Topic | What to do |
| --- | --- |
| **Export** | An e-mail version of the export procedure: `MODC.CreateExportTableEmail`, `CMHA.CreateExportTableEmail`; GSC exports from a `GSC.vwEmailData` view |
| **Suppressions** | Address suppressions off; missing or invalid e-mail; do-not-e-mail codes; and board members where the client requires it. Those jobs test validity with `NOT LIKE` — **`dbo.fnAppEmailCheck` is stricter** |
| **Dedupe** | **On ID or e-mail only: there is no merge-purge to catch the rest** |
| **Survey links** | Affinity surveys (ADA, CAMH, CCS, CBP) build each SurveyMonkey URL by replacing an `[ID_value]` token with an ID: a hashed Unique ID (`dbo.GetHashValue`) for ADA and CAMH, the CRM ID for CCS and CBP. **Open three URLs from the final file and check they resolve to the right version** |
| **Responder rounds** | Each wave, load the responder file and exclude it before the reminder. **Each round must join its own date's table** |
| **Outputs and QC** | Final Data and Sample Data CSVs per version or language, sometimes a backfeed. **THS 16510 exported its audiences with ad-hoc `SELECT`s and left no QC record: write the checks down even when there is no checklist for the job type** |

## Appendix: where each client puts things

From the 2025-26 scripts and Client Data Specifics. **Where two sources disagree, both are shown: resolve it with the AD before the job. Check the client's last job before relying on a row.**

| Client | Ask-derived fields | Variables | Scanline |
| --- | --- | --- | --- |
| **FBW** | 16216 script: tangibility `Custom9-11` (×2), and `Custom6-8` (×4). **FBW Client Data Specifics: tangibility `Custom2-4`, monthly asks `Custom6-8`. The sources disagree: raise it on every FBW job** | `VarCont1` salutation, `VarCont2` first name, `VarCont4` e-mail | None in segmentation |
| **KHP** | Match `Custom5-7` (Ask 2) | `VarCont3` province spelled out | — |
| **OC** | Match `Custom5-7` (×2) | `Custom2` province spelled out (late request) | — |
| **OHF** | — | `VarCont2` Donor Type, `VarCont3` first name, `VarCont4` card name (30 max) per Client Data Specifics | — |
| **VON** | `Custom3` last gift, blank under $35 | Card name: `Custom4` (16092 DEX) **vs** another Custom field (Client Data Specifics); `VarCont4` tributee | In segmentation |
| **ACF** | Tangibility `Custom2-4` | Province; `VarCont3` last-name initial | 18+10+5, in segmentation |
| **CMHA / CNHF** | Tangibility `Custom2-5` (**CNHF uses four asks**) | CNHF: carrier route, delivery point and NCOA data in `Custom8-10` | **CNHF: sequential, mod-10, in Final** |
| **TCT** | `Custom4-6` (French format) | "Friend(s) of the Trail" / "Ami(e) du Sentier" default | **From client, 37 characters** |
| **UNHCR / MODC** | — | — | UNHCR 37 characters; MoDC 39 characters for KCK |
| **NCC** | `Custom10` last gift year | EN/FR in package code | 41 characters, in segmentation |

## Exercise: review a script you didn't write

Open each from `G:\Clients` (read-only). **Each has at least one real defect.** Find it, say what it would do to the mailing, and say which QC step should have caught it.

1. UNHCR 15894F House 7: segmentation script, the lapsed segments (PY 31–36)
2. ACF 15871F Fall: segmentation script, priority 27
3. OC 16426F House 3: segmentation script, the `Custom5-7` block
4. CBP 16352F Affinity Survey: `Exclusion.sql`, the three responder rounds
5. THPF 13505F Affinity Survey: the first ten lines of the segmentation script
6. NCC 16256F: `"NCC - Data Extraction [DM].sql"`, lines 260–270

Then run the FBW 16216 training job end to end using this runbook.
