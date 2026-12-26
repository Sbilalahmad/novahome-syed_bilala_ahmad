-- Calculated insight: Warranty Expiring 60d (D24)
-- One row per unified customer with an Active warranty ending within the next 60 days.
-- Warranty -> Individual uses Warranty.contact_id (Contact Id = Individual Id for CRM data).
SELECT UnifiedssotIndividualNova__dlm.ssot__Id__c AS customer_id__c,
       COUNT(Warranty__dlm.warranty_id__c) AS warranties_expiring_60d__c
FROM Warranty__dlm
JOIN ssot__Individual__dlm
  ON Warranty__dlm.contact_id__c = ssot__Individual__dlm.ssot__Id__c
JOIN UnifiedLinkssotIndividualNova__dlm
  ON ssot__Individual__dlm.ssot__Id__c = UnifiedLinkssotIndividualNova__dlm.SourceRecordId__c
JOIN UnifiedssotIndividualNova__dlm
  ON UnifiedLinkssotIndividualNova__dlm.UnifiedRecordId__c = UnifiedssotIndividualNova__dlm.ssot__Id__c
WHERE Warranty__dlm.warranty_status__c = 'Active'
  AND Warranty__dlm.warranty_end_date__c >= CURRENT_DATE
  AND Warranty__dlm.warranty_end_date__c <= CURRENT_DATE + INTERVAL '60' DAY
GROUP BY customer_id__c
