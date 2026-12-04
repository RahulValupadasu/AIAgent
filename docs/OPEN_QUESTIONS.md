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

The `.md` files in `00_RAW/notebook_output` are LLM-written but reportedly
carry answers from Jeff, Anton and Dan that exist in no other source. Each
claim in them gets one of three outcomes:

1. **Restates a source already held** → dropped, so the same fact is not
   counted twice.
2. **New, and traceable to a named person** → `05_confirmed/`, attributed.
3. **New, with no traceable source** → **listed here**, for someone to
   confirm or reject.

*Not yet triaged — the eight files are the next batch of work.*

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
