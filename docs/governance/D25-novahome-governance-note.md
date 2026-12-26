# NovaHome Data Governance Note

1. **Scope:** This note covers customer data in Data 360, in the `default` data space, and every prompt or agent that uses it.
2. **PII fields:** First Name and Last Name (Individual), Email Address (Contact Point Email), and Telephone Number and Formatted E164 Phone Number (Contact Point Phone).
3. **Classification:** Tag all five fields as personal information in Data 360. Tag any new PII field before it is used in a segment, activation or prompt.
4. **Access:** Give users only the data their job needs. Replace the default all-data access policy with tag-based policies before production.
5. **Data spaces:** One data space is enough for a single brand. Add another when a brand or region must keep its customer data separate.
6. **Consent:** Exclude customers who opted out of contact or processing from every activation. Check consent when publishing, not only when building the segment.
7. **AI masking:** Keep Trust Layer masking on. Classify PII fields on the CRM object as `PII` and add them to prompts as record merge fields, so they are masked by classification. Data 360 tags do not turn on prompt masking.
8. **Masking limits:** Pattern detection can miss values, so do not send Data 360 or Apex text that contains email or phone to a prompt until a test shows it is masked. Salesforce does not mask data for agents.
9. **Data quality:** Store phones in E.164 format and emails in lowercase. Review identity resolution results after each new source is added.
10. **Review:** Preview `Contact_Card_Field_Masking` after any Trust Layer change and confirm that all five values are masked. Review this note every quarter.
