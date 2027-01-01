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

        Case saved = [SELECT CaseNumber, Subject, Description, SuppliedEmail, Origin, Status, Priority, OwnerId FROM Case LIMIT 1];
        Assert.isTrue(result.created);
        Assert.isNotNull(result.caseNumber);
        Assert.areEqual(saved.CaseNumber, result.caseNumber);
        Assert.areEqual('Fridge not cooling after power cut', saved.Subject);
        Assert.areEqual('tom@example.com', saved.SuppliedEmail);
        Assert.areEqual('Web', saved.Origin);
        Assert.areEqual('New', saved.Status);
        Assert.areEqual('Medium', saved.Priority, 'No reason given, so normal priority');
        Assert.isTrue(saved.Description.startsWith('Escalation reason: Other'));
    }

    @IsTest
    static void routesToQueueWithHighPriorityForAngryCustomer() {
        List<Group> queues = [SELECT Id, Name FROM Group WHERE Type = 'Queue' AND DeveloperName = :CreateEscalationCase.QUEUE_NAME];

        CreateEscalationCase.Request request = new CreateEscalationCase.Request();
        request.subject = 'Customer upset about late delivery';
        request.details = 'Order 00000123 is two weeks late.';
        request.customerEmail = 'amy@example.com';
        request.reason = 'Angry customer';

        CreateEscalationCase.Result result = CreateEscalationCase.createCases(
            new List<CreateEscalationCase.Request>{ request })[0];

        Case saved = [SELECT Priority, OwnerId, Description FROM Case LIMIT 1];
        Assert.areEqual('High', saved.Priority);
        Assert.areEqual('High', result.priority);
        Assert.isTrue(saved.Description.startsWith('Escalation reason: Angry customer'));
        if (!queues.isEmpty()) {
            Assert.areEqual(queues[0].Id, saved.OwnerId, 'Case should be owned by the escalation queue');
            Assert.areEqual(queues[0].Name, result.queueName);
        }
    }
}
