---
doc_id: G10
title: "The ask engine: CreateGrids, GridCalc, CapValue"
scope: FBW
phase: segmentation
artifact_type: code_reference
authority_rank: 1
source_fidelity: native_text
source_lineage:
  - "FBW.CreateGrids.sql (191 lines, exact)"
  - "FBW.GridCalc.sql (exact)"
  - "FBW.CapValue.sql (exact)"
  - "database [99998F - FBW Training - RV], scripted 2026-12-04"
see_also: ["G07 (runbook step 10)", "G09 (native SQL index)"]
identifier_warning: false
last_verified: 2026-12-04
---

# The ask engine

**`authority_rank: 1`. This is the code, exactly.** Everything below is read
from the procedure bodies, not from a scan or a description of them. Where it
contradicts a training document, this wins.

Three objects do all the ask arithmetic:

| Object | Role |
| --- | --- |
| `FBW.CreateGrids` | One `UPDATE Export` per DonationMatrix value. Sets `Ask1-3`, then tangibility, then monthly asks |
| `FBW.GridCalc` | Last gift × multiplier, rounded to a multiple of a factor |
| `FBW.CapValue` | Applies a ceiling — **or blanks the value, see below** |

## `CapValue` does not cap. Read this before anything else.

```sql
ALTER FUNCTION [FBW].[CapValue](@curGridValue money, @curCapValue money)
RETURNS money AS BEGIN
  IF (@curCapValue = 0)                      -- no ceiling requested
    SET @result = @curGridValue
  ELSE
    IF @curGridValue >= @curCapValue
      SET @result = NULL                     -- <-- NOT @curCapValue
    ELSE
      SET @result = @curGridValue
  RETURN @result
END
```

**Two behaviours that are easy to get wrong:**

1. **`@curCapValue = 0` means no ceiling at all.** The value passes through
   untouched.
2. **When a real ceiling is given and the value reaches it, the result is
   `NULL` — the ask is blanked, not reduced to the ceiling.**

**Every `GridCalc` call in `FBW.CreateGrids` passes `0`.** So no capping
happens inside the grid calculation; FBW caps separately at the end of the
procedure. That is a deliberate choice and it is why behaviour (2) does not
normally bite — but any new call site that passes a real cap will blank asks
rather than cap them.

## `GridCalc`

```
Temp = base × multiplier ÷ factor
  if Temp is a whole number → CapValue(base × multiplier, cap)
  if direction = 'UP'       → CapValue((int(Temp) + 1) × factor, cap)
  if direction = 'DOWN'     → CapValue(int(Temp) × factor, cap)
  if direction = 'NEAREST'  → CapValue(Round(Temp, 0) × factor, cap)
and if base < minBaseValue  → CapValue(minAsk, cap)
```

FBW always calls it with `factor = 5` and `'UP'`, so **asks land on multiples
of $5** — except when `base × multiplier` is already divisible by 5, in which
case the exact product is used.

## The matrices

Floor `$35`: below it, the minimums are used. Minimums **25 / 50 / 75**,
maximums **1000 / 1250 / 1500**. `Ask4` is cleared and never set — which
confirms why the QC view's Ask4 column shows every record (G07, step 15).

| DonationMatrix | Ask1 / Ask2 / Ask3 multiplier |
| --- | --- |
| `Minimum Ask` | flat 25 / 50 / 75 |
| `High Value Default` | flat 250 / 375 / 500 |
| `Upgrade`, `Control Upgrade` | ×1.25 / ×1.5 / ×1.75 |
| `No Upgrade`, `Control No Upgrade` | ×1 / ×1.25 / ×1.5 |
| `High Value Prospect Stretch Ask` | ×1.5 / ×1.75 / ×2 |
| `Test Upgrade` | ×1.5 / ×1.75 / ×2 |
| `Test No Upgrade` | ×1 / ×1.5 / ×1.75, and its own cap **1000 / 1500 / 1750** |
| `LV Default Grid` | flat 60 / 75 / 100 |
| `Static Ask ($25/$50/$75)` | flat 25 / 50 / 75 |

**Monthly** (joined to `tblSegments.MonthlyMatrix`, not `DonationMatrix`):

| MonthlyMatrix like | MonthlyAsk1 / 2 / 3 |
| --- | --- |
| `%Regular Donor Static%` | 30.41 / 45.63 / 91.25 |
| `%High Value Static%` | 45.63 / 91.25 / 182.50 |

**Tangibility:** `Custom9-11 = Format(Ask1-3 × 2, '#,###')` — **$1 = 2 meals**,
for every record where `Ask1` is not null.

> This settles open question 1 for `CreateGrids`: **tangibility is written to
> `Custom9-11`**, as the 16216 script does, not to `Custom2-4` as FBW's Client
> Data Specifics says. The monthly asks go to `MonthlyAsk1-3`, not `Custom6-8`.
> **The code and the Client Data Specifics disagree, and the code is what runs.**

