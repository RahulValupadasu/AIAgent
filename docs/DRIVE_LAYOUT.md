# Drive layout and folder IDs

Created 2026-12-04 in **Blakely knowledge base**
(`1K1oD5WpkAcByAUSi9Zk84YfwXMgNRYLK`).

The owner's permissions on the raw files are `canAddChildren: true`,
`canTrash: false`, `canMoveItemWithinDrive: false`. **Nothing already in the
folder can be deleted or moved from here** — the raw layer is immutable by
construction, not by convention. Folders created by this session are
editable, so curated output can be revised in place.

| Path | Drive ID |
| --- | --- |
| `Blakely knowledge base` | `1K1oD5WpkAcByAUSi9Zk84YfwXMgNRYLK` |
| `00_RAW` | `1lAdPDWrbquIiHMAlEOyo5JFFDLHxjGnT` |
| `00_RAW/training` | `1iwyTl0l_u3UwHjrMW2R8uHc5WpTga-TM` |
| `00_RAW/procedures` | `1NoBb1CypVQN6JSKaRIfJzfEnyj6XgQYU` |
| `00_RAW/reference` | `1co_gU1XlW6NIfOcYuQb-NGKGfp7rOajC` |
| `00_RAW/transcripts` | `1_89B58Ho5kXSKk21rByg-QR6o4I2lMrq` |
| `notebook_output` (owner-created, still at root) | `1ZpoJSbQHLa0BbkAZMBzjDJachFkP64Ws` |
| **`10_CURATED`** — the only folder a notebook ingests | `1Ie4W3lzV21Is2Jh4XeXTSYszpHnBF3ev` |
| `10_CURATED/01_foundation` | `1-0p7xHeo7BPBXnJ_NmAxlHEdTsy_rHaO` |
| `10_CURATED/02_segmentation` | `1t10cFtxZ7hm2YmU9O3qUgb6tMX6Yd_5h` |
| `10_CURATED/03_dex` | `19ynKrioMZixuBKZ-4bTflNrwH4GIvG2O` |
| `10_CURATED/04_production` | `1Vx2_nBeQ8yuzYRA4Mg26SMLJupCPHcMS` |
| `10_CURATED/05_confirmed` | `1ytHoWDLtQpVxqf4V_nm2mXu3_Pi2sWhb` |
| `20_CODE` | `1HKmh_cee4ug8Ui6XDahwi6IMo67F_PSp` |
| `20_CODE/verified` | `10i14yoT4876ajz7jxcoXfpMWEJqLKBfb` |
| `20_CODE/quarantine` | `1UgfmIyaIcnWo40tjeGSElKXEb-VTVxz1` |
| `90_PROCESS` | `1RImC4XKsXuSMBZFeAX_di74aXtZFA45D` |

## The one rule

**Point a notebook at `10_CURATED` and nothing else.**

Ingesting the whole folder would feed the same claim in two or three forms —
the scanned manual, the Gemini `.md` that summarised it, and the curated doc
written from both. A retrieval layer reads that agreement as corroboration
when it is one statement echoed. `20_CODE` stays out as well: SQL retrieves
badly in a RAG index and invites a model to quote half a procedure as though
it were runnable.

## The ledger keys on Drive file ID, not path

`corpus/manifest.csv` records `drive_id`. The raw files can be dragged into
`00_RAW/*` in any order, at any time, and nothing breaks.

## Added 2026-12-04 (second pass)

| Path | Drive ID |
|---|---|
| `10_CURATED/06_playbooks` | `1CNSQtwZsx030b7QmHa-tpx1KD9XTGOvN` |
| `10_CURATED/00_AGENT_GUIDE.md` | `1M2yspL3ujkYgBdTBt_6iO8nWP1xViQuD` |
| `10_CURATED/00_INDEX.md` (replaced) | `18vDpkC8pSwAf91UZn9nC8_KH4qEmdESD` |
| `10_CURATED/OPEN_QUESTIONS.md` (moved from `90_PROCESS`) | `1iR7oqOKsvHaDH55eKEbaNMvcQU_StDYV` |
| `10_CURATED/05_confirmed/C01_named_person_rulings.md` | `1GDh7bGJSSTsVZzmjdprs22k6EWg3nQ2U` |
| `10_CURATED/06_playbooks/P01...` | `17zJxS3KVYrJ7_DoY-v7bIazRFt_ZD7rL` |
| `10_CURATED/06_playbooks/P02...` | `1DxJYvL9794HO52iyEAwbkjLgXGbFPIgN` |
| `10_CURATED/06_playbooks/P03...` | `1MHHMXGpUvo_-IoRhEeXnr2cO7wgR3an8` |
| `10_CURATED/06_playbooks/P04...` | `1_e18_lpO79jBp-qDSjFB9MJevAFy1Kt8` |
| `10_CURATED/06_playbooks/P05...` | `10d_F0IN3sPVvXJG_M7ZOVJVXSlqdzOwi` |
| `10_CURATED/06_playbooks/P06...` | `1gyLtLif660fr1qghudtlRaZoDeBw0Dgf` |
| `10_CURATED/06_playbooks/P07...` | `1M4gqvmmoj7hr2ThrXeDMElRtsH_zQnOG` |
| `10_CURATED/06_playbooks/P08...` | `1awF3A6acrFReWnDt08me7ZzhLcLzT8Nw` |

**`OPEN_QUESTIONS.md` moved deliberately.** It was in `90_PROCESS`, which agents are not
pointed at, while `00_AGENT_GUIDE.md` instructs agents to check it before answering. A
document an agent is told to read must sit inside the folder the agent can see. The
`90_PROCESS` copy was trashed rather than duplicated.

**Still to be done by the owner:** move the `notebook_output` folder
(`1ZpoJSbQHLa0BbkAZMBzjDJachFkP64Ws`) from the Drive root to under `00_RAW/`. It is an input
to the curated layer, not a sibling of it, and leaving it at the root invites someone to point
a notebook at it alongside `10_CURATED` -- which would feed the same claim twice.
