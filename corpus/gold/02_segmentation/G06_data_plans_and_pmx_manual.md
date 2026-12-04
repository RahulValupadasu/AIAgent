---
doc_id: G06
title: "Data Plans and the PMX (reference manual)"
scope: global
phase: segmentation
artifact_type: reference_manual
authority_rank: 2
source_fidelity: ocr_layer_unverified
source_lineage:
  - "M2 - Data Plans and the PMX.pdf (8 screens, Module 2 manual)"
see_also: ["G02 (the Module 2 deck)", "G04"]
ocr_notes: "The requote threshold OCR'd as '£500'; the Module 2 deck gives it as ±500. Treat as ±500 and confirm."
last_verified: 2026-12-04
---

# Data Plans and the PMX

Module 2. Week 1, about 3 hours plus a walkthrough. Worked example: the real FBW 16216 Holiday Donor data plan and PMX — the same files used for the practice job.

## 1. What the data plan is for

It bridges client strategy and execution, doing five jobs:

- **Approval** — the creator builds it, presents it to the client, then e-mails for approval
- **Extraction guide** — whoever pulls the data uses it to decide what to include, which fields to take, what to exclude. **As programmer you will be asked to review the field requirements for completeness for any data the client extracts**
- **Segmentation guide** — identify segments, set client codes (appeal and package), set variable codes (paragraphs, tangibility) and grids
- **QC reference** — every check on the QC checklist goes back to the data plan
- **Programmer notes** — additional notes the programmer needs

### Revisions

**Before approval** the client comments in the plan and sends it back. **Clients should never edit the plan themselves** — the original creator makes the revision (R2, R3 …).

**After approval**, issues can come from execution or QC, from the client reviewing the IPR, from the CVR, from mid-campaign strategy changes, or from lettershop lives. Simple fixes: the programmer makes the change and posts a screenshot in the job's Teams channel. Complex ones go back to the creator, working with the AD and strategist.

### House rules printed on every Segments tab

- **No hidden rows or columns**
- **Do not change the column names in row 6: the upload to SQL depends on them**
- **Red font marks a revision. Yellow shading marks information still needed from the client**
- Data execution notes belong on their own tabs, not on Segments

> **Check for hidden sheets anyway.** 16216 has two: a postal-code table and the internal Feedback Tracker. If in doubt, ask the question.

## 2. The data plan, tab by tab

### Segments

The heart of the plan. **Every row with a number in column A is a segment. A record goes to the first segment it qualifies for, top to bottom — so the order of the rows *is* the logic.** Excluded segments sit high up the list precisely so they catch records before any mailing segment can.

Structure varies somewhat by client; these are the common fields:

| Column | Field | What it tells you (16216) |
| --- | --- | --- |
| A | Priority | 1–34. Order of evaluation. **If duplicates are found, the record with the lowest priority number (closest to 1) is kept and the others are suppressed** |
| B/C | Segment / Criteria | Name and rule, e.g. PY19 "Active-Offline & Multi-Channel: Last OT Gift between Jan 1, 2025 and Date of Extraction". OT = one-time gift |
| D | Filter | Any extra filter. Blank in 16216 |
| G | Primary ask strategy | Which grid prints on the **front** of the coupon: Upgrade, No Upgrade, Static Ask, or the I/J/K test logic for mid-level. Definitions on the Grid tab |
| H | Secondary ask strategy | **Back** of the coupon: the static monthly grid (alternate art by panel). The amounts may also have to be written to data fields for QC and the CVR — check the Custom Fields tab |
| J/K | Paragraph variable | Letter copy code, B/C/D/F, matching the Variable Strategy tab |
| L | Data panel | A/B (split), I/J/K (test), C or D |
| M | Package matrix version | P1–P4, or "Exclude" |
| — | Appeal code / package code | `WDM-26` for everything mailed. Package codes such as `OFMC (C/T)` — **the bracket means "append the test/control letter"** |
| — | Net counts | Filled in later; rarely used in practice |
| — | Include Y/N | Y = mailed. N = excluded or not mailed |

Below the grid: a date/author/comments area, the house rules, and the splitting instructions. In 16216, PY14–17 and PY19 split 50/50 by segment into **A** (control, code suffix **C**, P1) and **B** (test, suffix **T**, P2). PY10, 12 and 13 pick up their I/J panel from Thanksgiving job **16212**, and everyone else goes to **K**.

