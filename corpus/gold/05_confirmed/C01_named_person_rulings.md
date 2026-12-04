---
doc_id: "BLAKELY-CONFIRMED-001"
title: "Confirmed Rulings from Named People"
tier: "confirmed"
authority_rank: 2
source_fidelity: "derived"
attribution: "Jeff Eland, Anton, Dan (Data Team Manager)"
derived_from: "00_RAW/notebook_output/NB1–NB8 — chat confirmations recorded in no other source"
updated: "2026-12-04"
---

# Confirmed Rulings from Named People

## What this document is, and how far to trust it

Every ruling below was given by a named person — **Jeff Eland**, **Anton**, or **Dan** (Data Team
Manager) — in a chat or a training session, and recorded in the eight synthesised playbooks. None
of it appears in any official Blakely document in this knowledge base. That is precisely why it is
here: lose this file and this knowledge is gone.

**An honest limitation you must carry into any use of this file.** The *substance* of each ruling
is attributed. The *wording* is not. These are not quotations. They were paraphrased by a language
model from chat transcripts, and the paraphrase has not been read back to the person who said it.

So: cite these as "Jeff's ruling, as recorded in the playbooks" — never as "Jeff said:". If a
decision of consequence turns on the exact wording of one of these, confirm it with the person
before acting. Each entry carries a confidence note where there is reason for extra caution.

`authority_rank: 2` reflects that a named decision-maker stands behind the content. It does **not**
mean the text is verbatim.

---

## 1. Jeff Eland — global standards

### 1.1 Never substitute a cumulative total for a single largest gift
**This is a retraction and it supersedes earlier training chat.** Do **not** substitute
`[All Time Giving - $$]` (a cumulative lifetime total) for a single **Largest Lifetime Gift**
amount, or the reverse. They are different quantities and swapping them silently changes who
qualifies for a segment.

When the required column is missing from the extract:
1. Omit that filter on the affected segments — do not approximate it.
2. Add an inline `-- Spoke to CR / Missing Field:` comment at the point of omission.
3. Log it on the QC Checklist and in the AD notes.
4. Batch it to Anita for the next version of the Extraction Specs.

> **Confidence: high.** Recorded consistently in two independent playbooks (`P06 §4.3`, `P08 §6.3`)
> and flagged in both as superseding an earlier answer. The fact that it is a *correction* of
> earlier guidance is itself evidence it was deliberate.

### 1.2 The three-case suppression-file upload rule
What to do with a suppression file at the DEX hand-off depends on what is in it:

| Case | What you have | What to do |
|---|---|---|
| 1 | Applied in Segmentation, **IDs only**, no address fields | **Do not** upload to DEX. Already removed in RELIC, and `bMatch` cannot fuzzy-match without addresses |
| 2 | Applied in Segmentation, **name and address present** | **Do** upload (`K01` → `Input.SuppressionRecords`) so `bMatch` catches the same person under a different CRM ID |
| 3 | **Not** applied in Segmentation (e.g. a Last-Minute Kill File) | **Do** upload whenever provided. ID-only kills run in Mid-Point/Final SQL; name-and-address kills also run in dual merge/purge |

> **Confidence: high.** The reasoning is internally coherent and mechanically correct — case 1 turns
> on `bMatch` genuinely needing an address, which is independently documented.

### 1.3 The self-learner governance rule
Never dismiss a discrepancy between the `Custom Fields` tab, `Data Ex - Camp. Specific Notes`,
`Segments` and the `Grid` tab as "leftover noise". Any mismatch between documentation and template
SQL can put a wrong number on a printed mail piece, and **must** be flagged to the AD before
building.

### 1.4 The online-only standard
A segment meant to isolate online-only donors must require that the online gift count *equals* the
total lifetime gift count, not merely that it is above zero — otherwise untagged channels leak in:

```sql
ISNULL([Online_Gifts], 0) > 0
AND ISNULL([Online_Gifts], 0) = ISNULL([All_Time_Gifts], 0)
```

