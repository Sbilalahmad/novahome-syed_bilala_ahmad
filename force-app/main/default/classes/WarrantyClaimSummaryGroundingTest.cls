@isTest
public class WarrantyClaimSummaryGroundingTest {
    private static Warranty__c makeWarranty() {
        Loyalty_Member__c member = new Loyalty_Member__c(
            First_Name__c = 'Test',
            Last_Name__c = 'Member',
            Email__c = 'test.member@example.com',
            Phone__c = '+1-555-0100'
        );
        insert member;

        Warranty__c w = new Warranty__c(
            Product_Name__c = 'NovaMix Blender',
            Serial_Number__c = 'SN-TEST-001',
            Warranty_Status__c = 'Active',
            Warranty_Type__c = 'Standard',
            Warranty_Start_Date__c = Date.today().addMonths(-1),
            Warranty_End_Date__c = Date.today().addMonths(11),
            Warranty_Description__c = 'Test warranty.',
            Customer_Email__c = 'test.member@example.com',
            Loyalty_Member__c = member.Id
        );
        insert w;
        return w;
    }

    @isTest
    static void returnsGroundingTextForKnownWarranty() {
        Warranty__c w = [SELECT Id, Name FROM Warranty__c WHERE Id = :makeWarranty().Id];

        WarrantyClaimSummaryGrounding.Request req = new WarrantyClaimSummaryGrounding.Request();
        req.Warranty_Number = w.Name;

        Test.startTest();
        List<WarrantyClaimSummaryGrounding.Response> res =
            WarrantyClaimSummaryGrounding.getClaimContext(new List<WarrantyClaimSummaryGrounding.Request>{ req });
        Test.stopTest();

        System.assertEquals(1, res.size(), 'One grounding response expected');
        System.assert(res[0].Prompt.contains('Warranty Number: ' + w.Name), 'Prompt should include the warranty number');
        System.assert(res[0].Prompt.contains('Product: NovaMix Blender'), 'Prompt should include the product name');
        System.assert(res[0].Prompt.contains('Test Member'), 'Prompt should include the customer name');
        System.assert(res[0].Prompt.contains('In Coverage Today: Yes'), 'Active, unexpired warranty is in coverage');
    }

    @isTest
    static void activeStatusPastEndDateIsNotInCoverage() {
        Warranty__c w = makeWarranty();
        w.Warranty_Start_Date__c = Date.today().addMonths(-13);
        w.Warranty_End_Date__c = Date.today().addDays(-1);
        update w;
        w = [SELECT Name FROM Warranty__c WHERE Id = :w.Id];

        WarrantyClaimSummaryGrounding.Request req = new WarrantyClaimSummaryGrounding.Request();
        req.Warranty_Number = w.Name;

        List<WarrantyClaimSummaryGrounding.Response> res =
            WarrantyClaimSummaryGrounding.getClaimContext(new List<WarrantyClaimSummaryGrounding.Request>{ req });

        System.assert(res[0].Prompt.contains('In Coverage Today: No'), 'Past end date must override Active status');
    }

    @isTest
    static void handlesMissingWarranty() {
        WarrantyClaimSummaryGrounding.Request req = new WarrantyClaimSummaryGrounding.Request();
        req.Warranty_Number = 'WRR-DOES-NOT-EXIST';

        List<WarrantyClaimSummaryGrounding.Response> res =
            WarrantyClaimSummaryGrounding.getClaimContext(new List<WarrantyClaimSummaryGrounding.Request>{ req });

        System.assert(res[0].Prompt.contains('No warranty record found'), 'Missing record should be stated, not invented');
    }

    @isTest
    static void handlesBlankWarrantyNumber() {
        WarrantyClaimSummaryGrounding.Request req = new WarrantyClaimSummaryGrounding.Request();
        req.Warranty_Number = '';

        List<WarrantyClaimSummaryGrounding.Response> res =
            WarrantyClaimSummaryGrounding.getClaimContext(new List<WarrantyClaimSummaryGrounding.Request>{ req });

        System.assert(res[0].Prompt.contains('No warranty number was provided'), 'Blank input should be stated');
    }
}