> **This placement is changing:** on current data plans the splitting instructions are on the **Data Ex - Standard Notes** and **Campaign Specific Notes** tabs. **Look there first.**

### Extraction Specs

The fields and files the client is asked to send. Compare with what actually arrives. **If a segment's criteria use a field that isn't on this list, or the files received don't match it, that is a question for your AD before you start.**

### Grid

Every ask rule: multipliers per grid, minimum and maximum asks, default grids for records with no usable last gift, and rounding. In 16216:

- **Upgrade:** Last Gift +25% / +50% / +75%
- **No Upgrade:** Last Gift / +25% / +50%
- **Test grids:** a stretched version of each
- **Minimum:** if Last Gift is under $35 → ask $25 / $50 / $75
- **Maximum:** if Last Gift is $1,000 or more → ask $1,000 / $1,250 / $1,500
- **Rounding:** all amounts rounded **up** to the nearest $5

> **The plan and the procedure can differ.** The Grid tab says what the strategy wants; the client's grid procedure is what actually runs. Compare them line by line: default grids and what happens to a $0 or missing last gift, the minimum, the maximum (including any test grid's maximum), **the reset when a calculated ask passes the maximum**, and rounding. Where they differ, or it's unclear which grid applies, **raise it with the AD. Don't pick one yourself.**

### Variable Strategy

What each paragraph code means in the letter (**B** new donors, **C** lapsed, **D** current, **F** mid-level), and which back-of-coupon monthly grid each panel gets. **Every paragraph code on the Segments tab should have a row here; flag any mismatch to the AD.**

### Cut Strategy

The AD's order for dropping records if counts come in over budget. In 16216: Lapsed 6 Singles, then 5, then 4, **each starting with the lowest gift**.

### Data Ex - Standard Notes and Campaign Specific Notes

Execution instructions: which custom field holds what, splitting, NCOA, match amounts, tangibility, monthly amounts. **Read these with the Custom Fields tab. The two must agree, and if they don't, ask.**

### Custom Fields

The map of variable fields (`VariableContent1-4`, `Custom1-12`, `Paragraph1-3`) for the letter and coupon. **The Print Production Specialists use the same map, so it has to match the data exactly.** You keep this tab current: update it after segmentation and the CVR, and whenever requirements change during execution.

**Field meanings are per client, not fixed:**

| Client | Holds |
| --- | --- |
| FBW | Tangibility in `Custom9-11` |
| KHP and OC | Match amounts in `Custom5-7` |
| ACF | `Custom2-4` |
| OHF | Donor Type in `VarCont2` |

> Never assume a field from a previous client or project: **read this tab every job.**

