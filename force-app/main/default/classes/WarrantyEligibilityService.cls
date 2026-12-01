/**
 * Checks warranty eligibility for Flow and Agentforce callers.
 */
public with sharing class WarrantyEligibilityService {
    private static final String ACTIVE_STATUS = 'Active';
    private static final String NO_WARRANTY = 'No warranty found for the supplied email.';
    private static final String GENERIC_ERROR = 'Unable to check warranty eligibility. Please try again.';

    /**
     * Checks the latest matching warranty for each request.
     * @param requests Customer email with optional serial number
     * @return One response per request with eligibility and reason
     */
    @InvocableMethod(
        label='Check Warranty Eligibility'
        description='Checks whether a customer has an active warranty and returns the reason.'
        category='Warranty'
    )
    public static List<Response> checkEligibility(List<Request> requests) {
        List<Response> responses = new List<Response>();
        if (requests == null || requests.isEmpty()) {
            return responses;
        }

        Set<String> emails = new Set<String>();
        for (Request request : requests) {
            Response response = new Response();
            response.eligible = false;
            responses.add(response);

            if (request == null || String.isBlank(request.customerEmail)) {
                response.isSuccess = false;
                response.errorMessage = 'Customer email is required.';
                response.errorType = 'VALIDATION';
                continue;
            }
            emails.add(normalize(request.customerEmail));
        }

        if (emails.isEmpty()) {
            return responses;
        }

        Map<String, Warranty__c> latestByEmail = new Map<String, Warranty__c>();
        Map<String, Warranty__c> latestByEmailSerial = new Map<String, Warranty__c>();
        try {
            for (Warranty__c warranty : [
                SELECT Customer_Email__c, Serial_Number__c, Warranty_Status__c,
                       Warranty_End_Date__c, Warranty_Type__c
                FROM Warranty__c
                WHERE Customer_Email__c IN :emails
                WITH USER_MODE
                ORDER BY Warranty_End_Date__c DESC NULLS LAST
                LIMIT 2000
            ]) {
                String email = normalize(warranty.Customer_Email__c);
                String serial = normalize(warranty.Serial_Number__c);
                if (!latestByEmail.containsKey(email)) {
                    latestByEmail.put(email, warranty);
                }
                if (String.isNotBlank(serial)) {
                    String serialKey = email + '|' + serial;
                    if (!latestByEmailSerial.containsKey(serialKey)) {
                        latestByEmailSerial.put(serialKey, warranty);
                    }
                }
            }
        } catch (Exception queryError) {
            for (Response response : responses) {
                if (response.isSuccess == null) {
                    response.isSuccess = false;
                    response.errorMessage = GENERIC_ERROR;
                    response.errorType = queryError.getTypeName();
                }
            }
            return responses;
        }

        for (Integer index = 0; index < requests.size(); index++) {
            Response response = responses[index];
            if (response.isSuccess != null) {
                continue;
            }

            Request request = requests[index];
            String email = normalize(request.customerEmail);
            String serial = normalize(request.serialNumber);
            Warranty__c warranty = String.isBlank(serial)
                ? latestByEmail.get(email)
                : latestByEmailSerial.get(email + '|' + serial);

            if (warranty == null) {
                response.reason = NO_WARRANTY;
                response.isSuccess = true;
                continue;
            }

            Boolean isActive = ACTIVE_STATUS.equalsIgnoreCase(warranty.Warranty_Status__c);
            Boolean notExpired = warranty.Warranty_End_Date__c != null
                && warranty.Warranty_End_Date__c >= Date.today();
            response.eligible = isActive && notExpired;
            response.reason = !isActive
                ? 'Warranty is not active.'
                : (notExpired ? 'Warranty is active.' : 'Warranty has expired.');
            response.warrantyType = warranty.Warranty_Type__c;
            response.endDate = warranty.Warranty_End_Date__c == null
                ? null
                : String.valueOf(warranty.Warranty_End_Date__c);
            response.isSuccess = true;
        }
        return responses;
    }

    private static String normalize(String value) {
        return String.isBlank(value) ? '' : value.trim().toLowerCase();
    }

    /**
     * Input for a warranty eligibility check.
     */
    public class Request {
        @InvocableVariable(label='Customer Email' description='Email address on the warranty' required=true)
        public String customerEmail;

        @InvocableVariable(label='Serial Number' description='Optional product serial number' required=false)
        public String serialNumber;
    }

    /**
     * Output from a warranty eligibility check.
     */
    public class Response {
        @InvocableVariable(label='Eligible' description='Whether an active warranty covers the product')
        public Boolean eligible;

        @InvocableVariable(label='Reason' description='Explanation of the eligibility result')
        public String reason;

        @InvocableVariable(label='Warranty Type' description='Coverage level of the matching warranty')
        public String warrantyType;

        @InvocableVariable(label='End Date' description='Last covered date of the matching warranty')
        public String endDate;

        @InvocableVariable(label='Success' description='Whether the action completed successfully')
        public Boolean isSuccess;

        @InvocableVariable(label='Error Message' description='Error details if the action failed')
        public String errorMessage;

        @InvocableVariable(label='Error Type' description='Exception type if the action failed')
        public String errorType;
    }
}
