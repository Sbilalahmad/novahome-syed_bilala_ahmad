@IsTest
private class WarrantyDataActionParserTest {

    private static WarrantyDataActionParser.Result run(String payload) {
        WarrantyDataActionParser.Request req = new WarrantyDataActionParser.Request();
        req.payload = payload;
        return WarrantyDataActionParser.parse(new List<WarrantyDataActionParser.Request>{ req })[0];
    }

    @IsTest
    static void parsesFlatPayloadWithApiNames() {
        Contact c = new Contact(LastName = 'Parser');
        insert c;
        String endDate = String.valueOf(Date.today().addDays(30));
        String payload = JSON.serialize(new Map<String, Object>{
            'contact_id__c' => c.Id,
            'warranty_end_date__c' => endDate,
            'product_name__c' => 'NovaHome Smart Oven',
            'serial_number__c' => 'NH-SN-24001',
            'warranty_status__c' => 'Active',
            'customer_email__c' => 'parser@example.com'
        });

        WarrantyDataActionParser.Result r = run(payload);

        Assert.areEqual(c.Id, r.contactId);
        Assert.areEqual(Date.valueOf(endDate), r.endDate);
        Assert.areEqual(30, r.daysToExpiry);
        Assert.areEqual('NovaHome Smart Oven', r.productName);
        Assert.areEqual('NH-SN-24001', r.serialNumber);
        Assert.areEqual('Active', r.warrantyStatus);
    }

    @IsTest
    static void parsesWrappedPayloadWithLabelsAndDatetime() {
        String payload = '{"record":[{"Contact Id":"003000000000001","Warranty End Date":"'
            + String.valueOf(Date.today().addDays(-2)) + 'T00:00:00.000Z","Product Name":"Robot Vacuum"}]}';

        WarrantyDataActionParser.Result r = run(payload);

        Assert.areEqual('003000000000001', String.valueOf(r.contactId).left(15));
        Assert.areEqual(-2, r.daysToExpiry);
        Assert.areEqual('Robot Vacuum', r.productName);
    }

    @IsTest
    static void parsesEpochMillisDate() {
        Date d = Date.newInstance(2027, 1, 26);
        Long millis = Datetime.newInstanceGmt(d, Time.newInstance(12, 0, 0, 0)).getTime();
        WarrantyDataActionParser.Result r = run('{"warranty_end_date__c":' + millis + '}');

        Assert.areEqual(d, r.endDate);
        Assert.isNull(r.contactId);
    }

    @IsTest
    static void handlesBlankAndInvalidPayloads() {
        Assert.isNull(run(null).endDate);
        Assert.isNull(run('not json').contactId);
        Assert.isNull(run('[]').productName);
        Assert.isNull(run('"just a string"').productName);
        Assert.isNull(run('{"warranty_end_date__c":"bad"}').endDate);
    }
}
