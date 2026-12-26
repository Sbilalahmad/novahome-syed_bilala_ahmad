# D25 — PII Tagging and Trust Layer Masking

- **Date:** 2026-12-21
- **Org:** `agf_data360_training` (`00Dg700000QiDygEAF`)
- **Method:** Prompt template generations API, reading `requestMessages` and `slotsMaskingInformation`
- **Test data:** fictional customers

## Data 360 tags

Confirmed in Setup Audit Trail (`insertTagAssignment`).

| DMO | Field | Tag |
|---|---|---|
| Individual | First Name, Last Name | Personal Data.PII.PII |
| Contact Point Email | Email Address | Personal Data.PII.Email |
| Contact Point Phone | Telephone Number, Formatted E164 Phone Number | Personal Data.PII.Phone Number |

## Result: field-based masking works

Template `Contact_Card_Field_Masking` uses Contact merge fields. Contact Name, Email, Phone and MobilePhone have compliance category `PII`. Both test contacts (Alice, Kevin) gave the same result.

| Field | Sent to the LLM | Masked by |
|---|---|---|
| First Name | `<PERSON_1>` | Model |
| Last Name | `<PERSON_0>` | Model |
| Email | `<INPUT:CONTACT.EMAIL>` | Data Classification |
| Phone | `<INPUT:CONTACT.PHONE>` | Data Classification |
| Mobile Phone | `<INPUT:CONTACT.MOBILEPHONE>` | Data Classification |

Prompt Builder preview for Alice shows the same placeholders and "Masked Values: 5 values": `docs/screenshots/d25-masked-preview.png`. The generated response shows the real values because the Trust Layer restores them after the LLM replies.

## Open issue: pattern-based masking

Template `Customer_Contact_Card` reads the tagged DMO fields through Apex. Only names were masked. Email and both phone fields reached the LLM unmasked, although their Trust Layer policies are on. Test email, US phone, SSN and credit card values were not masked either.

The same check on WRR-0023 masked email and phone on 2026-12-07, so this is a change in the org or service. The cause is unknown. Turning masking off and on did not help.

The masked fields above are therefore Contact fields, the CRM source of the DMO data, and not the DMO fields themselves.
