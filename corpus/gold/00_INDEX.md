---
doc_id: INDEX
title: "Blakely data team knowledge base — index"
scope: global
authority_rank: 3
source_fidelity: derived
last_verified: 2026-12-04
---

# Blakely data team knowledge base

**This folder is the curated layer.** Every document here was written from a
named source, and each one states at the top where it came from and how much
to trust it. The originals live in `00_RAW/` and are never edited.

> **If you are a notebook or a retrieval tool: ingest this folder only.**
> `00_RAW/` holds the sources these documents were written from, so indexing
> both would feed you the same claim twice and make an echo look like
> agreement. `20_CODE/` holds exact SQL for people to open, not to retrieve.

## How to read the tags

Every document carries two independent ratings, because they are different
questions.

**`authority_rank` — how official is it?**

| | Meaning |
| --- | --- |
| 1 | Live code. The database or an exact copy of a script |
| 2 | Official course material, a client's own spec, or a named person's confirmation |
| 3 | A playbook or synthesis someone wrote |
| 4 | Recollection — a transcript of someone talking |

**`source_fidelity` — are the characters right?**

| | Meaning |
| --- | --- |
| `native_text` | Copy-pasted or exported. Exact |
| `ocr_layer_unverified` | From a scan. Prose is reliable, **object names are not** |
| `ocr_raw` | From a scan, unrepaired. Do not rely on any identifier |
| `derived` | Written by an LLM. The substance may be sound, the wording is not a quote |

These are separate on purpose. A transcript is exact text (`native_text`) but
only someone's recollection (rank 4). A scanned official manual is the
opposite: authoritative (rank 2) and character-unreliable. **One number
cannot say both.**

**`identifier_warning: true`** means object names in that document came from a
scan. **Verify every one against the database before you rely on it.**

## The documents

### 01_foundation — what the team is and how work arrives

| Doc | Subject | Rank / fidelity |
| --- | --- | --- |
| **G01** | The data team and how a job runs | 2 / ocr |
| **G05** | Blakely and the data team (manual) — client codes, roles, glossary | 2 / ocr |

### 02_segmentation — the data plan through to the IPR

| Doc | Subject | Rank / fidelity |
| --- | --- | --- |
| **G02** | Data plans and the PMX (deck) | 2 / ocr |
| **G03** | Getting client data in (deck) | 2 / ocr |
| **G04** | Extraction reference manual | 2 / ocr |
| **G06** | Data plans and the PMX (manual) — `tblSegments`, F2→F11 | 2 / ocr |
| **G07** | **Segmentation to IPR — the 16-step runbook** | 2 / ocr ⚠️ |
| **G08** | Setting up the job (Module 4 part 1 deck) | 2 / ocr ⚠️ |
| **G10** | **The ask engine** — `CreateGrids`, `GridCalc`, `CapValue`, read from the code | **1 / native** |

### 03_dex — name cleanup, merge-purge, mid-point, final

| Doc | Subject | Rank / fidelity |
| --- | --- | --- |
| **G09** | **The seven exact scripts** — the identifier ground truth | 1 / native |

### 04_production

Not yet written.

### 05_confirmed — answers from the team

Facts that exist in **no document** — they came from Jeff, Anton or Dan in
chat, and were relayed through a notebook. Each entry names who confirmed it.
The substance is theirs; the wording is not a quote.

Not yet written.

## Where to start

- **New to the team:** G05, then G01.
- **Running your first segmentation job:** G08 (set-up), then G07 (steps 1–16).
- **Writing or reading SQL:** G09 first — it says which scripts are exact and
  which names you can trust.
- **About to copy last job's script:** G07, "Copy-forward hazards".
- **Anything about asks, grids or tangibility:** G10. It is read from the
  procedure bodies, so it overrides every other document here — including on
  which Custom fields tangibility lands in.

> **G10 records a live defect:** tangibility (`Custom9-11`) is calculated
> before the $1,000 ask cap and never recalculated, so a high-value upgrade
> donor can be asked for $1,000 and told it buys 2,250 meals when it buys
> 2,000. See `90_PROCESS/OPEN_QUESTIONS.md`, defect A.

## What is deliberately not here

- **The 14 scanned stored-procedure PDFs.** Screenshots of the SSMS window:
  statement order scrambled by the line-number gutter, long lines clipped at
  the window edge, operators missing. Replaced by pasted copies — see
  `20_CODE/`. The scans stay in `00_RAW/procedures` as provenance.
- **`M0- direct mail fundraising` and `02-direct response 101`.** No text
  layer at all; images only. Awaiting an OCR'd re-export.
- **The individual KT transcripts.** Measured as 100% contained in
  `Blakely_KT_Master_1-17_Transcripts`. Kept in `00_RAW/transcripts` as the
  audit trail; indexing both would double-weight every sentence.
- **`99998_FBW_16216_Master_Discrepancy_Log.xlsx`.** Live job data rather than
  documentation, and the one file that might carry donor PII. Out of scope.
