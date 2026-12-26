# D30 – Zero Copy federation, Customer Value action, PII tag

Date: 2026-12-26 · Org: `agf_data360_training`

## 1. Snowflake TRANSACTIONS, federated with Zero Copy

| Item | Value |
|---|---|
| Snowflake table | `NOVAHOME_DB.SALES.TRANSACTIONS` (account `EYBXRVD-RT62629`) |
| Connection | `NovaHome_Snowflake` (key pair, user `DATA360_USER`, role `DATA360_ROLE`, SELECT only) |
| Data stream | `Snowflake_Transactions`, Stream Type **Direct Access**, Active, acceleration **off** |
| External DLO | `Snowflake_Transactions__dll` (Engagement, primary key `transaction_id__c`, event time `transaction_ts__c`) |

Check from Data 360 (Query API):

```sql
SELECT COUNT(*), COUNT(DISTINCT customer_email__c), SUM(total_amount__c)
FROM Snowflake_Transactions__dll
-- [[50, 50, 61495]]
```

After `data360/external/d30_transactions_to_200.sql` ran in Snowflake as ACCOUNTADMIN (TXN-0051 to TXN-0200), with no refresh in Data 360:

```sql
SELECT COUNT(*), COUNT(DISTINCT transaction_id__c), SUM(total_amount__c), MAX(transaction_id__c)
FROM Snowflake_Transactions__dll
-- [[200, 200, 289655, 'TXN-0200']]
```

Snowflake shows the same: 200 rows, 200 distinct ids, total 289655.00.

Notes:
- The first wizard step added only the primary key and event time fields. The other 9 fields were added afterwards with **Add Source Fields**.
- "Enable acceleration" is on by default and then requires a refresh frequency. It was turned off to keep the stream pure zero copy (no caching credits).

Screenshot: `docs/screenshots/d30-federated-transactions.png`

## 2. Apex action "Get Customer Value"

`GetCustomerValue` (invocable) reads `Customer_Lifetime_Value__cio` through `ConnectApi.CdpQuery.queryAnsiSqlV2`:
email → `ssot__ContactPointEmail__dlm` → `UnifiedLinkssotIndividualNova__dlm` → CLV insight.
It returns `found`, `message`, `lifetimeValue`, `orderCount`, `avgOrderValue` and `valueTier` (High ≥ 5000, Medium ≥ 1500, else Standard).
The email is checked against a plain-email pattern before it goes into the SQL text.

Tests: `GetCustomerValueTest`, 4/4 pass, 78% coverage (the live query lines cannot run in tests).

Live check (`scripts/apex/d30_get_customer_value.apex`):

| Email | lifetimeValue | orderCount | avgOrderValue | valueTier |
|---|---|---|---|---|
| tom@example.com | 7145.00 | 4 | 1786.25 | High |
| judy@example.com | 6293.00 | 4 | 1573.25 | High |
| nobody@example.com | – (found = false) | | | |

## 3. Added to NovaHome Service Agent v1

- New subagent `customer_value` with action `get_customer_value` → `apex://GetCustomerValue`; router line for lifetime value / total spend / value tier.
- `NovaHome_Agent_Access` permission set: class access for `GetCustomerValue` (the agent user already had this permission set).
- `sf agent validate authoring-bundle`: 0 errors. Deployed to the draft (Version 1, not published).

Agent preview (live actions):

| Question | Answer | Path |
|---|---|---|
| What is the customer value for tom@example.com? | $7,145.00, 4 orders, avg $1,786.25, High | router → customer_value → get_customer_value, GROUNDED |
| How much has judy@example.com spent with us in total? | $6,293.00, 4 orders, High | same |
| What is the lifetime value of nobody@example.com? | No customer value found | same |

Screenshot: `docs/screenshots/d30-agent-clv.png`

## 4. PII tag

`Snowflake_Transactions__dll` → Manage Tags → field `CUSTOMER_EMAIL` tagged **Personal Data.PII.Email**.
Classifications added with it: Data Sensitivity Restricted; Data Compliance CCPA, COPPA, GDPR, HIPAA, PCI DSS, PII.
Tag status shows **Inactive / Attached**. **Approve** is greyed out: it only applies to AI-suggested tags, and the page shows a license notice for the full feature set.
Contact Email and Phone were classified PII in D25.

Screenshot: `docs/screenshots/d30-pii-tag.png`
