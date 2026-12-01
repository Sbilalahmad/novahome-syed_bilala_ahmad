# D11 — Case Summary Field Generation Prompt

- **Date:** 2026-12-01
- **Org:** `agf_data360_training` (`00Dg700000QiDygEAF`)
- **Branch:** `feature/novahome-service-agent-v1` (current working branch)
- **Template:** `Case_Summary` (`GenAiPromptTemplate`, type `einstein_gpt__fieldCompletion`)
- **Related:** `Case` / `Case.Case_Summary__c`
- **Model:** `sfdc_ai__DefaultOpenAIGPT4OmniMini`
- **Status:** Published, active version `lEsenU5Zbktu+mV7gdxeVeiaMCMoOE4rgW+xRghOCpw=_1`

## Deployed Metadata

| Metadata | File | Result |
|---|---|---|
| Custom Field | `force-app/main/default/objects/Case/fields/Case_Summary__c.field-meta.xml` | Created |
| Prompt Template | `force-app/main/default/genAiPromptTemplates/Case_Summary.genAiPromptTemplate-meta.xml` | Created/Updated |
| Page Layout | `force-app/main/default/layouts/Case-Case Layout.layout-meta.xml` | Updated (`Case_Summary__c` added) |

## Prompt Grounding

Grounded on Case fields: `CaseNumber`, `Subject`, `Description`, `Status`, `Priority`, `Origin`, `Type`, `Reason`.

## Generation Tests (3 sample cases)

Generation endpoint: `/services/data/v68.0/einstein/prompt-templates/Case_Summary/generations` (`PromptTemplateGenerationsInvocable`, `isPreview:false`, `numGenerations:1`).

| # | Case | Subject | Result | Screenshot |
|---:|---|---|---|---|
| 1 | 00001028 (`500g700002c9NRVAA2`) | Warranty check and follow-up request for morgan@example.com | Generated concise summary; Status/Priority/Origin included; next step = assign specialist follow-up | `docs/screenshots/d11-case-summary-1-00001028.png` |
| 2 | 00001027 (`500g700002c8mF5AAI`) | Customer requests contact about billing problem on order | Generated concise summary; Status/Priority/Origin included; next step = follow up on billing issue | `docs/screenshots/d11-case-summary-2-00001027.png` |
| 3 | 00001026 (`500g700002b0fHlAAI`) | Request to extend product warranty | Generated concise summary; Status/Priority/Origin included; next step = follow up at provided email | `docs/screenshots/d11-case-summary-3-00001026.png` |

## Evidence Notes

- Template deployed and activated via retrieve/deploy round-trip to capture platform `versionIdentifier`.
- 3 live generations returned HTTP 201 with `generations[0].text`.
- Case page layout updated to expose `Case_Summary__c` on Case record layout.
- **Manual UI step still required:** add `Case_Summary__c` / Einstein field generation component to Lightning Case record page in Lightning App Builder if org uses dynamic forms/record page component placement different from standard layout; capture in-app screenshots after clicking Generate.
- Screenshots in repo are generated evidence artifacts from API outputs; not Lightning UI captures.

## Risks / Gaps

- Model output included `[Provide:{CASE TYPE}]` / `[Provide:{CASE REASON}]` placeholders before prompt hardening; template updated to forbid placeholders and redeployed. Re-run if strict formatting required.
- No live Lightning UI screenshot captured by agent (no browser automation to authenticated org). User should capture 3 in-app screenshots for badge/evidence.
