# D37 – Advanced RAG: ensemble retriever, cited JSON answers, groundedness

Date: 1–2 Jan 2027 · Org: `agf_data360_training`

**Result: average groundedness 4.95 / 5 on the 20-question golden set (target ≥ 4.0).**

## 1. Ensemble retriever

| Setting | Value |
|---|---|
| Name / API name | NovaHome Cited Ensemble / `NovaHome_Cited_Ensemble_1Cx_Dyg20ae9c08` |
| Members | `File_NovaHome_Product_Manuals` (manuals library, 512-token chunks, D31) and `NovaHome Case Retriever Cited` (new, below) |
| Results | 6, merged and re-ranked across both members |
| Fields returned | `Chunk` (both), `SourceRecordId` (manuals: file path), `CaseNumber` (cases) |
| Status | Version 1 Active |

Screenshot: `docs/screenshots/d37-cited-ensemble-retriever.png`.

Steps and findings:

1. The first ensemble (`NovaHome Manuals and Cases Ensemble`) used the D29 `NovaHome Case Retriever`. That retriever returns only the chunk text, so an answer could not cite which case it came from.
2. Version 2 of `NovaHome Case Retriever`, which adds Case Number, was saved but could not be activated. Salesforce blocks activating, deactivating or deleting a retriever while a prompt template or ensemble references it. The D29 template `Case_Issue_Lookup` and the first ensemble both reference it.
3. A new individual retriever, `NovaHome Case Retriever Cited` (Case DMO, index NovaHome Case Description, 3 results), returns the chunk plus **Case → Case Number** (a direct attribute of the Case DMO). The cited ensemble uses it.
4. The first ensemble and the inactive version 2 of the D29 case retriever are no longer used. They can be deleted later.

## 2. Flex prompt template with cited JSON output

`Cited_Product_Answer` (Flex, input `Question`), version 2 active, model GPT 5.6 Luna. File: `force-app/main/default/genAiPromptTemplates/Cited_Product_Answer.genAiPromptTemplate-meta.xml`.

- Grounding: `{{EinsteinSearch.NovaHome_Cited_Ensemble_1Cx_Dyg20ae9c08.results}}`, with search text `{{Input.Question}}`.
- The prompt tells the model how to build a source id: a manual's file name from `SourceRecordId`, or `Case <CaseNumber>`.
- Rules: use only facts in the sources; prefer the manual over a case; check that the product matches; say when the manuals do not cover something and return an empty list; keep the answer to 3 sentences or fewer; list only the sources actually used.
- Output: `{"answer": "...", "source_ids": ["..."]}`.

Example from Prompt Builder preview (2.76 s, 2,927 tokens):

```json
{"answer":"RF-12 means a door has been open for more than 5 minutes. Close the door firmly and check that no shelf or food is preventing it from closing.","source_ids":["NovaFrost_Fridge_User_Manual.pdf"]}
```

Screenshot: `docs/screenshots/d37-prompt-builder-cited-json.png`.

## 3. Agent action

In the Service Agent, the `product_help` subagent now calls `answer_with_citations` (`generatePromptResponse://Cited_Product_Answer`, input `Input:Question`). The reply gives the answer, then a `Sources:` line with readable names. The old `SearchManuals` retriever action stays as a fallback for errors. The agent was published as BotVersion 3, which is now Active.

| Utterance | Agent reply |
|---|---|
| My fridge shows RF-44. What does it mean? | Defrost heater fault; unplug for 30 minutes; book a repair if it returns. Sources: NovaFrost Fridge User Manual |
| How do I wash wool in my NovaWash? | Program 7, at most 2 kg, wool detergent, at most 30 °C and 800 rpm. Sources: NovaWash Washer User Manual |
| How do I descale my NovaHome dishwasher? | The manuals do not cover it; offers a support case |

Builder preview screenshots:

- `docs/screenshots/d37-agent-preview-cited-answer.png`: RF-44 question. The trace shows Router → Product Help → action `answer_with_citations`, and the platform's output evaluation marks the reply **GROUNDED**. The reply ends with "Sources: NovaFrost Fridge User Manual".
- `docs/screenshots/d37-agent-preview-unanswerable.png`: dishwasher question. The same action runs, the reply says the manuals do not cover it and offers a support case, and the evaluation is GROUNDED.

Live Test on the committed, active version 3 still fails in this org with "Something went wrong" (the published-agent "Invalid Config" issue from D34). The screenshots were taken on draft version 4, made with **New Version** from version 3 with no changes. Version 4 is not committed or activated; version 3 stays live.

## 4. Golden set evaluation

All 20 questions from `data360/evaluation/d32_golden_set.csv` were run through `POST /einstein/prompt-templates/Cited_Product_Answer/generations`. A second call with `isPreview: true` captured the resolved prompt, so every answer could be checked against the exact chunks it saw.

Scoring:

- **Groundedness (1–5):** is every claim in the answer stated in the retrieved chunks? 5 = all claims supported; 4 = one minor unsupported detail; 3 = an unsupported step or number; 1–2 = mostly unsupported.
- **Correctness (1–5):** does the answer match the reference? Scored separately, because a grounded answer can still leave something out.

I scored each answer by hand. Every key phrase was also searched for in the retrieved text with a script. Per-question scores and notes: `data360/evaluation/d37_groundedness_scores.csv`. Raw outputs and retrieved chunks: `data360/evaluation/d37_golden_set_outputs.json`.

| Metric | Result |
|---|---|
| **Average groundedness** | **4.95 / 5** (19 × 5, 1 × 4) |
| Average correctness | 4.8 / 5 |
| Valid JSON | 20 / 20 |
| `source_ids` exactly the right manual(s) | 20 / 20 (both manuals for the cross-product question; empty list for both unanswerable ones) |
| Right manual ranked first | 17 / 18 answerable |
| Right manual(s) in the 6 results | 18 / 18 |
| Unanswerable handled (no invented answer) | 2 / 2 |
| Case chunks in the results | 26 chunks across 14 questions; none cited, because the manual answered every question |

Below 5:

| # | Score | Note |
|---|---|---|
| 9 | Groundedness 4, correctness 4 | Adds "switch off the vacuum" and "refit the brush bar and try again"; the manual's brush-bar section says neither. Leaves out the cause (hair wound round the bar). |
| 6 | Correctness 4 | Leaves out that the freezer keeps its normal setting. |
| 15 | Correctness 3 | Gives 1 h 50 min only; leaves out program 12, 90 °C, empty drum, every 40 washes. |

Question 16 (fridge compressor warranty) ranked the AC manual first and the fridge manual second. The answer still used and cited only the fridge manual. Rule 3 (product match) did its job here.

## What I learned

- An ensemble retriever only returns the fields its member retrievers return. To cite a record, add an id field (here Case Number) to the individual retriever first.
- A retriever version that a template or ensemble uses is locked. To change it, add a new retriever, or remove the references first.
- Cases help with context but add noise: 14 of 20 result sets held case chunks that did not answer the question. The "prefer the manual" rule kept them out of the answers.
