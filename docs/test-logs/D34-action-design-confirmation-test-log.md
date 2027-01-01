# D34 – Action design, fallback and escalation

Date: 28 Dec 2026 · Org: `agf_data360_training` · Agent: `NovaHome Service Agent v1` (Agent Script, draft Version 1)

## Changes

### 1. Clearer schemas for the 3 existing actions

| Action | Before | After |
|---|---|---|
| `get_order_status` (Flow `Get_Order_Status`) | "Retrieves NovaHome order status and ETA"; inputs "Order number to look up", "Customer email address"; outputs without descriptions | Says when to use it (both values known) and what it returns. Inputs give a format and an example and say not to guess or reformat. Every output has a description (`found` means both values matched; `eta` can be empty; `message` is shown when not found). |
| `check_warranty_eligibility` (Apex `WarrantyEligibilityService`) | "Checks whether a customer has an active warranty and returns the reason"; outputs without descriptions | States it is read-only and does not open a claim. Serial number input has an example and says to leave it empty if not given. Outputs describe `reason` (quote it, do not invent), `endDate` format, and `isSuccess`/`errorMessage`. |
| `get_customer_value` (Apex `GetCustomerValue`) | Generic description; outputs without descriptions | States it reads the Data 360 insight and is read-only. Outputs describe each figure and the tier thresholds (High ≥ 5000, Medium ≥ 1500, Standard). |

### 2. Clarifying question for ambiguous requests

Router rule: if the message does not say what the customer needs ("can you check it for me?", "it's not working"), do not pick a tool; ask one short question that offers order status, warranty, product help or a specialist.

### 3. Escalation with user confirmation ("Raise Warranty Claim" equivalent)

- New `escalation` subagent and router line for complaints, requests for a human, and warranty claims or support cases.
- Action `create_case` (label "Raise Support Case", Apex `CreateEscalationCase`) with `require_user_confirmation: True`, because it writes a Case record. Inputs and outputs are described.
- Instructions: need only email and problem; ask only for what is missing; call the action without asking permission (the platform confirms); if declined, do not create the case; never promise a repair, refund or claim approval.
- Fix in `CreateEscalationCase`: `caseNumber` was always empty, because CaseNumber is an auto-number that is not on the in-memory record after insert. The class now reads it back. New `CreateEscalationCaseTest` (1/1 pass, 19/19 lines). The FAQ agent's escalation uses the same class and gets the fix too.

## Tuning found during testing (CLI live preview)

| Try | Problem | Fix |
|---|---|---|
| 1 | The subagent asked "May I create a case?" and then the platform asked again: two confirmations | Tell the subagent not to ask permission itself; the platform confirmation is enough |
| 2 | The subagent asked for a model or serial number before creating the case | List the only two required items and forbid asking for anything else |
| 3 | One confirmation, then the case is created after "yes" | – |

## Results

CLI live preview (`sf agent preview`, live actions):

| Test | Input | Result |
|---|---|---|
| Ambiguous request | "Can you check it for me? My email is tom@example.com" | "What would you like me to check: order status, warranty, product help, or a specialist?" No action called. |
| Confirmation, accepted | "My fridge stopped cooling after a power cut and I want to raise a warranty claim. My email is tom@example.com", then "yes" | One confirmation prompt; after "yes": "Your warranty support case has been created: 00001047." Case 00001047 exists with subject "Fridge stopped cooling after power cut" and email tom@example.com. |
| Confirmation, declined | "I also want a specialist to call me about my washer leaking. Email eve@example.com", then "no" | Confirmation prompt; after "no": "What else can I help you with?" No case created for eve@example.com. |

Agentforce Builder Preview (same draft):

- `docs/screenshots/d34-clarifying-question.png`: the ambiguous request gets the clarifying question; trace shows only the router.
- `docs/screenshots/d34-confirmation.png`: "Warranty, please… raise a warranty claim" routes to `escalation`, and the agent asks for "yes" or "no" before creating the case.
- `docs/screenshots/d34-confirmation-declined.png`: "no" ends the flow with "What else can I help you with?"; no case was created.

Only one test case was created (00001047, from the accepted CLI test).

## Published

- `sf agent publish authoring-bundle -n NovaHome_Service_Agent_v1`: success (3 components deployed).
- `sf agent activate -n NovaHome_Service_Agent_v1 --version 1`: BotVersion 1 is Active (11:42 UTC, 28 Dec 2026).
- `docs/screenshots/d34-builder-active.png`: Agentforce Builder shows Version 1 as Active (with a Deactivate button), and the canvas shows the new Escalation subagent beside the other five.
- `docs/screenshots/d34-require-confirmation.png`: the Raise Support Case action in Builder with the output descriptions and "Require user confirmation" ticked.
- A CLI preview of the published agent (`sf agent preview start --api-name NovaHome_Service_Agent_v1`) fails with "Precondition Failed: Unable to load agent config: Invalid Config". The published FAQ agent gives the same error in this org, so it comes from the published-agent preview path, not from these changes. The draft tests above ran on the same script.
