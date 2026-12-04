---
doc_id: G03
title: "Getting Client Data In (Module 3 deck)"
scope: global
phase: extraction
artifact_type: training_deck
authority_rank: 2
source_fidelity: ocr_layer_unverified
source_lineage:
  - "07- Module 3 Getting Client Data In.pdf (16 slides, Module 3, Nov 2026)"
see_also: ["G04 (M3-Extraction reference manual — far more detail)"]
last_verified: 2026-12-04
---

# Getting Client Data In — Module 3 deck

Before you segment, the data has to be in. Module 3 covers how data arrives; Module 4 covers segmentation; Module 5 is with Anton.

> The reference manual **G04** covers the same ground in much more depth. Use this deck for the shape of the thing, G04 for the detail.

## Six routes, one per client (mostly)

| Route | Clients | How you recognise it |
| --- | --- | --- |
| **A** Pre-segmented files | OC, TCT, FBC, WRHNF, KHP, SBF | One file per segment, or one large file with a segment column. **No real `CASE` in the script** |
| **B** Pre-summarized; we segment | FBW, OFB, OHF, CI | One row per donor, first / last / largest gift worked out. The standard template flow |
| **C** Transfer database | UNHCR, MODC, WWF, CNHF, THS, CHT, CMHA, ACF | A `[Transfer<Client>]` database; the job copies Names from it |
| **D** We pull from the CRM | GSC, NCC (RE NXT); DC (Blackbaud CRM); VON | Query exports named with the docket; history copied from earlier jobs |
| **E** Database backup | CHT | A client backup restored on our servers; then works like C |
| **F** Survey | THPF, ADA, CAMH, CCS, BB | No DEX. E-mail jobs extract like the client's mail jobs |

**Find the route** in the last job's `Segmentation\Incoming Files` folder and at the top of its script.

## Where the routes lead: two tables

- **Names** — one row per constituent. Name, address, codes, and the giving summary
- **History** — one row per gift (some clients call it Transactions). Route B clients summarize it for us

## Route B on a real job: last year's FBW holiday mailing, 15233

| File | Records | Loaded table | Rows |
| --- | --- | --- | --- |
| `WDM-25 Data.CSV` | 41,253 | WDM-25 Data | 41,253 |
| `Lapsed monthly donors WDM-25.CSV` | 559 | Lapsed monthly donors WDM-25 | 559 |
| `Lapsed monthly donors to exclude WDM-25.CSV` | 124 | …to exclude WDM-25 | 124 |
| `WDM-25 Kill File.CSV` | 29,755 | WDM-25 Kill File | 29,755 |
| `WDM-25 LMKF.CSV` (arrived 7 Oct) | 29,879 | **not loaded** | — |

> Four of five files tie, row for row. **The fifth came after the IPR: a late file has to be tracked to where it was used.**

Some columns in `WDM-25 Data` — one row per donor: `CnBio_ID`, `CnBio_Key_Indicator`, `CnBio_First_Name`, `CnBio_Last_Name`, `CnAdrPrf_Postal_Code`. The giving summary: `CnFGf_1_Date`, `CnLGf_1_Date`, `[All Time Giving - #]`, `[2025 Giving - $$]`, `[2024 Giving - $$]`, `[2018 Giving - $$]`.

## Route A: the client has already decided who gets what

- **Map both ways** — every client segment maps to exactly one plan row, and every plan row to a client segment
- **Incoming = Export + Suppressed**, by segment. SBF's script has an "incoming vs export" query: use one on every job
- **No silent deletes** — every removal goes to Suppressed with a reason. Flag bad source rows to C/R
- **Our suppressions may still apply** — no suppression file and no word that they were applied? Flag it to C/R, and **get the answer in writing**

Seen on route A: one file per segment (FBC, WRHNF), a segment column (TCT), one file as sent (OC), priorities and model scores (SBF).

## Ten checks, before the first CASE

1. **Row counts match the source** — table rows against the file's *records*
2. **Date of extraction recorded** — latest gift date = extraction date; no gaps
3. **Every code is known** — appeal, fund, solicit codes all exist
4. **Dates parse the right way round** — dd/mm or mm/dd? Ask, don't guess
5. **First ≤ last** — count records where first > last: should be 0
6. **Formats understood** — `$1,234.56`, `(3000.00)`, `M/D/YYYY`, encoding
7. **Fields are what they say** — RE puts e-mails in phone fields
8. **IDs unique** — one row per constituent in the donor table
9. **Client rules read** — Client Data Specifics, scanline documents
10. **Job name is plain ASCII** — no en-dashes in folder or database names

## Lines are not records

- **41,295** lines in the 15233 donor file
- **41,253** donor records, and rows loaded — these tie
- **39** records with a line break inside a field

> A line break inside a quoted field splits one record over two lines. **Tie tables to records, not lines** — tie to a line count and you'll hunt for 41 records that were never missing.

**Know the encoding.** This file is **Windows-1252, not UTF-8**. Load it with the wrong one and every accent breaks. Check accented names after every load.

## Spot the problem

| Problem | What to do |
| --- | --- |
| OHF's gift dates read `03/04/2026` | 3 April or 4 March? **OHF sends dd/mm/yyyy.** Convert with **style 103**; if you can't tell, don't guess — flag to C/R and request an unambiguous format |
| Gift amounts arrive as `"$1,234.56"` and `"(3000.00)"` | They're **text**. Strip `$` and commas, read brackets as negative, and **cast once, in one place** |
| Donors whose first gift date is later than their last | It should be 0. Look for **`MIN` and `MAX` swapped** in the extraction (**NCC and CNHF both had this**) |
| Job folder named `16301F – Spring Appeal` with an en-dash | **Plain ASCII only.** An en-dash in one job's name garbled the `USE` statement and report names. Use a hyphen |

## Load, count, tie

1. **Create your practice job** with DPM Folder Creator — your own docket, and your initials in the name (e.g. `99991F - FBW Training Holiday RK`)
2. **Copy the files** into your job's `Incoming Files`. **Never edit them**; they're the record of what arrived
3. **Count each file's records** — records, not lines. Compare with the counts in the delivery note
4. **Load each file** with DPM SQL Upload, into your own database. Check accented names afterwards
5. **Count the tables** — `dbo.spoTableCounts '<pattern>'`: pass a pattern; **the default only looks for `'Import - %'`**

Bring a table of one row per file, with any difference explained.
