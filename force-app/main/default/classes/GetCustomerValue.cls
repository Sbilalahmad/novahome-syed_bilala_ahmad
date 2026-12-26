/**
 * D30: Agent action that returns a customer's lifetime value (CLV) from Data 360.
 * Path: email -> Contact Point Email -> unified individual (ruleset NOVA) -> Customer_Lifetime_Value__cio.
 */
public with sharing class GetCustomerValue {
    public class Request {
        @InvocableVariable(required=true description='Customer email address')
        public String customerEmail;
    }

    public class Result {
        @InvocableVariable public Boolean found;
        @InvocableVariable public String message;
        @InvocableVariable public Decimal lifetimeValue;
        @InvocableVariable public Integer orderCount;
        @InvocableVariable public Decimal avgOrderValue;
        @InvocableVariable public String valueTier;
    }

    // Data 360 queries cannot run in Apex tests, so tests set these rows instead.
    @TestVisible private static List<List<Object>> mockRows;

    @InvocableMethod(label='Get Customer Value' description='Returns customer lifetime value from Data 360 for an email address')
    public static List<Result> getValue(List<Request> requests) {
        List<Result> results = new List<Result>();
        for (Request request : requests) {
            results.add(lookup(request.customerEmail));
        }
        return results;
    }

    private static Result lookup(String email) {
        Result result = new Result();
        result.found = false;
        String clean = email == null ? '' : email.trim().toLowerCase();
        // Only plain email characters are allowed, so the value is safe to put in the SQL text.
        if (!Pattern.matches('[a-z0-9._%+\\-]+@[a-z0-9.\\-]+', clean)) {
            result.message = 'Please provide a valid email address.';
            return result;
        }

        String sql = 'SELECT c.lifetime_value__c, c.order_count__c, c.avg_order_value__c '
            + 'FROM ssot__ContactPointEmail__dlm e '
            + 'JOIN UnifiedLinkssotIndividualNova__dlm l ON l.SourceRecordId__c = e.ssot__PartyId__c '
            + 'JOIN Customer_Lifetime_Value__cio c ON c.customer_id__c = l.UnifiedRecordId__c '
            + 'WHERE LOWER(e.ssot__EmailAddress__c) = \'' + clean + '\' LIMIT 1';

        List<List<Object>> rows = new List<List<Object>>();
        try {
            if (Test.isRunningTest()) {
                rows = mockRows == null ? rows : mockRows;
            } else {
                ConnectApi.CdpQueryInput input = new ConnectApi.CdpQueryInput();
                input.sql = sql;
                ConnectApi.CdpQueryOutputV2 output = ConnectApi.CdpQuery.queryAnsiSqlV2(input);
                if (output.data != null) {
                    for (ConnectApi.CdpQueryV2Row row : output.data) {
                        rows.add(row.rowData);
                    }
                }
            }
        } catch (Exception e) {
            result.message = 'Customer value is not available right now: ' + e.getMessage();
            return result;
        }

        if (rows.isEmpty()) {
            result.message = 'No customer value found for that email.';
            return result;
        }
        List<Object> row = rows[0];
        result.found = true;
        result.lifetimeValue = toDecimal(row[0]).setScale(2);
        result.orderCount = toDecimal(row[1]).intValue();
        result.avgOrderValue = toDecimal(row[2]).setScale(2);
        result.valueTier = result.lifetimeValue >= 5000 ? 'High'
            : (result.lifetimeValue >= 1500 ? 'Medium' : 'Standard');
        result.message = 'Customer value found.';
        return result;
    }

    private static Decimal toDecimal(Object value) {
        return value == null ? 0 : Decimal.valueOf(String.valueOf(value));
    }
}
