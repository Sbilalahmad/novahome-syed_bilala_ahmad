# D36 – Standard template agent review

Date: 1 Jan 2027 · Org: `agf_data360_training`

## Templates offered in this org

Agentforce Studio → Agents → New Agent. Screenshot: `docs/screenshots/d36-agent-templates.png`.

| Ready to use | In the Works (not selectable) |
|---|---|
| Slack Employee Help | Field Service Mobile Work |
| Agentforce Service Agent | Flow Automation Agent |
| Agentforce Employee Agent | Agentforce for Guided Shopping – B2B & D2C |
| Slack Onboarding | Content Builder Agent |
| Agentforce Runtime Insights | Billing Employee Assistance |
| Enterprise AI Harness Agent | Sales Agent |
| Data 360 Marketing Agent | Field Service Dispatching |
| Slack Customer Insights | Knowledge Space Agent |

The Sales (SDR) agent shows as In the Works, so it cannot be created here. The Service Agent template is already covered by `NovaHome_Service_Agent_v1`. The Employee Agent is the new one.

## Agent created

| Setting | Value |
|---|---|
| Template | Agentforce Employee Agent (`EmployeeCopilot__AgentforceEmployeeAgent`) |
| Label / API name | NovaHome Employee Agent / `NovaHome_Employee_Agent` |
| Type | `AgentforceEmployeeAgent` (internal, runs in the Salesforce UI) |
| Model | GPT 5.6 Luna; router uses `DefaultEinsteinHyperClassifier` |
| State | Version 1 draft, not activated |
| Script | `force-app/main/default/aiAuthoringBundles/NovaHome_Employee_Agent_1/` |

Screenshots: `docs/screenshots/d36-employee-agent-canvas.png`, `docs/screenshots/d36-employee-agent-general-faq.png`.

## Subagents and actions

| Subagent | What it does | Actions |
|---|---|---|
| Agent Router (start) | Picks a subagent from the user's intent | Transitions to the 3 subagents |
| General FAQ | Answers questions about products, policies and procedures from knowledge only; asks a clarifying question when vague; offers escalation when it cannot answer | Answer Questions with Knowledge (`streamKnowledgeSearch`): input `query`, plus citation and RAG settings; outputs `knowledgeSummary` and `citationSources` |
| Off Topic | Redirects off-topic requests; refuses to reveal system details | None |
| Ambiguous Question | Asks the user to be more specific; calls no action | None |

Other template settings: memory, user profile and past conversations are on; page context variables (`currentAppName`, `currentObjectApiName`, `currentPageType`, `currentRecordId`) are passed in; knowledge citations are off and no RAG config is set.

## What to customize for NovaHome

The Employee Agent would serve NovaHome support staff and warehouse agents, not customers.

| Area | Change |
|---|---|
| Knowledge | Point `rag_feature_config_id` at the NovaHome FAQs library (D28) and the product manuals library (D31); turn citations on |
| Record context | Use `currentRecordId` on Case and Contact pages: summarize the case (D11 `Case_Summary`), the warranty claim (D16) and the customer's lifetime value (D30) |
| New subagent: Warranty desk | Reuse `WarrantyEligibilityService` and `Warranty_Claim_Summary`; add a confirmed "Raise Support Case" like D34 |
| New subagent: Orders | Reuse the `Get_Order_Status` flow, searching by order number only, because staff can see all orders |
| Data 360 | Add the Customer Product Context Apex (D32) so staff get warranties, tier and lifetime value in one answer |
| Instructions | Internal tone; allow account details that the customer agent must hide; keep the Off Topic and Ambiguous rules |
| Access | Permission set for support staff only; field masking stays on for PII (D25) |
| Model | Keep GPT 5.6 Luna; D35 showed Claude Sonnet 5.5 low effort was slower and wordier for this prompt |

## Catch-up item fixed on the way: Service Agent order lookup

Re-running the 15 D10 utterances on the current Service Agent found an order bug. The order subagent checked `@variables.order_number` and `@variables.customer_email`, which nothing ever sets, so it was told not to call the action. It sometimes asked again for details it already had, and sometimes said the lookup was unavailable. The fix replaces that check with plain instructions. A transition to the order subagent was also added to the warranty subagent, for messages that ask about both.

| Run | Orders (1–5) | Warranty (6–10, 15) | Off-topic (11–13) | Mixed (14) | Total |
|---|---|---|---|---|---|
| D10 original (1 Dec 2026) | 5/5 | 0/6 | 3/3 | pass (no result) | 9/15 |
| Re-run before fix | 2/5 | 6/6 | 3/3 | fail | 11/15 |
| After order fix | 5/5 | 6/6 | 3/3 | fail | 14/15 |
| After mixed-intent fix | 5/5 | 6/6 | 3/3 | pass | 15/15 |

The mixed request (#14) answered both parts in 2 of 3 tries after the fix. On the third try it said the order was "forwarded for lookup". The fix is published as BotVersion 2, which is now Active.
