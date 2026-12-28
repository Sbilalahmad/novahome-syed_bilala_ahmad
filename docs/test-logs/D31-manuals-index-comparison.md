# D31 – Manuals: chunk size comparison (512 vs 256 tokens)

Date: 27–28 Dec 2026 · Org: `agf_data360_training` · Library: `NovaHome Product Manuals` (5 PDFs)

## Indexes

All three are hybrid indexes on `ADL_NovaHome_Produc__dlm`, use section-aware chunking with overlap 0, and embed with `e5_large_v2` (1024 dimensions). All three are Ready.

| Index | Built by | Max tokens | Chunks | Picture text extracted |
|---|---|---|---|---|
| `ADL_NovaHome_Produc` | Data Library | 512 | 12 | Yes |
| `Manuals_Hybrid_256` | Search Index wizard | 256 | 20 | No |
| `Manuals_Enriched` | Search Index wizard, enrichment on (`AUGMENTED`) | 512 | 30 (20 text + 10 generated) | No |

Screenshot: `docs/screenshots/d31-indexes-ready.png`.

## Method

Each question was run on each index with `hybrid_search(..., 3)` in the Data 360 Query API. A hit means the chunk contains the expected text (case and spacing ignored). hit@1 = the first chunk; hit@3 = any of the top 3. Questions are worded differently from the manuals. Facts and where they sit: `data360/unstructured/d31_manual_facts.md`.

## Results

| # | Manual | Question | Expected text | Where | 512 hit@1 | 512 hit@3 | 256 hit@1 | 256 hit@3 | Enriched rank | Note |
|---|---|---|---|---|---|---|---|---|---|---|
| 1 | NovaCool AC | How often should I clean the air filter on my AC? | every two weeks | Text | ✔ | ✔ | ✔ | ✔ | 2 | Enriched: a generated-questions chunk ranks first; the answer is second |
| 2 | NovaCool AC | What does error E4 mean on my air conditioner? | low refrigerant pressure | Table | ✔ | ✔ | ✔ | ✔ | 1 |  |
| 3 | NovaCool AC | Can I connect the AC to my 5 GHz Wi-Fi? | 2.4 ghz | Text | ✔ | ✔ | ✔ | ✔ | 1 |  |
| 4 | NovaFrost Fridge | My fridge shows RF-21, what should I do? | alarm for 3 seconds | Table | ✔ | ✔ | ✔ | ✔ | 1 |  |
| 5 | NovaFrost Fridge | How often do I change the fridge water filter? | every 6 months | Text | ✖ | ✔ | ✖ | ✔ | 3 | 512 and Enriched: the start of the fridge manual ranks first; the water filter section is third (256: second) |
| 6 | NovaFrost Fridge | How many years is the fridge compressor covered? | sealed cooling system | Text | ✔ | ✔ | ✔ | ✔ | 1 |  |
| 7 | NovaWash Washer | How do I turn on the child lock on the washer? | temp and spin | Image | ✖ | ✔ | ✖ | ✖ | – | Image-only fact. 512: the Quick Care Card chunk is second. 256 and Enriched never extracted the picture text |
| 8 | NovaWash Washer | How do I clean the washer drum? | program 12 | Image | ✖ | ✔ | ✖ | ✖ | – | Image-only fact. 512: the Quick Care Card chunk is second. 256 and Enriched never extracted the picture text |
| 9 | NovaWash Washer | My washer shows WE-03, what does it mean? | does not drain | Text | ✖ | ✔ | ✔ | ✔ | 2 | 512: the start of the washer manual ranks first |
| 10 | NovaBake Oven | How hot does the oven get during self-cleaning and how long does it take? | 480 | Text | ✔ | ✔ | ✖ | ✔ | 2 | 256: the self-cleaning section is split; the second half ranks first, and the 480 °C half is third |
| 11 | NovaBake Oven | What bulb does the oven light use? | g9 | Text | ✔ | ✔ | ✔ | ✔ | 2 | Enriched: a generated-questions chunk ranks first |
| 12 | NovaBake Oven | How can I extend the warranty on my oven? | 60 days | Text | ✔ | ✔ | ✔ | ✔ | 1 |  |
| 13 | NovaClean Vacuum | How long does the vacuum run in Eco mode? | 45 minutes | Text | ✔ | ✔ | ✔ | ✔ | 2 | Enriched: a generated-questions chunk ranks first |
| 14 | NovaClean Vacuum | The red light on my vacuum blinks three times. What is wrong? | blinks 3 times | Text | ✔ | ✔ | ✔ | ✔ | 1 |  |
| 15 | NovaClean Vacuum | When should I replace the vacuum HEPA filter? | every 9 months | Text | ✔ | ✔ | ✔ | ✔ | 2 | Enriched: a generated-questions chunk ranks first |
| | **Total** | | | | **11/15** | **15/15** | **11/15** | **13/15** | hit@1 6/15, hit@3 13/15 | |

Without the two picture questions (13 text and table questions): 512 hit@1 11/13, hit@3 13/13; 256 hit@1 11/13, hit@3 13/13.

## Agent check (Step 4)

The library was added to `NovaHome Service Agent v1` as subagent `product_help` (action `SearchManuals`, target `retriever://File_NovaHome_Product_Manuals_1Cx_Dyg45497f1b`). Live preview: RF-21, washer child lock and vacuum Boost run time were all answered correctly from the matching PDF, each through `to_product_help` and `SearchManuals`. The child lock answer came from the picture-only Quick Care Card. Screenshot: `docs/screenshots/d31-agent-manuals.png`.

## Conclusion

_To be written: which setting won, what happened with the table and the picture, and which setting to keep._
