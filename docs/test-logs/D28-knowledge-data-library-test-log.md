# D28 — Knowledge-Based Agentforce Data Library

- **Date:** 2026-12-26
- **Org:** `agf_data360_training`
- **Agent:** `NovaHome_FAQ_Agent` (Agent Script), subagent `faq`
- **Articles:** `scripts/apex/d28_knowledge_articles.apex` (5 published NovaHome FAQs, Title + Summary)

## Setup

| Item | Value |
|---|---|
| Lightning Knowledge | Enabled; Summary added to the Knowledge page layout |
| Data Library | `NovaHome_FAQs`, Knowledge source, index fields Title and Summary, no data category or public-article filter |
| Created automatically | Stream `Knowledge_kav_Home`, search index `KA_NovaHome_FAQs` (hybrid), retriever `KA_NovaHome_FAQs`, action `Knowledge_NovaHome_FAQs` |
| Chunks | 10 (two per article, each with the full Title and Summary) |
| Agent action | `SearchFAQs`, target `retriever://KA_NovaHome_FAQs_1Cx_Dyg7e731c73`, input `searchText` |

## Fixes needed on the way

1. **Summary was not on the page layout,** so the first articles had no answer text. They were deleted and recreated by script.
2. **The first index run failed** (5 records skipped). A rebuild produced 10 chunks.
3. **Builder wrote the retriever Id as the action target** and left out the required `searchText` input. Both were fixed in the script.
4. **The retriever returned no results to the agent** (`"searchResults":[]`), although the same hybrid search returned the right article for an admin. The agent user had Read on Knowledge but not **Allow View Knowledge**. Adding that permission to `NovaHome_Agent_Access` fixed it.
5. **Router:** policy questions went to the record-lookup subagents. In the Builder preview, "When do my loyalty points expire?" went to Loyalty, which asked for an email. The router now sends policy questions to `faq` even when they say "my", and sends only record lookups to Warranty and Loyalty. The updated script was validated and deployed to draft Version 3.

## Results

**Builder Preview (Live Test, Version 3 after the router fix):** all five questions went Agent Router → `faq` → Search FAQs, the output evaluation was **GROUNDED**, and each answer listed one Knowledge source. Screenshots: `docs/screenshots/d28-q1.png` to `d28-q5.png`.

**Earlier check, live preview from the CLI (`sf agent preview --authoring-bundle NovaHome_FAQ_Agent --use-live-actions`), before the router fix:** Every question was routed to `faq`, called `SearchFAQs` and cited one article.

| # | Question | Answer (key facts) | Cited article | Grounded |
|---|---|---|---|---|
| 1 | How long is the compressor covered? | Compressors covered for 5 years; standard warranty 12 months | How long is the NovaHome warranty? | Yes |
| 2 | Can I return an opened product? | Within 14 days, 10% restocking fee, refund in 5–7 business days | How do I return a NovaHome product? | Yes |
| 3 | When do my loyalty points expire? | 18 months after you earn them; Gold members earn double | How do NovaHome loyalty points work? | Yes |
| 4 | Is delivery free? | Free over $300, 3–5 days; express $25, 1–2 days | How long does NovaHome delivery take? | Yes |
| 5 | How much is a repair visit? | $40, free under warranty, book 48 hours ahead | Does NovaHome offer installation and repair visits? | Yes |

Before the permission fix, question 1 returned: "The NovaHome FAQs don't specify how long the compressor is covered."

## Notes

- Each article produces two identical chunks (from the URL and Article Number fields with Title and Summary prepended), so the top two search results are usually the same article.
- Version 3 is saved but not committed, published or activated. The changes run only in the Builder preview until then.
