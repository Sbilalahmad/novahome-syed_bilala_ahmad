public with sharing class CustomerContactGrounding {
    // Grounds the Customer Contact Card prompt template with the five tagged PII fields
    // of one Individual, read from the Data 360 DMOs.
    private static final Pattern SAFE_ID = Pattern.compile('[A-Za-z0-9_-]{1,64}');

    @TestVisible
    private static ConnectApi.CdpQueryOutputV2 mockOutput;
    @TestVisible
    private static String lastSql;

    @InvocableMethod(label='Get Customer Contact Context')
    public static List<Response> getContactContext(List<Request> requests) {
        Response res = new Response();
        String individualId = requests[0].Individual_Id?.trim();

        // The ID goes into the SQL text, so reject anything that is not a plain identifier.
        if (String.isBlank(individualId) || !SAFE_ID.matcher(individualId).matches()) {
            res.Prompt = 'No valid Individual Id was provided.';
            return new List<Response>{ res };
        }

        List<List<Object>> rows = fetchRows(individualId);
        if (rows.isEmpty()) {
            res.Prompt = 'No customer found for the supplied Individual Id.';
            return new List<Response>{ res };
        }

        List<Object> r = rows[0];
        res.Prompt =
            'First Name: ' + text(r[0]) +
            '\nLast Name: ' + text(r[1]) +
            '\nEmail Address: ' + text(r[2]) +
            '\nTelephone Number: ' + text(r[3]) +
            '\nFormatted E164 Phone Number: ' + text(r[4]);
        return new List<Response>{ res };
    }

    private static String text(Object value) {
        return value == null ? 'missing' : String.valueOf(value);
    }

    private static List<List<Object>> fetchRows(String individualId) {
        ConnectApi.CdpQueryInput input = new ConnectApi.CdpQueryInput();
        input.sql =
            'SELECT i.ssot__FirstName__c, i.ssot__LastName__c, e.ssot__EmailAddress__c, ' +
            'p.ssot__TelephoneNumber__c, p.ssot__FormattedE164PhoneNumber__c ' +
            'FROM ssot__Individual__dlm i ' +
            'LEFT JOIN ssot__ContactPointEmail__dlm e ON e.ssot__PartyId__c = i.ssot__Id__c ' +
            'LEFT JOIN ssot__ContactPointPhone__dlm p ON p.ssot__PartyId__c = i.ssot__Id__c ' +
            'WHERE i.ssot__Id__c = \'' + String.escapeSingleQuotes(individualId) + '\' LIMIT 1';

        List<List<Object>> rows = new List<List<Object>>();
        lastSql = input.sql;
        ConnectApi.CdpQueryOutputV2 output = Test.isRunningTest()
            ? mockOutput
            : ConnectApi.CdpQuery.queryAnsiSqlV2(input);
        if (output.data != null) {
            for (ConnectApi.CdpQueryV2Row row : output.data) {
                rows.add(row.rowData);
            }
        }
        return rows;
    }

    public class Request {
        @InvocableVariable(required=true)
        public String Individual_Id;
    }

    public class Response {
        @InvocableVariable
        public String Prompt;
    }
}
