# Open questions

Things the corpus does not settle. **Nothing here should be treated as fact
until a named person confirms it.** When one does, the answer moves to
`10_CURATED/05_confirmed/` with their name against it.

## Contradictions between sources

| # | Question | Why it is open |
| --- | --- | --- |
| 1 | ~~**FBW tangibility and monthly-ask fields?**~~ **ANSWERED by the code.** `FBW.CreateGrids` writes tangibility to **`Custom9-11`** and monthly asks to **`MonthlyAsk1-3`**. The Client Data Specifics (`Custom2-4` / `Custom6-8`) does **not** match what runs. **Still worth raising:** is the spec wrong, or is the procedure wrong? See G10 | Resolved against `authority_rank: 1` source, but the spec should be corrected either way |
| 2 | **OHF first name: `VarCont2` or `VarCont3`?** | Client Data Specifics says `VarCont3`; the 16831 DEX instructions say `VarCont2` |
| 3 | **VON supporter-card name: `Custom4` or another Custom field?** | 16092's DEX used one, Client Data Specifics names another |
| 4 | **`FBC` or `CFB`?** | Appears both ways. One is a client code, the other may be a scan error. G07 and G08 both flag it |
| 5 | **FBW's example job: 15233 or 16216?** | The M4 manual teaches 16216, the part-1 deck teaches 15233. Both are real and they differ in `@RunSamples` behaviour. Which is the training job? |

## Defects found in live code (confirmed from exact source)

These are not ambiguities — they are things the code does that it probably
should not. **Each needs a decision, not a confirmation.**

| # | Defect | Where | Impact |
| --- | --- | --- | --- |
| **A** | **Tangibility (`Custom9-11`) is calculated before the $1,000 cap is applied, and never recalculated.** An `Upgrade` donor with a last gift of ~$801–999 is asked for $1,000 but told it buys the uncapped number of meals — e.g. 2,250 instead of 2,000 | `FBW.CreateGrids`, tangibility at line 153, cap at line 183 | **Donor-facing. Up to ~12% wrong, on high-value donors.** Fix: move the tangibility update after the cap. Interim: QC that `Custom9 = Format(Ask1*2,'#,###')` |
| **B** | **The `Upgrade` and `No Upgrade` blocks each appear twice** with identical multipliers; the second pass also covers the `Control` variants | `FBW.CreateGrids` lines 72–78 / 99–105 and 81–87 / 108–114 | Result is correct today. The run log prints each label twice with different counts, and changing one block and not the other would diverge silently. The first of each pair is dead code |
| **C** | **`FBW.CreateGrids` is described as "GRID CALCULATIONS FOR [CMHA] Segmentation"** | Header comment of a live `FBW` object | Harmless to execution; means **comments cannot be trusted to say whose logic you are reading** |
| **D** | **`CapValue` returns `NULL`, not the cap, when a value reaches the ceiling.** FBW avoids this by always passing a cap of `0` (no ceiling) and capping separately | `FBW.CapValue` | No impact today. **Any new call site that passes a real cap will blank asks instead of capping them** |
| **E** | **`Static Ask ($25/$50/$75)` prints no row count** | `FBW.CreateGrids` line 142 | That segment's count is invisible in the run log |
| **F** | **A blank (`''`) `Preferred_Country` is deleted; a `NULL` one is kept** | `FBW.DataHygiene` | Records silently dropped depending on how the upload wrote the field. Check after every load |

## Things the documents assert without evidence

| # | Question | Why it is open |
| --- | --- | --- |
| 6 | **Is `MODC.BuildScanlines` safe to use?** | Carries the comment "not ready for prime time". Is there a replacement? |
| 7 | **Was ACF's tab-vs-space scanline bug ever fixed in production**, or only commented in the Final Script? | The comment says "Incorrect; uses tab instead of space" but the code remains |
| 8 | **Should the `±250` variance threshold be ±250 absolute, or a percentage?** | The scan rendered it `£250`. ±250 records means very different things to a 500-record segment and a 50,000-record one |

## Gaps in what was supplied

| # | Question |
| --- | --- |
| 9 | **`M0- direct mail fundraising` and `02-direct response 101` have no text layer** — images only. Need an OCR'd re-export or the original PowerPoint |
| 10 | **Module 4 parts 2, 3 and 4 exist as a manual but not as decks.** Were they taught from the manual, or are the decks elsewhere? |
| 11 | **No document explains the `spo` vs `usp` prefix split.** `spoFileCounts`/`spoTableCounts` are real; everything else is `usp`. Is `spo` deprecated, or does it mean something? |

## Claims from the notebook `.md` files

**All eight files have now been read and triaged.** They are promoted into
`10_CURATED/06_playbooks/` as `P01`-`P08` with a curator's note on each. The
triage policy was applied as agreed; the outcome was that almost nothing was a
restatement (measured claim-level overlap with the curated layer: 28.6%
Jaccard, and complementary rather than duplicative - see `docs/FINDINGS.md`).

Reading them surfaced the following, which are now live open questions.

### Contradictions inside the playbook set itself

