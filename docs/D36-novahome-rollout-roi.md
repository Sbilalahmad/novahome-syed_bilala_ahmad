# NovaHome Agentforce rollout and ROI

One-page plan · 1 Jan 2027

## Problem

NovaHome support handles four repeat questions: order status, warranty cover, appliance error codes, and loyalty points. Each one needs a lookup in CRM or a manual, and each takes an agent 5–8 minutes. Data 360 already unifies the customer (orders, cases, warranties, loyalty, Snowflake transactions), so an agent can answer most of these without a person.

## What is already built

| Piece | Where |
|---|---|
| Customer FAQ agent, grounded in 5 Knowledge articles | NovaHome FAQ Agent (D28) |
| Service Agent: orders, warranty eligibility, manuals, customer value, confirmed escalation | NovaHome Service Agent v1, BotVersion 2 active (D10–D36) |
| Product manual search, hybrid index, 512-token chunks | D31 |
| Customer context prompt with CRM warranties and Data 360 lifetime value | D32–D33 |
| Employee Agent draft for support staff | D36 |
| Guardrails: PII field masking, action confirmation, golden set, model comparison | D25, D34, D32, D35 |

## Phases

| Phase | Scope | Length | Exit criteria |
|---|---|---|---|
| 1. Pilot | Service Agent on web chat, 10% of traffic; orders, warranty and manuals only | 4 weeks | Deflection ≥ 30%, escalation ≤ 25%, no drop in CSAT, golden set ≥ 18/20 grounded |
| 2. Expand | 100% of web chat; add WhatsApp; loyalty questions; claim summaries | 6 weeks | Deflection ≥ 40%, average handle time on escalated cases −15% |
| 3. Scale | Employee Agent for support staff; Data 360 segments trigger proactive warranty-expiry messages | 8 weeks | 80% of staff use it weekly; warranty renewals from the expiry segment measured |

## ROI model

The volumes and costs are assumptions for planning. Replace them with NovaHome's real numbers before any decision.

| Input | Assumption |
|---|---|
| Support conversations per month | 2,000 |
| Share the agent resolves without a person (deflection) | 30% in the pilot, 40% at scale |
| Fully loaded cost of a human-handled conversation | $6.00 |
| Agent cost per conversation | $0.30 (about 3 actions at $0.10 each with Flex Credits, list price at the time of writing) |

| | Pilot (30%) | Scale (40%) |
|---|---|---|
| Conversations the agent resolves | 600 | 800 |
| Human cost avoided | $3,600 | $4,800 |
| Agent cost (all 2,000 conversations) | $600 | $600 |
| Net monthly saving | $3,000 | $4,200 |
| Net yearly saving | $36,000 | $50,400 |

Formula: net saving = conversations × deflection × human cost − conversations × agent cost.

This leaves out setup time, licences that NovaHome already pays for, and gains that are hard to price, such as 24/7 answers and faster warranty renewals.

## KPIs

- Deflection rate: conversations closed without escalation
- Escalation rate, and the share of escalations with a correct case summary
- Average handle time on escalated cases
- Groundedness and answer accuracy on the 20-question golden set, rerun after every change
- CSAT after each conversation
- Cost per resolved conversation

## Risks and guardrails

| Risk | Guardrail |
|---|---|
| Wrong warranty or order answers | Actions return data; instructions forbid guessing; golden set and 15-utterance regression before each publish |
| PII exposure | Field-based masking on classified Contact fields (pattern masking is unreliable in this org) |
| Risky actions done without consent | `require_user_confirmation` on case creation |
| Model change or retirement | Configured models and side-by-side comparison, as in D35; GPT 4.1 retires around March 2027 |
| Stale knowledge | Article owners review the FAQ library monthly |

## Centre of Excellence

- **Owner:** Support operations lead; a Salesforce admin owns agent changes
- **Weekly:** review escalated and low-rated conversations; update instructions or articles
- **Change rule:** every change goes to draft, passes the regression set, then is published and activated, with the version noted in the log
- **Monthly:** KPI report against the exit criteria, and a go or no-go for the next phase
