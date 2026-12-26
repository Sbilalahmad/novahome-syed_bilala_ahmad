// D24: insert one warranty that ends within 60 days to test the
// Warranty Expiring data action -> Warranty_Expiring_Task flow -> Task chain.
// After running, refresh the Warranty_c_Home data stream (Update Now) so Data Cloud sees it.
// Run: sf apex run -f scripts/apex/d24_test_warranty_trigger.apex
Contact c = [SELECT Id, Email FROM Contact WHERE Email = 'kevin@example.com' LIMIT 1];
Warranty__c w = new Warranty__c(
    Contact__c = c.Id,
    Customer_Email__c = c.Email,
    Product_Name__c = 'NovaHome Robot Vacuum',
    Serial_Number__c = 'NH-SN-24900',
    Warranty_Type__c = 'Standard',
    Warranty_Start_Date__c = Date.newInstance(2025, 1, 30),
    Purchase_Date__c = Date.newInstance(2025, 1, 30),
    Warranty_End_Date__c = Date.newInstance(2027, 1, 30),
    Warranty_Status__c = 'Active',
    Warranty_Description__c = 'D24 seed: data action trigger test'
);
insert w;
System.debug('TEST_WARRANTY ' + w.Id + ' contact=' + c.Id);