**When the sources disagree** (Custom Fields, Standard Notes, Campaign Notes, the Client Data Specifics, last job's script): make a short table with one row per field and what each source says, and send it to the AD **before you build**. Don't resolve it by copying last job's script — **it may carry the same conflict.**

## 3. The PMX

The AM's document. Describes the physical packages and is the source of truth for quantities, seeds, components and the lettershop.

| Section | What to take from it |
| --- | --- |
| **Versions (P1–P4)** | P1 Control-House, P2 Test-House, P3 High-Value, P4 Reactivation. Each is a distinct physical package, and each should have a brief description |
| **Data panels** | A/B = outer-envelope copy test (50/50, "Our" vs "Your"). I/J/K = grid test (control vs stretch) plus balance. C/D = reactivation, split by which monthly ask is on the coupon back. **Package splits are needed whenever different components are combined.** Data panels subdivide a split, for a test, a variable element or grouping for analysis. **Each data panel should have an easy-to-follow description; you'll need it for QC** |
| **Seeds and samples** | Blakely seeds by name, client seeds, the sample quantity and the ship-to address |
| **Mail date** | Week of 2 November 2026 |
| **Components** | Outer envelope, letter/reply, lift note, bounce-back, **buck slip (P4 only)**, BRE. **Personalized components drive the variable fields you build** |
| **Lettershop / matching** | AllM. **"2-Way" matching means two personalized pieces have to match each other in the envelope. This is lettershop matching, not a gift match** |
| **Quantities** | Budget, gross (from your counts) and final print quantity. **If final totals move by ±500 or more, the PMX has to be requoted.** 16216: budget 26,500 against gross 30,567; the note shows print was ordered to gross. **As you segment, update the gross counts in the PMX; update the final quantity once merge-purge is complete, and again after any last-minute removals or killfiles** |

### When the PMX and the data plan disagree

The AM owns the PMX and the data plan creator owns the plan. **Neither is automatically right.** Raise it in the job's Teams channel with the AM, the AD and the data plan creator, and include the Data Team manager. **Wait for the answer before you build.**

## 4. From the plan to SQL — building `tblSegments`

The **DB & Data Plan Prep** template turns the Segments tab into the table that drives everything else.

1. Find the job in `[_Master_].dbo.tblSegFolders`. Folder Creator has already made the database
2. **DPM uploads the data plan automatically** when Folder Creator makes the job. To re-upload after significant revisions, use DPM's SQL Upload (**server RELIC**, the job database). Either way this creates a table named after the plan's Segments tab
3. **Delete every row that isn't a numbered priority**, and every segment marked **Exclude** or **Let Fall**, so `tblSegments` holds only mailed segments
   - Your segmentation `CASE` **still needs a `WHEN` for each Exclude segment** — that is what stops those records falling into a mailed segment further down
   - **`Let Fall` segments get no `WHEN`**: their records are *meant* to fall through to later segments
4. **Drop unused columns and rename the generic Excel columns.** The upload names them `F2`, `F3`…:

   | Upload column | Rename to |
   | --- | --- |
   | `F2` | Segment |
   | `F3` | Criteria |
   | `F5` | DonationMatrix |
   | `F6` | MonthlyMatrix |
   | `F7` | VariableParagraph1 |
   | `F8` | AppealCode |
   | `F9` | PackageCode |
   | `F10` | DataPanel |
   | `F11` | PackageVersion |

   > **These positions vary by plan, so check every time.**

5. **Build `<CLIENT>.tblSegments` and copy it to `dbo.tblSegments`.** The standard grid, counts and sample procedures all read `dbo.tblSegments`
6. **Look at the result.** Line breaks in plan cells are stripped, which can run words together (e.g. `"UpgradeJ"`). **That matters if you match on that text later**

## 5. Reading a plan before you build

Go through this on every job, before any segmentation SQL. **Send your questions in one message, not one at a time.** You won't spot every gap at this stage; some only show up in execution, so don't spend too long here. Keep a running document of anything unclear and any assumptions you make, and send it to CR in Teams.

- Does every included segment's criteria use only fields actually in the files you received?
- Does every included segment have an appeal code, a package code, a package version and a panel? **Is anything still highlighted in yellow?**
- Do the panels and versions on the Segments tab match the PMX?
- Do the splitting instructions cover every segment with a split panel (A/B, I/J/K)? Do they say how to code each panel?
  > **The combination of appeal and package code (sometimes source code too) must be unique for every segment and test/control split** — usually this means a suffix on the package code
- Does the Grid tab cover zero or missing last gifts, the minimum, the maximum and rounding? **Can any rule produce duplicate asks?**
- Do the Custom Fields tab, the Standard Notes and the Campaign Notes agree on which field holds what?
- Are there criteria like "has only ever given to…" that need history you weren't sent?
- **What date is "Date of Extraction"? Write it down. Every year boundary depends on it.** Usually the date you extracted from the CRM, or the date the client provided it
- Is gross likely to exceed budget? Does the cut strategy cover the versions that will be over?

## 6. Exercise

Answer from the 16216 data plan and PMX; your trainer has the answers.

1. A donor made a single one-time gift of $600 on 10 March 2025 and lives in Elmira (N3B). Which segment, and why?
2. A donor's last gift was in 2023. They have only ever given online, lifetime giving $80. Which segment, and is it mailed?
3. Which package version and data panel does PY20 go to? Which monthly grid is on the back of their coupon?
4. A PY19 donor's last gift was $36. What are Ask 1–3?
5. A PY17 donor's last gift was $20. What are Ask 1–3?
6. Which package version includes the buck slip?
7. For P4, what are the budget and the gross quantity on the PMX?
8. What does panel K mean, and which records go there?
9. Which field holds the last gift year?
10. PY14 New Regional Donors: list every condition a record must meet.

> Answers to 1, 2 and the reasoning behind them are recorded in **G02** (the deck's exercise-review slides).
