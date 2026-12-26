-- Calculated insight: Customer Lifetime Value (D24)
-- One row per unified customer: total order value, order count and average order value.
-- Joins go Sales Order -> Individual -> unified link -> Unified Individual, following
-- the data model relationships (Data Cloud rejects joins that skip a relationship).
SELECT UnifiedssotIndividualNova__dlm.ssot__Id__c AS customer_id__c,
       SUM(ssot__SalesOrder__dlm.ssot__GrandTotalAmount__c) AS lifetime_value__c,
       COUNT(ssot__SalesOrder__dlm.ssot__Id__c) AS order_count__c,
       SUM(ssot__SalesOrder__dlm.ssot__GrandTotalAmount__c) / COUNT(ssot__SalesOrder__dlm.ssot__Id__c) AS avg_order_value__c
FROM ssot__SalesOrder__dlm
JOIN ssot__Individual__dlm
  ON ssot__SalesOrder__dlm.ssot__SoldToCustomerId__c = ssot__Individual__dlm.ssot__Id__c
JOIN UnifiedLinkssotIndividualNova__dlm
  ON ssot__Individual__dlm.ssot__Id__c = UnifiedLinkssotIndividualNova__dlm.SourceRecordId__c
JOIN UnifiedssotIndividualNova__dlm
  ON UnifiedLinkssotIndividualNova__dlm.UnifiedRecordId__c = UnifiedssotIndividualNova__dlm.ssot__Id__c
GROUP BY customer_id__c