> **Caution on the FBW column names.** `P08 §2` records that FBW's Raiser's Edge extract spells
> these `[On-line Gifts]` (a **count**) and `[On-line Gifts_1]` (**dollars**) — and that confusing
> the two is a known trap. The identifiers in the snippet above are generic placeholders, not FBW
> column names. Resolve the real spelling against the job's own extract before using it.

### 1.5 The space-normalisation rule for postal codes
When comparing postal codes, strip spaces on **both** sides so `'N0B1M0'` matches `'N0B 1M0'`:
`REPLACE(UPPER(TRIM(...)), ' ', '')`. Applies whenever a Data Plan lookup tab mixes 3-character
FSAs with 6-character rural postal codes — which it does on the FBW Wilmot & Woolwich tab.

### 1.6 Phone left-packing (KT 16 standard)
After separating emails out of the phone columns, left-pack the remaining numbers into
`Preferred_Phone1`–`3` so `Phone1` is not left `NULL` while `Phone2` or `Phone3` holds a number.

> **Confidence: medium — and it is load-bearing on something unverified.** Whether this is
> *required* depends on whether `dbo.vwQCCheckPhoneEmail` flags that condition, and that view's
> definition is in no file here. `P04 §5` flags the same gap. Treat left-packing as good practice,
> not as a known QC requirement.

---

## 2. Jeff Eland — AD rulings for FBW dockets 16216 and 99998

**Scope warning: these are decisions about two specific dockets for one client.** They are the
best worked example in the knowledge base of how an AD resolves a real waterfall, and they are
useful as a model of reasoning. They are **not** global rules. Do not carry any of them to another
client or another docket.

| # | Priorities | Ruling |
|---|---|---|
| 1 | `PY22`–`PY30` | The Largest Lifetime Gift retraction (§1.1). Omit the dollar floor on affected lapsed segments |
| 2 | `PY1`, `PY6`, `PY7`–`9`, `PY31`–`34` | Pre-excluded by FBW, or the lists were never supplied. 0 rows. Keep an active `WHEN 1 = 0` clause with a `-- Spoke to CR` comment so the priority position is preserved |
| 3 | `PY2`, `PY3` | No `'MGD'` code exists in the file. For `PY2` use `$10,000+` cumulative giving across `2023–2026`; for `PY3` match `CnBio_Constit_Code = 'Major Gift Prospect'` — **the full string, not `'MGP'`** |
| 4 | `PY4`, `PY5` | Match against the 723-row Active Monthly Match File. Last recurring gift `>= $84` **or** 2025/2026 giving `>= $1,000` → `PY4`; everyone else → `PY5` |
| 5 | `PY14` | Skip the `Fund_ID` check (not in the file). Match on one lifetime gift between `2025-01-01` and `@RunDate`, `CnBio_Key_Indicator = 'I'`, and the space-normalised Wilmot & Woolwich FSA list |
| 6 | `PY26` | Covid-only: last gift in `2020` **and both** first and last gift are `'COVID Response'` or `'COVID-DM'` |
| 7 | PackageCode spacing | A single space before the split suffix: `WWW C`, `WWW T`, `HVD-A I`, `HVD-A J`, `MID-B K` |
| 8 | Cut strategy, if over budget | Drop `PY30` (Lapsed 6 Singles) first, then `PY28` (Lapsed 5), then `PY25` (Lapsed 4) — lowest gift first within each |

> **Note on the count.** `P08 §6.3` lists eight rulings in its body; its own coverage table at the
> foot of the file says "Jeff's 7 AD rulings". The body is the substantive record and is reproduced
> above. The discrepancy is a bookkeeping slip in the generated file, not a missing ruling — but it
> is a fair illustration of why that file's self-certified "0 dropped technical rules" line should
> carry no weight.

---

## 3. Anton — DEX execution rules

### 3.1 Cascading missed-dupes — cascade down only, never up
Each check **overwrites** `Phase3_MergePurge.MissedDupes`, so finish reviewing and applying pass 1
before running pass 2.

| Job's merge/purge level | Passes to run, in order |
|---|---|
| `Household` | `Household` → `Individual + Spousal` → `Individual` |
| `Individual + Spousal` | `Individual + Spousal` → `Individual` (**skip** `Household`) |
| `Individual` | `Individual` only |

