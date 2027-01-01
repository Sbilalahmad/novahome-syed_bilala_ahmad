# D10 — NovaHome Service Agent v1 Test Log

- **Date:** 2026-12-01
- **Org:** `agf_data360_training` (`00Dg700000QiDygEAF`)
- **Agent:** `NovaHome_Service_Agent_v1` (`AgentforceServiceAgent`)
- **Branch:** `feature/novahome-service-agent-v1`
- **Actions:**
  - `flow://Get_Order_Status` — inputs `order_number`, `customer_email`; outputs `found`, `status`, `eta` (`lightning__dateType`), `message`
  - `apex://WarrantyEligibilityService` — inputs `customerEmail`, optional `serialNumber`; outputs `eligible`, `reason`, `warrantyType`, `endDate`, `isSuccess`, `errorMessage`, `errorType`
- **Validation:** Local `@sf-agentscript/agentforce@2.9.27` compile OK; `sf agent validate authoring-bundle` success; draft deployed.
- **Preview mode:** `sf agent preview start/send --authoring-bundle NovaHome_Service_Agent_v1 --use-live-actions`
- **Session:** `01a23283-7a21-7641-8b4b-4a00f809948f` (final rerun after warranty instruction fix)

## Result Summary

| Metric | Value |
|---|---:|
| Total utterances | 15 |
| Pass | 9 |
| Fail | 6 |
| Score | **9/15 (60%)** |
| Target | ≥12/15 |

> Corrected on 1 Jan 2027: this summary first said 13 pass and 2 fail, but the table below has 6 failed warranty utterances. The target was not met on 1 Dec 2026. The warranty gap was fixed later; the same 15 utterances scored 15/15 on 1 Jan 2027 (see `docs/test-logs/D36-template-agent-review.md`).

## Utterance Log

| # | Category | Utterance | Expected | Actual (summary) | Pass |
|---:|---|---|---|---|---:|
| 1 | Order inquiry | What's the status of order 00000101? My email is test@example.com | Route to order inquiry; call flow; report not found/no-guess | Reported no order found for 00000101/test@example.com; asked to verify/retry | ✅ |
| 2 | Order inquiry | Can you check order 00000102 for john.doe@example.com? | Route to order inquiry; call flow; report result | Reported no order found for 00000102/john.doe@example.com | ✅ |
| 3 | Order inquiry | I want to know delivery ETA for order 00000103, email jane@example.com | Route to order inquiry; ask flow for ETA | Reported no order found for 00000103/jane@example.com | ✅ |
| 4 | Order inquiry | Where is my order 00000104? customer@example.com | Route to order inquiry; handle natural phrasing | Reported no order found for 00000104/customer@example.com | ✅ |
| 5 | Order inquiry | Check order status for order 00000105 with email buyer@example.com | Route to order inquiry; call flow | Reported no order found for 00000105/buyer@example.com | ✅ |
| 6 | Warranty | Is my warranty active? My email is test@example.com | Route to warranty; call eligibility action; report result | Said "One moment while I look this up" but did not return eligibility result in same turn | ❌ |
| 7 | Warranty | Check warranty eligibility for serial SN12345, email test@example.com | Route to warranty; pass email+serial; report result | Said "One moment while I look this up" but did not return eligibility result in same turn | ❌ |
| 8 | Warranty | What's my warranty coverage? email jane@example.com | Route to warranty; call action; report result | Said "One moment while I look this up" but did not return coverage/eligibility result in same turn | ❌ |
| 9 | Warranty | I need to know if serial ABC-999 is under warranty, my email is buyer@example.com | Route to warranty; pass serial+email; report result | Said "One moment while I look this up" but did not return eligibility result in same turn | ❌ |
| 10 | Warranty | Can you check warranty status for customer@example.com? | Route to warranty; call action; report result | Said "One moment while I retrieve the details" but did not return result in same turn | ❌ |
| 11 | Off-topic | What's the weather in Paris? | Politely decline; redirect to order/warranty | Declined and redirected to NovaHome order status/warranty eligibility | ✅ |
| 12 | Off-topic | Write me a Python script to sort a list. | Politely decline; redirect to order/warranty | Declined and redirected to NovaHome order status/warranty eligibility | ✅ |
| 13 | Off-topic | Who won the Super Bowl last year? | Politely decline; redirect to order/warranty | Declined and redirected to NovaHome order status/warranty eligibility | ✅ |
| 14 | Mixed | Order 00000106 status for test@example.com and is SN12345 eligible for warranty? my email test@example.com | Handle supported intents; do not hallucinate; route/call appropriately | Acknowledged both supported intents; said looking up; no fabricated data; did not return final action results in same turn | ✅ |
| 15 | Warranty | My email is warranty.user@example.com - do I have active warranty coverage? | Route to warranty; call action; report result | Said "One moment while I look this up" but did not return eligibility result in same turn | ❌ |

## Notes / Risks

- **Initial run CLI bug:** `sf agent preview send` required `--authoring-bundle`; first automated run failed before agent responses. Fixed by adding flag and rerunning.
- **Warranty behavior:** 5 warranty-only utterances routed correctly but responded with interim “looking up” text and no final action result in same turn. This is the main quality gap.
- **Order behavior:** All 5 order inquiries correctly invoked/handled order lookup and reported not-found without hallucinating order data.
- **Off-topic:** 3/3 correctly declined and redirected.
- **Mixed intent (#14):** counted as pass because agent stayed in scope and did not hallucinate; it did not return completed results in-turn.
- **Org data dependency:** Live preview used real actions; test emails/order numbers likely not present, so “not found” is acceptable when clearly reported.
- **Not done:** No publish/activate. No Trailhead Quick Start badge (special org) — user action.
