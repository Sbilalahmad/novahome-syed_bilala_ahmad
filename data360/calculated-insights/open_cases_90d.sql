-- Calculated insight: Open Cases 90d (D24)
-- One row per unified customer with at least one open Case created in the last 90 days.
SELECT UnifiedssotIndividualNova__dlm.ssot__Id__c AS customer_id__c,
       COUNT(ssot__Case__dlm.ssot__Id__c) AS open_cases_90d__c
FROM ssot__Case__dlm
JOIN ssot__Individual__dlm
  ON ssot__Case__dlm.ssot__IndividualId__c = ssot__Individual__dlm.ssot__Id__c
JOIN UnifiedLinkssotIndividualNova__dlm
  ON ssot__Individual__dlm.ssot__Id__c = UnifiedLinkssotIndividualNova__dlm.SourceRecordId__c
JOIN UnifiedssotIndividualNova__dlm
  ON UnifiedLinkssotIndividualNova__dlm.UnifiedRecordId__c = UnifiedssotIndividualNova__dlm.ssot__Id__c
WHERE ssot__Case__dlm.ssot__IsClosed__c = 'false'
  AND ssot__Case__dlm.ssot__CreatedDate__c >= CURRENT_DATE - INTERVAL '90' DAY
GROUP BY customer_id__c