Delete false positives out of `MissedDupes` **before** calling `uspApplyMissedDupes`.

> **Open point, flagged in `P02 §10`:** whether `uspSpousalDupeCheck` already includes plain
> individual duplicates is unconfirmed, because the procedure's text is not in this knowledge base.
> Until it is, always cascade spousal → individual.

### 3.2 Client name-building modes
- **`As provided`** (most clients): leave `Primary_Salutation` in whatever valid format it arrives,
  even mixed across records, as long as it reads cleanly when printed.
- **`Build from components`** (e.g. UNHCR): a pre-built script constructs the first name only, with
  no initials.

### 3.3 Data Editor rules (Step 6, manual clean)
- Finish name cleanup **in one sitting**. Closing DEX mid-cleanup returns you to the start of the tab.
- **Never click `Ignore All`.**
- `VariableContent6` and `VariableContent7` are temporary helper fields. Never edit them and never
  compare against them as a rule; they are blanked in the Final Script.
  *(Blanking confirmed in byte-exact source at Final Script lines 503–510.)*
- `Does Not Match Cleaned Name` accounts for roughly **73%** of all flags. If the print fields are
  clean and valid per the DEX Instructions: `Ignore` → `Save`.
- To fix a record later, use the **DEX Menu-Editor** by `SeqNumber`, not a raw SSMS `UPDATE` — the
  Menu-Editor syncs across `P1W`–`P4W` and stamps `Corrected (Menu-Editor)`.

### 3.4 Training-docket iAddress bypass
To skip live `iAddress` on a practice docket: copy any real Address Correction validation report
into `Execution\Reports\Address Correction - NCOA`, rename it to match the DEX project name exactly,
and reopen DEX to unlock **Finish**. Or ask Anton to push the project to merge/purge.

> **Use only on `9xxxx` practice dockets.** On a live job this bypasses the ≥95% Canada Post
> validity hard stop, which is a postage-rate and deliverability control, not a formality.

---

## 4. Dan — ownership

**Dumps and Counts review is owned by the Primary Segmentation Programmer.** Standard turnaround
is 2 days from Data to Lettershop.

> A formal line-by-line Dumps & Counts checklist does **not** exist in this knowledge base.
> Ownership is settled; the procedure is not. Logged in `OPEN_QUESTIONS.md`.

---

## 5. Collective — escalation and authority

### 5.1 Neither the AM nor Anita wins automatically
The **AM** owns the PMX. The **Data Plan Creator (Anita)** owns the Data Plan. When the two
disagree, **neither document overrides the other**. Raise it in the job's Teams channel tagging the
AM, the AD and Anita, CC the Data Team Manager (Dan), and **wait for written sign-off**.

This is the rule an agent is most likely to break, because picking the more authoritative-looking
document feels like diligence. It is not. There is no more authoritative document.

### 5.2 Onboarding: batch questions through a senior first
In your early days, review your batched questions with **Dan, Anton or Jeff** before sending them
to the wider team.

### 5.3 Who to route what to
| Topic | Owner |
|---|---|
| Campaign strategy, budget vs. gross counts, cuts, copy-vs-proof discrepancies | **AD** |
| Segment criteria, `DoE` cutoffs, grid multipliers, FSA rules, mover logic, DP typos | **Anita** |
| PMX, creative revisions, client seeds, sample quantity, schedule impacts | **AM** |
| Print specs, lettershop, EPS coupon backs, VDP, camera matching, Canada Post promo codes | **Print Production** |
| Technical, SQL, DEX behaviour | **Dan, Anton or Jeff** |

---

## 6. Keeping this document honest

This file should grow as a real job surfaces new answers. When adding one, record **who** said it,
**when**, **in what channel**, and **what question it answered**. An unattributed entry does not
belong here — it belongs in `OPEN_QUESTIONS.md`.

If a ruling here is ever contradicted by live code, the code wins on *what the system does*; the
ruling may still stand on *what we should do about it*. Note both rather than deleting either —
a ruling that is wrong about the code is often still right about the intent, and the gap between
them is usually the bug.
