/**
 * Reads the JSON payload of a Data Cloud data action event (DataObjectDataChgEvent)
 * for the Warranty data model object and returns the fields the
 * "Warranty Expiring Task" flow needs. Flow cannot parse JSON, so this class does
 * only that; the flow decides and creates the Task.
 *
 * Field keys are matched by name, case-insensitive, so the parser works whether the
 * payload uses the DMO API names (contact_id__c) or labels (Contact Id).
 */
public with sharing class WarrantyDataActionParser {

    public class Request {
        @InvocableVariable(label='Payload JSON' description='PayloadCurrentValue from the data action event' required=true)
        public String payload;
    }

    public class Result {
        @InvocableVariable(label='Contact Id')
        public Id contactId;
        @InvocableVariable(label='Product Name')
        public String productName;
        @InvocableVariable(label='Serial Number')
        public String serialNumber;
        @InvocableVariable(label='Warranty Status')
        public String warrantyStatus;
        @InvocableVariable(label='Warranty End Date')
        public Date endDate;
        @InvocableVariable(label='Days To Expiry' description='Days from today to the end date; negative if already expired')
        public Integer daysToExpiry;
    }

    @InvocableMethod(label='Parse Warranty Data Action Payload' category='Data Cloud')
    public static List<Result> parse(List<Request> requests) {
        List<Result> results = new List<Result>();
        for (Request req : requests) {
            results.add(parseOne(req == null ? null : req.payload));
        }
        return results;
    }

    @TestVisible
    private static Result parseOne(String payload) {
        Result r = new Result();
        Map<String, Object> fields = flatten(payload);
        for (String key : fields.keySet()) {
            String k = key.toLowerCase().replace(' ', '').replace('_', '');
            Object v = fields.get(key);
            if (v == null) {
                continue;
            }
            String s = String.valueOf(v);
            if (k.contains('contact') && s.startsWith('003') && (s.length() == 15 || s.length() == 18)) {
                r.contactId = Id.valueOf(s);
            } else if (k.contains('enddate')) {
                r.endDate = toDate(v);
            } else if (k.contains('product')) {
                r.productName = s;
            } else if (k.contains('serial')) {
                r.serialNumber = s;
            } else if (k.contains('status')) {
                r.warrantyStatus = s;
            }
        }
        if (r.endDate != null) {
            r.daysToExpiry = Date.today().daysBetween(r.endDate);
        }
        return r;
    }

    // Payloads are usually a flat JSON object, but some releases wrap the record
    // in an array or under a key; take the first object found.
    private static Map<String, Object> flatten(String payload) {
        if (String.isBlank(payload)) {
            return new Map<String, Object>();
        }
        Object parsed;
        try {
            parsed = JSON.deserializeUntyped(payload);
        } catch (JSONException e) {
            return new Map<String, Object>();
        }
        for (Integer depth = 0; depth < 5; depth++) {
            if (parsed instanceof List<Object>) {
                List<Object> items = (List<Object>) parsed;
                if (items.isEmpty()) {
                    return new Map<String, Object>();
                }
                parsed = items[0];
            } else if (parsed instanceof Map<String, Object>) {
                Map<String, Object> m = (Map<String, Object>) parsed;
                if (m.size() == 1 && !(m.values()[0] instanceof String)
                        && (m.values()[0] instanceof Map<String, Object> || m.values()[0] instanceof List<Object>)) {
                    parsed = m.values()[0];
                } else {
                    return m;
                }
            } else {
                return new Map<String, Object>();
            }
        }
        return new Map<String, Object>();
    }

    // Accepts "2027-01-26", "2027-01-26T00:00:00.000Z" or epoch milliseconds.
    private static Date toDate(Object v) {
        if (v instanceof Long) {
            return Datetime.newInstance((Long) v).dateGmt();
        }
        if (v instanceof Integer) {
            return Datetime.newInstance(Long.valueOf(String.valueOf(v))).dateGmt();
        }
        if (v instanceof Decimal) {
            return Datetime.newInstance(((Decimal) v).longValue()).dateGmt();
        }
        String s = String.valueOf(v);
        if (s.length() >= 10) {
            try {
                return Date.valueOf(s.substring(0, 10));
            } catch (Exception e) {
                return null;
            }
        }
        return null;
    }
}
