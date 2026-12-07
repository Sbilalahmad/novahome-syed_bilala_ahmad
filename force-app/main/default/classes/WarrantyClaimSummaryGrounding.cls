public with sharing class WarrantyClaimSummaryGrounding {
    // Grounds the Warranty Claim Summary prompt template with one warranty record.
    @InvocableMethod(label='Get Warranty Claim Context')
    public static List<Response> getClaimContext(List<Request> requests) {
        Request req = requests[0];
        Response res = new Response();

        if (String.isBlank(req.Warranty_Number)) {
            res.Prompt = 'No warranty number was provided.';
            return new List<Response>{ res };
        }

        List<Warranty__c> rows = [
            SELECT Name, Product_Name__c, Serial_Number__c, Warranty_Status__c, Warranty_Type__c,
                   Warranty_Start_Date__c, Warranty_End_Date__c, Warranty_Description__c, Customer_Email__c,
                   Loyalty_Member__r.Name, Loyalty_Member__r.First_Name__c,
                   Loyalty_Member__r.Last_Name__c, Loyalty_Member__r.Phone__c
            FROM Warranty__c
            WHERE Name = :req.Warranty_Number
            LIMIT 1
        ];

        if (rows.isEmpty()) {
            res.Prompt = 'No warranty record found for ' + req.Warranty_Number + '.';
            return new List<Response>{ res };
        }

        Warranty__c w = rows[0];
        String customerName = (w.Loyalty_Member__r == null)
            ? null
            : (w.Loyalty_Member__r.First_Name__c + ' ' + w.Loyalty_Member__r.Last_Name__c).trim();
        String phone = (w.Loyalty_Member__r == null) ? null : w.Loyalty_Member__r.Phone__c;

        // Status alone is not enough: a record can stay Active after its end date.
        Boolean inCoverage = w.Warranty_Status__c == 'Active'
            && w.Warranty_End_Date__c != null
            && w.Warranty_End_Date__c >= Date.today();

        res.Prompt =
            'Warranty Number: ' + w.Name +
            '\nCustomer Name: ' + customerName +
            '\nCustomer Email: ' + w.Customer_Email__c +
            '\nCustomer Phone: ' + phone +
            '\nProduct: ' + w.Product_Name__c +
            '\nSerial Number: ' + w.Serial_Number__c +
            '\nWarranty Status: ' + w.Warranty_Status__c +
            '\nWarranty Type: ' + w.Warranty_Type__c +
            '\nStart Date: ' + String.valueOf(w.Warranty_Start_Date__c) +
            '\nEnd Date: ' + String.valueOf(w.Warranty_End_Date__c) +
            '\nIn Coverage Today: ' + (inCoverage
                ? 'Yes. A new claim can proceed.'
                : 'No. A new claim cannot proceed under this warranty.') +
            '\nDescription: ' + w.Warranty_Description__c;

        return new List<Response>{ res };
    }

    public class Request {
        @InvocableVariable(required=true)
        public String Warranty_Number;
    }

    public class Response {
        @InvocableVariable
        public String Prompt;
    }
}
