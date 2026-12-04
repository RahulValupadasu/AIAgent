# Open questions

Things the corpus does not settle. **Nothing here should be treated as fact
until a named person confirms it.** When one does, the answer moves to
`10_CURATED/05_confirmed/` with their name against it.

## Contradictions between sources

| # | Question | Why it is open |
| --- | --- | --- |
| 1 | **FBW tangibility and monthly-ask fields: `Custom9-11` + `Custom6-8`, or `Custom2-4` + `Custom6-8`?** | The 16216 script does one thing, FBW's own Client Data Specifics says another. **Both are "official".** This affects every FBW job |
| 2 | **OHF first name: `VarCont2` or `VarCont3`?** | Client Data Specifics says `VarCont3`; the 16831 DEX instructions say `VarCont2` |
| 3 | **VON supporter-card name: `Custom4` or another Custom field?** | 16092's DEX used one, Client Data Specifics names another |
| 4 | **`FBC` or `CFB`?** | Appears both ways. One is a client code, the other may be a scan error. G07 and G08 both flag it |
| 5 | **FBW's example job: 15233 or 16216?** | The M4 manual teaches 16216, the part-1 deck teaches 15233. Both are real and they differ in `@RunSamples` behaviour. Which is the training job? |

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
