# D35 – Model Builder and model choice

Date: 28 Dec 2026 · Org: `agf_data360_training`

## Goal

Open the foundation models in Model Builder, create a configured model with different settings, switch one prompt template to it, and compare 5 outputs on quality and latency.

## 1. Foundation models in the org

`GET /services/data/v65.0/ssot/machine-learning/configured-models` lists 75 models. 67 are generative (49 Enabled, 18 Rerouted to newer ones) and 8 are predictive. This count was taken before the new configured model was added.

| Provider | Enabled generative models (examples) |
|---|---|
| OpenAI | GPT 4.1, GPT 5.x, GPT 5.6 Luna / Sol / Terra, GPT 6 / 6.1 |
| Anthropic (Amazon Bedrock) | Claude Haiku 4.5 / 5.5, Sonnet 4.5 – 5.5, Opus 4.5 – 5.5 |
| Google (Vertex AI) | Gemini 3.1 – 3.8 Flash, Gemini 4 Argon / Carbon / Hydrogen / Neon |
| Amazon | Nova Lite, Nova 2 Lite, Nova Pro |
| Others | Salesforce Koa Express, Mistral Ministral 3 14B, NVIDIA Nemotron 3 Nano / Super |

Each model lists the parameters it lets you override. Claude Sonnet 5.5 on Amazon exposes `max_tokens` (1–128,000) and `reasoning_budget_effort` (none, low, medium, high, xhigh, max). It does not expose `temperature`.

## 2. Configured model

| Setting | Value |
|---|---|
| Label | NovaHome Claude Sonnet 5.5 Low Effort |
| API name | `NovaHome_Claude_Sonnet_5_5_Low_Effort_CM_12l_Dyg1a6f1048` |
| Foundation model | Anthropic Claude Sonnet 5.5 on Amazon (`llmgateway__BedrockAnthropicClaude55Sonnet`) |
| Capability | Chat Completion |
| Overrides | `reasoning_budget_effort = low`, `max_tokens = 1000` |
| Status | Enabled |

Created through the Models API:

1. `POST .../ssot/machine-learning/configured-models` with `label`, `description`, `artifact {name, namespace}` and `capability`. A new configured model starts as Disabled.
2. `PATCH .../configured-models/12lg7000003P59FAAS` with `{"status":"Enabled"}`.
3. `PATCH` the same record with `parameterOverrides`. A Continuous parameter takes `continuousValue` and a Discrete parameter takes `discreteValue`:

```json
{"parameterOverrides":[
  {"parameterName":"max_tokens","continuousValue":1000},
  {"parameterName":"reasoning_budget_effort","discreteValue":"low"}]}
```

The Model Builder page (AI Models → Generate) shows the model and its parent model. It does not show the overrides; the API returns them.

Screenshot: `docs/screenshots/d35-configured-model.png`.

### Model Playground check

Model Builder → Generate → the new model → Edit opens Model Playground with the configured model selected. Test prompt, sent with no grounding: "A NovaFrost fridge shows error RF-21. In one sentence, what should the customer check first?"

Response time was 3.29 s. Without the manual, the model said it had no reliable information on RF-21 and pointed to the user manual or NovaFrost support. It did not invent a fix. The grounded template run in section 4 gives the real answer from the manual (power cut over 2 hours, press ALARM for 3 seconds). Update was not clicked, so the model settings did not change.

Screenshot: `docs/screenshots/d35-model-playground.png`.

## 3. Prompt template switch

`Customer_Product_Help` version 5 is a copy of version 4 (the D33 JSON + few-shot prompt) with one change: `primaryModel` is the configured model instead of `sfdc_ai__DefaultGPT56Luna`. A custom configured model is referenced by its API name without a namespace.

Screenshot: `docs/screenshots/d35-prompt-builder-v5-claude.png` (Model Type Custom, Version 5 Active).

## 4. Comparison

Same 5 inputs as D33, run one at a time through `POST /einstein/prompt-templates/Customer_Product_Help/generations`, first with version 4 active, then with version 5 active. Latency is wall-clock time per call, including about 3–4 s of `sf` CLI start-up, so compare the difference, not the absolute values.

Raw outputs: `data360/evaluation/d35_model_comparison_outputs.json`.

| # | Input | GPT 5.6 Luna (v4) | Claude Sonnet 5.5, low effort (v5) |
|---|---|---|---|
| 1 | Fridge RF-21 + warranty | 11.7 s. Correct steps, warranty active to 28 Dec 2026. | 13.1 s. Same facts, adds "ends today". Opens with "Thank you for your prompt response." |
| 2 | Oven self-clean time | 10.8 s. 2 h and door lock below 250 °C; drops 480 °C. | 10.9 s. All facts in steps, including 480 °C. Reply says the excerpts do not name the start button. |
| 3 | Washer child lock | 11.2 s. TEMP + SPIN 3 s, key symbol. | 13.0 s. Same, plus how to unlock. |
| 4 | Vacuum red light + cover | 11.0 s. Blockage steps, mismatch flagged. | 12.1 s. Same, mismatch flagged, explained more clearly. |
| 5 | Fridge + Alexa (not in manual) | 10.9 s. `answer_found false`, no invented steps. | 12.5 s. `answer_found false`, no invented steps. |

| Measure | GPT 5.6 Luna | Claude Sonnet 5.5 low |
|---|---|---|
| Valid JSON | 5/5 | 5/5 |
| Facts correct, nothing invented | 5/5 | 5/5 |
| Product mismatch flagged (#4) | Yes | Yes |
| Key fact missed | 1 (480 °C in #2) | 0 |
| Filler phrases in reply | 0 | 5/5 ("Thank you for your patience" and similar) |
| Average reply length | 39 words | 50 words |
| Average latency | 11.1 s | 12.3 s |

## Conclusion

Both models follow the D33 prompt: valid JSON, no invented steps, and the mismatch flag. Claude Sonnet 5.5 at low effort keeps more manual detail (it kept 480 °C), but it is 1.2 s slower per call, about 30% longer, and adds a thank-you phrase to every reply that the prompt did not ask for. For a short customer-facing answer, GPT 5.6 Luna is the better fit.

Version 4 (GPT 5.6 Luna) is active again. Version 5 stays in the template as the Claude option. To use Claude here, add a rule against filler phrases first.