| # | Question | Why it is open |
|---|---|---|
| 12 | **What does `BOC` mean on the Hot List?** | `P05 §7` lists `BOC` as unconfirmed and says explicitly *do not guess*. `P04 §1.2` confidently decodes `BOC in revs` as "Back of Carrier artwork in revisions". Two files in the same set, one guessing where the other forbade it. `P05` is the safer reading. Ask Dan, Anton or Jeff |
| 13 | **`Test No Upgrade` maximum cap: `$1,000/$1,500/$1,750` or `$1,000/$1,250/$1,500`?** | `[FBW].[CreateGrids]` caps at the first set; the `16216` Grid tab lists the second for all `$1,000+` gifts. Matches what I read in the procedure. `P08` says follow the procedure and flag it - correct, but it is still unresolved. **This one changes the amount printed on a donor's reply coupon.** Ask Jeff |
| 14 | **Panel `K` - flat `Control No Upgrade`, or grouped with `I`?** | The `16216` Data Plan assigns Panel `K` (Balance) flat `Control No Upgrade` regardless of 2026 giving; KT 15 briefly grouped `I` and `K` on the 2026 check. Follow the Data Plan; confirm with Jeff |

### Internals asserted but not checkable

| # | Question | Why it is open |
|---|---|---|
| 15 | **Nine QC views and functions are described, and none of their definitions exist in this corpus.** `vwCvrVariables`, `vwCvrAsksCheck`, `vwQCGridCalculations`, `vwQCGridRepeatValues`, `vwQCDuplicatesInExport`, `vwQCCheckPhoneEmail`, `vwForeignCharacters`, `vwSampleRecords`, `fnAppEmailCheck` | Six are *referenced* in byte-exact SQL, so they exist. But every statement about what they do is hearsay - including the claimed `MIN` bug in `vwCvrVariables` ("Newest Gift Year" returning the oldest year) and the `Ask4` behaviour of `vwCvrAsksCheck`. **The `MIN` bug is worth sourcing: if real it is a live QC defect.** Script them out of SSMS and add to `20_CODE/verified/` |
| 16 | **Does `dbo.vwQCCheckPhoneEmail` flag a blank `Preferred_Phone1` when `Phone2`/`Phone3` is populated?** | Jeff's left-packing standard is only *required* if it does. `P04 §5` flags this itself. Needs the view definition |
| 17 | **Is the `_Warrens` export view really used for every vendor?** | `P02 §8` says so. The string "Warrens" appears nowhere in the byte-exact corpus. Unverified |
| 18 | **Single-sourced counts with nothing to check them against** | The 100-column `dbo.Export` contract, `model` at 45 tables / 79 procedures / 35 views, and the 68M-record `Cleansing.NamesArchive`. All plausible, none corroborated. Low risk, but do not quote them as established |

### A hazard in the "verbatim" Runbook 1 pattern

| # | Question | Why it is open |
|---|---|---|
| 19 | **`P06` presents Runbook 1 Steps 4-12 as a verbatim global pattern, including specific `F`-column renames** (`F2`->`Segment`, `F5`->`DonationMatrix`, dropping `F4`/`F12`/`F13`). The `DB & Data Plan Prep` and `Segmentation` templates are **not** in this corpus in native text, so this cannot be checked - and `F`-column positions are specific to one Data Plan's column layout | Running that `sp_rename` block as given on a different Data Plan renames the wrong columns, and the damage is silent: `tblSegments` builds, and the segmentation runs against mislabelled criteria. **Flagged in the `P06` curator's note. Get the two templates as `.sql` files to close this** |

### Resolved by reading the files

- **Tangibility affected band: `$670` vs `$801`** - *not a conflict.* Both are right for
  different matrices: `1000/1.5 = $667` on the 1.5x Test Upgrade and Stretch grids,
  `1000/1.25 = $800` on the 1.25x Upgrade grid. `$670` is the outer floor. Recorded in
  `00_AGENT_GUIDE.md §6` and the `P08` curator's note.
- **`spo` vs `usp` (question 11 above)** - still unexplained, but `P07` independently lists
  both prefixes as real, which corroborates the byte-exact finding. Lower priority now.
- **The `Postcard` name-building NULL-salutation hazard** - `P08` claimed it; **verified against
  byte-exact source.** The inner `CASE` for `Primary_Key_Indicator = 'I'` has no `ELSE`. Promoted
  out of "open question" into a known defect in `00_AGENT_GUIDE.md §6`.
- **The `@RunSamples` guard trap** - `P06` claimed it; **verified against the byte-exact
  `dbo.ProcessSamples`.** Passing `0` restores the saved samples via the `ELSE` branch, so
  guarding the `EXEC` loses them. Promoted to a known defect.

### Still missing a procedure

| # | Question | Why it is open |
|---|---|---|
| 20 | **There is no line-by-line Dumps & Counts checklist.** Dan confirmed the Primary Segmentation Programmer *owns* the review; nobody has written down what the review consists of | `P05 §7` flags this. Worth capturing during the first live job |

## How to use this file going forward

Add a row whenever a job raises a question the documents do not settle. When
someone answers it:

1. **Strike the row here** and note who answered and when.
2. **Add the answer to `10_CURATED/05_confirmed/`** with their name on it.
3. If the answer contradicts a curated document, **correct that document and
   say so in its `source_lineage`.**

The value of this file is that it stays honest about what is not known. A
knowledge base with no open-questions list is not complete — it is just one
that has stopped admitting the gaps.
