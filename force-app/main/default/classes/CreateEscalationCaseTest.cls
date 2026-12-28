@IsTest
private class CreateEscalationCaseTest {
    @IsTest
    static void createsCaseAndReturnsNumber() {
        CreateEscalationCase.Request request = new CreateEscalationCase.Request();
        request.subject = 'Fridge not cooling after power cut';
        request.details = 'RF-21 shown; customer wants a technician visit.';
        request.customerEmail = 'tom@example.com';

        CreateEscalationCase.Result result = CreateEscalationCase.createCases(
            new List<CreateEscalationCase.Request>{ request })[0];

        Case saved = [SELECT CaseNumber, Subject, Description, SuppliedEmail, Origin, Status FROM Case LIMIT 1];
        Assert.isTrue(result.created);
        Assert.isNotNull(result.caseNumber);
        Assert.areEqual(saved.CaseNumber, result.caseNumber);
        Assert.areEqual('Fridge not cooling after power cut', saved.Subject);
        Assert.areEqual('tom@example.com', saved.SuppliedEmail);
        Assert.areEqual('Web', saved.Origin);
        Assert.areEqual('New', saved.Status);
    }
}
