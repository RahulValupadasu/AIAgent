# Corpus processing ledger

**70 files total**

| status | count | meaning |
| --- | --- | --- |
| `pending` | 18 | in scope, not yet processed |
| `archive` | 17 | audit trail only, excluded from the index |
| `done` | 15 | Gold document written |
| `resource` | 15 | unusable source — owner must re-supply |
| `delete` | 4 | proven redundant — owner to remove |
| `ignore` | 1 | out of scope |

**Processing progress: 15 / 33 (45%)**

## dex_transcript (3) — 0 done, 1 pending

| file | status | gold output | note |
| --- | --- | --- | --- |
| Blakely Training DEX-0 to 2 | `pending` | — | superset of the other two DEX docs |
| Blakely training DEX -02 | `delete` | — | 100% inside Blakely Training DEX-0 to 2 |
| Copy of Blakely Training DEX - 1 | `delete` | — | 100% inside Blakely Training DEX-0 to 2 |

## empty (1)

| file | status | gold output | note |
| --- | --- | --- | --- |
| Blakely_DP_PMX_CVR_Audit_Playbook.md (v1.2).md | `delete` | — | 0 bytes — failed upload |

## job_data (1)

| file | status | gold output | note |
| --- | --- | --- | --- |
| 99998_FBW_16216_Master_Discrepancy_Log.xlsx | `ignore` | — | owner excluding; possible PII |

## kt_individual (17)

| file | status | gold output | note |
| --- | --- | --- | --- |
| Blakely KT - 4 | `archive` | — | 100% inside the master; audit trail |
| Blakely KT -5 | `archive` | — | 100% inside the master; audit trail |
| Blakely KT 1.1 | `archive` | — | 100% inside the master; audit trail |
| Blakely KT 10 | `archive` | — | 100% inside the master; audit trail |
| Blakely KT 11 | `archive` | — | 100% inside the master; audit trail |
| Blakely KT 13 | `archive` | — | 100% inside the master; audit trail |
| Blakely KT 14 | `archive` | — | 100% inside the master; audit trail |
| Blakely KT 15 | `archive` | — | 100% inside the master; audit trail |
| Blakely KT 2 | `archive` | — | 100% inside the master; audit trail |
| Blakely KT 7 | `archive` | — | 100% inside the master; audit trail |
| Blakely KT 8 | `archive` | — | 100% inside the master; audit trail |
| Blakely KT 9 | `archive` | — | 100% inside the master; audit trail |
| Blakely KT :12 | `archive` | — | 100% inside the master; audit trail |
| Blakely KT-6 | `archive` | — | 100% inside the master; audit trail |
| Blakley KT -1 | `archive` | — | 100% inside the master; audit trail |
| Blakley KT 16 | `archive` | — | 100% inside the master; audit trail |
| Blakley KT 17 | `archive` | — | 100% inside the master; audit trail |

## kt_master (1) — 0 done, 1 pending

| file | status | gold output | note |
| --- | --- | --- | --- |
| Blakely_KT_Master_1-17_Transcripts | `pending` | — | verified 100% superset of individuals |

## meeting_transcript (2) — 0 done, 2 pending

| file | status | gold output | note |
| --- | --- | --- | --- |
| Product meeting transcript 2. | `pending` | — | native text, low authority |
| Production meeting transcript. | `pending` | — | native text, low authority |

## other (2) — 0 done, 2 pending

| file | status | gold output | note |
| --- | --- | --- | --- |
| Anton clarify the question name building. | `pending` | — |  |
| Blakely_DP_PMX_CVR_Audit_Playbook.md v1.2 | `pending` | — |  |

## reference_scan (12) — 0 done, 12 pending

