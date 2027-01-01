public with sharing class CreateEscalationCase {
    // Cases created by the agent go to this queue so a human specialist picks them up.
    @TestVisible
    static final String QUEUE_NAME = 'NovaHome_Escalations';

    // Reasons that need a faster human response.
    static final Set<String> HIGH_PRIORITY_REASONS = new Set<String>{
        'Angry customer', 'Repeated lookup failures'
    };

    public class Request {
        @InvocableVariable(required=true description='Short summary of the customer request')
        public String subject;

        @InvocableVariable(description='Full details of the customer request')
        public String details;

        @InvocableVariable(description='Customer email address')
        public String customerEmail;

        @InvocableVariable(description='Why the case is raised: Angry customer, Requested a human, Repeated lookup failures, Warranty claim, or Other')
        public String reason;
    }

    public class Result {
        @InvocableVariable public Boolean created;
        @InvocableVariable public String caseNumber;
        @InvocableVariable public String queueName;
        @InvocableVariable public String priority;
        @InvocableVariable public String message;
    }

    @InvocableMethod(label='Create Escalation Case' description='Creates a support case for human follow-up and routes it to the NovaHome Escalations queue')
    public static List<Result> createCases(List<Request> requests) {
        Group queue = findQueue();

        List<Case> cases = new List<Case>();
        for (Request request : requests) {
            String reason = String.isBlank(request.reason) ? 'Other' : request.reason.trim();
            String details = request.details == null ? '' : request.details;
            Case newCase = new Case(
                Subject = request.subject,
                Description = 'Escalation reason: ' + reason + '\n\n' + details,
                SuppliedEmail = request.customerEmail,
                Origin = 'Web',
                Status = 'New',
                Priority = HIGH_PRIORITY_REASONS.contains(reason) ? 'High' : 'Medium'
            );
            if (queue != null) {
                newCase.OwnerId = queue.Id;
            }
            cases.add(newCase);
        }
        insert cases;

        // CaseNumber is an auto-number set by the database, so read it back after insert.
        Map<Id, Case> saved = new Map<Id, Case>([SELECT Id, CaseNumber, Priority FROM Case WHERE Id IN :cases]);

        List<Result> results = new List<Result>();
        for (Case newCase : cases) {
            Case savedCase = saved.get(newCase.Id);
            Result result = new Result();
            result.created = true;
            result.caseNumber = savedCase.CaseNumber;
            result.priority = savedCase.Priority;
            result.queueName = queue == null ? null : queue.Name;
            result.message = queue == null
                ? 'Support case created.'
                : 'Support case created and sent to the ' + queue.Name + ' queue.';
            results.add(result);
        }
        return results;
    }

    private static Group findQueue() {
        List<Group> queues = [
            SELECT Id, Name FROM Group
            WHERE Type = 'Queue' AND DeveloperName = :QUEUE_NAME
            LIMIT 1
        ];
        return queues.isEmpty() ? null : queues[0];
    }
}
