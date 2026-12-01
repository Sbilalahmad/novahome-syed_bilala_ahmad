/**
 * Tests for WarrantyEligibilityService: positive, negative, serial-specific and bulk paths.
 */
@isTest
private class WarrantyEligibilityServiceTest {
    @isTest
    static void shouldReturnEligible_WhenActiveWarrantyMatches() {
        List<Warranty__c> warranties = TestDataFactory.createWarranties(1, false);
        warranties[0].Customer_Email__c = 'buyer@example.com';
        insert warranties;

        Test.startTest();
        List<WarrantyEligibilityService.Response> results = WarrantyEligibilityService.checkEligibility(
            new List<WarrantyEligibilityService.Request>{ buildRequest('BUYER@example.com', null) }
        );
        Test.stopTest();

        Assert.areEqual(1, results.size(), 'Should return one response');
        Assert.isTrue(results[0].isSuccess, 'Action should succeed');
        Assert.isTrue(results[0].eligible, 'Active warranty should be eligible');
        Assert.areEqual('Warranty is active.', results[0].reason, 'Reason should explain eligibility');
        Assert.areEqual('Standard', results[0].warrantyType, 'Warranty type should be returned');
    }

    @isTest
    static void shouldReturnNotEligible_WhenWarrantyStatusIsExpired() {
        List<Warranty__c> warranties = TestDataFactory.createWarranties(1, false);
        warranties[0].Customer_Email__c = 'expired@example.com';
        warranties[0].Warranty_Status__c = 'Expired';
        insert warranties;

        Test.startTest();
        List<WarrantyEligibilityService.Response> results = WarrantyEligibilityService.checkEligibility(
            new List<WarrantyEligibilityService.Request>{ buildRequest('expired@example.com', null) }
        );
        Test.stopTest();

        Assert.isTrue(results[0].isSuccess, 'Action should succeed');
        Assert.isTrue(results[0].eligible == false, 'Expired status should not be eligible');
        Assert.areEqual('Warranty is not active.', results[0].reason, 'Reason should explain status');
    }

    @isTest
    static void shouldReturnNotEligible_WhenEndDateHasPassed() {
        List<Warranty__c> warranties = TestDataFactory.createWarranties(1, false);
        warranties[0].Customer_Email__c = 'past@example.com';
        warranties[0].Warranty_End_Date__c = Date.today().addDays(-1);
        insert warranties;

        Test.startTest();
        List<WarrantyEligibilityService.Response> results = WarrantyEligibilityService.checkEligibility(
            new List<WarrantyEligibilityService.Request>{ buildRequest('past@example.com', null) }
        );
        Test.stopTest();

        Assert.isTrue(results[0].isSuccess, 'Action should succeed');
        Assert.isTrue(results[0].eligible == false, 'Past end date should not be eligible');
        Assert.areEqual('Warranty has expired.', results[0].reason, 'Reason should explain expiry');
    }

    @isTest
    static void shouldReturnNotFound_WhenEmailDoesNotMatch() {
        List<Warranty__c> warranties = TestDataFactory.createWarranties(1, false);
        warranties[0].Customer_Email__c = 'someone@example.com';
        insert warranties;

        Test.startTest();
        List<WarrantyEligibilityService.Response> results = WarrantyEligibilityService.checkEligibility(
            new List<WarrantyEligibilityService.Request>{ buildRequest('nobody@example.com', null) }
        );
        Test.stopTest();

        Assert.isTrue(results[0].isSuccess, 'Action should succeed');
        Assert.isTrue(results[0].eligible == false, 'No match should not be eligible');
        Assert.areEqual('No warranty found for the supplied email.', results[0].reason, 'Reason should report no match');
    }

    @isTest
    static void shouldUseSerialNumber_WhenProvided() {
        List<Warranty__c> warranties = TestDataFactory.createWarranties(2, false);
        for (Warranty__c warranty : warranties) {
            warranty.Customer_Email__c = 'serial@example.com';
        }
        warranties[0].Serial_Number__c = 'SN-ACTIVE';
        warranties[1].Serial_Number__c = 'SN-CLAIMED';
        warranties[1].Warranty_Status__c = 'Claimed';
        insert warranties;

        Test.startTest();
        List<WarrantyEligibilityService.Response> results = WarrantyEligibilityService.checkEligibility(
            new List<WarrantyEligibilityService.Request>{
                buildRequest('serial@example.com', 'sn-active'),
                buildRequest('serial@example.com', 'SN-CLAIMED')
            }
        );
        Test.stopTest();

        Assert.isTrue(results[0].eligible, 'Matching active serial should be eligible');
        Assert.isTrue(results[1].eligible == false, 'Matching claimed serial should not be eligible');
    }

    @isTest
    static void shouldReturnError_WhenEmailIsBlank() {
        Test.startTest();
        List<WarrantyEligibilityService.Response> results = WarrantyEligibilityService.checkEligibility(
            new List<WarrantyEligibilityService.Request>{ buildRequest('   ', null) }
        );
        Test.stopTest();

        Assert.isTrue(results[0].isSuccess == false, 'Blank email should fail');
        Assert.areEqual('VALIDATION', results[0].errorType, 'Error type should be validation');
        Assert.areEqual('Customer email is required.', results[0].errorMessage, 'Error message should explain input issue');
    }

    @isTest
    static void shouldReturnEmpty_WhenRequestsAreEmpty() {
        Test.startTest();
        List<WarrantyEligibilityService.Response> results = WarrantyEligibilityService.checkEligibility(
            new List<WarrantyEligibilityService.Request>()
        );
        Test.stopTest();

        Assert.areEqual(0, results.size(), 'No requests should produce no responses');
    }

    @isTest
    static void shouldHandleBulkRequests_WhenProcessing251() {
        List<Warranty__c> warranties = TestDataFactory.createWarranties(251, true);
        List<WarrantyEligibilityService.Request> requests = new List<WarrantyEligibilityService.Request>();
        for (Warranty__c warranty : warranties) {
            requests.add(buildRequest(warranty.Customer_Email__c, null));
        }

        Test.startTest();
        List<WarrantyEligibilityService.Response> results = WarrantyEligibilityService.checkEligibility(requests);
        Test.stopTest();

        Assert.areEqual(251, results.size(), 'Every request should get a response');
        for (WarrantyEligibilityService.Response result : results) {
            Assert.isTrue(result.isSuccess, 'Bulk request should succeed');
            Assert.isTrue(result.eligible, 'Bulk warranty should be eligible');
        }
    }

    private static WarrantyEligibilityService.Request buildRequest(String email, String serial) {
        WarrantyEligibilityService.Request request = new WarrantyEligibilityService.Request();
        request.customerEmail = email;
        request.serialNumber = serial;
        return request;
    }
}
