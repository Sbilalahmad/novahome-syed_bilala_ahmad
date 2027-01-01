# D29 – Custom retriever in a Flex prompt template

Date: 2026-12-26 · Org: `agf_data360_training`

## Setup (built in the UI by the user)

| Item | Value |
|---|---|
| Retriever | `NovaHome Case Retriever` (Individual, Data Cloud), API name `NovaHome_Case_Retriever_1Cx_Dyg34f97c3b` |
| Source | DMO **Case**, search index **NovaHome Case Description** (hybrid, D27) |
| Results | Top 3, field **Chunk** (`NovaHome_Case_Description_chunk__dlm.Chunk__c`, picked under Related Attributes) |
| Prompt template | Flex `Case_Issue_Lookup`, input `Question` (String), model GPT 5.6 Luna, Version 1 (Draft) |
| Retriever search text | `{{Input.Question}}` |

Template body: `force-app/main/default/genAiPromptTemplates/Case_Issue_Lookup.genAiPromptTemplate-meta.xml`.

## Preview

Question: `My fridge shows RF-21 and is not cooling`

Resolved prompt, "Past cases:" section (3 chunks from the retriever):

| Rank | Chunk | Hybrid score | Vector | Keyword |
|---|---|---|---|---|
| 1 | Refrigerator stopped cooling after a power cut … Display shows error code RF-21. | 1.000 | 0.912 | 2.957 |
| 2 | The fridge shows error code RF-07 and the fan does not spin … | 0.799 | 0.887 | 1.725 |
| 3 | Cooling is weak since the unit was moved to a new kitchen … | 0.662 | 0.851 | 0.934 |

Generated response named RF-21, the power cut and the silent compressor, and suggested a technician visit.
Response time 3.68 s, 838 tokens.

Screenshot: `docs/screenshots/d29-resolved-prompt.png`

## Notes
- Individual retriever = one index. An ensemble retriever merges and re-ranks results from several individual retrievers.
- In the Fields to Return picker, the Direct Attributes list shows only Case fields; the chunk text is under Related Attributes → NovaHome Case Description chunk → Chunk.
