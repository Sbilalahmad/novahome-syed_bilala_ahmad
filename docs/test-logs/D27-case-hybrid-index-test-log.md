# D27 — Hybrid Search Index on Case Description

- **Date:** 2026-12-22
- **Org:** `agf_data360_training`
- **Evidence:** `docs/screenshots/d27-case-index-ready.png` (index Ready), `docs/screenshots/d27-case-chunks.png` (5 chunks in Query Editor)
- **Queries:** `data360/vector-search/d27_case_chunks.sql`, `data360/vector-search/d27_case_hybrid_search.sql`

## Data preparation

18 of the 21 seeded Cases had the Description `D17 seed`, which is not worth searching. `scripts/apex/d27_case_descriptions.apex` replaced it with realistic refrigerator and oven problems, including the error codes RF-07, RF-21 and OV-14. The index was built after the `Case_Home` stream carried the new text into Data 360.

## Index

| Setting | Value |
|---|---|
| Name | `NovaHome Case Description` (`NovaHome_Case_Description`) |
| Setup | Search Indexes > New > Advanced Setup |
| Search type | Hybrid |
| Source DMO | Case (`ssot__Case__dlm`) |
| Chunked field | Description, Passage Extraction (512 tokens maximum, HTML stripped) |
| Embedding model | E5 Large V2 |
| Filtering fields, ranking factors, enrichment | None |
| Processing | Near real time |
| Status | Ready, refreshed 2026-12-22 09:52 UTC |
| Objects created | `NovaHome_Case_Description_chunk__dlm`, `NovaHome_Case_Description_index__dlm` |

## Results

- **Chunks:** 21, one per Case. Every Description is shorter than the 512-token limit, so none was split.
- **Five chunks inspected** (`d27_case_chunks.sql`): each holds the full Description of one Case, with the Case Id in `SourceRecordId__c` and sequence number 1.
- **Hybrid search for `RF-21`:** the only Case with that code ranked first (hybrid score 1, keyword score 1.17). The RF-07 Case came second (0.5647), with a keyword score of 0 and only vector similarity.

## Notes

- **No chunk text in the search result.** For an index on a DMO field, `hybrid_search` returns IDs and scores only (`RecordId__c`, `hybrid_score__c`, `keyword_score__c`, `vector_score__c`). The text comes from the chunk object through a join on `RecordId__c`. The D26 Data Library index returned `Chunk__c` directly.
- **Direct reads work here.** `SELECT` on this chunk object returns all 21 rows. On the D26 Data Library chunk object the same read returned 0.
- **Subject is not indexed.** Only Description was chunked, so a chunk does not carry the Case Subject.
- **Hybrid indexes use about twice the Data 360 credits of vector indexes.**
