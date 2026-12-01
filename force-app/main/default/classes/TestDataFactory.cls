/**
 * Minimal test data factory for warranty eligibility tests.
 */
@isTest
public class TestDataFactory {
    public static List<Warranty__c> createWarranties(Integer count, Boolean doInsert) {
        List<Warranty__c> warranties = new List<Warranty__c>();
        for (Integer index = 0; index < count; index++) {
            warranties.add(new Warranty__c(
                Customer_Email__c = 'warranty' + index + '@example.com',
                Product_Name__c = 'Test Product ' + index,
                Serial_Number__c = 'SN-' + index,
                Purchase_Date__c = Date.today().addDays(-30),
                Warranty_Start_Date__c = Date.today().addDays(-20),
                Warranty_End_Date__c = Date.today().addDays(20),
                Warranty_Status__c = 'Active',
                Warranty_Type__c = 'Standard',
                Warranty_Description__c = 'Test warranty'
            ));
        }
        if (doInsert) {
            insert warranties;
        }
        return warranties;
    }
}