## ⚠️ Tangibility is calculated before the cap is applied

**This is a live defect.** The procedure does this, in this order:

```sql
-- line 153: tangibility, from the current Ask values
UPDATE E SET E.Custom9  = Format(([ask1] * 2), '#,###'), ...
FROM Export E WHERE E.Ask1 IS NOT NULL

-- line 183: the cap, AFTER tangibility
UPDATE EXPORT SET
    ASK1 = 1000,
    ASK2 = CASE WHEN DonationMatrix <> 'Test No Upgrade' THEN 1250 ELSE 1500 END,
    ASK3 = CASE WHEN DonationMatrix <> 'Test No Upgrade' THEN 1500 ELSE 1750 END
WHERE ASK1 > 1000
```

`Custom9-11` are **never recalculated** after the cap. So any record whose
`Ask1` exceeded 1000 before line 183 ends up with meal counts derived from the
uncapped asks.

**Which records?** `GridCalc` is uncapped (cap `0`), and the outer `IIf` only
forces the maximum when `LastGiftAmount >= 1000`. So for an **`Upgrade`
record with a last gift between about $801 and $999**, `Ask1` lands above
1000 and is then pulled back by line 183. Worked example, last gift **$900**:

| | Ask1 | Ask2 | Ask3 |
| --- | --- | --- | --- |
| After the Upgrade block | 1125 | 1350 | 1575 |
| `Custom9-11` written from those | **2,250** | **2,700** | **3,150** meals |
| After the cap at line 183 | **1000** | **1250** | **1500** |
| What the meals should say | 2,000 | 2,500 | 3,000 |

**The donor is asked for $1,000 and told it buys 2,250 meals.** It buys 2,000.
The error is up to about 12% and it only affects high-value upgrade donors —
the people most likely to notice.

**Fix:** move the tangibility `UPDATE` to after the cap block, or re-run it
there. **Until then, add a QC check:** `Custom9` should equal
`Format(Ask1 * 2, '#,###')` for every record.

```sql
SELECT Primary_ID, Ask1, Custom9, Format(Ask1 * 2, '#,###') AS expected
FROM Export
WHERE Ask1 IS NOT NULL
  AND Custom9 <> Format(Ask1 * 2, '#,###')
```

## Two more things to know about this procedure

**The `Upgrade` and `No Upgrade` blocks each appear twice.** Lines 72–78 handle
`= 'Upgrade'`, then lines 99–105 handle `in ('Upgrade', 'Control Upgrade')`
with **identical multipliers**. Same for `No Upgrade` at 81–87 and 108–114.
The second pass rewrites the same rows with the same values, so the result is
correct — but:

- **The run log prints "Upgrade:" and "No Upgrade:" twice, with different
  counts.** The first is the plain matrix, the second includes the Control
  variant. Reading the log without knowing this is confusing.
- **It is a maintenance trap.** Change the multiplier in one block and not the
  other and the outcome depends silently on which runs last. The first block
  of each pair is dead code and should be deleted.

**The header says the wrong client.**

```
-- Description: GRID CALCULATIONS FOR [CMHA] Segmentation
ALTER PROCEDURE [FBW].[CreateGrids]
```

An `FBW` procedure described as CMHA's — copy-forward, exactly the class of
error G07 warns about, left in a live object. Harmless to execution, but it
means **the comment cannot be trusted to tell you whose logic you are reading.**

**`Static Ask ($25/$50/$75)` prints no row count** (just `PRINT ('---')`),
so that segment's count never appears in the run log. Check it in the table.

## `FBW.DataHygiene` — the blank-country trap, confirmed

```sql
DELETE FROM Export
WHERE isnull([Preferred_Country], 'Canada') NOT IN ('Canada')
```

**A `NULL` country is treated as Canada and kept. An empty string is not
`NULL`, so it fails the test and the record is deleted.** G07 flagged this from
the training material; here it is in the source. **After loading, check whether
the upload produced `''` or `NULL` in `Preferred_Country`** — the two behave
oppositely, and one silently drops records.

It also deletes `%Estate of%` from both `Primary_Addressee` and
`Primary_Org_Name`. The missing-address and email-in-phone-field blocks are
**commented out** in this version.

## `dbo.ProcessSamples` — the procedure is fine; the caller is the risk

The procedure handles both cases properly: on `@RunSamples = 1` it selects new
samples and saves the IDs to `SelectedSamples`; on `0` it restores them by
joining that table.

**So the hazard in G08 is in the calling script, not here.** A script written as
`IF @RunSamples = 1 EXEC dbo.ProcessSamples` never reaches the restore branch,
and since `CreateExportTable` truncates Export, the sample flags are simply
gone. **Call it as `EXEC dbo.ProcessSamples @RunSamples`** and let the
procedure decide.
