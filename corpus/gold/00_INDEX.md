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

> **If you are an agent: read `00_AGENT_GUIDE.md` first.** It holds the scope
> rule, the precedence order for conflicting sources, the hard stops, and the
> known defects. This index is the document catalogue; the guide is the rules.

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

### Control documents — read these first

| Doc | Subject | Rank / fidelity |
| --- | --- | --- |
| **00_AGENT_GUIDE.md** | **Scope rule, tag precedence, hard stops, known defects, where to start.** Read before answering anything | 1 / native |
| **00_INDEX.md** | This catalogue | 3 / derived |
| **OPEN_QUESTIONS.md** | What we know we do not know, and who to ask. **Check before answering** | 2 / derived |

### 01_foundation — what the team is and how work arrives

| Doc | Subject | Rank / fidelity |
| --- | --- | --- |
| **G01** | The data team and how a job runs | 2 / ocr |
| **G05** | Blakely and the data team (manual) — client codes, roles, glossary | 2 / ocr |

### 02_segmentation — Phase 1 on `BEAS07\RELIC`

| Doc | Subject | Rank / fidelity |
| --- | --- | --- |
| **G02** | Data plans and the PMX | 2 / ocr |
| **G03** | Getting client data into the job deck | 2 / ocr |
| **G04** | Extraction reference manual | 2 / ocr |
| **G06** | Data plans and the PMX (manual) | 2 / ocr |
| **G07** | Segmentation to IPR runbook — the deepest document here | 2 / ocr |
| **G08** | Setting up the job deck | 2 / ocr |
| **G10** | The ask engine — grids, floors, caps, rounding, tangibility | 1–2 / mixed |

### 03_dex — Phase 2 on `BEAS07\EXECUTION`

| Doc | Subject | Rank / fidelity |
| --- | --- | --- |
| **G09** | Index of the byte-exact SQL scripts and what each one does | 1 / native |

### 04_production — print, lettershop, net counts

*Thin. No dedicated document yet.* Production material currently lives in
`06_playbooks/P02 §8` (final files and delivery) and `P05 §3` (the lifecycle
from print through backfeed reconciliation). **Say so rather than filling the
gap** — see `00_AGENT_GUIDE.md §7`.

### 05_confirmed — answers from a named person, recorded nowhere else

| Doc | Subject | Rank / fidelity |
| --- | --- | --- |
| **C01** | Rulings from Jeff Eland, Anton and Dan — global standards, the FBW 16216/99998 AD rulings, DEX execution rules, escalation authority | 2 / derived |

**Highest-authority non-code material in the knowledge base.** The substance is
attributed; the wording is not a quotation. Cite as "Jeff's ruling, as recorded
in the playbooks", never as "Jeff said:".

### 06_playbooks — the eight synthesised SOP playbooks

Broadest coverage here, and the least verifiable. **Each file opens with a
curator's note** stating what was checked against byte-exact code and what was
not. Read it before relying on the file.

| Doc | Subject | Rank / fidelity |
| --- | --- | --- |
| **P01** | AD questions and discrepancy patterns — 16 archetypes, 4 false-positive guardrails, escalation matrix | 3 / derived |
| **P02** | DEX execution and merge/purge — steps 1–12, UI traps, DPM delivery | 3 / derived |
| **P03** | DP / PMX / CVR audit — the 9-step pre-flight, Gates 1–3 | 3 / derived |
| **P04** | Email, hot list and data solutions — hot list decoder, email hygiene | 3 / derived |
| **P05** | Process, production and terminology — 15-step lifecycle, acronym glossary | 3 / derived |
| **P06** | Phase 1 SQL implementation — 10 pre-segmentation gates, both runbooks | 3 / derived |
| **P07** | SQL schema and environment — servers, drives, objects, scanline functions | 3 / derived |
| **P08** | Client FBW playbook and quirks — `@ClientID = 251`, Route B, known bugs | 3 / derived |

**Scope tags matter here.** `P01`–`P07` are `scope: global`. `P08` is
`scope: client:FBW` — **do not generalise an FBW rule to another client.**
Field meanings vary strictly by client, and that is the most common way to get
a job wrong.

## Where to start

| The question is about | Go to |
| --- | --- |
| The rules of engagement, conflicts, what not to do | **`00_AGENT_GUIDE.md`** |
| Who owns a decision; what an acronym means | `01_foundation/`, then `P05` |
| Auditing a data plan before building | `02_segmentation/`, then `P03`, `P01` |
| Writing or reviewing Phase 1 SQL | `02_segmentation/`, then `P06` |
| Ask grids, caps, rounding, tangibility | `G10` |
| Servers, databases, objects, scanlines | `P07` |
| DEX, merge/purge, checkfile, lettershop | `P02`, `G09` |
| The client FBW | `P08`, then `C01` |
| "Has anyone actually confirmed this?" | `C01`, then `OPEN_QUESTIONS.md` |

## What is deliberately not here

- **Raw scans, transcripts and the notebook's own output.** They are in
  `00_RAW/`, kept as provenance and never indexed alongside this folder.
- **Real stored procedures.** They are in `20_CODE/verified/` for people to
  open in SSMS. Quoting them at a model invites near-miss SQL.
- **Ledgers and build notes about this knowledge base.** They are in
  `90_PROCESS/`.
- **Anything resembling live job data.** No donor rows, ever.
