# Corpus processing ledger

**91 files total**

| status | count | meaning |
| --- | --- | --- |
| `done` | 28 | Gold document written |
| `pending` | 26 | in scope, not yet processed |
| `archive` | 17 | audit trail only, excluded from the index |
| `superseded` | 13 | replaced by a better copy of the same content |
| `delete` | 4 | proven redundant — owner to remove |
| `resource` | 2 | unusable source — owner must re-supply |
| `ignore` | 1 | out of scope |

**Processing progress: 28 / 54 (51%)**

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

## notebook_output (8) — 0 done, 8 pending

| file | status | gold output | note |
| --- | --- | --- | --- |
| Blakely AD Questions & Discrepancy Patterns.md | `pending` | — | LLM-written, but may hold team confirmations found nowhere else |
| Blakely DEX Execution & MergePurge Playbook.md | `pending` | — | LLM-written, but may hold team confirmations found nowhere else |
| Blakely DP, PMX & CVR Audit Playbook.md | `pending` | — | LLM-written, but may hold team confirmations found nowhere else |
| Blakely Email, Hot List & Data Solutions Ops.md | `pending` | — | LLM-written, but may hold team confirmations found nowhere else |
| Blakely Process, Production & Terminology.md | `pending` | — | LLM-written, but may hold team confirmations found nowhere else |
| Blakely SQL Implementation & Execution Playbook.md | `pending` | — | LLM-written, but may hold team confirmations found nowhere else |
| Blakely SQL Schema & Environment.md | `pending` | — | LLM-written, but may hold team confirmations found nowhere else |
| Client FBW Playbook & Quirks.md | `pending` | — | LLM-written, but may hold team confirmations found nowhere else |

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

## sql_native_proc (13) — 13 done, 0 pending

| file | status | gold output | note |
| --- | --- | --- | --- |
| Dbo.ProcessSamples_storedproc | `done` | `corpus/procedures/dbo.ProcessSamples.sql` | re-supplied as a .sql upload; line breaks intact, 0 damage findings |
| Dbo.Splitfield_storedproc | `done` | `corpus/procedures/dbo.SplitField.sql` | re-pasted as a Doc; verified, 0 damage findings |
| Dbo.selectSamples_storedproc | `done` | `corpus/procedures/dbo.SelectSamples.sql` | re-pasted as a Doc; verified, 0 damage findings |
| FBW.CapValue_scalarfucntion | `done` | `corpus/gold/02_segmentation/G10_the_ask_engine.md` | re-pasted as a Doc; verified, 0 damage findings |
| FBW.CreateExportTable_storedproc | `done` | `corpus/procedures/FBW.CreateExportTable.sql` | re-pasted as a Doc; verified, 0 damage findings |
| FBW.DataHygiene_storedproc | `done` | `corpus/procedures/FBW.DataHygiene.sql` | re-supplied as a .sql upload; line breaks intact, 0 damage findings |
| FBW_CreateGrids_storedproc | `done` | `corpus/gold/02_segmentation/G10_the_ask_engine.md` | re-supplied as a .sql upload; line breaks intact, 0 damage findings |
| FBW_GridCalc_storedproc | `done` | `corpus/gold/02_segmentation/G10_the_ask_engine.md` | re-pasted as a Doc; verified, 0 damage findings |
| dbo.Splitpackage_storedproc | `done` | `corpus/procedures/dbo.SplitPackage.sql` | re-pasted as a Doc; verified, 0 damage findings |
| dbo.uspGrossCounts_storedproc | `done` | `corpus/procedures/dbo.uspGrossCounts.sql` | re-pasted as a Doc; verified, 0 damage findings |
| dbo.uspfinalPMXCounts_storedproc | `done` | `corpus/procedures/dbo.uspFinalPMXCounts.sql` | re-pasted as a Doc; verified, 0 damage findings |
| dbo_createpackagecounts_storedproc | `done` | `corpus/procedures/dbo.CreatePackageCounts.sql` | re-pasted as a Doc; verified, 0 damage findings |
| do.finalcounts_storedproc | `done` | `corpus/procedures/dbo.FinalCounts.sql` | re-pasted as a Doc; verified, 0 damage findings |

## sql_scan (14)

| file | status | gold output | note |
| --- | --- | --- | --- |
| FBW-CreateExportTable_storedproc.pdf | `delete` | — | duplicate of FBW_CreateExportTable (same proc, 1 day apart) |
| FBW-DataHygiene_storedproc.pdf | `superseded` | — | replaced by the re-pasted Google Doc |
| FBW_CapValue_Scalarfunction.pdf | `superseded` | — | replaced by the re-pasted Google Doc |
| FBW_CreateExportTable_storedproc.pdf | `superseded` | — | replaced by the re-pasted Google Doc |
| FBW_CreateGrids_storedproc.pdf | `superseded` | — | replaced by the re-pasted Google Doc |
| FBW_GridCalc_scalarfunction.pdf | `superseded` | — | replaced by the re-pasted Google Doc |
| FBW_SplitField_storedproc.pdf | `superseded` | — | replaced by the re-pasted Google Doc |
| FBW_SplitPackage_storedproc.pdf | `superseded` | — | replaced by the re-pasted Google Doc |
| dbo_SelectSamples_storedpric.pdf | `superseded` | — | replaced by the re-pasted Google Doc |
| dbo_createpackagecounts_storedproc.pdf | `superseded` | — | replaced by the re-pasted Google Doc |
| dbo_finalcounts_storedproc.pdf | `superseded` | — | replaced by the re-pasted Google Doc |
| dbo_processSamples_storedproc.pdf | `superseded` | — | replaced by the re-pasted Google Doc |
| dbo_uspFinalPMXCounts_storedproc.pdf | `superseded` | — | replaced by the re-pasted Google Doc |
| dbo_uspGrossCounts_storedproc.pdf | `superseded` | — | replaced by the re-pasted Google Doc |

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
