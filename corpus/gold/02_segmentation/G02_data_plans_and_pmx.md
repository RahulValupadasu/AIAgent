---
doc_id: G02
title: "Data Plans and the PMX"
scope: global
phase: segmentation
artifact_type: training_deck
authority_rank: 2
source_fidelity: ocr_layer_unverified
source_lineage:
  - "06- Data Plans and the PMX.pdf (32 slides, Module 2, Nov 2026)"
see_also: ["G05 (M2 reference manual)", "G01"]
ocr_notes: "Screen capture of PowerPoint in Protected View. The Segments-tab screenshot OCR'd very poorly; its criteria text is NOT reliable and is omitted here. Prose and rule slides are good."
last_verified: 2026-12-04
---

# Data Plans and the PMX

Module 2, two sessions. Worked example throughout: the FBW 16216 plan.

## One spreadsheet, five jobs

| Job | What it means |
| --- | --- |
| **Approval** | The plan creator builds it, presents it to the client, gets it approved |
| **Extraction guide** | Says what to pull. Review the field list for anything the client extracts |
| **Segmentation guide** | Segments, client codes (appeal, package), variable codes and grids |
| **QC reference** | Every check on the QC checklist goes back to the plan |
| **Programmer notes** | Anything else the programmer needs for this job |

**Revisions:** before approval the client comments and the creator revises (R2, R3…). **Clients never edit the plan themselves.**

**After approval:** simple fixes by you, with a screenshot in the job's Teams channel. Anything complex goes back to the creator.

## The tabs in the 16216 plan

| Tab | Contents |
| --- | --- |
| Segments | Who gets what: priority, criteria, codes, panels, versions |
| Extraction Specs | The fields and files the client is asked to send |
| Grid | Every ask rule: multipliers, defaults, minimum, maximum, rounding |
| Variable Strategy | What each paragraph code means; coupon backs by panel |
| Cut Strategy | What to drop, in order, if counts are over budget |
| Data Ex notes | Standard and campaign-specific notes; on current plans, the splitting instructions too |
| Custom Fields | The map of variable fields, shared with Print Production |
| Plan Approval | What the client still has to provide or confirm |
| Hidden sheets | A postal-code table and the internal Feedback Tracker |

## Reading the Segments tab

| Element | Meaning |
| --- | --- |
| **The orange row** | Job-level instructions: the 16212 carry-through, NCOA, match, who pulled the data |
| **The blue header row** | **The SQL upload depends on these names: never change them** |
| **Struck-through rows** | Excluded segments. **They still need a `WHEN` in your `CASE` statement** |

Every column is an instruction. For one row (PY19): priority (order of evaluation) · segment · criteria · primary ask (grid on the front of the coupon) · secondary ask (monthly ask on the back) · paragraph code · data panel · package version · appeal code · package code · include Y/N.

## Splitting instructions

**The envelope test (A/B)** — PY14–17 and PY19

- 50/50 by segment, at random
- A = control ("Our"): suffix **C**, package **P1**
- B = test ("Your"): suffix **T**, package **P2**

**The grid test (I/J/K)** — PY10, 12 and 13, in package **P3**

- I and J: **carried from Thanksgiving (16212)**
- **Matched back to 16212's final working table, not split again**
- K: everyone else, the balance

> A split you can't reproduce is a test you can't read. Random, proportionate by segment, **frozen once the IPR is approved**.

## The Grid tab, and the procedure that actually runs

| Rule | 16216 |
| --- | --- |
| Upgrade | Last gift +25% / +50% / +75% |
| No Upgrade | Last gift / +25% / +50% |
| Test grids | A stretched version of each |
| Minimum | Last gift under $35 → $25 / $50 / $75 |
| Maximum | Last gift $1,000+ → $1,000 / $1,250 / $1,500 |
| Rounding | All amounts rounded **up** to the nearest $5 |

> **Plan vs procedure.** The Grid tab is what the strategy *wants*. The client's grid procedure is what *actually runs*. Compare them line by line. Where they differ, **ask the AD — don't pick one.**

## Variable Strategy and Cut Strategy