| file | status | gold output | note |
| --- | --- | --- | --- |
| 16216 FBW Holiday donor DM PMX.pdf | `pending` | — | scanned reference material |
| 16216 FWB Holiday donor DM Data plan.pdf | `pending` | — | scanned reference material |
| AD question - 99998 job -RV test.pdf | `pending` | — | scanned reference material |
| DEX Instructions template.pdf | `pending` | — | scanned reference material |
| DEX Process Map (6(Name building) to 12(Final files and delivery)).pdf | `pending` | — | scanned reference material |
| DEX Process map_(1(Segmentation handoff ) to 5(Name Cleanup).pdf | `pending` | — | scanned reference material |
| Practice Job Brief - FBW 16216 Training.pdf | `pending` | — | scanned reference material |
| Template-DB and Data plan Prep.pdf | `pending` | — | scanned reference material |
| Template_Segmentation.pdf | `pending` | — | scanned reference material |
| incoming files columns list.pdf | `pending` | — | scanned reference material |
| incoming files, additional etc info.pdf | `pending` | — | scanned reference material |
| previous job 16212 thankings giving donor sample.pdf | `pending` | — | scanned reference material |

## sql_native (7) — 7 done, 0 pending

| file | status | gold output | note |
| --- | --- | --- | --- |
| DEX Data Quality QC script  | `done` | `corpus/gold/03_dex/G09_native_sql_index.md` | native text — exact characters |
| Name building-FBW (postcard) script | `done` | `corpus/gold/03_dex/G09_native_sql_index.md` | native text — exact characters |
| Name building-FBW(As provided) script | `done` | `corpus/gold/03_dex/G09_native_sql_index.md` | native text — exact characters |
| Segmentation_QC_Script | `done` | `corpus/gold/03_dex/G09_native_sql_index.md` | native text — exact characters |
| Template -Final script  | `done` | `corpus/gold/03_dex/G09_native_sql_index.md` | native text — exact characters |
| Template-Mid-Point-Script | `done` | `corpus/gold/03_dex/G09_native_sql_index.md` | native text — exact characters |
| Template-segmentation-QC-Script | `done` | `corpus/gold/03_dex/G09_native_sql_index.md` | native text — exact characters |

## sql_scan (14)

| file | status | gold output | note |
| --- | --- | --- | --- |
| FBW-CreateExportTable_storedproc.pdf | `delete` | — | duplicate of FBW_CreateExportTable (same proc, 1 day apart) |
| FBW-DataHygiene_storedproc.pdf | `resource` | — | SSMS screenshot: order scrambled, lines clipped, operators lost |
| FBW_CapValue_Scalarfunction.pdf | `resource` | — | SSMS screenshot: order scrambled, lines clipped, operators lost |
| FBW_CreateExportTable_storedproc.pdf | `resource` | — | SSMS screenshot: order scrambled, lines clipped, operators lost |
| FBW_CreateGrids_storedproc.pdf | `resource` | — | SSMS screenshot: order scrambled, lines clipped, operators lost |
| FBW_GridCalc_scalarfunction.pdf | `resource` | — | SSMS screenshot: order scrambled, lines clipped, operators lost |
| FBW_SplitField_storedproc.pdf | `resource` | — | SSMS screenshot: order scrambled, lines clipped, operators lost |
| FBW_SplitPackage_storedproc.pdf | `resource` | — | SSMS screenshot: order scrambled, lines clipped, operators lost |
| dbo_SelectSamples_storedpric.pdf | `resource` | — | SSMS screenshot: order scrambled, lines clipped, operators lost |
| dbo_createpackagecounts_storedproc.pdf | `resource` | — | SSMS screenshot: order scrambled, lines clipped, operators lost |
| dbo_finalcounts_storedproc.pdf | `resource` | — | SSMS screenshot: order scrambled, lines clipped, operators lost |
| dbo_processSamples_storedproc.pdf | `resource` | — | SSMS screenshot: order scrambled, lines clipped, operators lost |
| dbo_uspFinalPMXCounts_storedproc.pdf | `resource` | — | SSMS screenshot: order scrambled, lines clipped, operators lost |
| dbo_uspGrossCounts_storedproc.pdf | `resource` | — | SSMS screenshot: order scrambled, lines clipped, operators lost |

## training_deck (5) — 4 done, 0 pending

| file | status | gold output | note |
| --- | --- | --- | --- |
| 02-direct response 101 | `resource` | — | 29MB, zero extractable text - re-source or re-export with OCR |
| 05- The data team and how a job runs.pdf | `done` | `corpus/gold/01_foundation/G01_data_team_and_job_lifecycle.md` | PowerPoint slide deck |
| 06- Data Plans and the PMX.pdf | `done` | `corpus/gold/02_segmentation/G02_data_plans_and_pmx.md` | PowerPoint slide deck |
| 07- Module 3 Getting Client Data In.pdf | `done` | `corpus/gold/02_segmentation/G03_getting_client_data_in_deck.md` | PowerPoint slide deck |
| 08-M4 PART 1- SETTING UP THE JOB.pdf | `done` | `corpus/gold/02_segmentation/G08_setting_up_the_job_deck.md` | PowerPoint slide deck |

## training_manual (5) — 4 done, 0 pending

| file | status | gold output | note |
| --- | --- | --- | --- |
| M0- direct mail fundraising.pdf | `resource` | — | 12 pages, 27MB, zero text layer (no OCR at all) - re-source or re-export with OCR |
| M1- Blakely and the data team.pdf | `done` | `corpus/gold/01_foundation/G05_blakely_and_the_data_team_manual.md` | written reference manual |
| M2 - Data Plans and the PMX.pdf | `done` | `corpus/gold/02_segmentation/G06_data_plans_and_pmx_manual.md` | written reference manual |
| M3-Extraction.pdf | `done` | `corpus/gold/02_segmentation/G04_extraction_reference_manual.md` | written reference manual |
| M4- Segmentation to IPR.pdf | `done` | `corpus/gold/02_segmentation/G07_segmentation_to_ipr_runbook.md` | written reference manual |
