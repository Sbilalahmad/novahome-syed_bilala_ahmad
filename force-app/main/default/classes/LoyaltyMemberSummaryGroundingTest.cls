@isTest
private class LoyaltyMemberSummaryGroundingTest {

    // Helper: creates and inserts a member
    private static Loyalty_Member__c makeMember(String email, String status, Decimal points) {
        Loyalty_Member__c m = new Loyalty_Member__c(
            First_Name__c = 'Test',
            Last_Name__c = 'Member',
            Email__c = email,
            Member_Status__c = status,
            Loyalty_Points__c = points
        );
        insert m;
        return m;
    }

    // Helper: runs the grounding method for one email and returns the Prompt text
    private static String runFor(String email) {
        LoyaltyMemberSummaryGrounding.Request req = new LoyaltyMemberSummaryGrounding.Request();
        req.Member_Email = email;
        return LoyaltyMemberSummaryGrounding.getMemberContext(
            new List<LoyaltyMemberSummaryGrounding.Request>{ req }
        )[0].Prompt;
    }

    @isTest
    static void activeMemberWithPointsCanRedeem() {
        // Arrange
        makeMember('active@example.com', 'Active', 200);

        // Act
        String prompt = runFor('active@example.com');

        // Assert
        Assert.isTrue(prompt.contains('Can Redeem: Yes'), 'Active member with points should be able to redeem');
        Assert.isTrue(prompt.contains('Loyalty Points: 200'), 'Points should appear in the prompt');
    }

    @isTest
    static void suspendedMemberCannotRedeem() {
        makeMember('suspended@example.com', 'Suspended', 500);

        String prompt = runFor('suspended@example.com');

        Assert.isTrue(prompt.contains('Can Redeem: No'), 'Suspended member should not be able to redeem');
        Assert.isTrue(prompt.contains('Suspended'), 'The reason should name the status');
    }

    @isTest
    static void activeMemberWithZeroPointsCannotRedeem() {
        makeMember('nopoints@example.com', 'Active', 0);

        String prompt = runFor('nopoints@example.com');

        Assert.isTrue(prompt.contains('Can Redeem: No. Member has no points.'), 'Active member with 0 points should not redeem');
    }

    @isTest
    static void emailMatchIgnoresCaseAndSpaces() {
        makeMember('mixed@example.com', 'Active', 50);

        String prompt = runFor('  MIXED@Example.com ');

        Assert.isTrue(prompt.contains('Email: mixed@example.com'), 'Lookup should ignore case and surrounding spaces');
    }

    @isTest
    static void blankFieldsShowMissing() {
        insert new Loyalty_Member__c(First_Name__c = 'Empty', Email__c = 'empty@example.com');

        String prompt = runFor('empty@example.com');

        Assert.isTrue(prompt.contains('Membership Tier: Missing'), 'Blank fields should say Missing, not null');
        Assert.isFalse(prompt.contains('null'), 'The word null should never reach the prompt');
    }

    @isTest
    static void unknownEmailIsReported() {
        String prompt = runFor('nobody@example.com');

        Assert.isTrue(prompt.contains('No loyalty member found'), 'Unknown email should be stated, not invented');
    }

    @isTest
    static void blankEmailIsRejected() {
        String prompt = runFor('');

        Assert.areEqual('Email is required.', prompt, 'Blank email should return the validation message');
    }
}
