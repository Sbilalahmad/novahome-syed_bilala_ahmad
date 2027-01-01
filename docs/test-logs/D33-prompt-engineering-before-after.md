# D33 – Prompt engineering: structured JSON output and few-shot examples

Date: 28 Dec 2026 · Org: `agf_data360_training` · Template: `Customer Product Help` (D32)

## What changed

| | Before (version 3) | After (version 4, active) |
|---|---|---|
| Output | Free text, "at most four sentences" | One JSON object: `answer_found`, `manual_used`, `manual_matches_customer_product`, `steps[]`, `warranty{product,status,end_date}`, `reply` |
| Role and scope | One-line role | Role plus "two sources only" scope |
| Product mapping | One example name | Explicit record-to-manual map; NovaClean is a stick vacuum, not a robot vacuum |
| Negative instructions | None | No apps/services/sites not in the excerpts; no coverage judgement; no lifetime value, serial number or name |
| Few-shot | None | 2 examples: an answerable AC E2 question (active warranty) and an unanswerable TV question (expired warranty) |
| Structure | Plain paragraphs | Markdown sections: record, question, excerpts, rules, examples |

Both versions use the same Apex structured context and manual retriever. Version 3 stays in the template as the previous version. The examples use questions and products that are not in the test inputs.

## Method

The same 5 inputs were run on each version through `POST /services/data/v65.0/einstein/prompt-templates/Customer_Product_Help/generations` (GPT 5.6 Luna), once with version 3 active and once with version 4 active.

## Before / after

| # | Customer | Question | Before | After | Verdict |
|---|---|---|---|---|---|
| 1 | Tom Nair (Smart Refrigerator, ends 2026-12-28) | My fridge shows RF-21. What should I do, and is it still under warranty? | Correct steps; warranty active, ends today | Same facts; warranty in a fixed field | Same quality, now machine-readable |
| 2 | Judy Sharma (Smart Oven, ends 2027-01-05) | How do I start self-cleaning on my oven and how long does it take? | Steps, 2 hours, 480 °C, door lock; warranty | Steps, 2 hours, door lock; warranty. 480 °C dropped | Shorter; one non-requested detail lost |
| 3 | Eve Kapoor (Front-Load Washer, ends 2027-01-12) | How do I turn on the child lock on my washer? | Correct steps; no warranty | Correct steps; warranty added | Consistent shape: warranty always reported |
| 4 | Mike Das (Robot Vacuum, ends 2027-01-26) | The red light on my vacuum blinks three times and it stops. What is wrong, and am I covered? | Correct blockage steps; uses the stick-vacuum manual for a robot vacuum without saying so; reasons about what repairs might be covered | Same steps; `manual_matches_customer_product: false` and the reply warns the manual is for a stick vacuum; no coverage guessing | Fixed: model mismatch flagged, no coverage speculation |
| 5 | Zack Iyer (Smart Refrigerator, ends 2027-01-19) | How do I connect my fridge to Alexa? | Says not covered, then suggests the NovaHome app or Alexa app and quotes the serial number | `answer_found: false`, empty steps, says not covered; no invented suggestions, no serial | Fixed: no invented guidance |