**Paragraph codes:** B new donors · C lapsed and inactive · D recent and current · F mid-level.
**Coupon backs:** static monthly grid, by data panel.

**Cut Strategy** — the AD's order for dropping records if counts are over budget:
1. Lapsed 6 Singles
2. Lapsed 5 Singles
3. Lapsed 4 Singles

Each starting with the lowest gift.

## The field map: Data Ex notes and Custom Fields

| Client | Example of what a field holds |
| --- | --- |
| FBW | Tangibility in `Custom9-11` |
| KHP and OC | Match amounts in `Custom5-7` |
| ACF | `Custom2-4` |
| OHF | Donor type in `VarCont2` |

> **The same field means different things for different clients.** Never assume from last job or another client. When sources disagree: one row per field, what each source says, send it to the AD **before you build**. Don't copy last job's script to settle it.

## Extraction Specs: three things that must line up

- **Asked for** — the Extraction Specs tab: every field and file the client should send
- **Arrived** — the files in Incoming Files: their columns and record counts
- **Needed** — every field the Segments criteria and the Grid actually use

A field the criteria need that isn't on the list, or a file that doesn't match: **ask the AD before you start.**

## The PMX: the AM's document

**Top of the PMX:** versions, panels, seeds, samples, mail date.
**Bottom of the PMX:** budget, gross and final print quantities.

### Plan and PMX, side by side (16216)

| Version | What it is | Panels |
| --- | --- | --- |
| P1 | Control – House | A: envelope test control ("Our") |
| P2 | Test – House | B: envelope test ("Your") |
| P3 | High Value | I: grid control · J: stretch grid · K: balance |
| P4 | Reactivation | C: high-value monthly ask · D: regular monthly ask |

> **When they disagree, neither wins.** The AM owns the PMX; the plan creator owns the plan. Raise it in the job's Teams channel with the AM, the AD and the plan creator (copy the Data Team manager), **and wait.**

## Quantities: budget, gross, final

- Budget quantity: **26,500**
- Gross quantity (from your counts): **30,567**
- **±500 is the change that forces a requote**

In 16216, print was ordered to the gross count, so the extra 4,000 were mailed rather than cut. **A cut is a decision, made by the AD.**

## How to send your questions

One message, **before any SQL**. Numbered questions. For each:

- Where you found it: document, tab, row
- What goes wrong if you guess
- Your proposed answer, if you have one

Worked examples from the deck include a Minimum Ask ambiguity ("is that $25/$50/$75 for everyone, or only where the last gift is under $35? If I guess wrong, every inactive donor over $35 gets the wrong asks"), a three-way Tangibility conflict between a hidden tab, the campaign notes and the proof, and a "Let fall below" instruction whose target segment and salutation are unstated.

## Worked exercise answers

| Case | Answer |
| --- | --- |
| A single $600 one-time gift on 10 Mar 2025, Elmira (N3B) | **PY12 Mid-Level Prospects (Tier 1).** $600 is in the $500–$999.99 band, and PY12 is checked before PY14: **priority wins** |
| Last gift 2023, only ever online, $80 lifetime | **PY21 Online Only Inactives: excluded.** Checked before PY22 Lapsed 2 |

## The practice job — FBW 16216

- A copy of the real 16216 holiday mailing: the real data plan and PMX, a training donor file
- **Date of extraction: Monday 14 September 2026**
- Three working days, including QC
- **Never mails: every record is `TRAINING - DO NOT MAIL`**

**Assessed on:** counts by segment and panel against the expected result; a record-by-record check of grids, codes and variables; the questions you raised and when; a walk-through of your script with a senior programmer.

### Setup

1. Connect to the RDS Server from your laptop
2. Open DPM → Folder Creator. Docket **99998** (Rahul) / **99997** (Richard); Client: The Food Banks of Waterloo Region; Year 2026; Project: `Training - RV` / `Training - RI`
3. Copy the contents of `G:\Training Build\Practice Job - FBW 16216\Trainee` into the new project folder
4. Follow `Practice Job Brief - FBW 16216 Training.docx`
