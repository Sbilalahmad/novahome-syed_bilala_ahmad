# D16 — Warranty Claim Summary: Prompt Template, Masking and Grid

- **Date:** 2026-12-07
- **Org:** `agf_data360_training` (`00Dg700000QiDygEAF`)
- **Branch:** `feature/novahome-service-agent-v1`
- **Template:** `Warranty_Claim_Summary` (Flex, `einstein_gpt__flex`), version 2 active
- **Grounding:** `apex://WarrantyClaimSummaryGrounding`, input `Warranty_Number`
- **Model:** `sfdc_ai__DefaultOpenAIGPT4OmniMini`

## Results

| Requirement | Result | Evidence |
|---|---|---|
| Apex-grounded Flex template | Active; 4/4 Apex tests pass | `docs/screenshots/d16-prompt-template-v2.png` |
| Template added as agent action | `summarize_warranty_claim` in the Warranty subagent; draft deployed | Agent preview below |
| Masking for name, email, phone | All three policies on | `docs/screenshots/d16-trust-layer-masking-config.png` |
| Masking shown in the resolved prompt | 3 values masked for WRR-0023 | `docs/screenshots/d16-masked-resolved-prompt.png` |
| Prompt run on 20 rows in Grid | 20/20 generated (WRR-0001 to WRR-0020) | `docs/screenshots/d16-grid-column-config.png`, `docs/screenshots/d16-grid-20-rows.png` |

## Masking Proof (WRR-0023)

| Field | Record value | Sent to the LLM |
|---|---|---|
| Name | Priya Kapoor | `<PERSON_0>` |
| Email | priya.kapoor@example.com | `<EMAIL_ADDRESS_0>` |
| Phone | +91 98000 00012 | `<US_PHONE_NUMBER_0>` |

WRR-0023 and its loyalty member are fictional records created for this test.

## Agent Preview (live actions)

`sf agent preview start --authoring-bundle NovaHome_Service_Agent_v1 --use-live-actions`

| Utterance | Result | Pass |
|---|---|---:|
| Give me a claim summary for warranty WRR-0023 | Summary returned; in coverage, claim can proceed | ✅ |
| Summarize my warranty claim, then WRR-0001 | Asked for the number, then reported not covered | ✅ |
| Claim summary for WRR-9999 | Reported no record found | ✅ |
| Is my warranty active? (with email) | Existing eligibility action still works | ✅ |
| What's the weather in Paris? | Declined and redirected | ✅ |

## Issues Found and Fixed

- The template was deployed without an active version, so generation failed with `No active template version`.
- WRR-0001 has status Active but ended 2024-12-31, and the first summary said to proceed. Apex now computes `In Coverage Today`.
- Version 1 printed the customer's email and phone in the summary. Version 2 forbids name, email and phone in the output. Editing a published version has no effect, so this needed a new version.
- The first Grid run advised proceeding with the claim on WRR-0012 and WRR-0013, which are not covered. The grounding text now states whether a new claim can proceed. The Grid rerun was correct on 20/20.

## Known Gaps

- **Masking is not complete on the 20 sample rows.** Their phone numbers have 9 digits after +91 instead of 10, so they are not detected and reach the LLM unmasked. For 8 rows (WRR-0001 to 0006, 0015, 0016) only the first name is masked and the surname is not. Pattern-based masking is probabilistic. Field-based masking covers only record merge fields, not text returned by Apex.
- **No ownership check on the summary action.** Anyone who supplies a warranty number gets that product's details, and the numbers are sequential. Add an email match before publishing the agent to customers.
- The agent is a draft. It has not been published or activated.
