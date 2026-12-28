# D32 – One Flex prompt, two kinds of context

Date: 28 Dec 2026 · Org: `agf_data360_training`

## Template

`Customer Product Help` (`force-app/main/default/genAiPromptTemplates/Customer_Product_Help.genAiPromptTemplate-meta.xml`), Flex, active version 3, model GPT 5.6 Luna. Inputs: `Customer` (Contact) and `Question` (text).

| Context | Source | Resource in the template |
|---|---|---|
| Structured | Warranty__c (CRM) and the Data 360 calculated insight `Customer_Lifetime_Value__cio` | Apex `CustomerProductContext` (`customerId = Input.Customer.Id`), which reuses `GetCustomerValue` for the insight |
| Unstructured | Product manual chunks (D31 library, 512-token hybrid index) | Retriever `File_NovaHome_Product_Manuals_1Cx_Dyg45497f1b` (`searchText = Input.Question`) |

## Why Apex and not a data graph merge field

- Prompt Builder in this org offers Inputs, Apex, Flows, Prompt Template, Retrievers, Salesforce Data Action and Global under Insert Resource. There is no Data Graph resource, although two data graphs are Ready (`Customer_360_Graph`, `Customer_Orders_Cases_Warranti`).
- `CapabilityType='FlexTemplate://…'` is rejected in this org ("isn't available"), even for a template made in Prompt Builder. A plain invocable action that returns `Prompt` works, the same way as `CustomerContactGrounding` (D25).
- `{!$Flow:CurrentDate}` is not a valid merge field in Prompt Builder. The Apex class adds today's date instead.

Apex: `CustomerProductContext` + `CustomerProductContextTest`, 3/3 tests pass, 42 of 43 lines covered.

## Run

Input: Customer = Tom Nair, Question = "My fridge shows RF-21. What should I do, and is it still under warranty?" Run through `POST /services/data/v65.0/einstein/prompt-templates/Customer_Product_Help/generations`.

### Resolved prompt (structured part, verbatim)

```
You are a NovaHome support assistant.

Customer record (CRM warranties and Data 360 lifetime value):
Today: 2026-12-28
Customer: Tom Nair
Warranties:
- NovaHome Smart Refrigerator (serial NH-SN-24001, Extended) ends 2026-12-28: active
Lifetime value (Data 360 insight): 7145.00 over 4 orders, High tier

Question: My fridge shows RF-21. What should I do, and is it still under warranty?
```

### Resolved prompt (retrieved chunks)

| # | Score | File | Chunk start |
|---|---|---|---|
| 1 | 1.0 | NovaFrost_Fridge_User_Manual.pdf | **5. Cleaning** Switch the refrigerator off before you clean it. Wash the shelves and drawers in lukewarm water with mild soap. Do not wash glass shelves in the… |
| 2 | 0.858 | NovaCool_AC_User_Manual.pdf | **6. Troubleshooting** **The unit does not cool the room** Check that the unit is in Cool mode and that the set temperature is below the room temperature. Clean… |
| 3 | 0.727 | NovaFrost_Fridge_User_Manual.pdf | NovaFrost Fridge User Manual NovaHome bottom-freezer refrigerator, model NF-450. Manual version 1.0. NovaHome is a fictional company used for training. 1. Safet… |
| 4 | 0.614 | NovaBake_Oven_User_Manual.pdf | Error code F3 means the door lock failed during self-cleaning. Switch the oven off at the wall for 1 minute and try again. If F3 returns, book a repair. Error c… |
| 5 | 0.586 | NovaClean_Vacuum_User_Manual.pdf | NovaClean Vacuum User Manual NovaHome cordless stick vacuum cleaner, model NV-20. Manual version 1.0. NovaHome is a fictional company used for training. 1. Safe… |
| 6 | 0.547 | NovaWash_Washer_User_Manual.pdf | NovaWash Washer User Manual NovaHome front-loading washing machine, model NW-800. Manual version 1.0. NovaHome is a fictional company used for training. 1. Safe… |
| 7 | 0.531 | NovaWash_Washer_User_Manual.pdf | **NovaWash NW-800 Quick Care Card** * **Child Lock** * Hold TEMP and SPIN together for 3 seconds. * A key symbol lights up. * Repeat to unlock. * **Drum Clean**… |
| 8 | 0.508 | NovaFrost_Fridge_User_Manual.pdf | After installation, dispense and throw away the first 3 liters of water to flush the system. Replace the water filter every 6 months, or sooner if the water flo… |
| 9 | 0.483 | NovaCool_AC_User_Manual.pdf | **NovaCool AC User Manual** NovaHome split air conditioner, model NC-120. Manual version 1.0. NovaHome is a fictional company used for training. **1. Safety** R… |
| 10 | 0.432 | NovaBake_Oven_User_Manual.pdf | NovaBake Oven User Manual NovaHome built-in electric oven, model NB-60. Manual version 1.0. NovaHome is a fictional company used for training. 1. Safety A quali… |

The first chunk holds the fridge error-code table with the RF-21 row ("Press ALARM for 3 seconds to clear the code").

### Template output

> RF-21 means the power was cut for more than two hours. Check the food in both compartments and discard anything that has thawed, then press and hold ALARM for 3 seconds to clear the code. Your NovaHome Smart Refrigerator warranty is active today, December 28, 2026, and ends today.

The answer uses both kinds of context: the steps come from the manual chunk, and the warranty status and end date come from the CRM record. Tom's warranty ends on the day of the test; the class marks an end date of today as active, and the answer says so.

### Prompt Builder preview

Same input, run in Prompt Builder Preview (version 3, active): response time 3.91 s, 5,736 tokens.

- `docs/screenshots/d32-prompt-builder-preview.png`: resolved prompt with the structured block (date, warranty, lifetime value) and the generated response.
- `docs/screenshots/d32-resolved-prompt-chunk.png`: the resolved prompt scrolled to the retrieved fridge chunk with the RF-21 row.

In Prompt Builder the Trust Layer masked the customer name as `<PERSON_0>` before it reached the model (Masked Values: 1). The API run above shows the unmasked prompt, as the stored resolution does.

## Golden set

`data360/evaluation/d32_golden_set.csv`: 20 questions for the NovaHome manuals, in RAGAS column names (`user_input`, `reference`). Mix: 6 single fact, 4 paraphrase, 3 table, 2 picture-only, 2 multi-hop, 1 cross-product, 2 unanswerable. None repeats a D31 question. Every reference was checked against the manual HTML sources. At evaluation time, add `response` and `retrieved_contexts` to score faithfulness, answer relevance, context precision and context recall.