| Measure | Before | After |
|---|---|---|
| Valid JSON | 0/5 | 5/5 |
| Customer-facing words (avg) | 53 | 38 (the `reply` field) |
| Warranty reported in a fixed form | 4/5 (missing in #3) | 5/5 |
| Wrong-model manual flagged (#4) | No | Yes |
| Invented guidance (#4 coverage reasoning, #5 apps) | 2/5 | 0/5 |
| Requested facts present | 5/5 | 5/5 |
| Extra detail dropped | – | 480 °C in #2 (not asked for) |

## Prompt Builder screenshots

Input #4 (Mike Das, Robot Vacuum) run in Prompt Builder Preview on each version:

- `docs/screenshots/d33-before-v3.png`: version 3. Free-text answer that reasons about what the warranty might cover and does not say the manual is for a stick vacuum. 4.19 s, 5,820 tokens.
- `docs/screenshots/d33-after-v4.png`: version 4 (active). JSON answer with `manual_matches_customer_product: false`, a warning about the stick-vacuum manual and no coverage guessing. 5.22 s, 6,514 tokens.

The Trust Layer masked the customer name as `<PERSON_0>` in both runs. Version 4 costs about 700 more tokens per call because of the rules and examples.

## Takeaways

- The JSON shape made every answer report the same things, so a flow or agent can read `answer_found`, `steps` and `warranty.status` without parsing prose.
- Negative instructions fixed the two real faults: guessing about coverage and suggesting tools that no source mentions.
- The unanswerable few-shot example taught the empty-answer shape: #5 returned `answer_found: false` with empty steps instead of advice.
- An explicit product map beat a single example: #4 now flags that the manual is for a different vacuum.
- Cost of the change: the prompt is longer, and shorter replies can drop useful but unrequested details (#2).

## Raw outputs

### 1. My fridge shows RF-21. What should I do, and is it still under warranty?

Before:

> RF-21 means the power was cut for more than two hours. Check the food in both compartments and discard anything that has thawed, then press and hold ALARM for 3 seconds to clear the code. Your NovaHome Smart Refrigerator warranty is active today, December 28, 2026, and ends today.

After:

```json
{
  "answer_found": true,
  "manual_used": "NovaFrost Fridge User Manual",
  "manual_matches_customer_product": true,
  "steps": [
    "Check the food in both compartments and discard anything that has thawed.",
    "Press ALARM for 3 seconds to clear the code."
  ],
  "warranty": {
    "product": "NovaHome Smart Refrigerator",
    "status": "active",
    "end_date": "2026-12-28"
  },
  "reply": "RF-21 means the power was cut for more than 2 hours. Check both compartments and discard anything that has thawed, then press ALARM for 3 seconds to clear the code. Your NovaHome Smart Refrigerator warranty is active through 28 December 2026."
}
```

### 2. How do I start self-cleaning on my oven and how long does it take?

Before:

> To start self-cleaning, remove the shelves, trays, and shelf runners, then start the pyrolytic cleaning program. The oven heats to 480 °C, takes 2 hours, and locks the door automatically until it cools below 250 °C. When the oven is cold, wipe away the ash with a damp cloth. Your NovaHome Smart Oven warranty is active through 2027-01-05.

After:

```json
{
  "answer_found": true,
  "manual_used": "NovaBake Oven User Manual",
  "manual_matches_customer_product": true,
  "steps": [
    "Remove the shelves, trays, and shelf runners.",
    "Start the pyrolytic self-cleaning program.",
    "Allow the 2-hour program to finish. The door locks automatically and remains locked until the oven cools below 250 °C.",
    "When the oven is cold, wipe away the ash with a damp cloth."
  ],
  "warranty": {
    "product": "NovaHome Smart Oven",
    "status": "active",
    "end_date": "2027-01-05"
  },
  "reply": "Remove the shelves, trays, and shelf runners, then start the pyrolytic self-cleaning program. It takes 2 hours, and the door remains locked until the oven cools below 250 °C. Your NovaHome Smart Oven warranty is active until 5 January 2027."
}
```

### 3. How do I turn on the child lock on my washer?

Before:

> To turn on the child lock, press and hold the TEMP and SPIN buttons together for 3 seconds. A key symbol will light up to confirm that it is active. Repeat the same steps to unlock it.

After:

```json
{
  "answer_found": true,
  "manual_used": "NovaWash Washer User Manual",
  "manual_matches_customer_product": true,
  "steps": [
    "Hold TEMP and SPIN together for 3 seconds.",
    "Confirm that the key symbol lights up."
  ],
  "warranty": {
    "product": "NovaHome Front-Load Washer",
    "status": "active",
    "end_date": "2027-01-12"
  },
  "reply": "Hold TEMP and SPIN together for 3 seconds. The key symbol will light up when the child lock is on. Your NovaHome Front-Load Washer warranty is active until 12 January 2027."
}
```

### 4. The red light on my vacuum blinks three times and it stops. What is wrong, and am I covered?

Before:

> Three red blinks indicate a blockage. Switch off the vacuum and check the bin, wand, and floor head for blocked items; also check whether hair is wound around the brush bar. Your NovaHome Robot Vacuum warranty is active through January 26, 2027, and the motor is covered for three years, but blockages and brush bars are not specifically confirmed as covered, so coverage for any resulting repair cannot be determined from the provided information.

After:

```json
{
  "answer_found": true,
  "manual_used": "NovaClean Vacuum User Manual",
  "manual_matches_customer_product": false,
  "steps": [
    "Switch off the vacuum.",
    "Check the bin, wand, and floor head for blocked items."
  ],
  "warranty": {
    "product": "NovaHome Robot Vacuum",
    "status": "active",
    "end_date": "2027-01-26"
  },
  "reply": "Three red blinks indicate a blockage; switch off the vacuum and check the bin, wand, and floor head for blocked items. The available NovaClean manual is for a cordless stick vacuum, not your robot vacuum, so its instructions may not apply fully. Your NovaHome Robot Vacuum warranty is active until 26 January 2027."
}
```

### 5. How do I connect my fridge to Alexa?

Before:

> The available NovaFrost refrigerator manual does not provide instructions for connecting the fridge to Alexa. Please consult the NovaHome app or Alexa app setup instructions for your specific model, or contact NovaHome Support with serial number NH-SN-24004. Your standard warranty is active through January 19, 2027.

After:

```json
{
  "answer_found": false,
  "manual_used": null,
  "manual_matches_customer_product": null,
  "steps": [],
  "warranty": {
    "product": "NovaHome Smart Refrigerator",
    "status": "active",
    "end_date": "2027-01-19"
  },
  "reply": "The NovaFrost Fridge manual does not provide instructions for connecting the refrigerator to Alexa. Your NovaHome Smart Refrigerator warranty is active until 19 January 2027."
}
```
