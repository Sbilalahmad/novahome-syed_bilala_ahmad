/**
 * Structured grounding for the Customer_Product_Help Flex prompt template (D32).
 * Returns today's date, the customer's warranties (CRM) and lifetime value from the
 * Data 360 calculated insight Customer_Lifetime_Value__cio (through GetCustomerValue)
 * as plain text. The template adds unstructured context (product manual chunks)
 * through its retriever.
 */
public with sharing class CustomerProductContext {
    public class Request {
        @InvocableVariable(required=true description='Contact Id of the customer')
        public String customerId;
    }

    public class Response {
        @InvocableVariable
        public String Prompt;
    }

    @InvocableMethod(
        label='Get Customer Product Context'
        description='Today\'s date, warranties and lifetime value for a customer'
    )
    public static List<Response> getContext(List<Request> requests) {
        List<Response> responses = new List<Response>();
        for (Request req : requests) {
            Response res = new Response();
            res.Prompt = build(req.customerId);
            responses.add(res);
        }
        return responses;
    }

    private static String build(String customerId) {
        Date today = Date.today();
        List<String> lines = new List<String>{ 'Today: ' + String.valueOf(today) };
        List<Contact> contacts = String.isBlank(customerId) ? new List<Contact>()
            : [SELECT Id, Name, Email FROM Contact WHERE Id = :customerId LIMIT 1];
        if (contacts.isEmpty()) {
            lines.add('No customer record was found.');
            return String.join(lines, '\n');
        }
        Contact c = contacts[0];
        lines.add('Customer: ' + c.Name);

        List<Warranty__c> warranties = [
            SELECT Product_Name__c, Serial_Number__c, Warranty_Type__c, Warranty_End_Date__c
            FROM Warranty__c
            WHERE Contact__c = :c.Id
            ORDER BY Warranty_End_Date__c DESC
            LIMIT 10
        ];
        if (warranties.isEmpty()) {
            lines.add('Warranties: none on record.');
        } else {
            lines.add('Warranties:');
            for (Warranty__c w : warranties) {
                String state = w.Warranty_End_Date__c == null ? 'end date unknown'
                    : (w.Warranty_End_Date__c < today ? 'expired' : 'active');
                lines.add('- ' + w.Product_Name__c
                    + ' (serial ' + valueOrNone(w.Serial_Number__c)
                    + ', ' + valueOrNone(w.Warranty_Type__c)
                    + ') ends ' + String.valueOf(w.Warranty_End_Date__c)
                    + ': ' + state);
            }
        }

        if (String.isBlank(c.Email)) {
            lines.add('Lifetime value: unknown (no email on record).');
        } else {
            GetCustomerValue.Request valueRequest = new GetCustomerValue.Request();
            valueRequest.customerEmail = c.Email;
            GetCustomerValue.Result value = GetCustomerValue.getValue(
                new List<GetCustomerValue.Request>{ valueRequest })[0];
            lines.add(value.found
                ? 'Lifetime value (Data 360 insight): ' + value.lifetimeValue + ' over '
                    + value.orderCount + ' orders, ' + value.valueTier + ' tier'
                : 'Lifetime value: not found in Data 360.');
        }
        return String.join(lines, '\n');
    }

    private static String valueOrNone(String value) {
        return String.isBlank(value) ? 'none' : value;
    }
}
