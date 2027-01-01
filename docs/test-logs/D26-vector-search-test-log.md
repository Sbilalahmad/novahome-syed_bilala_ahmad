# D26 — Vector Search on a NovaHome Manual

- **Date:** 2026-12-21
- **Org:** `agf_data360_training` (`00Dg700000QiDygEAF`)
- **Source:** `data360/unstructured/NovaCool_AC_User_Manual.pdf` (3 pages, fictional)
- **Query:** `data360/vector-search/top3_chunks.sql`
- **Evidence:** `docs/screenshots/d26-vector-search-top3.png` (Query Editor, workspace "D26 Vector Search")

## Setup

The PDF was uploaded through an Agentforce Data Library (`NovaHome_Manuals`, Enterprise type, Intelligent Context off). The library created the Data 360 objects and the search index.

| Setting | Value (defaults) |
|---|---|
| Search index | `ADL_NovaHome_Manual`, Ready |
| Search type | Hybrid (vector + keyword) |
| PDF chunking | Section-aware, 512 tokens maximum, 0 overlap |
| Embedding model | `multilingual-e5-large`, 1,024 dimensions |
| Vector index | HNSW, cosine similarity |
| Chunks created | 3 |

## Results

| Question | Top chunk contains | Top score | 2nd | 3rd |
|---|---|---|---|---|
| My AC is not cooling the room. What should I check? | Wi-Fi, cleaning and troubleshooting, including "The unit does not cool the room" | 0.7962 | 0.7773 | 0.7745 |
| How long is the compressor covered? | Error codes and warranty, including the compressor cover | 0.8361 | 0.7692 | 0.7674 |
| How do I connect the app to Wi-Fi? | Wi-Fi, cleaning and troubleshooting, including the Wi-Fi steps | 0.7873 | 0.7535 | 0.7424 |

The top chunk held the answer for all three questions.

## Notes

- **The index has only 3 chunks,** so a top 3 query always returns the whole manual. Only the order shows how well the search works.
- **Chunks mix topics.** The default settings did not split at the numbered sections, and the error code table is cut between two chunks. Smaller chunks with some overlap are worth testing.
- **Direct reads return 0 rows.** `SELECT COUNT(*)` on the chunk and index objects returned 0 while `vector_search` returned all 3 chunks. The cause is unknown. The query therefore reads the text from the search result and does not join the chunk object.
